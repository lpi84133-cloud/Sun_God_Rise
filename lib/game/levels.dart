/// One difficulty entry for a game level.
class LevelConfig {
  const LevelConfig({
    required this.level,
    required this.swapCount,
    required this.swapSpeedMs,
    required this.roundsToComplete,
    required this.revealDurationMs,
  });

  /// 1-based display number.
  final int level;

  /// How many pyramid swaps happen during the shuffle phase.
  final int swapCount;

  /// Milliseconds between individual swaps (lower = faster).
  final int swapSpeedMs;

  /// Correct picks needed to clear this level.
  final int roundsToComplete;

  /// Milliseconds the scarab is shown before hiding.
  final int revealDurationMs;
}

/// All 40 levels, ordered from easiest to hardest.
const List<LevelConfig> gameLevels = <LevelConfig>[
  // ── Tier 1: Beginner (1-5) ──────────────────────────────────────────────────
  LevelConfig(level:  1, swapCount:  3, swapSpeedMs: 560, roundsToComplete: 3, revealDurationMs: 2000),
  LevelConfig(level:  2, swapCount:  3, swapSpeedMs: 520, roundsToComplete: 3, revealDurationMs: 1900),
  LevelConfig(level:  3, swapCount:  4, swapSpeedMs: 490, roundsToComplete: 3, revealDurationMs: 1800),
  LevelConfig(level:  4, swapCount:  4, swapSpeedMs: 460, roundsToComplete: 3, revealDurationMs: 1700),
  LevelConfig(level:  5, swapCount:  5, swapSpeedMs: 440, roundsToComplete: 3, revealDurationMs: 1600),

  // ── Tier 2: Easy (6-10) ─────────────────────────────────────────────────────
  LevelConfig(level:  6, swapCount:  5, swapSpeedMs: 420, roundsToComplete: 3, revealDurationMs: 1500),
  LevelConfig(level:  7, swapCount:  6, swapSpeedMs: 400, roundsToComplete: 3, revealDurationMs: 1400),
  LevelConfig(level:  8, swapCount:  6, swapSpeedMs: 380, roundsToComplete: 4, revealDurationMs: 1400),
  LevelConfig(level:  9, swapCount:  7, swapSpeedMs: 360, roundsToComplete: 4, revealDurationMs: 1300),
  LevelConfig(level: 10, swapCount:  7, swapSpeedMs: 340, roundsToComplete: 4, revealDurationMs: 1200),

  // ── Tier 3: Medium (11-15) ──────────────────────────────────────────────────
  LevelConfig(level: 11, swapCount:  8, swapSpeedMs: 320, roundsToComplete: 4, revealDurationMs: 1200),
  LevelConfig(level: 12, swapCount:  8, swapSpeedMs: 305, roundsToComplete: 4, revealDurationMs: 1100),
  LevelConfig(level: 13, swapCount:  9, swapSpeedMs: 290, roundsToComplete: 4, revealDurationMs: 1100),
  LevelConfig(level: 14, swapCount:  9, swapSpeedMs: 275, roundsToComplete: 4, revealDurationMs: 1000),
  LevelConfig(level: 15, swapCount: 10, swapSpeedMs: 260, roundsToComplete: 4, revealDurationMs: 1000),

  // ── Tier 4: Medium-Hard (16-20) ─────────────────────────────────────────────
  LevelConfig(level: 16, swapCount: 10, swapSpeedMs: 250, roundsToComplete: 4, revealDurationMs:  950),
  LevelConfig(level: 17, swapCount: 11, swapSpeedMs: 240, roundsToComplete: 4, revealDurationMs:  950),
  LevelConfig(level: 18, swapCount: 11, swapSpeedMs: 230, roundsToComplete: 5, revealDurationMs:  900),
  LevelConfig(level: 19, swapCount: 12, swapSpeedMs: 220, roundsToComplete: 5, revealDurationMs:  900),
  LevelConfig(level: 20, swapCount: 12, swapSpeedMs: 215, roundsToComplete: 5, revealDurationMs:  850),

  // ── Tier 5: Hard (21-25) ────────────────────────────────────────────────────
  LevelConfig(level: 21, swapCount: 13, swapSpeedMs: 210, roundsToComplete: 5, revealDurationMs:  850),
  LevelConfig(level: 22, swapCount: 13, swapSpeedMs: 205, roundsToComplete: 5, revealDurationMs:  800),
  LevelConfig(level: 23, swapCount: 14, swapSpeedMs: 200, roundsToComplete: 5, revealDurationMs:  800),
  LevelConfig(level: 24, swapCount: 14, swapSpeedMs: 195, roundsToComplete: 5, revealDurationMs:  750),
  LevelConfig(level: 25, swapCount: 15, swapSpeedMs: 190, roundsToComplete: 5, revealDurationMs:  750),

  // ── Tier 6: Hard+ (26-30) ───────────────────────────────────────────────────
  LevelConfig(level: 26, swapCount: 15, swapSpeedMs: 185, roundsToComplete: 5, revealDurationMs:  700),
  LevelConfig(level: 27, swapCount: 16, swapSpeedMs: 180, roundsToComplete: 5, revealDurationMs:  700),
  LevelConfig(level: 28, swapCount: 16, swapSpeedMs: 175, roundsToComplete: 6, revealDurationMs:  680),
  LevelConfig(level: 29, swapCount: 17, swapSpeedMs: 170, roundsToComplete: 6, revealDurationMs:  660),
  LevelConfig(level: 30, swapCount: 17, swapSpeedMs: 165, roundsToComplete: 6, revealDurationMs:  640),

  // ── Tier 7: Expert (31-35) ──────────────────────────────────────────────────
  LevelConfig(level: 31, swapCount: 18, swapSpeedMs: 160, roundsToComplete: 6, revealDurationMs:  620),
  LevelConfig(level: 32, swapCount: 18, swapSpeedMs: 158, roundsToComplete: 6, revealDurationMs:  600),
  LevelConfig(level: 33, swapCount: 19, swapSpeedMs: 156, roundsToComplete: 6, revealDurationMs:  580),
  LevelConfig(level: 34, swapCount: 19, swapSpeedMs: 154, roundsToComplete: 6, revealDurationMs:  560),
  LevelConfig(level: 35, swapCount: 20, swapSpeedMs: 152, roundsToComplete: 6, revealDurationMs:  550),

  // ── Tier 8: Master (36-40) ──────────────────────────────────────────────────
  LevelConfig(level: 36, swapCount: 20, swapSpeedMs: 150, roundsToComplete: 7, revealDurationMs:  540),
  LevelConfig(level: 37, swapCount: 21, swapSpeedMs: 150, roundsToComplete: 7, revealDurationMs:  520),
  LevelConfig(level: 38, swapCount: 22, swapSpeedMs: 150, roundsToComplete: 7, revealDurationMs:  500),
  LevelConfig(level: 39, swapCount: 23, swapSpeedMs: 150, roundsToComplete: 7, revealDurationMs:  480),
  LevelConfig(level: 40, swapCount: 25, swapSpeedMs: 150, roundsToComplete: 7, revealDurationMs:  450),
];
