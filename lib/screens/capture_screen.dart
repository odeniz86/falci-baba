import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../config/app_config.dart';
import '../models/expert_reader.dart';
import '../models/fal_focus.dart';
import '../models/relationship_status.dart';
import '../services/image_pipeline.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../theme/brand_theme.dart';
import '../widgets/coffee_background.dart';
import '../widgets/primary_cta.dart';
import 'reading_loading_screen.dart';
import 'reading_result_screen.dart';

enum _CupSlot { cup1, cup2, saucer }

class CaptureScreen extends StatefulWidget {
  const CaptureScreen({
    super.key,
    this.specialTier = false,
    this.expert,
  });

  final bool specialTier;
  final ExpertReader? expert;

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  final _pipeline = ImagePipeline();
  final Map<_CupSlot, File?> _slots = {
    _CupSlot.cup1: null,
    _CupSlot.cup2: null,
    _CupSlot.saucer: null,
  };
  String? _hint;
  int _cupTestIndex = 0;
  FalFocus? _focusOverride;
  RelationshipStatus? _relationshipOverride;
  /// Benim yerime iç: gizli fincan dosyası (UI'da gösterilmez).
  File? _drinkForMeFile;
  var _adBusy = false;

  static const _cupTestAssets = [
    'assets/img/test1.jpeg',
    'assets/img/test2.jpeg',
    'assets/img/test3.jpeg',
  ];

  List<File> get _files {
    if (_drinkForMeFile != null) {
      return [_drinkForMeFile!];
    }
    return _slots.values.whereType<File>().toList(growable: false);
  }

  Future<void> _fillSlot(_CupSlot slot, ImageSource source) async {
    final file = await _pipeline.pickCropCompress(
      source: source,
      title: switch (slot) {
        _CupSlot.cup1 => 'Fincan 1',
        _CupSlot.cup2 => 'Fincan 2',
        _CupSlot.saucer => 'Tabak',
      },
    );
    if (file == null) return;
    setState(() {
      _drinkForMeFile = null; // kullanıcı kendi fotoğrafını seçti
      _slots[slot] = file;
      _hint = null;
    });
  }

  Future<void> _chooseSource(_CupSlot slot) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Kamera'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Galeri'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    await _fillSlot(slot, source);
  }

  Future<void> _drinkForMe() async {
    final asset = _cupTestAssets[_cupTestIndex % _cupTestAssets.length];
    final data = await rootBundle.load(asset);
    final dir = await getTemporaryDirectory();
    final n = (_cupTestIndex % _cupTestAssets.length) + 1;
    final file = File('${dir.path}/cup_for_me_$n.jpeg');
    await file.writeAsBytes(data.buffer.asUint8List(), flush: true);
    final compressed = await _pipeline.compress(file);
    if (!mounted) return;
    setState(() {
      // Fincanı slotlarda gösterme — sadece fal için sakla
      _drinkForMeFile = compressed;
      _slots[_CupSlot.cup1] = null;
      _slots[_CupSlot.cup2] = null;
      _slots[_CupSlot.saucer] = null;
      _hint = null;
      _cupTestIndex++;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Senin için içtim… falına bakabilirsin ☕'),
      ),
    );
  }

  Future<void> _watchAdForQuota() async {
    if (_adBusy) return;
    setState(() => _adBusy = true);
    final state = context.read<AppState>();
    final ok = await state.watchAdForFortune();
    if (!mounted) return;
    setState(() => _adBusy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Hak eklendi! Kalan: ${state.remainingQuota}'
              : (state.errorMessage ??
                  'Reklam izlenemedi. Biraz sonra dene.'),
        ),
      ),
    );
  }

  Future<void> _continue() async {
    final images = _files;
    if (images.isEmpty) {
      setState(() => _hint = 'En az bir fincan fotoğrafı ekle canım.');
      return;
    }

    final state = context.read<AppState>();
    final focus = _focusOverride ?? state.profile?.focus ?? FalFocus.genel;
    final rel = _relationshipOverride ??
        state.profile?.relationship ??
        RelationshipStatus.alone;
    await state.saveProfile(
      name: state.displayName ?? state.profile?.name ?? 'Canım',
      birthYear: state.profile?.birthYear,
      focus: focus,
      intention: state.profile?.intention ?? '',
      relationship: rel,
    );
    if (!context.mounted) return;

    if (widget.specialTier) {
      if (!state.isPremium) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Özel fal Premium üyeliğe özeldir.'),
          ),
        );
        return;
      }
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.roast,
          title: Text(
            'Özel seans',
            style: TextStyle(color: AppColors.foam),
          ),
          content: Text(
            'Fincanın hazır… birkaç dakika dikkatle bakıyorum.\n\n'
            'Premium seansın: daha derin, sana özel yorum.',
            style: TextStyle(color: AppColors.foam, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Seansa başla'),
            ),
          ],
        ),
      );
      if (proceed != true || !mounted) return;
    }

    if (AppConfig.enforceDailyQuota && !widget.specialTier && !state.isPremium) {
      final allowed = await state.canReadFortune();
      if (!allowed) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              state.errorMessage ??
                  'Hak doldu. Reklam izle veya Premium’a geç.',
            ),
          ),
        );
        return;
      }
    }

    // Özel falda en fazla 2 görsel
    final limited = widget.specialTier ? images.take(2).toList() : images;

    if (!mounted) return;
    // Future builder dışında — her rebuild yeni fal/geçmiş kaydı üretmesin
    final future = state.readFortune(
      limited,
      special: widget.specialTier,
      expert: widget.expert,
    );
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReadingLoadingScreen(
          kind: RitualKind.coffee,
          special: widget.specialTier || widget.expert != null,
          readerName: widget.expert?.name,
          future: future,
          onDone: (reading) {
            if (reading == null) {
              Navigator.of(context).pop();
              final msg = context.read<AppState>().errorMessage;
              if (msg != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(msg)),
                );
              }
              return;
            }
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => ReadingResultScreen(reading: reading),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<AppState>().profile;
    final focus = _focusOverride ?? profile?.focus ?? FalFocus.genel;
    final rel =
        _relationshipOverride ?? profile?.relationship ?? RelationshipStatus.alone;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.expert != null
              ? '${widget.expert!.name} · Fincan'
              : (widget.specialTier ? 'Özel fal · Fincan' : 'Fincan fotoğrafı'),
        ),
      ),
      body: CoffeeBackground(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (widget.specialTier || widget.expert != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.roast.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.45),
                  ),
                ),
                child: Text(
                  widget.expert != null
                      ? '${widget.expert!.name} fincanına bakacak. '
                          'Net bir fincan içi + telve fotoğrafı en iyisi.'
                      : 'Özel seans: Fincanına daha uzun bakılacak. '
                          'Net bir fincan içi + telve fotoğrafı en iyisi.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.foam,
                        height: 1.35,
                      ),
                ),
              ),
              const SizedBox(height: 14),
            ],
            Text('İlişki durumum',
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: RelationshipStatus.values.map((r) {
                return ChoiceChip(
                  label: Text(r.label),
                  selected: rel == r,
                  onSelected: (_) =>
                      setState(() => _relationshipOverride = r),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Text('Fal odağı', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: FalFocus.values.map((f) {
                return ChoiceChip(
                  label: Text(f.label),
                  selected: focus == f,
                  onSelected: (_) => setState(() => _focusOverride = f),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            Text(
              'Fincan ve tabak (en az biri)',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _slotCard(_CupSlot.cup1, 'Fincan 1')),
                const SizedBox(width: 8),
                Expanded(child: _slotCard(_CupSlot.cup2, 'Fincan 2')),
                const SizedBox(width: 8),
                Expanded(child: _slotCard(_CupSlot.saucer, 'Tabak')),
              ],
            ),
            if (_hint != null) ...[
              const SizedBox(height: 10),
              Text(_hint!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: _drinkForMe,
                    icon: const Icon(Icons.local_cafe_outlined),
                    label: Text(
                      _drinkForMeFile != null
                          ? 'Benim yerime iç ✓'
                          : 'Benim yerime iç',
                    ),
                  ),
                ),
              ],
            ),
            if (_drinkForMeFile != null) ...[
              Text(
                'Fincan senin adına hazır — fotoğraf gerekmez.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.foam.withValues(alpha: 0.75),
                    ),
              ),
              const SizedBox(height: 8),
            ],
            PrimaryCta(
              label: widget.specialTier ? 'Özel seansa bak' : 'Falıma bak',
              icon: Icons.auto_awesome,
              onPressed: _continue,
            ),
            if (!widget.specialTier) ...[
              const SizedBox(height: 10),
              if (_adBusy)
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  ),
                )
              else
                OutlinedButton.icon(
                  onPressed: _watchAdForQuota,
                  icon: const Icon(Icons.play_circle_outline_rounded),
                  label: const Text('Reklam izle · +1 fal hakkı'),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _slotCard(_CupSlot slot, String label) {
    final file = _slots[slot];
    return AspectRatio(
      aspectRatio: 1,
      child: Material(
        color: AppColors.roast.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _chooseSource(slot),
          child: Stack(
            fit: StackFit.expand,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.bean),
                ),
                child: file == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo_outlined,
                              color: AppColors.caramel),
                          const SizedBox(height: 6),
                          Text(label,
                              style: TextStyle(
                                  color: AppColors.foam, fontSize: 12)),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(file, fit: BoxFit.cover),
                      ),
              ),
              if (file != null)
                Positioned(
                  top: 4,
                  right: 4,
                  child: CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.foam.withValues(alpha: 0.55),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      iconSize: 16,
                      icon: Icon(Icons.close, color: AppColors.caramel),
                      onPressed: () => setState(() => _slots[slot] = null),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
