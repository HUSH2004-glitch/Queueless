import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/network/ws_client.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/shared/widgets/neu_pill.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';
import 'package:mobile/shared/widgets/status_dot.dart';

class QueueConnectionIndicator extends ConsumerWidget {
  const QueueConnectionIndicator({required this.queueId, super.key});

  final String queueId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final tokens = QueuelessTokens.of(context);
    final connection = ref.watch(wsConnectionStateProvider(queueId));
    final state = connection.asData?.value ?? WsConnectionState.connecting;

    if (state == WsConnectionState.reconnecting) {
      return NeuSurface(
        key: const Key('queue-reconnecting-banner'),
        width: double.infinity,
        borderRadius: NeuRadii.button,
        borderColor: tokens.warning,
        padding: const EdgeInsets.symmetric(
          horizontal: NeuSpacing.s16,
          vertical: NeuSpacing.s12,
        ),
        child: Row(
          children: [
            const StatusDot(tone: StatusDotTone.warning, size: 10),
            const SizedBox(width: NeuSpacing.s12),
            Expanded(
              child: Text(
                strings.reconnecting,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: tokens.warning,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final (label, tone, textColor) = switch (state) {
      WsConnectionState.connected => (
        strings.liveBadge,
        StatusDotTone.success,
        tokens.success,
      ),
      WsConnectionState.connecting => (
        strings.connectionConnecting,
        StatusDotTone.warning,
        tokens.warning,
      ),
      WsConnectionState.reconnecting => (
        strings.reconnecting,
        StatusDotTone.warning,
        tokens.warning,
      ),
      WsConnectionState.disconnected => (
        strings.connectionOffline,
        StatusDotTone.muted,
        tokens.muted,
      ),
    };

    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: NeuPill(
        key: const Key('queue-connection-indicator'),
        label: label,
        mono: true,
        textColor: textColor,
        semanticsLabel: label,
        leading: StatusDot(tone: tone, size: 8),
      ),
    );
  }
}
