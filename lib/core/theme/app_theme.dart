import 'package:material_ui/material_ui.dart';

/// Semantic color tokens for Kakeibo financial indicators.
@immutable
class KakeiboColors extends ThemeExtension<KakeiboColors> {
  const KakeiboColors({
    required this.income,
    required this.incomeContainer,
    required this.expense,
    required this.expenseContainer,
    required this.investment,
    required this.investmentContainer,
    required this.liability,
    required this.liabilityContainer,
    required this.warning,
    required this.warningContainer,
    required this.mutedText,
    required this.chartPalette,
  });

  final Color income;
  final Color incomeContainer;
  final Color expense;
  final Color expenseContainer;
  final Color investment;
  final Color investmentContainer;
  final Color liability;
  final Color liabilityContainer;
  final Color warning;
  final Color warningContainer;
  final Color mutedText;
  final List<Color> chartPalette;

  static const KakeiboColors light = KakeiboColors(
    income: Color(0xFF047857),
    incomeContainer: Color(0xFFD1FAE5),
    expense: Color(0xFFBE123C),
    expenseContainer: Color(0xFFFFE4E6),
    investment: Color(0xFF1D4ED8),
    investmentContainer: Color(0xFFDBEAFE),
    liability: Color(0xFFB45309),
    liabilityContainer: Color(0xFFFEF3C7),
    warning: Color(0xFFD97706),
    warningContainer: Color(0xFFFEF3C7),
    mutedText: Color(0xFF64748B),
    chartPalette: [
      Color(0xFF0F766E),
      Color(0xFF2563EB),
      Color(0xFFE11D48),
      Color(0xFFD97706),
      Color(0xFF7C3AED),
      Color(0xFF0891B2),
      Color(0xFF65A30D),
    ],
  );

  static const KakeiboColors dark = KakeiboColors(
    income: Color(0xFF34D399),
    incomeContainer: Color(0xFF064E3B),
    expense: Color(0xFFFB7185),
    expenseContainer: Color(0xFF4C0519),
    investment: Color(0xFF60A5FA),
    investmentContainer: Color(0xFF1E3A8A),
    liability: Color(0xFFFBBF24),
    liabilityContainer: Color(0xFF451A03),
    warning: Color(0xFFF59E0B),
    warningContainer: Color(0xFF451A03),
    mutedText: Color(0xFF94A3B8),
    chartPalette: [
      Color(0xFF2DD4BF),
      Color(0xFF60A5FA),
      Color(0xFFFB7185),
      Color(0xFFFBBF24),
      Color(0xFFA78BFA),
      Color(0xFF22D3EE),
      Color(0xFFA3E635),
    ],
  );

  @override
  KakeiboColors copyWith({
    Color? income,
    Color? incomeContainer,
    Color? expense,
    Color? expenseContainer,
    Color? investment,
    Color? investmentContainer,
    Color? liability,
    Color? liabilityContainer,
    Color? warning,
    Color? warningContainer,
    Color? mutedText,
    List<Color>? chartPalette,
  }) {
    return KakeiboColors(
      income: income ?? this.income,
      incomeContainer: incomeContainer ?? this.incomeContainer,
      expense: expense ?? this.expense,
      expenseContainer: expenseContainer ?? this.expenseContainer,
      investment: investment ?? this.investment,
      investmentContainer: investmentContainer ?? this.investmentContainer,
      liability: liability ?? this.liability,
      liabilityContainer: liabilityContainer ?? this.liabilityContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      mutedText: mutedText ?? this.mutedText,
      chartPalette: chartPalette ?? this.chartPalette,
    );
  }

  @override
  KakeiboColors lerp(covariant ThemeExtension<KakeiboColors>? other, double t) {
    if (other is! KakeiboColors) {
      return this;
    }

    final interpolatedPalette = List<Color>.generate(
      chartPalette.length,
      (index) =>
          Color.lerp(
            chartPalette[index],
            other.chartPalette[index % other.chartPalette.length],
            t,
          ) ??
          chartPalette[index],
    );

    return KakeiboColors(
      income: Color.lerp(income, other.income, t) ?? income,
      incomeContainer:
          Color.lerp(incomeContainer, other.incomeContainer, t) ??
          incomeContainer,
      expense: Color.lerp(expense, other.expense, t) ?? expense,
      expenseContainer:
          Color.lerp(expenseContainer, other.expenseContainer, t) ??
          expenseContainer,
      investment: Color.lerp(investment, other.investment, t) ?? investment,
      investmentContainer:
          Color.lerp(investmentContainer, other.investmentContainer, t) ??
          investmentContainer,
      liability: Color.lerp(liability, other.liability, t) ?? liability,
      liabilityContainer:
          Color.lerp(liabilityContainer, other.liabilityContainer, t) ??
          liabilityContainer,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t) ??
          warningContainer,
      mutedText: Color.lerp(mutedText, other.mutedText, t) ?? mutedText,
      chartPalette: interpolatedPalette,
    );
  }
}

/// Convenience accessors for Kakeibo theme tokens.
extension KakeiboThemeX on BuildContext {
  KakeiboColors get kakeiboColors =>
      Theme.of(this).extension<KakeiboColors>() ?? KakeiboColors.light;
}

/// Applies tabular figure glyphs so monetary columns align cleanly.
TextStyle? tabularFigures(TextStyle? base) {
  return base?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

/// Material 3 light and dark theme configuration for Kakeibo.
abstract final class AppTheme {
  static const Color _seedColor = Color(0xFF0F766E);

  static ThemeData get light => _buildTheme(
    brightness: Brightness.light,
    kakeiboColors: KakeiboColors.light,
    scaffoldBackground: const Color(0xFFF4F7F6),
  );

  static ThemeData get dark => _buildTheme(
    brightness: Brightness.dark,
    kakeiboColors: KakeiboColors.dark,
    scaffoldBackground: const Color(0xFF0B1413),
  );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required KakeiboColors kakeiboColors,
    required Color scaffoldBackground,
  }) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: brightness,
    );

    final isDark = brightness == Brightness.dark;
    final cardBackground = isDark
        ? const Color(0xFF13201E)
        : Colors.white;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      extensions: [kakeiboColors],
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackground,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: cardBackground,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: isDark ? 0.5 : 0.7),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.45)
            : colorScheme.surfaceContainerLowest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        backgroundColor: cardBackground,
        indicatorColor: colorScheme.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: cardBackground,
        indicatorColor: colorScheme.primaryContainer,
      ),
    );
  }
}
