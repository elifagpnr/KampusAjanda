/// İki ders arasındaki boş zaman. Saklanmaz; telefondaki ders programından
/// hesaplanır ve eşleştirme algoritmasında kullanılır (ekran 6'daki şerit).
class FreeSlot {
  const FreeSlot({
    required this.day,
    required this.start,
    required this.end,
  });

  final int day; // 1 = Pazartesi ... 5 = Cuma
  final DateTime start;
  final DateTime end;

  /// Boş zamanın uzunluğu (Profil'deki "bu hafta boş saat" toplamı için).
  Duration get duration => end.difference(start);
}
