import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_config.dart';
import '../models/fal_reading.dart';
import '../services/notification_service.dart';
import '../services/pending_reveal_service.dart';
import '../services/sound_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../theme/brand_theme.dart';
import '../widgets/magical_welcome_layer.dart';
import '../widgets/primary_cta.dart';

class ReadingLoadingScreen extends StatefulWidget {
  const ReadingLoadingScreen({
    super.key,
    required this.future,
    required this.onDone,
    this.kind = RitualKind.coffee,
    this.special = false,
    this.readerName,
    this.waitDuration,
  });

  final Future<FalReading?> future;
  final void Function(FalReading? reading) onDone;
  final RitualKind kind;
  final bool special;
  final String? readerName;
  final Duration? waitDuration;

  @override
  State<ReadingLoadingScreen> createState() => _ReadingLoadingScreenState();
}

class _ReadingLoadingScreenState extends State<ReadingLoadingScreen>
    with WidgetsBindingObserver {
  late final List<String> _messages;
  int _index = 0;
  bool _alive = true;

  FalReading? _reading;
  var _futureDone = false;
  var _finished = false;
  var _appInForeground = true;
  var _readyNotifHandled = false;

  late Duration _remaining;
  DateTime? _deadline;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    SoundService.instance.startWaiting();
    _remaining = widget.waitDuration ?? AppConfig.fortuneWait;

    if (widget.special) {
      _messages = const [
        'Fincanı önüme aldım… yavaşça çeviriyorum…',
        'Telve çizgilerini tek tek okuyorum…',
        'Bir şekil belirdi, notumu yazıyorum…',
        'Sana özel satırları demliyorum…',
        'Azıcık daha… seans bitmek üzere…',
      ];
    } else if (widget.kind == RitualKind.tarot) {
      _messages = const [
        'Kartların enerjisi çok yüksek, azıcık sabret…',
        'Her kartı tek tek dinliyorum evladım…',
        'Yıldızlar fısıldıyor, sözler demleniyor…',
        'Biraz daha… kapı aralanıyor…',
      ];
    } else {
      _messages = const [
        'Fincanındaki her çizgiyi tek tek inceliyorum evladım…',
        'Telve konuşuyor, kulak veriyorum…',
        'Buharın arasından gelecek görünüyor…',
        'Sabırlı ol, falın demleniyor…',
      ];
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final premium = context.read<AppState>().isPremium;
      if (widget.waitDuration == null) {
        var wait = AppConfig.fortuneWait;
        if (premium || widget.special) {
          wait = AppConfig.fortuneWaitPremium;
        }
        if (widget.kind == RitualKind.tarot) {
          wait = premium
              ? AppConfig.fortuneWaitPremium
              : AppConfig.fortuneWait;
        }
        _remaining = wait;
      }
      _deadline = DateTime.now().add(_remaining);
      _scheduleReadyNotif();
      context.read<AppState>().rewardedAds.preload();
    });

    Future.doWhile(() async {
      await Future<void>.delayed(
        Duration(milliseconds: widget.special ? 2800 : 2200),
      );
      if (!_alive || !mounted) return false;
      setState(() => _index = (_index + 1) % _messages.length);
      return true;
    });

    // Sayaç arka planda; UI’da gösterilmez
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());

    () async {
      final reading = await widget.future;
      if (!_alive) return;
      _reading = reading;
      _futureDone = true;
      if (reading == null || reading.needsRetake) {
        _remaining = Duration.zero;
        _deadline = DateTime.now();
        await PendingRevealService().clear();
      } else {
        final when = _deadline ?? DateTime.now().add(_remaining);
        _deadline = when;
        await PendingRevealService().save(reading, revealAt: when);
        if (mounted) {
          await context.read<AppState>().refreshPendingReveal();
        }
      }
      if (mounted) setState(() {});
      _tryFinish();
    }();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _appInForeground = true;
      NotificationService.instance.cancelWaitingOngoing();
      _syncRemainingFromDeadline();
      () async {
        final left = _deadline?.difference(DateTime.now());
        if (left != null && left.inSeconds <= 0) {
          final shown = await NotificationService.instance
              .deliverPendingFortuneReadyIfDue(force: true);
          if (shown) _readyNotifHandled = true;
        }
        if (_alive) _tryFinish();
      }();
    } else if (state == AppLifecycleState.paused) {
      _appInForeground = false;
      SoundService.instance.stopWaiting();
      _scheduleReadyNotif();
      NotificationService.instance.showWaitingOngoing();
    } else if (state == AppLifecycleState.inactive) {
      _appInForeground = false;
      SoundService.instance.stopWaiting();
    }
  }

  void _syncRemainingFromDeadline() {
    final d = _deadline;
    if (d == null) return;
    final left = d.difference(DateTime.now());
    _remaining = left.isNegative ? Duration.zero : left;
  }

  Future<void> _scheduleReadyNotif() async {
    final when = _deadline ?? DateTime.now().add(_remaining);
    _deadline = when;
    _readyNotifHandled = false;
    await NotificationService.instance.scheduleFortuneReady(when);
  }

  void _onTick() {
    if (!_alive || !mounted) return;
    _syncRemainingFromDeadline();
    if (_remaining.inSeconds <= 0) {
      _tryFinish();
    }
  }

  Future<void> _goHomeWhileWaiting() async {
    SoundService.instance.playTap();
    await _scheduleReadyNotif();
    if (_reading != null && !_reading!.needsRetake) {
      final when = _deadline ?? DateTime.now().add(_remaining);
      await PendingRevealService().save(_reading!, revealAt: when);
    }
    await NotificationService.instance.showWaitingOngoing();
    if (!mounted) return;
    // Bekleme sürsün; stack’i ana sayfaya indir
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _tryFinish() async {
    if (_finished || !_alive) return;
    if (!_futureDone) return;
    _syncRemainingFromDeadline();
    if (_remaining.inSeconds > 0 &&
        _reading != null &&
        !_reading!.needsRetake) {
      return;
    }
    _finished = true;
    _tick?.cancel();
    await SoundService.instance.stopWaiting();

    final timeUp = _remaining.inSeconds <= 0 &&
        _reading != null &&
        !_reading!.needsRetake;

    if (!_readyNotifHandled) {
      _readyNotifHandled = true;
      if (timeUp) {
        if (!_appInForeground) {
          await NotificationService.instance.cancelFortuneReady();
          await NotificationService.instance.showFortuneReadyNow();
        } else {
          final shown = await NotificationService.instance
              .deliverPendingFortuneReadyIfDue(force: true);
          if (!shown) {
            await NotificationService.instance.cancelFortuneReady();
          }
        }
      } else {
        await NotificationService.instance.cancelFortuneReady();
      }
    }

    if (_reading != null && !_reading!.needsRetake) {
      await PendingRevealService().save(
        _reading!,
        revealAt: DateTime.now().subtract(const Duration(seconds: 1)),
      );
      if (mounted) {
        await context.read<AppState>().refreshPendingReveal();
      }
    }

    if (!mounted) return;
    widget.onDone(_reading);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _alive = false;
    _tick?.cancel();
    SoundService.instance.stopWaiting();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final speaker =
        (widget.readerName != null && widget.readerName!.trim().isNotEmpty)
            ? widget.readerName!.trim()
            : 'Falcı Baba';
    final status = widget.special
        ? (widget.readerName != null && widget.readerName!.trim().isNotEmpty
            ? 'Özel seans · $speaker bakıyor'
            : 'Özel seans · Falcı Baba bakıyor')
        : '$speaker bakıyor';
    final canLeaveHome = _reading != null &&
        !_reading!.needsRetake &&
        _remaining.inSeconds > 2;

    return Scaffold(
      backgroundColor: AppColors.night,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const MagicalWelcomeLayer(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: Column(
                children: [
                  const Spacer(),
                  _SpeechBubble(speaker: speaker, text: _messages[_index]),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: AppColors.kraft,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    status,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.foam.withValues(alpha: 0.85),
                        ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Falın hazır olunca sana haber vereceğim.\n'
                    'İstersen ana sayfaya dönebilirsin.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.foam.withValues(alpha: 0.65),
                          height: 1.35,
                        ),
                  ),
                  if (canLeaveHome) ...[
                    const SizedBox(height: 22),
                    PrimaryCta(
                      label: 'Ana sayfaya dön',
                      icon: Icons.home_outlined,
                      onPressed: _goHomeWhileWaiting,
                    ),
                  ],
                  const Spacer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeechBubble extends StatelessWidget {
  const _SpeechBubble({required this.speaker, required this.text});

  final String speaker;
  final String text;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      child: Container(
        key: ValueKey(text),
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        decoration: BoxDecoration(
          color: AppColors.roast.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.kraft.withValues(alpha: 0.55)),
          boxShadow: [
            BoxShadow(
              color: AppColors.kraft.withValues(alpha: 0.18),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              speaker,
              style: TextStyle(
                color: AppColors.kraft,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              text,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.foam,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
