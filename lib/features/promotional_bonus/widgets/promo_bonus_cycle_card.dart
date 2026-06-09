import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../models/promo_bonus_cycle.dart';

const Color _titleColor = Color(0xFF7DD3FC);
const Color _activeColor = Color(0xFF4ADE80);
const Color _completeColor = Color(0xFF7DD3FC);
const Color _pendingColor = Color(0xFFFBBF24);
const Color _confirmBlue = Color(0xFF2563EB);

class PromoBonusCycleCard extends StatefulWidget {
  const PromoBonusCycleCard({
    super.key,
    required this.cycle,
    this.onSaveTitle,
    this.onOpen,
  });

  final PromoBonusCycle cycle;
  final Future<void> Function(String title)? onSaveTitle;
  final VoidCallback? onOpen;

  @override
  State<PromoBonusCycleCard> createState() => _PromoBonusCycleCardState();
}

class _PromoBonusCycleCardState extends State<PromoBonusCycleCard> {
  final _titleController = TextEditingController();
  final _titleFocusNode = FocusNode();
  bool _editing = false;
  bool _saving = false;

  @override
  void didUpdateWidget(covariant PromoBonusCycleCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_editing && oldWidget.cycle.title != widget.cycle.title) {
      _titleController.text = widget.cycle.title;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _titleFocusNode.dispose();
    super.dispose();
  }

  void _startEditing() {
    _titleController.text = widget.cycle.title;
    setState(() => _editing = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _titleFocusNode.requestFocus();
    });
  }

  void _cancelEditing() {
    _titleController.text = widget.cycle.title;
    setState(() => _editing = false);
  }

  Future<void> _confirmEditing() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.promoBonusTitleRequired)),
      );
      return;
    }
    if (title == widget.cycle.title) {
      setState(() => _editing = false);
      return;
    }

    final onSaveTitle = widget.onSaveTitle;
    if (onSaveTitle == null) return;

    setState(() => _saving = true);
    try {
      await onSaveTitle(title);
      if (!mounted) return;
      setState(() {
        _editing = false;
        _saving = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cycle = widget.cycle;
    final status = cycle.cycleStatus;
    final statusColor = switch (status) {
      PromoBonusCycleStatus.active => _activeColor,
      PromoBonusCycleStatus.complete => _completeColor,
      PromoBonusCycleStatus.pending => _pendingColor,
    };

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _editing ? null : widget.onOpen,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0C1531),
            Color(0xFF0F1936),
            Color(0xFF0A0F24),
          ],
          stops: [0.0, 0.5, 1.0],
        ),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: AppColors.teal.withValues(alpha: 0.35),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14.r),
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.all(12.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_editing)
                    _TitleEditor(
                      controller: _titleController,
                      focusNode: _titleFocusNode,
                      saving: _saving,
                      onCancel: _cancelEditing,
                      onConfirm: _confirmEditing,
                    )
                  else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            cycle.title,
                            textAlign: TextAlign.start,
                            style: TextStyle(
                              color: _titleColor,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: BoxConstraints(
                            minWidth: 28.w,
                            minHeight: 28.w,
                          ),
                          onPressed: _startEditing,
                          icon: Icon(
                            Icons.edit_outlined,
                            color: AppColors.white.withValues(alpha: 0.45),
                            size: 16.sp,
                          ),
                        ),
                      ],
                    ),
                  SizedBox(height: 8.h),
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.white.withValues(alpha: 0.08),
                  ),
                  SizedBox(height: 10.h),
                  _DetailLine(
                    prefix: '+',
                    label: AppStrings.promoBonusBatches,
                    value: '${cycle.batchesCount}',
                  ),
                  SizedBox(height: 6.h),
                  _DetailLine(
                    prefix: '+',
                    label: AppStrings.promoBonusStatus,
                    value: status.label,
                    valueColor: statusColor,
                  ),
                  SizedBox(height: 6.h),
                  _DetailLine(
                    prefix: '•',
                    label: AppStrings.promoBonusCreatedAt,
                    value: cycle.displayDate,
                  ),
                ],
              ),
            ),
            if (status.isActive)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: Container(
                  width: 4.w,
                  color: _activeColor,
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

class _TitleEditor extends StatelessWidget {
  const _TitleEditor({
    required this.controller,
    required this.focusNode,
    required this.saving,
    required this.onCancel,
    required this.onConfirm,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool saving;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        children: [
          _EditActionButton(
            icon: Icons.close_rounded,
            backgroundColor: AppColors.white.withValues(alpha: 0.08),
            borderColor: AppColors.white.withValues(alpha: 0.12),
            iconColor: AppColors.white.withValues(alpha: 0.85),
            onTap: saving ? null : onCancel,
          ),
          SizedBox(width: 6.w),
          _EditActionButton(
            icon: Icons.check_rounded,
            backgroundColor: _confirmBlue,
            borderColor: _confirmBlue.withValues(alpha: 0.8),
            iconColor: AppColors.white,
            onTap: saving ? null : onConfirm,
            loading: saving,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              enabled: !saving,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.92),
                fontSize: 12.sp,
              ),
              decoration: InputDecoration(
                isDense: true,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
                filled: true,
                fillColor: AppColors.white.withValues(alpha: 0.04),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(
                    color: AppColors.white.withValues(alpha: 0.18),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(
                    color: AppColors.teal.withValues(alpha: 0.55),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditActionButton extends StatelessWidget {
  const _EditActionButton({
    required this.icon,
    required this.backgroundColor,
    required this.borderColor,
    required this.iconColor,
    required this.onTap,
    this.loading = false,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color borderColor;
  final Color iconColor;
  final VoidCallback? onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(8.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8.r),
        child: Container(
          width: 32.w,
          height: 32.w,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: borderColor),
          ),
          alignment: Alignment.center,
          child: loading
              ? SizedBox(
                  width: 14.w,
                  height: 14.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: iconColor,
                  ),
                )
              : Icon(icon, color: iconColor, size: 16.sp),
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.prefix,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String prefix;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$prefix ',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 11.sp,
          ),
        ),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: TextStyle(
                color: AppColors.white,
                fontSize: 10.5.sp,
                height: 1.4,
              ),
              children: [
                TextSpan(text: '$label: '),
                TextSpan(
                  text: value,
                  style: TextStyle(color: valueColor ?? AppColors.white),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
