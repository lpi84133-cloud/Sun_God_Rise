/// Central list of bundled image assets used across the game.
class AppAssets {
  AppAssets._();

  static const String logo = 'assets/Game_Name.webp';
  static const String verticalLoading = 'assets/Vertical_Loading_Screen.webp';
  static const String horizontalLoading = 'assets/Horizontal_Loading_Screen.webp';

  static const String scarab = 'assets/scarab_asset.webp';
  static const String pyramid = 'assets/sandstone_pyramid_asset.webp';
  static const String coin = 'assets/coin_asset.webp';
  static const String column = 'assets/column_asset.webp';
  static const String obelisk = 'assets/obelisk_asset.webp';
  static const String statue = 'assets/Egyptian_Pharaoh_statue_asset.webp';

  static const List<String> backgrounds = <String>[
    'assets/bg1_asset.webp',
    'assets/bg2_asset.webp',
    'assets/bg3_asset.webp',
    'assets/bg4_asset.webp',
    'assets/bg5_asset.webp',
    'assets/bg6_asset.webp',
  ];

  /// Background used for the main menu.
  static const String menuBackground = 'assets/bg6_asset.webp';

  /// Background used for the gameplay screen.
  static const String gameBackground = 'assets/bg4_asset.webp';

  /// Everything that must be decoded before gameplay starts.
  static const List<String> preloadImages = <String>[
    logo,
    verticalLoading,
    horizontalLoading,
    scarab,
    pyramid,
    coin,
    column,
    obelisk,
    statue,
    'assets/bg1_asset.webp',
    'assets/bg2_asset.webp',
    'assets/bg3_asset.webp',
    'assets/bg4_asset.webp',
    'assets/bg5_asset.webp',
    'assets/bg6_asset.webp',
  ];
}
