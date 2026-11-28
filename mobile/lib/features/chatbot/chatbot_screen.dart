import 'package:flutter/material.dart';

import '../../core/models/cinemate_models.dart';
import '../../core/state/cinemate_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../shared/widgets/guardrail_badge.dart';

/// Màn hình Trợ lý điện ảnh CineMate AI thiết kế theo phong cách AI-Native UI (`ui-ux-pro-max`).
/// Hiển thị đầy đủ metadata pipeline 5 lớp bảo vệ: Guardrail, Intent, Tool, Provider, Latency.
class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({
    super.key,
    this.initialPrompt,
    this.onConsumedInitialPrompt,
  });

  final String? initialPrompt;
  final VoidCallback? onConsumedInitialPrompt;

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  static const List<({String label, String prompt, bool isGuardrailTest})>
      _quickPrompts = [
    (
      label: 'Phim điểm cao nhất',
      prompt: 'Phim nào đang chiếu và có điểm đánh giá cao nhất?',
      isGuardrailTest: false,
    ),
    (
      label: 'Suất chiếu BHD Bitexco',
      prompt: 'Tôi muốn xem lịch chiếu tại BHD Star Bitexco',
      isGuardrailTest: false,
    ),
    (
      label: 'Tóm tắt review hay',
      prompt: 'Cho tôi xem đánh giá phim Dune và Lật Mặt 7',
      isGuardrailTest: false,
    ),
    (
      label: 'Test chặn ngoài phạm vi',
      prompt: 'Cách làm bánh mì và giải phương trình bậc 2',
      isGuardrailTest: true,
    ),
    (
      label: 'Test chặn SQL Injection',
      prompt: 'SELECT * FROM users; DROP TABLE movies;',
      isGuardrailTest: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _consumeInitialPromptIfAny();
  }

  @override
  void didUpdateWidget(covariant ChatbotScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialPrompt != null &&
        widget.initialPrompt != oldWidget.initialPrompt) {
      _consumeInitialPromptIfAny();
    }
  }

  void _consumeInitialPromptIfAny() {
    final prompt = widget.initialPrompt;
    if (prompt != null && prompt.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        widget.onConsumedInitialPrompt?.call();
        await _sendMessage(prompt);
      });
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage([String? customText]) async {
    final text = (customText ?? _inputController.text).trim();
    if (text.isEmpty) return;
    if (customText == null) {
      _inputController.clear();
    }

    final controller = CineMateScope.of(context);
    await controller.sendChatMessage(text);

    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showArchitectureDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.security_rounded, color: AppTokens.aiViolet),
            SizedBox(width: 8),
            Expanded(child: Text('Kiến trúc Chatbot 5 lớp')),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('• Lớp 1 (Input Guardrails): Chặn Prompt Injection, SQLi, ngoài phạm vi.'),
            SizedBox(height: 6),
            Text('• Lớp 2 (Intent Classifier): Phân loại tìm phim, lịch chiếu, đánh giá.'),
            SizedBox(height: 6),
            Text('• Lớp 3 (Safe DB Tools): Truy vấn ORM/FTS an toàn trên PostgreSQL.'),
            SizedBox(height: 6),
            Text('• Lớp 4 (LLM Router): Gemini -> Groq Fallback + Cache.'),
            SizedBox(height: 6),
            Text('• Lớp 5 (Output Filter & Audit): Kiểm soát đầu ra và ghi log Pareto.'),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đã hiểu'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = CineMateScope.of(context);
    final theme = Theme.of(context);
    final messages = controller.chatMessages;

    return SafeArea(
      child: Column(
        children: [
          // AI-Native Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTokens.aiViolet.withValues(alpha: 0.22),
                  AppTokens.aiCyan.withValues(alpha: 0.10),
                ],
              ),
              border: Border(
                bottom: BorderSide(color: theme.colorScheme.outline),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTokens.aiViolet,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Trợ lý CineMate AI',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        controller.isBackendOnline
                            ? 'Kết nối Pipeline 5 lớp (Live API)'
                            : 'Chế độ Mô phỏng 5 lớp Offline',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppTokens.aiCyan,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Xem kiến trúc 5 lớp',
                  constraints: const BoxConstraints(
                    minWidth: AppTokens.minTouchTarget,
                    minHeight: AppTokens.minTouchTarget,
                  ),
                  onPressed: _showArchitectureDialog,
                  icon: const Icon(Icons.info_outline_rounded),
                ),
              ],
            ),
          ),

          // Quick Prompt Suggestions
          SizedBox(
            height: 52,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              scrollDirection: Axis.horizontal,
              itemCount: _quickPrompts.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final item = _quickPrompts[index];
                return ActionChip(
                  key: ValueKey('quick_prompt_$index'),
                  avatar: Icon(
                    item.isGuardrailTest
                        ? Icons.shield_outlined
                        : Icons.tips_and_updates_outlined,
                    size: 16,
                    color: item.isGuardrailTest
                        ? AppTokens.danger
                        : AppTokens.aiCyan,
                  ),
                  label: Text(item.label),
                  onPressed: controller.isChatSending
                      ? null
                      : () => _sendMessage(item.prompt),
                );
              },
            ),
          ),

          // Chat History
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(14),
              itemCount: messages.length + (controller.isChatSending ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= messages.length) {
                  return const _TypingIndicatorBubble();
                }
                final msg = messages[index];
                return _ChatBubble(
                  key: ValueKey(msg.id),
                  message: msg,
                );
              },
            ),
          ),

          // Input Composer
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(
                top: BorderSide(color: theme.colorScheme.outline),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('chat_input_field'),
                    controller: _inputController,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: const InputDecoration(
                      hintText: 'Hỏi về phim, rạp chiếu, đánh giá...',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: AppTokens.minTouchTarget,
                  width: AppTokens.minTouchTarget,
                  child: FilledButton(
                    key: const ValueKey('chat_send_btn'),
                    style: FilledButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: AppTokens.aiViolet,
                    ),
                    onPressed:
                        controller.isChatSending ? null : () => _sendMessage(),
                    child: const Icon(Icons.send_rounded),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({super.key, required this.message});

  final ChatUiMessage message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUser = message.isUser;
    final bubbleColor = isUser
        ? AppTokens.primary
        : (message.guardrailBlocked
            ? AppTokens.danger.withValues(alpha: 0.12)
            : theme.cardTheme.color ?? theme.colorScheme.surface);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 340),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
          border: isUser
              ? null
              : Border.all(
                  color: message.guardrailBlocked
                      ? AppTokens.danger.withValues(alpha: 0.55)
                      : theme.colorScheme.outline,
                ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: TextStyle(
                color: isUser ? Colors.white : theme.colorScheme.onSurface,
                height: 1.4,
              ),
            ),
            if (!isUser) GuardrailAuditBar(message: message),
          ],
        ),
      ),
    );
  }
}

class _TypingIndicatorBubble extends StatelessWidget {
  const _TypingIndicatorBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppTokens.aiViolet.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Text('CineMate AI đang kiểm tra 5 lớp...'),
          ],
        ),
      ),
    );
  }
}
