import 'package:flutter/material.dart';

import '../../core/state/cinemate_controller.dart';
import '../../core/theme/app_tokens.dart';

/// BottomSheet cho phép người dùng chấm sao 1–5 và gửi bài đánh giá phim.
class ReviewFormSheet extends StatefulWidget {
  const ReviewFormSheet({
    super.key,
    required this.movieId,
    required this.movieTitle,
  });

  final int movieId;
  final String movieTitle;

  @override
  State<ReviewFormSheet> createState() => _ReviewFormSheetState();
}

class _ReviewFormSheetState extends State<ReviewFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  int _rating = 5;
  bool _isSpoiler = false;
  bool _isSubmitting = false;
  String? _errorText;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });

    final controller = CineMateScope.of(context);
    final err = await controller.submitReview(
      movieId: widget.movieId,
      title: _titleController.text,
      content: _contentController.text,
      rating: _rating,
      isSpoiler: _isSpoiler,
    );

    if (!mounted) return;
    if (err != null) {
      setState(() {
        _isSubmitting = false;
        _errorText = err;
      });
      return;
    }

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppTokens.spaceMd,
          AppTokens.spaceMd,
          AppTokens.spaceMd,
          bottomInset + AppTokens.spaceMd,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Đánh giá phim',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.movieTitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppTokens.primarySoft,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Chấm điểm của bạn ($_rating / 5 sao)',
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 6),
                Row(
                  children: List.generate(5, (index) {
                    final star = index + 1;
                    final selected = star <= _rating;
                    return IconButton(
                      key: ValueKey('rate_star_$star'),
                      onPressed: () => setState(() => _rating = star),
                      constraints: const BoxConstraints(
                        minWidth: AppTokens.minTouchTarget,
                        minHeight: AppTokens.minTouchTarget,
                      ),
                      tooltip: '$star sao',
                      icon: Icon(
                        selected
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: selected ? AppTokens.gold : Colors.grey,
                        size: 32,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Tiêu đề bài đánh giá',
                    hintText: 'Ví dụ: Kỹ xảo đỉnh cao, rất đáng xem',
                  ),
                  validator: (val) {
                    if (val == null || val.trim().length < 3) {
                      return 'Vui lòng nhập tiêu đề tối thiểu 3 ký tự.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _contentController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Cảm nhận chi tiết',
                    hintText: 'Chia sẻ cảm nhận về kịch bản, diễn xuất, âm thanh...',
                  ),
                  validator: (val) {
                    if (val == null || val.trim().length < 10) {
                      return 'Nội dung đánh giá cần tối thiểu 10 ký tự.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _isSpoiler,
                  onChanged: (v) => setState(() => _isSpoiler = v),
                  title: const Text('Chứa nội dung tiết lộ cốt truyện (Spoiler)'),
                  subtitle: const Text('Ẩn nội dung mặc định cho người chưa xem'),
                ),
                if (_errorText != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTokens.danger.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                      border: Border.all(
                        color: AppTokens.danger.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      _errorText!,
                      style: const TextStyle(color: AppTokens.danger),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _isSubmitting ? null : _submit,
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_rounded),
                    label: Text(
                      _isSubmitting ? 'Đang gửi...' : 'Đăng bài đánh giá',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
