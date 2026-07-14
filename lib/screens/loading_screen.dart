import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_assets.dart';
import '../theme.dart';
import 'menu_screen.dart';

/// First screen the user sees.
///
/// * Adapts to portrait (vertical art) and landscape (horizontal art).
/// * Shows a left-to-right progress bar that starts empty and fills up in
///   stages, together with a synced percentage counter.
/// * The bar reaches exactly 100% right before the menu is shown and the whole
///   sequence always finishes in well under 10 seconds — it can never get stuck
///   at 97% because progress is time-driven, not tied to asset callbacks.
class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with TickerProviderStateMixin {
  late final AnimationController _progressController;
  late final Animation<double> _progress;
  late final AnimationController _dotsController;

  bool _assetsReady = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    // The loading screen is allowed to be shown in any orientation so the
    // horizontal art can appear on landscape / tablet devices.
    SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    );

    // Staged progression: bursts of movement separated by short holds so the
    // percentage visibly climbs "step by step", always ending exactly at 1.0.
    _progress = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem(tween: Tween(begin: 0.00, end: 0.22), weight: 20),
      TweenSequenceItem(tween: ConstantTween(0.22), weight: 6),
      TweenSequenceItem(tween: Tween(begin: 0.22, end: 0.48), weight: 20),
      TweenSequenceItem(tween: ConstantTween(0.48), weight: 6),
      TweenSequenceItem(tween: Tween(begin: 0.48, end: 0.71), weight: 20),
      TweenSequenceItem(tween: ConstantTween(0.71), weight: 6),
      TweenSequenceItem(tween: Tween(begin: 0.71, end: 0.90), weight: 18),
      TweenSequenceItem(tween: ConstantTween(0.90), weight: 5),
      TweenSequenceItem(tween: Tween(begin: 0.90, end: 1.00), weight: 16),
    ]).animate(_progressController);

    _progress.addListener(() {
      if (mounted) setState(() {});
    });
    _progressController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _tryFinish();
      }
    });

    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    _progressController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) => _preload());
  }

  Future<void> _preload() async {
    // Decode every gameplay image up-front so the game itself is instant and
    // fully playable offline. Local decoding is fast and finishes long before
    // the progress animation, so it never blocks the bar.
    for (final path in AppAssets.preloadImages) {
      try {
        await precacheImage(AssetImage(path), context);
      } catch (_) {
        // Ignore a single failed asset — the app must still start.
      }
    }
    _assetsReady = true;
    _tryFinish();
  }

  void _tryFinish() {
    if (_navigated) return;
    if (!_assetsReady) return;
    if (_progressController.status != AnimationStatus.completed) return;

    _navigated = true;

    // Lock the actual game to portrait only.
    SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
      DeviceOrientation.portraitUp,
    ]);

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, a, b) => const MenuScreen(),
        transitionsBuilder: (_, animation, b, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _progressController.dispose();
    _dotsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;
    final background =
        isPortrait ? AppAssets.verticalLoading : AppAssets.horizontalLoading;

    return Scaffold(
      backgroundColor: AppColors.night,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(background, fit: BoxFit.cover),
          // Subtle darkening so the bar and text stay readable on bright art.
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.transparent,
                  Color(0x66000000),
                ],
              ),
            ),
          ),
          SafeArea(
            child: isPortrait ? _buildPortrait() : _buildLandscape(),
          ),
        ],
      ),
    );
  }

  int get _percent => (_progress.value.clamp(0.0, 1.0) * 100).round();

  Widget _buildPortrait() {
    return Align(
      alignment: const Alignment(0, 0.82),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LoadingLabel(controller: _dotsController, fontSize: 24),
            const SizedBox(height: 16),
            _ProgressBar(value: _progress.value, height: 22),
            const SizedBox(height: 12),
            _PercentText(percent: _percent, fontSize: 22),
          ],
        ),
      ),
    );
  }

  Widget _buildLandscape() {
    // Horizontal art: bar + text pushed toward the bottom-centre so the
    // title art in the upper portion of the image stays fully visible.
    return Align(
      alignment: const Alignment(0, 0.78),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LoadingLabel(controller: _dotsController, fontSize: 18),
          const SizedBox(height: 10),
          FractionallySizedBox(
            widthFactor: 0.38,
            child: _ProgressBar(value: _progress.value, height: 12),
          ),
          const SizedBox(height: 8),
          _PercentText(percent: _percent, fontSize: 16),
        ],
      ),
    );
  }
}

class _LoadingLabel extends StatelessWidget {
  const _LoadingLabel({required this.controller, required this.fontSize});

  final AnimationController controller;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final dotCount = (controller.value * 4).floor() % 4;
        final dots = '.' * dotCount;
        return Text(
          'Loading$dots',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: 1.5,
            shadows: const [
              Shadow(color: Colors.black87, blurRadius: 6, offset: Offset(0, 2)),
            ],
          ),
        );
      },
    );
  }
}

class _PercentText extends StatelessWidget {
  const _PercentText({required this.percent, required this.fontSize});

  final int percent;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$percent%',
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        color: AppColors.gold,
        letterSpacing: 1.0,
        shadows: const [
          Shadow(color: Colors.black87, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value, required this.height});

  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(height),
        border: Border.all(color: AppColors.deepGold, width: 2),
        boxShadow: const [
          BoxShadow(color: Colors.black54, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: clamped == 0 ? 0.0001 : clamped,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.deepGold, AppColors.gold, Colors.white],
                  stops: [0.0, 0.7, 1.0],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
