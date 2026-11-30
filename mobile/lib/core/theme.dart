import 'package:flutter/material.dart';

/// AgriOptima design tokens: night-field green, fresh lime and ripe wheat gold.
///
/// The same palette is used by the pitch deck and the project website, so the app,
/// slides and site read as one brand. Text colours keep at least 4.5:1 contrast.
const Color nightField = Color(0xFF0B1F16); // deepest green, headers and nav bar
const Color forest = Color(0xFF14532D);
const Color leafGreen = Color(0xFF2E7D32);
const Color freshLime = Color(0xFFC6F432); // accent on dark surfaces only
const Color wheatGold = Color(0xFFF2B134);
const Color soilBrown = Color(0xFF8D6E63);
const Color clay = Color(0xFFE8664A);
const Color sky = Color(0xFF4FC3F7);
const Color cream = Color(0xFFF5F3EA);

const Map<String, Color> cropColors = {
  'wheat': Color(0xFFD9A22B),
  'rice': Color(0xFF7CB342),
  'cotton': Color(0xFF78909C),
  'maize': Color(0xFFF9A825),
  'sugarcane': Color(0xFF2E7D32),
  'potato': Color(0xFF8D6E63),
  'tomato': Color(0xFFD84315),
  'mango': Color(0xFFFF8F00),
};

/// Brand gradient used for headers and hero cards.
const LinearGradient fieldGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF0B1F16), Color(0xFF123B24), Color(0xFF1B5E35)],
  stops: [0, 0.55, 1],
);

const LinearGradient harvestGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF1B5E35), Color(0xFF2E7D32), Color(0xFF7FAE2E)],
);

/// Corner radii and spacing, one scale for the whole app.
abstract final class Radii {
  static const double sm = 12, md = 18, lg = 24, xl = 32;
}

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final base = ColorScheme.fromSeed(seedColor: leafGreen, brightness: brightness);
  final scheme = base.copyWith(
    primary: dark ? const Color(0xFF8BD67F) : forest,
    onPrimary: dark ? nightField : Colors.white,
    primaryContainer: dark ? const Color(0xFF1E4D2E) : const Color(0xFFDDEFCF),
    onPrimaryContainer: dark ? const Color(0xFFD5F5C8) : nightField,
    secondary: dark ? const Color(0xFFF6C561) : const Color(0xFF8A5A00),
    secondaryContainer: dark ? const Color(0xFF4A3A10) : const Color(0xFFFCE7B6),
    onSecondaryContainer: dark ? const Color(0xFFFCE7B6) : const Color(0xFF3A2600),
    tertiary: dark ? freshLime : const Color(0xFF4F6B00),
    tertiaryContainer: dark ? const Color(0xFF33420A) : const Color(0xFFEAF8B8),
    onTertiaryContainer: dark ? const Color(0xFFEAF8B8) : const Color(0xFF1F2A00),
    surface: dark ? const Color(0xFF0F1A13) : cream,
    surfaceContainerLowest: dark ? const Color(0xFF15231A) : Colors.white,
    surfaceContainerLow: dark ? const Color(0xFF1A2A20) : const Color(0xFFF9F8F2),
    surfaceContainer: dark ? const Color(0xFF203327) : const Color(0xFFEFEDE2),
    outlineVariant: dark ? const Color(0xFF2E4235) : const Color(0xFFE3E0D2),
    error: dark ? const Color(0xFFFFB4A6) : const Color(0xFFB3261E),
  );

  final textBase = (dark ? Typography.material2021().white : Typography.material2021().black).apply(
    bodyColor: scheme.onSurface,
    displayColor: scheme.onSurface,
  );
  final text = textBase.copyWith(
    displaySmall: textBase.displaySmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1.0, height: 1.05),
    headlineMedium: textBase.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.6),
    headlineSmall: textBase.headlineSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.4),
    titleLarge: textBase.titleLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.2),
    titleMedium: textBase.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    labelLarge: textBase.labelLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.2),
    bodyLarge: textBase.bodyLarge?.copyWith(height: 1.45),
    bodyMedium: textBase.bodyMedium?.copyWith(height: 1.45),
  );

  const touch = Size(64, 54); // large touch targets
  const pill = StadiumBorder();
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    textTheme: text,
    scaffoldBackgroundColor: scheme.surface,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    splashFactory: InkSparkle.splashFactory,
    appBarTheme: AppBarTheme(
      backgroundColor: nightField,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleLarge?.copyWith(color: Colors.white, fontSize: 21),
      iconTheme: const IconThemeData(color: Colors.white),
      actionsIconTheme: const IconThemeData(color: Colors.white),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 7),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.lg),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      color: scheme.surfaceContainerLowest,
      shadowColor: nightField.withValues(alpha: 0.08),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: touch,
        shape: pill,
        backgroundColor: dark ? freshLime : forest,
        foregroundColor: dark ? nightField : Colors.white,
        textStyle: text.labelLarge?.copyWith(fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: touch,
        shape: pill,
        side: BorderSide(color: scheme.primary, width: 1.4),
        textStyle: text.labelLarge?.copyWith(fontSize: 16),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48), textStyle: text.labelLarge),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide(color: scheme.outlineVariant),
      labelStyle: text.labelLarge,
      selectedColor: scheme.primaryContainer,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(minimumSize: const Size(48, 48), shape: pill),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLowest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 70,
      backgroundColor: nightField,
      surfaceTintColor: Colors.transparent,
      indicatorColor: freshLime,
      indicatorShape: const StadiumBorder(),
      elevation: 0,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? nightField : const Color(0xFFB9CBBE),
          size: 24,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => text.labelMedium?.copyWith(
          color: states.contains(WidgetState.selected) ? freshLime : const Color(0xFFB9CBBE),
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    // tabs sit on the dark header
    tabBarTheme: TabBarThemeData(
      labelColor: freshLime,
      unselectedLabelColor: const Color(0xFFCFE3C8),
      indicatorColor: freshLime,
      dividerColor: Colors.transparent,
      labelStyle: text.labelLarge,
      unselectedLabelStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w500),
    ),
    dialogTheme: DialogThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.xl))),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: nightField,
      contentTextStyle: text.bodyMedium?.copyWith(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.md)),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: freshLime,
      foregroundColor: nightField,
      shape: StadiumBorder(),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 24),
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.lg)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
    ),
  );
}
