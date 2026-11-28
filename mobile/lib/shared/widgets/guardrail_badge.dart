import 'package:flutter/material.dart';

import '../../core/models/cinemate_models.dart';
import '../../core/theme/app_tokens.dart';

/// Thanh hiển thị thông tin kiểm soát 5 lớp của Chatbot AI
/// (`intent`, `provider`, `tool_called`, `guardrail_blocked`, `latency_ms`).
class GuardrailAuditBar extends StatelessWidget {
  const GuardrailAuditBar({super.key, required this.message});

  final ChatUiMessage message;

  @override
  Widget build(BuildContext context) {
    final blocked = message.guardrailBlocked;
    final statusColor = blocked ? AppTokens.danger : AppTokens.success;

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          _AuditPill(
            icon: blocked ? Icons.gpp_bad_rounded : Icons.verified_user_rounded,
            label: blocked ? 'Guardrail Chặn' : '5-Layer Safe',
            color: statusColor,
          ),
          if (message.intent != null)
            _AuditPill(
              icon: Icons.psychology_alt_rounded,
              label: message.intent!,
              color: AppTokens.aiViolet,
            ),
          if (message.toolCalled != null && message.toolCalled != 'none')
            _AuditPill(
              icon: Icons.build_circle_outlined,
              label: message.toolCalled!,
              color: AppTokens.aiCyan,
            ),
          if (message.provider != null)
            _AuditPill(
              icon: Icons.bolt_rounded,
              label: message.provider!,
              color: AppTokens.gold,
            ),
          if (message.latencyMs != null)
            _AuditPill(
              icon: Icons.speed_rounded,
              label: '${message.latencyMs}ms',
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.65),
            ),
        ],
      ),
    );
  }
}

class _AuditPill extends StatelessWidget {
  const _AuditPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
