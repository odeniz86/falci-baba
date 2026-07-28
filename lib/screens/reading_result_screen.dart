import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../config/app_config.dart';
import '../data/cup_symbols.dart';
import '../models/fal_reading.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/coffee_background.dart';
import '../widgets/cup_symbol_reveal_card.dart';
import '../widgets/primary_cta.dart';

class ReadingResultScreen extends StatefulWidget {
  const ReadingResultScreen({super.key, required this.reading});

  final FalReading reading;

  @override
  State<ReadingResultScreen> createState() => _ReadingResultScreenState();
}

class _ReadingResultScreenState extends State<ReadingResultScreen> {
  String _visible = '';
  Timer? _timer;
  var _typingDone = false;

  FalReading get reading => widget.reading;

  /// Ana fal metni: tek akış, paragraflara bölünmüş.
  String get _fullBody {
    if (reading.needsRetake) return reading.text;
    final fromText = reading.text.trim();
    if (fromText.isNotEmpty) return fromText;
    // Eski kayıtlar: sections varsa akıcı birleştir
    final parts = <String>[];
    const order = [
      'impression',
      'ask',
      'career',
      'health',
      'caution',
      'closing',
      'general',
    ];
    for (final key in order) {
      final v = reading.sections[key]?.trim();
      if (v != null && v.isNotEmpty) parts.add(v);
    }
    return parts.isEmpty ? reading.text : parts.join('\n\n');
  }

  List<String> get _paragraphs {
    return _fullBody
        .split(RegExp(r'\n\s*\n'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AppState>().clearPendingReveal();
    });
    if (reading.isSpecial && !reading.needsRetake) {
      _startTyping(_fullBody);
    } else {
      _visible = _fullBody;
      _typingDone = true;
    }
  }

  void _startTyping(String full) {
    var i = 0;
    _timer = Timer.periodic(const Duration(milliseconds: 14), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      i += 3;
      if (i >= full.length) {
        setState(() {
          _visible = full;
          _typingDone = true;
        });
        t.cancel();
      } else {
        setState(() => _visible = full.substring(0, i));
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _share() async {
    final symbol = CupSymbolCatalog.byId(reading.cupSymbolId);
    final buffer = StringBuffer()
      ..writeln('☕ ${AppConfig.appName}')
      ..writeln()
      ..writeln(_fullBody);
    if (symbol != null) {
      buffer
        ..writeln()
        ..writeln('${symbol.emoji} ${symbol.name}')
        ..writeln(symbol.reading);
    }
    buffer
      ..writeln()
      ..writeln('— Arkadaşını da davet et: ${AppConfig.inviteLink}')
      ..writeln()
      ..writeln(AppConfig.entertainmentNote);

    if (reading.imagePath != null && File(reading.imagePath!).existsSync()) {
      await Share.shareXFiles(
        [XFile(reading.imagePath!)],
        text: buffer.toString(),
      );
    } else {
      await Share.share(buffer.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final showSymbol = !reading.needsRetake &&
        reading.cupSymbolId != null &&
        reading.cupSymbolId!.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          reading.needsRetake
              ? 'Yeniden çekim'
              : (reading.isSpecial ? 'Özel seans' : 'Falın'),
        ),
        actions: [
          if (!reading.needsRetake)
            IconButton(
              onPressed: _share,
              icon: const Icon(Icons.ios_share_rounded),
              tooltip: 'Paylaş',
            ),
        ],
      ),
      body: CoffeeBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            if (reading.imagePath != null &&
                File(reading.imagePath!).existsSync()) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Image.file(
                    File(reading.imagePath!),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (reading.isSpecial && !reading.needsRetake) ...[
              Text(
                'Falcı Baba yazıyor…',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.gold,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
            ],
            // Ana fal — her zaman tam okunur (kilit burayı engellemez)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.roast.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: reading.isSpecial
                      ? AppColors.gold.withValues(alpha: 0.4)
                      : AppColors.mystic.withValues(alpha: 0.55),
                ),
              ),
              child: reading.isSpecial && !_typingDone
                  ? Text(
                      '$_visible▍',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            height: 1.6,
                            color: AppColors.foam,
                          ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < _paragraphs.length; i++) ...[
                          if (i > 0) const SizedBox(height: 16),
                          Text(
                            _paragraphs[i],
                            style:
                                Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      height: 1.6,
                                      color: AppColors.foam,
                                    ),
                          ),
                        ],
                      ],
                    ),
            ),
            // Sembol kilidi: falın ALTINDA — isteğe bağlı ekstra
            if (showSymbol && (_typingDone || !reading.isSpecial)) ...[
              const SizedBox(height: 18),
              CupSymbolRevealCard(symbolId: reading.cupSymbolId!),
            ],
            const SizedBox(height: 14),
            Text(
              AppConfig.entertainmentNote,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.foam.withValues(alpha: 0.65),
                  ),
            ),
            const SizedBox(height: 20),
            if (reading.needsRetake)
              PrimaryCta(
                label: 'Yeniden çek',
                icon: Icons.camera_alt_rounded,
                onPressed: () => Navigator.of(context).pop(),
              )
            else ...[
              PrimaryCta(
                label: 'Arkadaşına gönder',
                icon: Icons.share_rounded,
                onPressed: _share,
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () =>
                    Navigator.of(context).popUntil((r) => r.isFirst),
                child: const Text('Ana sayfaya dön'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
