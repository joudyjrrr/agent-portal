import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_card_theme.dart';
import '../../../core/theme/app_colors.dart';
import '../models/timeline_filters.dart';

const Color _purple = Color(0xFF9333EA);
const Color _fieldBg = Color(0xFF12244A);

Future<TimelineFilters?> showTimelineFilterDialog(
  BuildContext context, {
  required TimelineFilters initial,
}) {
  return showDialog<TimelineFilters>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (_) => TimelineFilterDialog(initial: initial),
  );
}

class TimelineFilterDialog extends StatefulWidget {
  const TimelineFilterDialog({super.key, required this.initial});

  final TimelineFilters initial;

  @override
  State<TimelineFilterDialog> createState() => _TimelineFilterDialogState();
}

class _TimelineFilterDialogState extends State<TimelineFilterDialog> {
  late TimelineSourceFilter _source;
  late TimelineTypeFilter _type;

  @override
  void initState() {
    super.initState();
    _source = widget.initial.sourceFilter;
    _type = widget.initial.typeFilter;
    _normalizeTypeForSource();
  }

  void _normalizeTypeForSource() {
    if (_source == TimelineSourceFilter.referral &&
        _type == TimelineTypeFilter.exit) {
      _type = TimelineTypeFilter.all;
    }
  }

  void _onSourceChanged(TimelineSourceFilter value) {
    setState(() {
      _source = value;
      _normalizeTypeForSource();
    });
  }

  TimelineFilters _buildFilters() {
    return widget.initial.copyWith(
      sourceFilter: _source,
      typeFilter: _type,
    );
  }

  @override
  Widget build(BuildContext context) {
    final exitDisabled = _source == TimelineSourceFilter.referral;

    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20.r),
              child: DecoratedBox(
                decoration: appProfileDialogDecoration(
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 10.h),
                      child: Row(
                        children: [
                          Container(
                            width: 34.w,
                            height: 34.w,
                            decoration: BoxDecoration(
                              color: _purple.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10.r),
                              border: Border.all(
                                color: _purple.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Icon(
                              Icons.tune_rounded,
                              color: _purple,
                              size: 18.sp,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            AppStrings.filters,
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.close, color: AppColors.white),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(14.w, 0, 14.w, 10.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _FilterSection(
                            label: AppStrings.sourceLabel,
                            children: [
                              _FilterSegment(
                                label: AppStrings.allCountries,
                                selected: _source == TimelineSourceFilter.all,
                                onTap: () =>
                                    _onSourceChanged(TimelineSourceFilter.all),
                              ),
                              SizedBox(width: 6.w),
                              _FilterSegment(
                                label: AppStrings.referralBadge,
                                selected: _source == TimelineSourceFilter.referral,
                                onTap: () =>
                                    _onSourceChanged(TimelineSourceFilter.referral),
                              ),
                              SizedBox(width: 6.w),
                              _FilterSegment(
                                label: AppStrings.transferBadge,
                                selected: _source == TimelineSourceFilter.transfer,
                                onTap: () =>
                                    _onSourceChanged(TimelineSourceFilter.transfer),
                              ),
                            ],
                          ),
                          SizedBox(height: 14.h),
                          Divider(
                            height: 1,
                            color: AppColors.white.withValues(alpha: 0.08),
                          ),
                          SizedBox(height: 14.h),
                          _FilterSection(
                            label: AppStrings.typeLabel,
                            children: [
                              _FilterSegment(
                                label: AppStrings.allCountries,
                                selected: _type == TimelineTypeFilter.all,
                                onTap: () => setState(
                                  () => _type = TimelineTypeFilter.all,
                                ),
                              ),
                              SizedBox(width: 6.w),
                              _FilterSegment(
                                label: AppStrings.timelineIn,
                                selected: _type == TimelineTypeFilter.entry,
                                onTap: () => setState(
                                  () => _type = TimelineTypeFilter.entry,
                                ),
                              ),
                              SizedBox(width: 6.w),
                              _FilterSegment(
                                label: AppStrings.timelineOut,
                                selected: _type == TimelineTypeFilter.exit,
                                enabled: !exitDisabled,
                                onTap: exitDisabled
                                    ? null
                                    : () => setState(
                                          () => _type = TimelineTypeFilter.exit,
                                        ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(14.w, 8.h, 14.w, 14.h),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: FilledButton(
                              onPressed: () =>
                                  Navigator.pop(context, _buildFilters()),
                              style: FilledButton.styleFrom(
                                backgroundColor: _purple,
                                foregroundColor: AppColors.white,
                                padding: EdgeInsets.symmetric(vertical: 13.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              child: Text(
                                AppStrings.applyFilters,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                foregroundColor:
                                    AppColors.white.withValues(alpha: 0.7),
                                side: BorderSide(
                                  color: AppColors.white.withValues(alpha: 0.15),
                                ),
                                padding: EdgeInsets.symmetric(vertical: 13.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              child: Text(
                                AppStrings.cancel,
                                style: TextStyle(fontSize: 13.sp),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FilterSection extends StatelessWidget {
  const _FilterSection({
    required this.label,
    required this.children,
  });

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.white.withValues(alpha: 0.85),
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 10.h),
        Row(children: children),
      ],
    );
  }
}

class _FilterSegment extends StatelessWidget {
  const _FilterSegment({
    required this.label,
    required this.selected,
    required this.onTap,
    this.enabled = true,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 9.h),
          decoration: BoxDecoration(
            color: !enabled
                ? _fieldBg.withValues(alpha: 0.5)
                : selected
                    ? _purple
                    : _fieldBg,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: !enabled
                  ? AppColors.white.withValues(alpha: 0.06)
                  : selected
                      ? _purple
                      : AppColors.white.withValues(alpha: 0.12),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: enabled
                  ? AppColors.white
                  : AppColors.white.withValues(alpha: 0.25),
              fontSize: 11.sp,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
