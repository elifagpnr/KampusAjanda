/// Türkçe tarih yazımı, intl'in Türkçe ayarına gerek kalmadan.
/// Örnek: trDayMonth(d) → "12 Aralık", trFull(d) → "Cumartesi 12 Aralık", hhmm(d) → "16:00"
const _days = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];
const _months = ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz',
  'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'];

String trDayMonth(DateTime d) => '${d.day} ${_months[d.month - 1]}';

String trFull(DateTime d) => '${_days[d.weekday - 1]} ${trDayMonth(d)}';

String hhmm(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
