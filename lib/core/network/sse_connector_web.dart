import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'auth_session_manager.dart';

@JS('EventSource')
extension type _JSEventSource._(JSObject _) implements JSObject {
  external factory _JSEventSource(String url);
  external int get readyState;
  external set onopen(JSFunction? handler);
  external set onmessage(JSFunction? handler);
  external set onerror(JSFunction? handler);
  external void close();
}

@JS('MessageEvent')
extension type _JSMessageEvent._(JSObject _) implements JSObject {
  external JSAny? get data;
}

const String _globalPoolKey = '__tcActiveEventSources';

/// Fecha quaisquer conexões `EventSource` órfãs deixadas no navegador antes de um Hot Restart,
/// evitando esgotar o limite de conexões HTTP/1.1 do Chrome para `localhost:5000`.
void cleanupStaleSseConnections() {
  try {
    final existing = globalContext.getProperty<JSAny?>(_globalPoolKey.toJS);
    if (existing != null && existing.isA<JSArray>()) {
      final list = (existing as JSArray).toDart;
      for (final item in list) {
        if (item != null && item.isA<JSObject>()) {
          try {
            (item as JSObject).callMethod('close'.toJS);
          } catch (_) {}
        }
      }
    }
    globalContext.setProperty(_globalPoolKey.toJS, <JSAny?>[].toJS);
  } catch (_) {}
}

void _registerEventSource(_JSEventSource es) {
  try {
    final existing = globalContext.getProperty<JSAny?>(_globalPoolKey.toJS);
    final List<JSAny?> current =
        (existing != null && existing.isA<JSArray>())
            ? List<JSAny?>.from((existing as JSArray).toDart)
            : <JSAny?>[];
    current.add(es);
    globalContext.setProperty(_globalPoolKey.toJS, current.toJS);
  } catch (_) {}
}

void _unregisterEventSource(_JSEventSource es) {
  try {
    final existing = globalContext.getProperty<JSAny?>(_globalPoolKey.toJS);
    if (existing != null && existing.isA<JSArray>()) {
      final list = List<JSAny?>.from((existing as JSArray).toDart);
      list.remove(es);
      globalContext.setProperty(_globalPoolKey.toJS, list.toJS);
    }
  } catch (_) {}
}

/// Usa o `EventSource` nativo do navegador (idêntico ao exemplo JS `new EventSource(url)`),
/// entregando cada mensagem SSE instantaneamente e reconectando de forma nativa.
Stream<String> connectSseStream(String url) {
  late StreamController<String> controller;
  _JSEventSource? eventSource;
  Timer? reconnectTimer;
  bool isActive = true;
  int consecutiveErrors = 0;
  int refreshReconnectAttempts = 0;
  const int maxConsecutiveErrors = 3;
  const int maxRefreshReconnectAttempts = 3;

  void closeCurrentEventSource() {
    final es = eventSource;
    eventSource = null;
    if (es != null) {
      try {
        es.onopen = null;
        es.onmessage = null;
        es.onerror = null;
        es.close();
      } catch (_) {}
      _unregisterEventSource(es);
    }
  }

  void stop() {
    isActive = false;
    reconnectTimer?.cancel();
    reconnectTimer = null;
    closeCurrentEventSource();
    if (!controller.isClosed) {
      unawaited(controller.close());
    }
  }

  late Future<void> Function() start;

  Future<void> recoverWithFreshToken() async {
    if (!isActive || controller.isClosed) return;
    if (refreshReconnectAttempts >= maxRefreshReconnectAttempts) {
      stop();
      return;
    }
    refreshReconnectAttempts++;
    closeCurrentEventSource();

    final refreshed = await AuthSessionManager.instance.ensureValidAccessToken(
      forceRefresh: true,
    );
    if (!isActive || controller.isClosed) return;
    if (refreshed == null || refreshed.isEmpty) {
      stop();
      return;
    }

    consecutiveErrors = 0;
    reconnectTimer?.cancel();
    reconnectTimer = Timer(const Duration(seconds: 2), () {
      if (isActive && !controller.isClosed) {
        unawaited(start());
      }
    });
  }

  start = () async {
    try {
      if (!isActive || controller.isClosed) return;
      final token = await AuthSessionManager.instance.ensureValidAccessToken();
      if (!isActive || controller.isClosed) return;
      if (token == null || token.isEmpty) {
        stop();
        return;
      }

      final sep = url.contains('?') ? '&' : '?';
      final targetUrl = '$url${sep}access_token=${Uri.encodeComponent(token)}';

      final es = _JSEventSource(targetUrl);
      eventSource = es;
      _registerEventSource(es);

      es.onopen = ((JSAny? _) {
        consecutiveErrors = 0;
        refreshReconnectAttempts = 0;
      }).toJS;

      es.onmessage = ((_JSMessageEvent event) {
        if (!isActive || controller.isClosed) return;
        consecutiveErrors = 0;
        refreshReconnectAttempts = 0;
        final rawData = event.data;
        if (rawData != null && rawData.isA<JSString>()) {
          final text = (rawData as JSString).toDart.trim();
          if (text.isNotEmpty && !controller.isClosed) {
            controller.add(text);
          }
        }
      }).toJS;

      es.onerror = ((JSAny? _) {
        if (!isActive || controller.isClosed) {
          stop();
          return;
        }
        consecutiveErrors++;
        // Em readyState == 2 (CLOSED) ou erros consecutivos (ex: JWT 15min expirado),
        // tenta renovar o token uma vez antes de encerrar o stream.
        if (es.readyState == 2 || consecutiveErrors >= maxConsecutiveErrors) {
          unawaited(recoverWithFreshToken());
        }
      }).toJS;
    } catch (_) {
      if (isActive) {
        stop();
      }
    }
  };

  controller = StreamController<String>(
    onListen: () => unawaited(start()),
    onCancel: stop,
  );

  return controller.stream;
}
