import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/club.dart';
import '../../../models/user_profile.dart';
import '../../auth/viewmodel/auth_validators.dart';
import '../viewmodel/club_admin_view_model.dart';
import '../viewmodel/club_panel_view_model.dart' show clubProvider;

/// Ekran 10.1: Yetkililer (Nisa)
/// Ayrı sayfa değil: Kulüp Paneli'nin üstünde alttan açılan pencere.
/// Açmak için: ClubAdminsSheet.show(context, clubId)
class ClubAdminsSheet extends ConsumerStatefulWidget {
  const ClubAdminsSheet({super.key, required this.clubId});

  final String clubId;

  static Future<void> show(BuildContext context, String clubId) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ClubAdminsSheet(clubId: clubId),
    );
  }

  @override
  ConsumerState<ClubAdminsSheet> createState() => _ClubAdminsSheetState();
}

class _ClubAdminsSheetState extends ConsumerState<ClubAdminsSheet> {
  final _email = TextEditingController();
  String? _emailError;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final error = AuthValidators.email(_email.text); // Elif'in e-posta kuralı
    setState(() => _emailError = error);
    if (error != null) return;
    final ok = await ref
        .read(clubAdminsViewModelProvider(widget.clubId).notifier)
        .add(_email.text);
    if (ok) _email.clear();
  }

  Future<void> _remove(UserProfile user) async {
    // Yanlışlıkla basılmasın diye onay sor.
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Yetkiliyi çıkar'),
        content: Text('${user.name} artık kulüp paneline giremeyecek.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Çıkar')),
        ],
      ),
    );
    if (sure == true) {
      await ref.read(clubAdminsViewModelProvider(widget.clubId).notifier).remove(user.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final club = ref.watch(clubProvider(widget.clubId)).valueOrNull;
    final admins = ref.watch(clubAdminsProvider(widget.clubId));
    final action = ref.watch(clubAdminsViewModelProvider(widget.clubId));
    final me = currentUid;
    final iAmPresident = club?.presidentUid == me;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('Yetkililer', style: text.titleLarge)),
              IconButton(
                tooltip: 'Kapat',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          Text('En fazla ${Club.maxAdmins} kişi panele kendi hesabıyla girer.',
              style: text.bodySmall),
          const SizedBox(height: 12),
          admins.when<Widget>(
            loading: () => const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Text('Yetkililer yüklenemedi.\n$e'),
            data: (list) => Column(
              children: [
                for (final u in list)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: AppColors.bgPink,
                      child: Text(_initials(u.name),
                          style: text.labelLarge?.copyWith(color: AppColors.navy)),
                    ),
                    title: Text(u.name.isEmpty ? u.email : u.name),
                    subtitle: Text([
                      u.uid == club?.presidentUid ? 'Başkan' : 'Yardımcı',
                      if (u.uid == me) 'sen',
                    ].join(' · ')),
                    // Sadece başkan çıkarabilir; kimse kendini çıkaramaz.
                    trailing: iAmPresident && u.uid != me
                        ? TextButton(
                            style: TextButton.styleFrom(foregroundColor: AppColors.redText),
                            onPressed: action.isLoading ? null : () => _remove(u),
                            child: const Text('Çıkar'),
                          )
                        : null,
                  ),
              ],
            ),
          ),
          const Divider(height: 24),
          Text('Yetkili ekle', style: text.titleSmall),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  enabled: club?.canAddAdmin ?? false,
                  decoration: InputDecoration(
                    hintText: 'ad.soyad@std.yildiz.edu.tr',
                    errorText: _emailError,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: (club?.canAddAdmin ?? false) && !action.isLoading ? _add : null,
                  child: const Text('Ekle'),
                ),
              ),
            ],
          ),
          if (club != null && !club.canAddAdmin)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('Kulübün ${Club.maxAdmins} yetkilisi var, yeni eklemek için birini çıkar.',
                  style: text.bodySmall),
            ),
          if (action.hasError)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(action.error.toString(),
                  style: text.bodySmall?.copyWith(color: AppColors.redText)),
            ),
          const SizedBox(height: 8),
          Text('Eklenen kişi uygulamaya kayıtlı olmalı. Paneli bir sonraki açışında görür.',
              style: text.bodySmall),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }
}

/// "Mert Demir" → "MD"
String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  final first = parts.first.characters.first;
  final last = parts.length > 1 ? parts.last.characters.first : '';
  return (first + last).toUpperCase();
}
