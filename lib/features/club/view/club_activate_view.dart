import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../viewmodel/club_admin_view_model.dart';

/// Ekran 09.1: Kulüp hesabını etkinleştir (Nisa)
/// Ayrı sayfa değil: Profil'in üstünde alttan açılan pencere.
/// Açmak için: ClubActivateSheet.show(context)
class ClubActivateSheet extends ConsumerStatefulWidget {
  const ClubActivateSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true, // klavye açılınca pencere yukarı kayabilsin
      showDragHandle: true,
      builder: (_) => const ClubActivateSheet(),
    );
  }

  @override
  ConsumerState<ClubActivateSheet> createState() => _ClubActivateSheetState();
}

class _ClubActivateSheetState extends ConsumerState<ClubActivateSheet> {
  static const _codeLength = 8;
  final _controller = TextEditingController();
  String _code = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _activate() async {
    final router = GoRouter.of(context); // pencere kapanınca da kullanabilmek için önceden al
    final navigator = Navigator.of(context);
    final ok = await ref.read(activateCodeViewModelProvider.notifier).activate(_code);
    if (ok) {
      navigator.pop(); // pencereyi kapat
      router.go(AppRoutes.clubPanel); // kulüp paneline geç
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final complete = _code.length == _codeLength;
    // Kod 8 karakter olunca otomatik kontrol edilir.
    final preview = complete ? ref.watch(codePreviewProvider(_code)) : null;
    final activation = ref.watch(activateCodeViewModelProvider);

    return Padding(
      // Klavye açılınca içerik klavyenin üstünde kalsın.
      padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('Kulüp hesabını etkinleştir', style: text.titleLarge)),
              IconButton(
                tooltip: 'Kapat',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          Text('SKS\'nin kulübüne ilettiği 8 haneli kodu gir.', style: text.bodySmall),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            autofocus: true,
            maxLength: _codeLength,
            textCapitalization: TextCapitalization.characters,
            style: text.titleMedium?.copyWith(letterSpacing: 2),
            decoration: const InputDecoration(hintText: 'Örn. AB12CD34', counterText: ''),
            onChanged: (v) => setState(() => _code = v.trim().toUpperCase()),
          ),
          const SizedBox(height: 12),
          if (preview != null)
            preview.when<Widget>(
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => _Message(text: e.toString(), ok: false),
              data: (club) => _Message(
                ok: true,
                text: 'Bu kod ${club.name}\'ne ait. Onaylarsan kulübün yetkilisi olursun.\n'
                    'Kod bir kez kullanılır, 30 gün geçerlidir.',
              ),
            ),
          if (activation.hasError) _Message(text: activation.error.toString(), ok: false),
          const SizedBox(height: 16),
          FilledButton(
            // Sadece kod geçerliyse ve işlem sürmüyorsa basılabilir.
            onPressed: (preview?.hasValue ?? false) && !activation.isLoading ? _activate : null,
            child: activation.isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                : const Text('Yetkili Ol'),
          ),
        ],
      ),
    );
  }
}

/// Yeşil (geçerli) ya da kırmızı (hatalı) bilgi kutusu.
class _Message extends StatelessWidget {
  const _Message({required this.text, required this.ok});

  final String text;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ok ? AppColors.greenBg : AppColors.redBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ok ? Icons.check_circle_outline : Icons.error_outline,
              size: 18, color: ok ? AppColors.greenText : AppColors.redText),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: ok ? AppColors.greenText : AppColors.redText)),
          ),
        ],
      ),
    );
  }
}
