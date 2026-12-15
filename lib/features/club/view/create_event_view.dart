import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/tr_date.dart';
import '../../../core/widgets/gradient_background.dart';
import '../../../core/widgets/interest_chip.dart';
import '../../../models/club.dart';
import '../../../models/event.dart';
import '../../onboarding/viewmodel/interests_view_model.dart' show allInterests;
import '../viewmodel/club_panel_view_model.dart';
import '../viewmodel/create_event_view_model.dart';

/// Ekran 11: Etkinlik Oluştur (Nisa)
/// Kulüp Paneli'ndeki "Yeni Etkinlik Oluştur" ile açılır. "Yayınla" etkinliği
/// Firestore'a yazar; öğrencilerin Sana Uygun listesine anında düşer.
/// Ekran 12'de "Düzenle" denirse aynı form [initial] ile dolu açılır.
class CreateEventView extends ConsumerStatefulWidget {
  const CreateEventView({super.key, this.initial});

  /// Düzenlenen etkinlik; null ise yeni etkinlik.
  final Event? initial;

  @override
  ConsumerState<CreateEventView> createState() => _CreateEventViewState();
}

class _CreateEventViewState extends ConsumerState<CreateEventView> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _location = TextEditingController();
  final _capacity = TextEditingController(text: '40');

  final _tags = <String>{};
  // Varsayılan: yarın öğle arası (çoğu öğrencinin dersinin olmadığı saat).
  DateTime _date = DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 1));
  TimeOfDay _start = const TimeOfDay(hour: 12, minute: 15);
  TimeOfDay _end = const TimeOfDay(hour: 13, minute: 30);
  bool _isOutdoor = false;
  bool _triedOnce = false; // hatalar ilk "Yayınla"dan sonra görünsün, açar açmaz değil

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    // Düzenlemede form etkinliğin şimdiki bilgileriyle dolu gelsin.
    final e = widget.initial;
    if (e != null) {
      _title.text = e.title;
      _description.text = e.description;
      _location.text = e.location;
      _capacity.text = '${e.capacity}';
      _tags.addAll(e.tags);
      _date = DateUtils.dateOnly(e.startTime);
      _start = TimeOfDay.fromDateTime(e.startTime);
      _end = TimeOfDay.fromDateTime(e.endTime);
      _isOutdoor = e.isOutdoor;
    }
  }

  @override
  void dispose() {
    for (final c in [_title, _description, _location, _capacity]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Seçilen gün + saat → tam tarih.
  DateTime _at(TimeOfDay t) => DateTime(_date.year, _date.month, _date.day, t.hour, t.minute);

  String? get _tagsError => _triedOnce ? EventFormValidators.tags(_tags) : null;
  String? get _timesError => _triedOnce ? EventFormValidators.times(_at(_start), _at(_end)) : null;

  void _toggleTag(String tag) => setState(() {
        if (!_tags.remove(tag)) _tags.add(tag);
      });

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(today) ? today : _date,
      firstDate: today,
      lastDate: today.add(const Duration(days: 180)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  /// Önce başlangıç, ardından bitiş saati sorulur.
  Future<void> _pickTimes() async {
    final start = await showTimePicker(
      context: context,
      initialTime: _start,
      helpText: 'Başlangıç saati',
    );
    if (start == null || !mounted) return;
    final end = await showTimePicker(
      context: context,
      initialTime: _end,
      helpText: 'Bitiş saati',
    );
    setState(() {
      _start = start;
      if (end != null) _end = end;
    });
  }

  Future<void> _publish(Club club) async {
    setState(() => _triedOnce = true);
    final formOk = _formKey.currentState!.validate();
    if (!formOk ||
        EventFormValidators.tags(_tags) != null ||
        EventFormValidators.times(_at(_start), _at(_end)) != null) {
      return; // hatalar ekranda kırmızıyla görünüyor
    }

    final messenger = ScaffoldMessenger.of(context); // ekran kapanınca da kullanabilmek için
    final ok = await ref.read(createEventViewModelProvider.notifier).publish(
          editing: widget.initial,
          club: club,
          title: _title.text,
          description: _description.text,
          tags: _tags,
          start: _at(_start),
          end: _at(_end),
          location: _location.text,
          capacity: int.parse(_capacity.text.trim()),
          isOutdoor: _isOutdoor,
        );
    if (!ok || !mounted) return;
    messenger.showSnackBar(SnackBar(
        content: Text(_isEditing ? 'Değişiklikler kaydedildi' : 'Etkinlik yayınlandı')));
    context.pop(); // geldiği ekrana dön; değişiklik orada da anında görünür
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final panel = ref.watch(clubPanelProvider);
    final club = panel.valueOrNull?.club;
    final publishing = ref.watch(createEventViewModelProvider);

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 24, 0),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Geri',
                      icon: const Icon(Icons.arrow_back, color: AppColors.navy),
                      onPressed: () => context.pop(),
                    ),
                    Text(_isEditing ? 'Etkinliği Düzenle' : 'Yeni Etkinlik',
                        style: text.headlineMedium),
                  ],
                ),
              ),
              Expanded(
                child: panel.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : club == null
                        ? const _NotAdmin()
                        : _form(context),
              ),
              if (club != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (publishing.hasError)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text('Yayınlanamadı, internetini kontrol edip tekrar dene.',
                              style: text.bodySmall?.copyWith(color: AppColors.redText)),
                        ),
                      FilledButton(
                        onPressed: publishing.isLoading ? null : () => _publish(club),
                        child: publishing.isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2.5, color: Colors.white))
                            : Text(_isEditing ? 'Kaydet' : 'Yayınla'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _form(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tagsKey = (_tags.toList()..sort()).join(',');

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
      child: Form(
        key: _formKey,
        autovalidateMode:
            _triedOnce ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'Etkinlik adı'),
              validator: EventFormValidators.title,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _description,
              textCapitalization: TextCapitalization.sentences,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(hintText: 'Kısa açıklama'),
              validator: EventFormValidators.description,
            ),
            const SizedBox(height: 20),
            Text('Etiketler (eşleştirme için)', style: text.titleMedium),
            Text('En fazla ${EventFormValidators.maxTags} tane. Bu alanlarla ilgilenen öğrencilere önerilir.',
                style: text.bodySmall?.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final tag in allInterests)
                  InterestChip(
                    label: tag,
                    selected: _tags.contains(tag),
                    onTap: () => _toggleTag(tag),
                  ),
              ],
            ),
            if (_tagsError != null) _ErrorText(_tagsError!),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _PickerField(
                    icon: Icons.calendar_today_outlined,
                    label: '${trDayMonth(_date)} ${_date.year}',
                    onTap: _pickDate,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _PickerField(
                    icon: Icons.schedule,
                    label: '${hhmm(_at(_start))}–${hhmm(_at(_end))}',
                    onTap: _pickTimes,
                  ),
                ),
              ],
            ),
            if (_timesError != null) _ErrorText(_timesError!),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _location,
                    decoration: const InputDecoration(hintText: 'Derslik B-204'),
                    validator: EventFormValidators.location,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _capacity,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly], // sadece rakam
                    decoration: const InputDecoration(suffixText: 'kişi'),
                    validator: (v) => EventFormValidators.capacity(v,
                        attending: widget.initial?.attendeeCount ?? 0),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Card(
              margin: EdgeInsets.zero,
              child: SwitchListTile(
                title: const Text('Açık hava etkinliği'),
                subtitle: const Text('Öğrencilere o saatin hava durumu gösterilir'),
                value: _isOutdoor,
                onChanged: (v) => setState(() => _isOutdoor = v),
              ),
            ),
            const SizedBox(height: 12),
            if (_tags.isNotEmpty) _ReachCard(tagsKey: tagsKey),
          ],
        ),
      ),
    );
  }
}

/// Tarih / saat kutusu: yazı kutusu gibi görünür, dokununca seçici açılır.
class _PickerField extends StatelessWidget {
  const _PickerField({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          prefixIcon: Icon(icon, size: 20, color: AppColors.navy),
          // İkonun kapladığı yeri daralt, yazıya yer kalsın.
          prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 24),
        ),
        // Tek satır; dar telefonda sığmazsa yazı biraz küçülür, alt satıra kaymaz.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(label, maxLines: 1, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ),
    );
  }
}

/// "Tahmini erişim: N öğrenci" kutusu. Etiket değişince yeniden hesaplanır.
class _ReachCard extends ConsumerWidget {
  const _ReachCard({required this.tagsKey});

  final String tagsKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final reach = ref.watch(estimatedReachProvider(tagsKey));
    // Hesaplanamazsa kutuyu hiç gösterme; yayınlamaya engel değil.
    if (reach.hasError) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgPink,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.pink),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            reach.hasValue ? 'Tahmini erişim: ${reach.value} öğrenci' : 'Tahmini erişim hesaplanıyor…',
            style: text.titleMedium?.copyWith(color: AppColors.navy),
          ),
          const SizedBox(height: 4),
          Text('Bu etiketlerden biriyle ilgilenen kayıtlı öğrenciler',
              style: text.bodySmall?.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 4),
      child: Text(message,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.redText)),
    );
  }
}

class _NotAdmin extends StatelessWidget {
  const _NotAdmin();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text('Etkinlik oluşturmak için bir kulübün yetkilisi olmalısın.\n'
            'Profil → "Kulüp hesabını etkinleştir"',
            textAlign: TextAlign.center),
      ),
    );
  }
}
