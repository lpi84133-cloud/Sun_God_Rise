import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../app_assets.dart';
import '../game/game_storage.dart';
import '../game/levels.dart';
import '../theme.dart';

// ─── Phase ───────────────────────────────────────────────────────────────────

enum _Phase {
  intro,
  revealing,
  hiding,
  shuffling,
  waiting,
  result,
  levelComplete,
  gameOver,
  victory,
}

// ─── Screen ──────────────────────────────────────────────────────────────────

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  static const int _slots = 3;
  static const int _startLives = 3;

  final Random _rng = Random();

  // Level progress
  int _levelIdx = 0;
  int _roundsInLevel = 0;

  // Session stats
  int _score = 0;
  int _bestScore = 0;
  int _streak = 0;
  int _bestStreakSession = 0;
  int _totalScarabs = 0;
  int _totalRounds = 0;
  int _correctPicks = 0;
  int _wrongPicks = 0;
  int _lives = _startLives;

  // Pyramid state
  late List<int> _slotFor; // pyramid id → slot index
  int _scarabPyramid = 0;
  final Set<int> _lifted = {};

  _Phase _phase = _Phase.intro;
  int? _pickedPyramid;
  bool? _lastCorrect;
  String _banner = '';
  Duration _moveDuration = const Duration(milliseconds: 350);
  bool _saved = false;

  LevelConfig get _cfg => gameLevels[_levelIdx];
  bool get _isLastLevel => _levelIdx >= gameLevels.length - 1;

  @override
  void initState() {
    super.initState();
    _slotFor = List.generate(_slots, (i) => i);
    GameStorage.load().then((r) {
      if (mounted) setState(() => _bestScore = r.bestScore);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _startRound());
  }

  Future<void> _delay(int ms) =>
      Future.delayed(Duration(milliseconds: ms));

  // ── Round lifecycle ─────────────────────────────────────────────────────────

  Future<void> _startRound() async {
    if (!mounted) return;
    _pickedPyramid = null;
    _lastCorrect = null;
    _lifted.clear();
    _scarabPyramid = _rng.nextInt(_slots);

    setState(() {
      _slotFor = List.generate(_slots, (i) => i);
      _phase = _Phase.intro;
      _banner = 'Level ${_levelIdx + 1}  •  ${_roundsInLevel + 1}/${_cfg.roundsToComplete}';
      _moveDuration = const Duration(milliseconds: 350);
    });
    await _delay(580);
    if (!mounted) return;

    // Show scarab
    setState(() {
      _phase = _Phase.revealing;
      _banner = 'Remember the scarab!';
      _lifted.add(_scarabPyramid);
    });
    await _delay(_cfg.revealDurationMs);
    if (!mounted) return;

    // Hide scarab
    setState(() {
      _phase = _Phase.hiding;
      _lifted.remove(_scarabPyramid);
    });
    await _delay(400);
    if (!mounted) return;

    await _shuffle();
    if (!mounted) return;

    setState(() {
      _phase = _Phase.waiting;
      _banner = 'Where is the scarab?';
    });
  }

  Future<void> _shuffle() async {
    setState(() {
      _phase = _Phase.shuffling;
      _banner = 'Watch carefully...';
      _moveDuration = Duration(milliseconds: _cfg.swapSpeedMs);
    });
    await _delay(160);

    for (int i = 0; i < _cfg.swapCount; i++) {
      if (!mounted) return;
      int a = _rng.nextInt(_slots);
      int b = _rng.nextInt(_slots);
      while (b == a) {
        b = _rng.nextInt(_slots);
      }
      final pA = _slotFor.indexOf(a);
      final pB = _slotFor.indexOf(b);
      _slotFor[pA] = b;
      _slotFor[pB] = a;
      setState(() {});
      await _delay(_cfg.swapSpeedMs + 55);
    }
  }

  Future<void> _onPick(int pyramidId) async {
    if (_phase != _Phase.waiting) return;
    final correct = pyramidId == _scarabPyramid;

    setState(() {
      _phase = _Phase.result;
      _pickedPyramid = pyramidId;
      _lastCorrect = correct;
      _moveDuration = const Duration(milliseconds: 280);
      _lifted.add(pyramidId);
      if (!correct) _lifted.add(_scarabPyramid);
    });

    if (correct) {
      final gained = _calcScore();
      setState(() {
        _score += gained;
        _streak++;
        _bestStreakSession = max(_bestStreakSession, _streak);
        _correctPicks++;
        _totalScarabs++;
        _totalRounds++;
        _roundsInLevel++;
        _bestScore = max(_bestScore, _score);
        _banner = '+$gained  Correct!';
      });
      await _delay(950);
      if (!mounted) return;
      if (_roundsInLevel >= _cfg.roundsToComplete) {
        await _completedLevel();
      } else {
        await _startRound();
      }
    } else {
      setState(() {
        _streak = 0;
        _wrongPicks++;
        _totalRounds++;
        _lives--;
        _banner = _lives > 0 ? 'Wrong!  Lives: $_lives' : 'Game Over';
      });
      await _delay(1400);
      if (!mounted) return;
      if (_lives > 0) {
        await _startRound();
      } else {
        await _endGame();
      }
    }
  }

  int _calcScore() {
    const base = 100;
    final streakBonus = _streak * 10;
    final levelBonus = _levelIdx * 15;
    return base + streakBonus + levelBonus;
  }

  Future<void> _completedLevel() async {
    final bonus = (_levelIdx + 1) * 50;
    setState(() {
      _score += bonus;
      _bestScore = max(_bestScore, _score);
      _phase = _Phase.levelComplete;
    });
    await _delay(2600);
    if (!mounted) return;
    if (_isLastLevel) {
      await _endVictory();
    } else {
      _levelIdx++;
      _roundsInLevel = 0;
      await _startRound();
    }
  }

  Future<void> _endGame() async {
    setState(() => _phase = _Phase.gameOver);
    await _persist();
  }

  Future<void> _endVictory() async {
    setState(() => _phase = _Phase.victory);
    await _persist();
  }

  Future<void> _persist() async {
    if (_saved) return;
    _saved = true;
    await GameStorage.save(
      score: _score,
      streak: _bestStreakSession,
      scarabsFound: _totalScarabs,
      roundsCompleted: _totalRounds,
      bestLevel: _levelIdx + 1,
    );
  }

  void _restart() {
    setState(() {
      _levelIdx = 0;
      _roundsInLevel = 0;
      _score = 0;
      _streak = 0;
      _bestStreakSession = 0;
      _lives = _startLives;
      _totalScarabs = 0;
      _totalRounds = 0;
      _correctPicks = 0;
      _wrongPicks = 0;
      _saved = false;
    });
    _startRound();
  }

  // ── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background cycles through 6 art pieces as levels progress.
          Image.asset(
            AppAssets.backgrounds[_levelIdx % AppAssets.backgrounds.length],
            fit: BoxFit.cover,
          ),
          Container(color: Colors.black.withValues(alpha: 0.18)),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHud(),
                _buildLevelProgressBar(),
                _buildBanner(),
                Expanded(child: _buildStage()),
                const SizedBox(height: 12),
              ],
            ),
          ),

          // Overlays (only one visible at a time)
          if (_phase == _Phase.levelComplete) _levelCompleteOverlay(),
          if (_phase == _Phase.gameOver) _gameOverOverlay(),
          if (_phase == _Phase.victory) _victoryOverlay(),
        ],
      ),
    );
  }

  // ── HUD ────────────────────────────────────────────────────────────────────

  Widget _buildHud() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 2),
      child: Column(
        children: [
          // Row 1 ─ navigation + level + lives
          Row(
            children: [
              _iconBtn(Icons.arrow_back_rounded, () => Navigator.maybePop(context)),
              const SizedBox(width: 6),
              Expanded(
                child: Center(
                  child: _pill('Level ${_levelIdx + 1} / 40', AppColors.gold),
                ),
              ),
              _livesRow(),
            ],
          ),
          const SizedBox(height: 6),
          // Row 2 ─ main stats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _chip('SCORE', _fmtNum(_score)),
              _chip('BEST', _fmtNum(_bestScore)),
              _chip('\u{1F525} STREAK', '$_streak'),
              _chip('\u{1FAB2} SCARABS', '$_totalScarabs'),
            ],
          ),
          const SizedBox(height: 4),
          // Row 3 ─ session details
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _chip('\u2714 CORRECT', '$_correctPicks'),
              _chip('\u2718 WRONG', '$_wrongPicks'),
              _chip('ROUNDS', '$_totalRounds'),
              _chip('ACCURACY', _accuracy()),
            ],
          ),
        ],
      ),
    );
  }

  String _accuracy() {
    if (_totalRounds == 0) return '—';
    return '${((_correctPicks / _totalRounds) * 100).round()}%';
  }

  String _fmtNum(int n) => n >= 1000 ? '${(n / 1000).toStringAsFixed(1)}k' : '$n';

  Widget _buildLevelProgressBar() {
    final prog = _cfg.roundsToComplete == 0
        ? 0.0
        : _roundsInLevel / _cfg.roundsToComplete;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Round ${_roundsInLevel + 1} / ${_cfg.roundsToComplete}',
                style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600),
              ),
              Text(
                '${(_roundsInLevel * 100 ~/ _cfg.roundsToComplete)}%',
                style: const TextStyle(color: AppColors.gold, fontSize: 11, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 3),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: prog.clamp(0.0, 1.0),
              backgroundColor: Colors.white12,
              valueColor: const AlwaysStoppedAnimation(AppColors.gold),
              minHeight: 5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBanner() {
    Color color = Colors.white;
    if (_phase == _Phase.result) {
      color = _lastCorrect == true ? AppColors.turquoise : const Color(0xFFE0533B);
    } else if (_phase == _Phase.waiting) {
      color = AppColors.gold;
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 16),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: Text(
          _banner,
          key: ValueKey(_banner),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
            shadows: const [Shadow(color: Colors.black87, blurRadius: 5, offset: Offset(0, 2))],
          ),
        ),
      ),
    );
  }

  // ── Stage (pyramids centred on screen) ─────────────────────────────────────

  Widget _buildStage() {
    return LayoutBuilder(builder: (context, constraints) {
      final sw = constraints.maxWidth;
      final sh = constraints.maxHeight;

      // Pyramid group: 84 % of screen width, centred.
      final groupW = sw * 0.84;
      final hPad = (sw - groupW) / 2;
      final slotW = groupW / _slots;
      final pyramidW = slotW * 0.86;
      final pyramidH = pyramidW * 1.05;
      final liftH = pyramidH * 0.54;
      final scarabW = pyramidW * 0.44;

      // Stage height: fit both pyramid at rest and lifted height with margin.
      final stageH = min(sh * 0.94, pyramidH + liftH + 18.0);
      final groundBottom = 0.0;

      double leftPyramid(int slot) =>
          hPad + slot * slotW + (slotW - pyramidW) / 2;
      double leftScarab(int slot) =>
          hPad + slot * slotW + (slotW - scarabW) / 2;

      final scarabSlot = _slotFor[_scarabPyramid];
      final scarabVisible = _lifted.contains(_scarabPyramid);
      final canTap = _phase == _Phase.waiting;

      return Center(
        child: SizedBox(
          width: sw,
          height: stageH,
          child: Stack(
            children: [
              // Ground shadow strip
              Positioned(
                left: hPad,
                right: hPad,
                bottom: groundBottom,
                child: Container(
                  height: 10,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),

              // Scarab (behind pyramids, moves with the scarab pyramid)
              AnimatedPositioned(
                duration: _moveDuration,
                curve: Curves.easeInOut,
                left: leftScarab(scarabSlot),
                bottom: groundBottom + 4,
                width: scarabW,
                height: scarabW,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 170),
                  opacity: scarabVisible ? 1.0 : 0.0,
                  child: Image.asset(AppAssets.scarab, fit: BoxFit.contain),
                ),
              ),

              // Pyramids
              for (int id = 0; id < _slots; id++)
                AnimatedPositioned(
                  key: ValueKey('p$id'),
                  duration: _moveDuration,
                  curve: Curves.easeInOut,
                  left: leftPyramid(_slotFor[id]),
                  bottom: _lifted.contains(id) ? liftH : groundBottom + 2,
                  width: pyramidW,
                  height: pyramidH,
                  child: GestureDetector(
                    onTap: canTap ? () => _onPick(id) : null,
                    child: _PyramidWidget(
                      glowCorrect: _phase == _Phase.result &&
                          id == _scarabPyramid &&
                          _lastCorrect != null,
                      glowWrong: _phase == _Phase.result &&
                          _pickedPyramid == id &&
                          _lastCorrect == false,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }

  // ── Overlays ────────────────────────────────────────────────────────────────

  Widget _levelCompleteOverlay() {
    final bonus = (_levelIdx + 1) * 50;
    return _overlayShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'LEVEL COMPLETE!',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.gold, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 1),
          ),
          const SizedBox(height: 10),
          Text(
            'Level ${_levelIdx + 1} cleared',
            style: const TextStyle(color: Colors.white70, fontSize: 15),
          ),
          const SizedBox(height: 6),
          Text(
            '+$bonus bonus points',
            style: const TextStyle(color: AppColors.turquoise, fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          _rowStat('Score', _fmtNum(_score)),
          _rowStat('Streak', '$_streak'),
          const SizedBox(height: 8),
          const Text(
            'Continuing to next level...',
            style: TextStyle(color: Colors.white38, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _gameOverOverlay() {
    return _overlayShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'GAME OVER',
            style: TextStyle(color: Color(0xFFE0533B), fontSize: 28, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 14),
          _rowStat('Score', _fmtNum(_score)),
          _rowStat('Best Score', _fmtNum(_bestScore)),
          _rowStat('Level Reached', '${_levelIdx + 1} / 40'),
          _rowStat('Rounds Played', '$_totalRounds'),
          _rowStat('Correct Picks', '$_correctPicks'),
          _rowStat('Wrong Picks', '$_wrongPicks'),
          _rowStat('Scarabs Found', '$_totalScarabs'),
          _rowStat('Best Streak', '$_bestStreakSession'),
          _rowStat('Accuracy', _accuracy()),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _overlayBtn('MENU', false, () => Navigator.maybePop(context))),
              const SizedBox(width: 10),
              Expanded(child: _overlayBtn('RETRY', true, _restart)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _victoryOverlay() {
    return _overlayShell(
      border: AppColors.gold,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'VICTORY!',
            style: TextStyle(color: AppColors.gold, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 2),
          ),
          const Text(
            'All 40 levels cleared!',
            style: TextStyle(color: Colors.white70, fontSize: 15),
          ),
          const SizedBox(height: 14),
          _rowStat('Final Score', _fmtNum(_score)),
          _rowStat('Best Score', _fmtNum(_bestScore)),
          _rowStat('Scarabs Found', '$_totalScarabs'),
          _rowStat('Total Rounds', '$_totalRounds'),
          _rowStat('Accuracy', _accuracy()),
          _rowStat('Best Streak', '$_bestStreakSession'),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _overlayBtn('MENU', false, () => Navigator.maybePop(context))),
              const SizedBox(width: 10),
              Expanded(child: _overlayBtn('PLAY AGAIN', true, _restart)),
            ],
          ),
        ],
      ),
    );
  }

  // ── Small helpers ───────────────────────────────────────────────────────────

  Widget _overlayShell({required Widget child, Color? border}) {
    return Container(
      color: Colors.black.withValues(alpha: 0.72),
      alignment: Alignment.center,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 22),
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
        decoration: BoxDecoration(
          color: AppColors.panel,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: border ?? AppColors.deepGold, width: 3),
          boxShadow: border == null
              ? null
              : [BoxShadow(color: border.withValues(alpha: 0.4), blurRadius: 30)],
        ),
        child: child,
      ),
    );
  }

  Widget _rowStat(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  Widget _overlayBtn(String label, bool primary, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Ink(
          height: 50,
          decoration: BoxDecoration(
            gradient: primary
                ? const LinearGradient(colors: [AppColors.gold, AppColors.deepGold])
                : null,
            color: primary ? null : const Color(0xFF2A1B0A),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.deepGold, width: 2),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: primary ? AppColors.night : Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap) {
    return Material(
      color: AppColors.panel,
      shape: const CircleBorder(side: BorderSide(color: AppColors.deepGold, width: 2)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, color: AppColors.gold, size: 20),
        ),
      ),
    );
  }

  Widget _pill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 2),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 0.4)),
    );
  }

  Widget _livesRow() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(_startLives, (i) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1),
        child: Icon(
          i < _lives ? Icons.favorite : Icons.favorite_border,
          color: i < _lives ? const Color(0xFFE0533B) : Colors.white30,
          size: 22,
        ),
      )),
    );
  }

  Widget _chip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.48),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800)),
          Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 8.5, letterSpacing: 0.5, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// ─── Pyramid widget ───────────────────────────────────────────────────────────

class _PyramidWidget extends StatelessWidget {
  const _PyramidWidget({required this.glowCorrect, required this.glowWrong});

  final bool glowCorrect;
  final bool glowWrong;

  @override
  Widget build(BuildContext context) {
    Color? glow = glowCorrect
        ? AppColors.turquoise
        : glowWrong
            ? const Color(0xFFE0533B)
            : null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        boxShadow: glow == null
            ? null
            : [BoxShadow(color: glow.withValues(alpha: 0.82), blurRadius: 26, spreadRadius: 2)],
      ),
      child: Image.asset(AppAssets.pyramid, fit: BoxFit.contain),
    );
  }
}
