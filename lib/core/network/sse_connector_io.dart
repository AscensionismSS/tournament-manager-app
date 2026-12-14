import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'auth_session_manager.dart';

/// Implementação IO (Desktop/Mobile) de conexão Server-Sent Events (SSE).
void cleanupStaleSseConnections() {
  // No-op fora do navegador Web
}

/// Calcula o atraso de reconexão SSE com backoff exponencial limitado a 30s.
@visibleForTesting
Duration computeSseReconnectDelay(int attempt) {
  final clampedAttempt = attempt < 0 ? 0 : (attempt > 4 ? 4 : attempt);
  final seconds = (2 << clampedAttempt).clamp(2, 30);
  return Duration(seconds: seconds);
}

Stream<String> connectSseStream(String url) {
  return connectSseStreamWithClient(
    url,
    clientFactory: http.Client.new,
    tokenProvider: AuthSessionManager.instance.ensureValidAccessToken,
    forceRefreshTokenProvider: () =>
        AuthSessionManager.instance.ensureValidAccessToken(forceRefresh: true),
  );
}

@visibleForTesting
Stream<String> connectSseStreamWithClient(
  String url, {
  required http.Client Function() clientFactory,
  required Future<String?> Function() tokenProvider,
  Future<String?> Function()? forceRefreshTokenProvider,
  Duration Function(int attempt)? backoffStrategy,
}) {
  late StreamController<String> controller;
  http.Client? client;
  StreamSubscription<String>? sub;
  Timer? reconnectTimer;
  bool isActive = true;
  int retryAttempt = 0;
  bool hasRetried401WithRefresh = false;
  String? overrideTokenOnce;
  final resolveDelay = backoffStrategy ?? computeSseReconnectDelay;

  void stopStream() {
    isActive = false;
    reconnectTimer?.cancel();
    reconnectTimer = null;
    unawaited(sub?.cancel());
    sub = null;
    client?.close();
    client = null;
    if (!controller.isClosed) {
      unawaited(controller.close());
    }
  }

  late Future<void> Function() connect;

  void scheduleReconnect() {
    if (!isActive || controller.isClosed) return;
    reconnectTimer?.cancel();
    final delay = resolveDelay(retryAttempt++);
    reconnectTimer = Timer(delay, () => unawaited(connect()));
  }

  connect = () async {
    if (!isActive || controller.isClosed) return;
    unawaited(sub?.cancel());
    sub = null;
    client?.close();
    client = clientFactory();

    try {
      final token = overrideTokenOnce ?? await tokenProvider();
      overrideTokenOnce = null;
      if (!isActive || controller.isClosed) {
        client?.close();
        client = null;
        return;
      }

      final request = http.Request('GET', Uri.parse(url));
      request.headers['Accept'] = 'text/event-stream';
      request.headers['Cache-Control'] = 'no-cache';
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      final response = await client!.send(request);
      if (!isActive || controller.isClosed) {
        client?.close();
        client = null;
        return;
      }

      if (response.statusCode == 401 &&
          !hasRetried401WithRefresh &&
          forceRefreshTokenProvider != null) {
        hasRetried401WithRefresh = true;
        final refreshed = await forceRefreshTokenProvider();
        if (refreshed != null && refreshed.isNotEmpty) {
          overrideTokenOnce = refreshed;
          client?.close();
          client = null;
          scheduleReconnect();
          return;
        }
      }

      if (response.statusCode == 401 || response.statusCode == 403) {
        stopStream();
        return;
      }

      if (response.statusCode != 200) {
        client?.close();
        client = null;
        scheduleReconnect();
        return;
      }

      retryAttempt = 0;
      hasRetried401WithRefresh = false;
      sub = response.stream
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen(
        (line) {
          if (!isActive || controller.isClosed) return;
          final trimmed = line.trim();
          if (trimmed.startsWith('data:')) {
            final payload = trimmed.substring(5).trim();
            if (payload.isNotEmpty && !controller.isClosed) {
              controller.add(payload);
            }
          }
        },
        onError: (_) {
          scheduleReconnect();
        },
        onDone: () {
          scheduleReconnect();
        },
        cancelOnError: true,
      );
    } catch (_) {
      client?.close();
      client = null;
      scheduleReconnect();
    }
  };

  controller = StreamController<String>(
    onListen: () => unawaited(connect()),
    onCancel: stopStream,
  );

  return controller.stream;
}
