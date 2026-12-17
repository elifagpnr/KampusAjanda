/// Türkçe tarih yazımı, intl'in Türkçe ayarına gerek kalmadan.
/// Örnek: trDayMonth(d) → "12 Aralık", trFull(d) → "Cumartesi 12 Aralık", hhmm(d) → "16:00"
const _days = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];
const _months = ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz',
  'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'];

String trDayMonth(DateTime d) => '${d.day} ${_months[d.month - 1]}';

String trFull(DateTime d) => '${_days[d.weekday - 1]} ${trDayMonth(d)}';

String hhmm(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// Kartlar için kısa gün: "Bugün", "Yarın" ya da "Cumartesi 19 Aralık".
String trRelativeDay(DateTime d, {DateTime? now}) {
  final today = DateTime((now ?? DateTime.now()).year, (now ?? DateTime.now()).month,
      (now ?? DateTime.now()).day);
  final day = DateTime(d.year, d.month, d.day);
  final diff = day.difference(today).inDays;
  if (diff == 0) return 'Bugün';
  if (diff == 1) return 'Yarın';
  return trFull(d);
}
