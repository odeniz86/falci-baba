import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/fal_context.dart';
import '../models/fal_focus.dart';
import '../services/dream_dictionary.dart';
import '../services/dream_service.dart';
import '../services/interstitial_ad_service.dart';
import '../services/sound_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/coffee_background.dart';
import '../widgets/primary_cta.dart';

class DreamScreen extends StatefulWidget {
  const DreamScreen({super.key});

  @override
  State<DreamScreen> createState() => _DreamScreenState();
}

class _DreamScreenState extends State<DreamScreen> {
  final _dream = TextEditingController();
  final _feeling = TextEditingController();
  final _search = TextEditingController();
  final _service = DreamService();
  final _ads = InterstitialAdService();

  DreamReading? _reading;
  var _busy = false;
  String? _error;
  final Set<String> _selectedSymbols = {};
  List<String> _searchHits = DreamDictionary.searchKeys('');

  @override
  void initState() {
    super.initState();
    _ads.preload();
    _search.addListener(_onSearch);
  }

  void _onSearch() {
    setState(() {
      _searchHits = DreamDictionary.searchKeys(_search.text);
    });
  }

  @override
  void dispose() {
    _dream.dispose();
    _feeling.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _interpret() async {
    SoundService.instance.playTap();
    final text = _dream.text.trim();
    if (text.length < 8 && _selectedSymbols.isEmpty) {
      setState(
        () => _error =
            'Rüyanı birkaç cümleyle anlat veya sembol ara/seç, canım.',
      );
      return;
    }

    final state = context.read<AppState>();
    final isPremium = state.isPremium;

    if (!isPremium) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.roast,
          title: Text(
            'Rüya tabiri',
            style: TextStyle(color: AppColors.foam),
          ),
          content: Text(
            'Kişisel tabirini görmek için kısa bir reklam izlemen yeterli.\n\n'
            'Premium ile reklamsız, sınırsız bakabilirsin.',
            style: TextStyle(color: AppColors.foam, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Reklamı izle'),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }

    setState(() {
      _busy = true;
      _error = null;
      _reading = null;
    });

    if (!isPremium) {
      var shown = await _ads.show();
      if (!mounted) return;
      if (!shown) {
        final proceed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppColors.roast,
            title: Text('Reklam yüklenemedi',
                style: TextStyle(color: AppColors.foam)),
            content: Text(
              'Şu an reklam açılmadı. Yine de yerel tabirini görmek ister misin?',
              style: TextStyle(color: AppColors.foam, height: 1.4),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Vazgeç'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Tabire devam'),
              ),
            ],
          ),
        );
        if (proceed != true || !mounted) {
          setState(() => _busy = false);
          return;
        }
      }
    }

    try {
      final ctx = state.profile ??
          FalContext(
            name: state.displayName ?? 'Canım',
            focus: FalFocus.genel,
          );
      final result = await _service.interpret(
        dreamText: text,
        feeling: _feeling.text,
        context: ctx,
        extraSymbols: _selectedSymbols.toList(),
      );
      if (!mounted) return;
      setState(() {
        _reading = result;
        _busy = false;
      });
      if (!isPremium) _ads.preload();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Tabir bakılamadı. Tekrar dene.';
      });
    }
  }

  void _reset() {
    setState(() {
      _reading = null;
      _error = null;
    });
    _ads.preload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_reading == null ? 'Rüya tabiri' : 'Tabirin'),
        leading: _reading != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: _reset,
              )
            : null,
      ),
      body: CoffeeBackground(
        child: SafeArea(
          child: _busy
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Rüyan okunuyor…'),
                    ],
                  ),
                )
              : (_reading != null
                  ? _ResultView(reading: _reading!)
                  : _FormView(
                      dream: _dream,
                      feeling: _feeling,
                      search: _search,
                      searchHits: _searchHits,
                      selected: _selectedSymbols,
                      error: _error,
                      onToggleSymbol: (key) {
                        setState(() {
                          if (_selectedSymbols.contains(key)) {
                            _selectedSymbols.remove(key);
                          } else {
                            _selectedSymbols.add(key);
                          }
                        });
                      },
                      onSubmit: _interpret,
                    )),
        ),
      ),
    );
  }
}

class _FormView extends StatelessWidget {
  const _FormView({
    required this.dream,
    required this.feeling,
    required this.search,
    required this.searchHits,
    required this.selected,
    required this.error,
    required this.onToggleSymbol,
    required this.onSubmit,
  });

  final TextEditingController dream;
  final TextEditingController feeling;
  final TextEditingController search;
  final List<String> searchHits;
  final Set<String> selected;
  final String? error;
  final void Function(String key) onToggleSymbol;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Text(
          'Sembol ara',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.foam,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: search,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search_rounded),
            hintText: 'deniz, yılan, uçmak…',
            labelText: 'Sözlükte ara',
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: searchHits.map((key) {
            final on = selected.contains(key);
            return FilterChip(
              label: Text(key),
              selected: on,
              onSelected: (_) => onToggleSymbol(key),
              selectedColor: AppColors.caramel.withValues(alpha: 0.55),
              checkmarkColor: AppColors.gold,
              labelStyle: TextStyle(color: AppColors.foam),
              side: BorderSide(
                color: on
                    ? AppColors.gold
                    : AppColors.bean.withValues(alpha: 0.7),
              ),
            );
          }).toList(),
        ),
        if (selected.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'Seçilen: ${selected.join(", ")}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.gold,
                ),
          ),
        ],
        const SizedBox(height: 20),
        Text(
          'Rüyanı anlat',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.foam,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          'Ne gördün, nerede geçti, kimler vardı? Sembol seçtiysen kısa yazman da yeter.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.foam.withValues(alpha: 0.85),
                height: 1.4,
              ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: dream,
          maxLines: 7,
          minLines: 5,
          textInputAction: TextInputAction.newline,
          decoration: const InputDecoration(
            hintText:
                'Örn: Denizde yüzüyordum, su berraktı ama kıyıya çıkamıyordum…',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: feeling,
          decoration: const InputDecoration(
            labelText: 'Uyanınca his (isteğe bağlı)',
            hintText: 'korku, ferahlık, özlem…',
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: 12),
          Text(
            error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 20),
        PrimaryCta(
          label: context.watch<AppState>().isPremium
              ? 'Tabir et'
              : 'Kısa reklam izle · Tabir et',
          icon: Icons.auto_awesome_rounded,
          onPressed: onSubmit,
        ),
        const SizedBox(height: 12),
        Text(
          'Her tabir için kısa bir reklam izlenir. Sonuç eğlence ve ilham amaçlıdır.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.foam.withValues(alpha: 0.65),
              ),
        ),
      ],
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({required this.reading});
  final DreamReading reading;

  @override
  Widget build(BuildContext context) {
    final sections = reading.sections;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        if (reading.symbols.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: reading.symbols
                .map(
                  (s) => Chip(
                    label: Text(s),
                    backgroundColor: AppColors.bean.withValues(alpha: 0.55),
                    labelStyle: TextStyle(color: AppColors.foam),
                    side: BorderSide(
                      color: AppColors.gold.withValues(alpha: 0.4),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 14),
        ],
        _CardBlock(title: 'Tabir', body: reading.text),
        if (sections['ask'] != null) ...[
          const SizedBox(height: 12),
          _CardBlock(title: 'Aşk / ilişkiler', body: sections['ask']!),
        ],
        if (sections['career'] != null) ...[
          const SizedBox(height: 12),
          _CardBlock(title: 'İş / yol', body: sections['career']!),
        ],
        if (sections['health'] != null) ...[
          const SizedBox(height: 12),
          _CardBlock(title: 'İç huzur', body: sections['health']!),
        ],
        if (sections['general'] != null) ...[
          const SizedBox(height: 12),
          _CardBlock(title: 'Genel mesaj', body: sections['general']!),
        ],
        const SizedBox(height: 16),
        Text(
          'Rüya tabiri eğlence ve ilham içindir; kesin bilgi veya kehanet değildir.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.foam.withValues(alpha: 0.65),
              ),
        ),
      ],
    );
  }
}

class _CardBlock extends StatelessWidget {
  const _CardBlock({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.roast.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.bean.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.gold,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.foam,
                  height: 1.5,
                ),
          ),
        ],
      ),
    );
  }
}
