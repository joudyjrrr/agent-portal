import '../locale/locale_controller.dart';

abstract final class DateLabels {
  static const _arabicMonths = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static const _englishMonths = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const _arabicWeekdays = [
    'أحد',
    'اثنين',
    'ثلاثاء',
    'أربعاء',
    'خميس',
    'جمعة',
    'سبت',
  ];

  static bool get _ar => LocaleController.instance.isArabic;

  static String chartLabel(DateTime date) {
    if (_ar) {
      return '${date.day} ${_arabicMonths[date.month - 1]}';
    }
    return '${_englishMonths[date.month - 1]} ${date.day}';
  }

  static String rangeLabel(DateTime date) {
    if (_ar) {
      return '${date.day} ${_arabicMonths[date.month - 1]} ${date.year}';
    }
    return '${_englishMonths[date.month - 1]} ${date.day}, ${date.year}';
  }

  static String isoDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  static String monthYear(DateTime date) {
    if (_ar) {
      return '${_arabicMonths[date.month - 1]} ${date.year}';
    }
    return '${_englishMonths[date.month - 1]} ${date.year}';
  }

  static String shortMonth(int month) {
    if (month < 1 || month > 12) return '';
    if (_ar) return _arabicMonths[month - 1];
    return _englishMonths[month - 1].substring(0, 3);
  }

  static List<String> weekdayHeaders() {
    if (_ar) {
      return [_arabicWeekdays[6], ..._arabicWeekdays.take(6)];
    }
    return ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  }
}
