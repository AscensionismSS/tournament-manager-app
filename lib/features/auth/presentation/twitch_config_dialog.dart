import 'package:flutter/material.dart';
import '../../../core/network/api_client.dart' show ApiException;
import '../../../core/shared_widgets/shared_widgets.dart';
import '../../../core/theme/theme.dart';
import '../../../core/utils/auth_input_rules.dart';
import '../../../core/utils/safe_url_launcher.dart';
import '../controllers/user_profile_controller.dart';
import '../models/login_response.dart';

/// Modal padronizado para vinculação opcional do canal da Twitch na conta do usuário.
/// - Sincroniza o estado atual via `GET /api/v1/auth/me`
/// - Permite vincular/atualizar (`PUT /api/v1/auth/twitch`) ou desvincular (`DELETE /api/v1/auth/twitch`)
/// - Atualiza imediatamente `TokenStorage.profileNotifier` e `TsurusLiveController.liveCountNotifier`.
class TwitchConfigDialog extends StatefulWidget {
  final LoginResponse? currentProfile;

  const TwitchConfigDialog({
    super.key,
    this.currentProfile,
  });

  static Future<bool?> show(
    BuildContext context, {
    LoginResponse? currentProfile,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.75),
      builder: (_) => TwitchConfigDialog(currentProfile: currentProfile),
    );
  }

  @override
  State<TwitchConfigDialog> createState() => _TwitchConfigDialogState();
}

class _TwitchConfigDialogState extends State<TwitchConfigDialog> {
  late final TextEditingController _channelController;
  String? _linkedLogin;
  String? _linkedChannelUrl;
  bool _showInTsurusLive = true;
  bool _isSaving = false;
  bool _isUnlinking = false;
  bool _hasEdited = false;
  bool _hasEditedVisibility = false;

  bool get _isBusy => _isSaving || _isUnlinking;
  bool get _isLinked => _linkedLogin != null && _linkedLogin!.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _linkedLogin = widget.currentProfile?.twitchLogin;
    _linkedChannelUrl = widget.currentProfile?.twitchChannelUrl;
    _showInTsurusLive = widget.currentProfile?.showInTsurusLive ?? true;
    _channelController = TextEditingController(text: _linkedLogin ?? '');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncFromAuthMe();
    });
  }

  Future<void> _syncFromAuthMe() async {
    try {
      final updated = await UserProfileController.syncCurrentProfile();
      if (!mounted || updated == null) return;
      setState(() {
        _linkedLogin = updated.twitchLogin;
        _linkedChannelUrl = updated.twitchChannelUrl;
        if (!_hasEdited) {
          _channelController.text = updated.twitchLogin ?? '';
        }
        if (!_hasEditedVisibility) {
          _showInTsurusLive = updated.showInTsurusLive;
        }
      });
    } catch (_) {}
  }

  Future<void> _handleSave() async {
    final raw = _channelController.text.trim();
    if (raw.isEmpty) {
      if (_isLinked) {
        await _handleUnlink();
        return;
      }
      AppFeedback.showWarning(
        context,
        message: 'Informe o nick ou link do seu canal da Twitch.',
      );
      return;
    }

    final validationError = AuthInputRules.validateTwitchChannel(raw);
    if (validationError != null) {
      AppFeedback.showWarning(
        context,
        message: validationError,
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final status = await UserProfileController.updateTwitchChannel(
        channel: raw,
        showInTsurusLive: _showInTsurusLive,
      );

      if (!mounted) return;
      AppFeedback.showSuccess(
        context,
        title: 'TWITCH VINCULADA',
        message: status.twitchLogin != null
            ? 'Canal twitch.tv/${status.twitchLogin} salvo com sucesso!'
            : 'Canal da Twitch atualizado.',
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) {
        AppFeedback.showError(context, message: e.message);
      }
    } catch (_) {
      if (mounted) {
        AppFeedback.showError(
          context,
          message: 'Falha ao salvar canal da Twitch. Verifique sua conexão.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _handleUnlink() async {
    setState(() => _isUnlinking = true);
    try {
      await UserProfileController.unlinkTwitchChannel();

      if (!mounted) return;
      AppFeedback.showSuccess(
        context,
        title: 'TWITCH DESVINCULADA',
        message: 'Seu canal da Twitch foi removido da conta.',
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) {
        AppFeedback.showError(context, message: e.message);
      }
    } catch (_) {
      if (mounted) {
        AppFeedback.showError(
          context,
          message: 'Falha ao desvincular canal da Twitch.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUnlinking = false);
      }
    }
  }

  @override
  void dispose() {
    _channelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      icon: Icons.live_tv_rounded,
      iconColor: AppColors.primaryNeon,
      title: 'CANAL DA TWITCH',
      maxWidth: 460,
      onClose: _isBusy ? null : () => Navigator.of(context).pop(false),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppInput(
            controller: _channelController,
            enabled: !_isBusy,
            labelText: 'Canal da Twitch',
            hintText: 'Ex: tsurus, @tsurus ou twitch.tv/tsurus',
            prefixIcon: Icons.live_tv_rounded,
            suffixIcon: _isLinked &&
                    _linkedChannelUrl != null &&
                    _linkedChannelUrl!.isNotEmpty
                ? AppIconButton(
                    icon: Icons.open_in_new_rounded,
                    size: AppIconButtonSize.small,
                    variant: AppIconButtonVariant.ghost,
                    tooltip: 'Abrir twitch.tv/$_linkedLogin',
                    onPressed: () => SafeUrlLauncher.open(
                      context,
                      _linkedChannelUrl!,
                      platformName: 'Twitch',
                    ),
                  )
                : null,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            enableSuggestions: false,
            onChanged: (_) => _hasEdited = true,
            onFieldSubmitted: (_) {
              if (!_isBusy) _handleSave();
            },
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 14,
                color: AppColors.dotaGold,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Opcional — aceita nick, @nick ou link da Twitch.',
                  style: TextStyle(
                    color: AppColors.textSecondary.withValues(alpha: 0.85),
                    fontSize: 11.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            borderColor: AppColors.border.withValues(alpha: 0.75),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Listar na aba Tsurus Live',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Exibe seu canal em Ao Vivo e Streamers da Comunidade.',
                        style: TextStyle(
                          color: AppColors.textSecondary.withValues(alpha: 0.85),
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Switch.adaptive(
                  value: _showInTsurusLive,
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.primaryNeon,
                  inactiveThumbColor: AppColors.textSecondary,
                  inactiveTrackColor: AppColors.canvasSurface,
                  onChanged: _isBusy
                      ? null
                      : (value) {
                          setState(() {
                            _hasEditedVisibility = true;
                            _showInTsurusLive = value;
                          });
                        },
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        if (_isLinked)
          AppButton.danger(
            text: 'DESVINCULAR',
            size: AppButtonSize.medium,
            isLoading: _isUnlinking,
            onPressed: _isBusy ? null : _handleUnlink,
          ),
        AppCancelButton(
          height: 44,
          label: 'CANCELAR',
          onPressed: _isBusy ? null : () => Navigator.of(context).pop(false),
        ),
        AppConfirmButton(
          height: 44,
          label: _isLinked ? 'SALVAR' : 'VINCULAR',
          isLoading: _isSaving,
          backgroundColor: AppColors.primaryNeon,
          onPressed: _isBusy ? null : _handleSave,
        ),
      ],
    );
  }
}
