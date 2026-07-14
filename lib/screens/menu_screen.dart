import 'package:flutter/material.dart';

import '../app_assets.dart';
import '../data/legal_content.dart';
import '../game/game_storage.dart';
import '../theme.dart';
import 'game_screen.dart';
import 'web_page_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  PlayerRecords _records = const PlayerRecords(
    bestScore: 0,
    bestStreak: 0,
    totalScarabs: 0,
    roundsCompleted: 0,
    bestLevel: 0,
  );

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final records = await GameStorage.load();
    if (mounted) setState(() => _records = records);
  }

  Future<void> _play() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const GameScreen()),
    );
    _refresh();
  }

  void _openPage(String title, String url, String fallback) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WebPageScreen(
          title: title,
          url: url,
          fallbackHtml: fallback,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(AppAssets.menuBackground, fit: BoxFit.cover),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x33000000), Color(0x00000000), Color(0xAA000000)],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Expanded(
                    flex: 5,
                    child: Center(
                      child: Image.asset(AppAssets.logo, fit: BoxFit.contain),
                    ),
                  ),
                  _BestScorePill(records: _records),
                  const SizedBox(height: 20),
                  _MenuButton(
                    label: 'PLAY',
                    icon: Icons.play_arrow_rounded,
                    primary: true,
                    onTap: _play,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _MenuButton(
                          label: 'Privacy',
                          icon: Icons.privacy_tip_outlined,
                          onTap: () => _openPage(
                            'Privacy Policy',
                            LegalContent.privacyUrl,
                            LegalContent.privacyHtml,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _MenuButton(
                          label: 'Support',
                          icon: Icons.support_agent_outlined,
                          onTap: () => _openPage(
                            'Support',
                            LegalContent.supportUrl,
                            LegalContent.supportHtml,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BestScorePill extends StatelessWidget {
  const _BestScorePill({required this.records});

  final PlayerRecords records;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.deepGold, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _stat('BEST', _fmt(records.bestScore)),
          _divider(),
          _stat('STREAK', '${records.bestStreak}'),
          _divider(),
          _stat('SCARABS', '${records.totalScarabs}'),
          _divider(),
          _stat('LEVEL', records.bestLevel > 0 ? '${records.bestLevel}/40' : '—'),
        ],
      ),
    );
  }

  static String _fmt(int n) => n >= 1000 ? '${(n / 1000).toStringAsFixed(1)}k' : '$n';

  Widget _divider() => Container(
        width: 1,
        height: 30,
        margin: const EdgeInsets.symmetric(horizontal: 16),
        color: AppColors.deepGold.withValues(alpha: 0.5),
      );

  Widget _stat(String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: AppColors.gold,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final gradient = primary
        ? const LinearGradient(
            colors: [AppColors.gold, AppColors.deepGold],
          )
        : const LinearGradient(
            colors: [Color(0xEE3A2610), Color(0xEE20140A)],
          );
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Ink(
          height: primary ? 64 : 52,
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.deepGold, width: 2),
            boxShadow: const [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: primary ? AppColors.night : AppColors.gold,
                size: primary ? 30 : 22,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: primary ? AppColors.night : Colors.white,
                  fontSize: primary ? 24 : 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
