import 'package:flutter/material.dart';

/// Henüz yazılmamış ekranlar için geçici sayfa.
/// Her ekranın sahibi kendi view dosyasında bunu silip gerçek tasarımı yazar.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({
    super.key,
    required this.screen,
    required this.title,
    this.links = const [],
  });

  /// Ekran numarası, ör. '06'
  final String screen;

  /// Ekran adı, ör. 'Sana Uygun'
  final String title;

  /// Test için diğer ekranlara giden butonlar: (buton yazısı, gidilecek fonksiyon)
  final List<(String, VoidCallback)> links;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Ekran $screen', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            const Text('Bu ekran henüz yazılmadı.'),
            const SizedBox(height: 24),
            for (final (label, onTap) in links)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OutlinedButton(onPressed: onTap, child: Text(label)),
              ),
          ],
        ),
      ),
    );
  }
}

/// Henüz yazılmamış alttan açılan pencereler (bottom sheet) için geçici içerik.
class PlaceholderSheet extends StatelessWidget {
  const PlaceholderSheet({super.key, required this.screen, required this.title});

  final String screen;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text('Ekran $screen · Bu pencere henüz yazılmadı.'),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Kapat'),
          ),
        ],
      ),
    );
  }
}
