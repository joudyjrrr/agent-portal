import 'package:flutter/material.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_card_theme.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_labels.dart';

const Color _cyan = Color(0xFF00AEEF);
const Color _fieldFill = Color(0xFF12244A);

Future<DateTimeRange?> showAppDateRangePicker(
  BuildContext context, {
  required DateTime initialFrom,
  required DateTime initialTo,
}) {
  return showDialog<DateTimeRange>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (_) => DateRangePickerDialog(
      initialFrom: initialFrom,
      initialTo: initialTo,
    ),
  );
}

class DateRangePickerDialog extends StatefulWidget {
  const DateRangePickerDialog({
    super.key,
    required this.initialFrom,
    required this.initialTo,
  });

  final DateTime initialFrom;
  final DateTime initialTo;

  @override
  State<DateRangePickerDialog> createState() => _DateRangePickerDialogState();
}

class _DateRangePickerDialogState extends State<DateRangePickerDialog> {
  late DateTime _from;
  late DateTime _to;
  late DateTime _displayedMonth;
  bool _editingTo = true;

  @override
  void initState() {
    super.initState();
    _from = _dateOnly(widget.initialFrom);
    _to = _dateOnly(widget.initialTo);
    _displayedMonth = DateTime(_to.year, _to.month);
  }

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  void _selectDay(DateTime day) {
    setState(() {
      if (_editingTo) {
        _to = day;
        if (_to.isBefore(_from)) {
          _from = _to;
        }
      } else {
        _from = day;
        if (_from.isAfter(_to)) {
          _to = _from;
        }
      }
    });
  }

  void _shiftMonth(int delta) {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + delta,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        final weekdays = DateLabels.weekdayHeaders();
        final daysInMonth = DateUtils.getDaysInMonth(
          _displayedMonth.year,
          _displayedMonth.month,
        );
        final firstWeekday = DateTime(
          _displayedMonth.year,
          _displayedMonth.month,
        ).weekday;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: DecoratedBox(
                decoration: appProfileDialogDecoration(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_month_rounded,
                            color: _cyan,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            AppStrings.toDate,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 16,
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
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _DateField(
                        label: AppStrings.fromDate,
                        value: DateLabels.isoDate(_from),
                        active: !_editingTo,
                        onTap: () => setState(() => _editingTo = false),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DateField(
                        label: AppStrings.toDate,
                        value: DateLabels.isoDate(_to),
                        active: _editingTo,
                        onTap: () => setState(() => _editingTo = true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => _shiftMonth(-1),
                      icon: const Icon(Icons.chevron_left, color: _cyan),
                    ),
                    Expanded(
                      child: Text(
                        DateLabels.monthYear(_displayedMonth),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _shiftMonth(1),
                      icon: const Icon(Icons.chevron_right, color: _cyan),
                    ),
                    const SizedBox(width: 4),
                    _YearChip(
                      year: _displayedMonth.year,
                      onChanged: (year) {
                        setState(() {
                          _displayedMonth = DateTime(
                            year,
                            _displayedMonth.month,
                          );
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final day in weekdays)
                      Expanded(
                        child: Text(
                          day,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.45),
                            fontSize: 11,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 4,
                  ),
                  itemCount: 42,
                  itemBuilder: (context, index) {
                    final offset = firstWeekday % 7;
                    final dayNumber = index - offset + 1;
                    if (dayNumber < 1 || dayNumber > daysInMonth) {
                      return const SizedBox.shrink();
                    }

                    final day = DateTime(
                      _displayedMonth.year,
                      _displayedMonth.month,
                      dayNumber,
                    );
                    final isFrom = _sameDay(day, _from);
                    final isTo = _sameDay(day, _to);
                    final isSelected = isFrom || isTo;

                    return GestureDetector(
                      onTap: () => _selectDay(day),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected ? _cyan : Colors.transparent,
                          border: isSelected
                              ? null
                              : Border.all(
                                  color: AppColors.white.withValues(alpha: 0.08),
                                  width: 0.5,
                                ),
                        ),
                        child: Text(
                          '$dayNumber',
                          style: TextStyle(
                            color: isSelected
                                ? AppColors.white
                                : AppColors.white.withValues(alpha: 0.85),
                            fontSize: 13,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.pop(
                          context,
                          DateTimeRange(start: _from, end: _to),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: _cyan,
                          foregroundColor: AppColors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(AppStrings.apply),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor:
                              AppColors.white.withValues(alpha: 0.7),
                          side: BorderSide(
                            color: AppColors.white.withValues(alpha: 0.15),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(AppStrings.cancel),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
        );
      },
    );
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.active,
    required this.onTap,
  });

  final String label;
  final String value;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: appProfileTileDecoration(
          borderRadius: BorderRadius.circular(12),
        ).copyWith(
          border: Border.all(
            color: active ? _cyan : AppColors.white.withValues(alpha: 0.1),
            width: active ? 1.5 : 1,
          ),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: _cyan.withValues(alpha: 0.25),
                    blurRadius: 8,
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.5),
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _YearChip extends StatelessWidget {
  const _YearChip({
    required this.year,
    required this.onChanged,
  });

  final int year;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      initialValue: year,
      color: AppColors.navyDark,
      onSelected: onChanged,
      itemBuilder: (context) {
        final currentYear = DateTime.now().year;
        return List.generate(6, (index) {
          final y = currentYear - index;
          return PopupMenuItem(
            value: y,
            child: Text(
              '$y',
              style: const TextStyle(color: AppColors.white),
            ),
          );
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: _fieldFill,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.white.withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            Text(
              '$year',
              style: const TextStyle(color: AppColors.white, fontSize: 13),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.white.withValues(alpha: 0.6),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
