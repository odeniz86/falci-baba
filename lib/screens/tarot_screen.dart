import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/expert_reader.dart';
import '../services/sound_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../theme/brand_theme.dart';
import '../widgets/coffee_background.dart';
import '../widgets/primary_cta.dart';
import 'reading_loading_screen.dart';
import 'reading_result_screen.dart';

class _CardDef {
  const _CardDef(this.nameTr, this.emoji);

  final String nameTr;
  final String emoji;
}

/// Türkçe, kısa isimler — İngilizce mistik isim yok.
const _deck = <_CardDef>[
  _CardDef('Yeni Yol', '🌱'),
  _CardDef('Sihirbaz', '✨'),
  _CardDef('Gizli Bilgi', '🌙'),
  _CardDef('Ana', '💐'),
  _CardDef('Güçlü Kral', '👑'),
  _CardDef('Aşk', '💕'),
  _CardDef('Zafer', '🏆'),
  _CardDef('Cesaret', '🦁'),
  _CardDef('Yalnızlık', '🕯️'),
  _CardDef('Şans Çarkı', '🎡'),
  _CardDef('Adalet', '⚖️'),
  _CardDef('Yıldız', '⭐'),
  _CardDef('Ay', '🌕'),
  _CardDef('Güneş', '☀️'),
  _CardDef('Uyanış', '🔔'),
  _CardDef('Dünya', '🌍'),
];

const _slotLabels = ['Dün', 'Bugün', 'Yarın'];

class TarotScreen extends StatefulWidget {
  const TarotScreen({super.key, this.expert});

  final ExpertReader? expert;

  @override
  State<TarotScreen> createState() => _TarotScreenState();
}

class _TarotScreenState extends State<TarotScreen> {
  var _need = 3;
  late List<_CardDef> _table;
  final _picked = <_CardDef>[];

  @override
  void initState() {
    super.initState();
    _shuffleTable();
  }

  void _shuffleTable() {
    final rnd = Random();
    final copy = List<_CardDef>.from(_deck)..shuffle(rnd);
    _table = copy.take(9).toList();
    _picked.clear();
  }

  String _slotFor(int index) {
    if (_need == 1) return 'Bugün';
    return _slotLabels[index.clamp(0, 2)];
  }

  Future<void> _read() async {
    if (_picked.length < _need) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _need == 1
                ? 'Önce 1 kart seç.'
                : 'Henüz ${_need - _picked.length} kart daha seç.',
          ),
        ),
      );
      return;
    }

    final labels = <String>[];
    for (var i = 0; i < _picked.length; i++) {
      labels.add('${_slotFor(i)}: ${_picked[i].nameTr}');
    }

    final state = context.read<AppState>();
    await state.setRitual(RitualKind.tarot);
    if (!mounted) return;

    // Future builder dışında — her rebuild yeni kayıt üretmesin
    final future = state.readTarot(
      cards: labels,
      spread: _need == 1 ? 'tek kart' : 'dün-bugün-yarın',
      expert: widget.expert,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReadingLoadingScreen(
          kind: RitualKind.tarot,
          special: widget.expert != null,
          readerName: widget.expert?.name,
          future: future,
          onDone: (reading) {
            if (reading == null) {
              Navigator.of(context).pop();
              final msg = context.read<AppState>().errorMessage;
              if (msg != null) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(msg)));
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

  void _onTapCard(_CardDef card) {
    SoundService.instance.playTap();
    setState(() {
      if (_picked.contains(card)) {
        _picked.remove(card);
        return;
      }
      if (_picked.length >= _need) return;
      _picked.add(card);
    });
  }

  @override
  Widget build(BuildContext context) {
    final done = _picked.length >= _need;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.expert != null
              ? '${widget.expert!.name} · Kart'
              : 'Kart falı',
        ),
      ),
      body: CoffeeBackground(
        brand: BrandThemes.tarot,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '1) Kaç kart?\n2) Kartlara dokun\n3) Yorumumu getir',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.foam,
                        height: 1.45,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _ChoiceChip(
                        selected: _need == 1,
                        title: '1 kart',
                        subtitle: 'Hızlı bakış',
                        onTap: () => setState(() {
                          _need = 1;
                          _picked.clear();
                        }),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ChoiceChip(
                        selected: _need == 3,
                        title: '3 kart',
                        subtitle: 'Dün · Bugün · Yarın',
                        onTap: () => setState(() {
                          _need = 3;
                          _picked.clear();
                        }),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Seçilen: ${_picked.length} / $_need',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.caramel,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                if (_picked.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var i = 0; i < _picked.length; i++)
                        Chip(
                          avatar: Text(_picked[i].emoji),
                          label: Text(
                            '${_slotFor(i)}: ${_picked[i].nameTr}',
                            style: const TextStyle(fontSize: 13),
                          ),
                          backgroundColor:
                              AppColors.roast.withValues(alpha: 0.9),
                          side: BorderSide(color: AppColors.bean),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                Expanded(
                  child: GridView.builder(
                    itemCount: _table.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.72,
                    ),
                    itemBuilder: (context, index) {
                      final card = _table[index];
                      final selected = _picked.contains(card);
                      final full = _picked.length >= _need && !selected;
                      return _TarotTile(
                        card: card,
                        selected: selected,
                        dimmed: full,
                        onTap: full ? null : () => _onTapCard(card),
                      );
                    },
                  ),
                ),
                TextButton(
                  onPressed: () => setState(_shuffleTable),
                  child: const Text('Kartları yeniden karıştır'),
                ),
                PrimaryCta(
                  label: done ? 'Yorumumu getir' : 'Önce kartları seç',
                  icon: Icons.auto_awesome,
                  onPressed: done ? _read : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool selected;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppColors.caramel
          : AppColors.roast.withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.caramel : AppColors.bean,
              width: selected ? 0 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: selected ? AppColors.onAccent : AppColors.foam,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  color: selected
                      ? AppColors.onAccent.withValues(alpha: 0.88)
                      : AppColors.foam.withValues(alpha: 0.7),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TarotTile extends StatelessWidget {
  const _TarotTile({
    required this.card,
    required this.selected,
    required this.dimmed,
    required this.onTap,
  });

  final _CardDef card;
  final bool selected;
  final bool dimmed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: dimmed ? 0.35 : 1,
      child: Material(
        color: selected ? AppColors.caramel : AppColors.roast,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? AppColors.blush : AppColors.bean,
                width: selected ? 2.5 : 1.2,
              ),
            ),
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(card.emoji, style: const TextStyle(fontSize: 28)),
                const SizedBox(height: 8),
                Text(
                  selected ? card.nameTr : '?',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? AppColors.onAccent : AppColors.foam,
                    fontWeight: FontWeight.w700,
                    fontSize: selected ? 13 : 22,
                  ),
                ),
                if (!selected) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Dokun',
                    style: TextStyle(
                      color: AppColors.foam.withValues(alpha: 0.65),
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
