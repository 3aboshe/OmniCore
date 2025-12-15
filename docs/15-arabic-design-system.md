# OmniCore MENA - Arabic-First Design System & Tokens

## Executive Summary

OmniCore MENA's design system is built from the ground up for Arabic-speaking Iraqi businesses. It prioritizes RTL (Right-to-Left) layout, Arabic typography, cultural sensitivity, and accessibility. The system uses design tokens for consistency across platforms and provides a comprehensive component library optimized for business applications.

**Key Principles:**
- **Arabic-First**: All design decisions prioritize Arabic readability
- **RTL Native**: Layout, typography, and interactions designed for RTL
- **Cultural Sensitivity**: Colors, imagery, and patterns respect Iraqi culture
- **Accessibility**: WCAG 2.1 AA compliance for inclusive design
- **Business-Focused**: Optimized for productivity and data density
- **Scalable**: Design tokens enable multi-tenant customization
- **Performance**: Lightweight assets optimized for Iraqi infrastructure

---

## 1. Design Philosophy

### Core Principles

1. **Readability First**
   - Arabic text must be clear and legible at all sizes
   - Sufficient contrast ratios (4.5:1 minimum)
   - Proper letter spacing and line height for Arabic

2. **Cultural Authenticity**
   - Respects Iraqi visual culture
   - Avoids culturally sensitive colors/imagery
   - Incorporates familiar metaphors and patterns

3. **Business Productivity**
   - Efficient layouts for data entry and review
   - Clear hierarchy for quick scanning
   - Optimized for both touch and desktop interactions

4. **Simplicity & Clarity**
   - Minimal cognitive load
   - Clear iconography
   - Intuitive navigation patterns

5. **Consistency**
   - Design tokens ensure uniform appearance
   - Predictable interactions
   - Standardized components

### Cultural Considerations

**Visual Culture in Iraq:**
- Green: Positive, Islamic heritage, natural
- Red: Danger, warnings, important alerts
- Blue: Trust, professionalism, stability
- Gold/Yellow: Premium, prosperity
- White: Purity, cleanliness, peace
- Black: Formal, authoritative, elegant

**Avoid:**
- Overly bright or neon colors
- Complex gradients
- Imagery depicting controversial topics
- Right-pointing arrows (use left-pointing for RTL)

---

## 2. Design Tokens

### Color Tokens

```dart
// lib/core/constants/app_colors.dart
class AppColors {
  // Primary Colors - Iraqi Green
  static const Color primary = Color(0xFF2D7A3E); // Iraqi flag green
  static const Color primaryLight = Color(0xFF4CAF50);
  static const Color primaryDark = Color(0xFF1B5E20);
  static const Color primaryContainer = Color(0xFFA5D6A7);

  // Secondary Colors - Gold
  static const Color secondary = Color(0xFFFFB300); // Iraqi flag gold
  static const Color secondaryLight = Color(0xFFFFCC02);
  static const Color secondaryDark = Color(0xFFFF8F00);
  static const Color secondaryContainer = Color(0xFFFFE082);

  // Tertiary Colors - Blue
  static const Color tertiary = Color(0xFF1976D2); // Trust, stability
  static const Color tertiaryLight = Color(0xFF42A5F5);
  static const Color tertiaryDark = Color(0xFF0D47A1);
  static const Color tertiaryContainer = Color(0xFF90CAF9);

  // Neutral Colors
  static const Color surface = Color(0xFFFAFAFA);
  static const Color surfaceVariant = Color(0xFFF5F5F5);
  static const Color onSurface = Color(0xFF1C1B1F);
  static const Color onSurfaceVariant = Color(0xFF757575);

  static const Color outline = Color(0xFFCCCCCC);
  static const Color outlineVariant = Color(0xFFE0E0E0);

  // Semantic Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFE53935);
  static const Color info = Color(0xFF2196F3);

  // Background Colors
  static const Color background = Color(0xFFFFFFFF);
  static const Color onBackground = Color(0xFF1C1B1F);

  // Text Colors
  static const Color textPrimary = Color(0xFF1C1B1F);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textDisabled = Color(0xFFBDBDBD);
  static const Color textHint = Color(0xFF9E9E9E);

  // Special Colors
  static const Color divider = Color(0xFFE0E0E0);
  static const Color shadow = Color(0x1A000000);
  static const Color overlay = Color(0x66000000);
}
```

### Typography Tokens

```dart
// lib/core/constants/app_fonts.dart
class AppFonts {
  // Font Families
  static const String primaryFont = 'NotoSansArabic';
  static const String englishFont = 'Roboto';

  // Font Weights
  static const FontWeight light = FontWeight.w300;
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;

  // Font Sizes (in sp)
  static const double displayLarge = 57.0; // For headlines
  static const double displayMedium = 45.0;
  static const double displaySmall = 36.0;

  static const double headlineLarge = 32.0; // Section headers
  static const double headlineMedium = 28.0;
  static const double headlineSmall = 24.0;

  static const double titleLarge = 22.0; // Card titles
  static const double titleMedium = 16.0;
  static const double titleSmall = 14.0;

  static const double bodyLarge = 16.0; // Primary text
  static const double bodyMedium = 14.0;
  static const double bodySmall = 12.0;

  static const double labelLarge = 14.0; // Buttons
  static const double labelMedium = 12.0;
  static const double labelSmall = 11.0;

  // Line Heights (in em)
  static const double lineHeightTight = 1.2; // Headlines
  static const double lineHeightNormal = 1.5; // Body text
  static const double lineHeightRelaxed = 1.75; // Long text

  // Letter Spacing
  static const double letterSpacingTight = -0.5;
  static const double letterSpacingNormal = 0.0;
  static const double letterSpacingWide = 0.5;
}
```

### Spacing Tokens

```dart
// lib/core/constants/app_dimensions.dart
class AppDimensions {
  // Base spacing unit (4dp)
  static const double unit = 4.0;

  // Spacing scale
  static const double xs = unit; // 4dp
  static const double sm = unit * 2; // 8dp
  static const double md = unit * 3; // 12dp
  static const double lg = unit * 4; // 16dp
  static const double xl = unit * 6; // 24dp
  static const double xxl = unit * 8; // 32dp
  static const double xxxl = unit * 12; // 48dp

  // Component-specific spacing
  static const double screenPadding = lg; // 16dp
  static const double cardPadding = lg; // 16dp
  static const double listPadding = sm; // 8dp
  static const double formFieldSpacing = lg; // 16dp
  static const double sectionSpacing = xl; // 24dp

  // Border radius
  static const double radiusSmall = 4.0;
  static const double radiusMedium = 8.0;
  static const double radiusLarge = 12.0;
  static const double radiusXLarge = 16.0;

  // Elevation (shadows)
  static const double elevationNone = 0.0;
  static const double elevationLow = 2.0;
  static const double elevationMedium = 4.0;
  static const double elevationHigh = 8.0;
}
```

### Component Dimensions

```dart
// lib/core/constants/app_components.dart
class AppComponents {
  // Button dimensions
  static const double buttonHeightSmall = 32.0;
  static const double buttonHeightMedium = 40.0;
  static const double buttonHeightLarge = 48.0;
  static const double buttonHorizontalPadding = 24.0;
  static const double buttonCornerRadius = 8.0;

  // Input field dimensions
  static const double inputFieldHeight = 48.0;
  static const double inputFieldPadding = 16.0;
  static const double inputFieldCornerRadius = 8.0;

  // Card dimensions
  static const double cardElevation = 2.0;
  static const double cardCornerRadius = 12.0;
  static const double cardMargin = 8.0;

  // App bar dimensions
  static const double appBarHeight = 56.0;
  static const double appBarElevation = 4.0;

  // List tile dimensions
  static const double listTileHeight = 64.0;
  static const double listTileHorizontalPadding = 16.0;
  static const double listTileVerticalPadding = 8.0;
}
```

---

## 3. Arabic Typography System

### Noto Sans Arabic Configuration

```dart
// lib/core/themes/arabic_text_theme.dart
import 'package:flutter/material.dart';
import '../constants/app_fonts.dart';
import '../constants/app_colors.dart';

class ArabicTextTheme {
  static TextTheme buildTextTheme() {
    return TextTheme(
      // Display styles
      displayLarge: TextStyle(
        fontFamily: AppFonts.primaryFont,
        fontSize: AppFonts.displayLarge,
        fontWeight: AppFonts.bold,
        height: AppFonts.lineHeightTight,
        color: AppColors.textPrimary,
        locale: const Locale('ar', 'IQ'),
      ),
      displayMedium: TextStyle(
        fontFamily: AppFonts.primaryFont,
        fontSize: AppFonts.displayMedium,
        fontWeight: AppFonts.bold,
        height: AppFonts.lineHeightTight,
        color: AppColors.textPrimary,
        locale: const Locale('ar', 'IQ'),
      ),
      displaySmall: TextStyle(
        fontFamily: AppFonts.primaryFont,
        fontSize: AppFonts.displaySmall,
        fontWeight: AppFonts.bold,
        height: AppFonts.lineHeightTight,
        color: AppColors.textPrimary,
        locale: const Locale('ar', 'IQ'),
      ),

      // Headline styles
      headlineLarge: TextStyle(
        fontFamily: AppFonts.primaryFont,
        fontSize: AppFonts.headlineLarge,
        fontWeight: AppFonts.semiBold,
        height: AppFonts.lineHeightTight,
        color: AppColors.textPrimary,
        locale: const Locale('ar', 'IQ'),
      ),
      headlineMedium: TextStyle(
        fontFamily: AppFonts.primaryFont,
        fontSize: AppFonts.headlineMedium,
        fontWeight: AppFonts.semiBold,
        height: AppFonts.lineHeightTight,
        color: AppColors.textPrimary,
        locale: const Locale('ar', 'IQ'),
      ),
      headlineSmall: TextStyle(
        fontFamily: AppFonts.primaryFont,
        fontSize: AppFonts.headlineSmall,
        fontWeight: AppFonts.medium,
        height: AppFonts.lineHeightTight,
        color: AppColors.textPrimary,
        locale: const Locale('ar', 'IQ'),
      ),

      // Title styles
      titleLarge: TextStyle(
        fontFamily: AppFonts.primaryFont,
        fontSize: AppFonts.titleLarge,
        fontWeight: AppFonts.medium,
        height: AppFonts.lineHeightNormal,
        color: AppColors.textPrimary,
        locale: const Locale('ar', 'IQ'),
      ),
      titleMedium: TextStyle(
        fontFamily: AppFonts.primaryFont,
        fontSize: AppFonts.titleMedium,
        fontWeight: AppFonts.medium,
        height: AppFonts.lineHeightNormal,
        color: AppColors.textPrimary,
        locale: const Locale('ar', 'IQ'),
      ),
      titleSmall: TextStyle(
        fontFamily: AppFonts.primaryFont,
        fontSize: AppFonts.titleSmall,
        fontWeight: AppFonts.medium,
        height: AppFonts.lineHeightNormal,
        color: AppColors.textSecondary,
        locale: const Locale('ar', 'IQ'),
      ),

      // Body styles
      bodyLarge: TextStyle(
        fontFamily: AppFonts.primaryFont,
        fontSize: AppFonts.bodyLarge,
        fontWeight: AppFonts.regular,
        height: AppFonts.lineHeightNormal,
        color: AppColors.textPrimary,
        locale: const Locale('ar', 'IQ'),
      ),
      bodyMedium: TextStyle(
        fontFamily: AppFonts.primaryFont,
        fontSize: AppFonts.bodyMedium,
        fontWeight: AppFonts.regular,
        height: AppFonts.lineHeightNormal,
        color: AppColors.textPrimary,
        locale: const Locale('ar', 'IQ'),
      ),
      bodySmall: TextStyle(
        fontFamily: AppFonts.primaryFont,
        fontSize: AppFonts.bodySmall,
        fontWeight: AppFonts.regular,
        height: AppFonts.lineHeightNormal,
        color: AppColors.textSecondary,
        locale: const Locale('ar', 'IQ'),
      ),

      // Label styles
      labelLarge: TextStyle(
        fontFamily: AppFonts.primaryFont,
        fontSize: AppFonts.labelLarge,
        fontWeight: AppFonts.medium,
        height: AppFonts.lineHeightNormal,
        color: AppColors.textPrimary,
        locale: const Locale('ar', 'IQ'),
      ),
      labelMedium: TextStyle(
        fontFamily: AppFonts.primaryFont,
        fontSize: AppFonts.labelMedium,
        fontWeight: AppFonts.medium,
        height: AppFonts.lineHeightNormal,
        color: AppColors.textPrimary,
        locale: const Locale('ar', 'IQ'),
      ),
      labelSmall: TextStyle(
        fontFamily: AppFonts.primaryFont,
        fontSize: AppFonts.labelSmall,
        fontWeight: AppFonts.medium,
        height: AppFonts.lineHeightNormal,
        color: AppColors.textSecondary,
        locale: const Locale('ar', 'IQ'),
      ),
    );
  }
}
```

### Arabic Text Widget

```dart
// lib/shared/widgets/arabic_text.dart
import 'package:flutter/material.dart';
import '../../core/constants/app_fonts.dart';
import '../../core/constants/app_colors.dart';

class ArabicText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;
  final Color? color;
  final double? fontSize;
  final FontWeight? fontWeight;

  const ArabicText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
    this.color,
    this.fontSize,
    this.fontWeight,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: style?.copyWith(
        fontFamily: AppFonts.primaryFont,
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
        locale: const Locale('ar', 'IQ'),
      ) ??
          TextStyle(
            fontFamily: AppFonts.primaryFont,
            color: AppColors.textPrimary,
            fontSize: AppFonts.bodyLarge,
            locale: const Locale('ar', 'IQ'),
          ),
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign ?? TextAlign.right,
      textDirection: TextDirection.rtl,
    );
  }
}
```

### Currency Formatting

```dart
// lib/shared/widgets/currency_text.dart
import 'package:flutter/material.dart';
import '../../core/utils/currency_formatter.dart';
import 'arabic_text.dart';

class CurrencyText extends StatelessWidget {
  final double amount;
  final bool useArabic;
  final bool showSymbol;
  final TextStyle? style;
  final int decimalPlaces;

  const CurrencyText({
    super.key,
    required this.amount,
    this.useArabic = true,
    this.showSymbol = true,
    this.style,
    this.decimalPlaces = 0,
  });

  @override
  Widget build(BuildContext context) {
    final formatted = _formatCurrency();

    return ArabicText(
      formatted,
      style: style,
    );
  }

  String _formatCurrency() {
    if (decimalPlaces > 0) {
      final formattedAmount = amount.toStringAsFixed(decimalPlaces);
      return CurrencyFormatter.formatIQD(
        double.parse(formattedAmount),
        useArabic: useArabic,
        showSymbol: showSymbol,
      );
    }

    return CurrencyFormatter.formatIQD(
      amount,
      useArabic: useArabic,
      showSymbol: showSymbol,
    );
  }
}
```

---

## 4. Color System

### Semantic Color Tokens

```dart
// lib/core/constants/semantic_colors.dart
class SemanticColors {
  // Success colors
  static const Color success = Color(0xFF4CAF50);
  static const Color successLight = Color(0xFF81C784);
  static const Color successDark = Color(0xFF388E3C);
  static const Color successContainer = Color(0xFFC8E6C9);

  // Warning colors
  static const Color warning = Color(0xFFFF9800);
  static const Color warningLight = Color(0xFFFFB74D);
  static const Color warningDark = Color(0xFFF57C00);
  static const Color warningContainer = Color(0xFFFFE0B2);

  // Error colors
  static const Color error = Color(0xFFE53935);
  static const Color errorLight = Color(0xFFEF5350);
  static const Color errorDark = Color(0xFFC62828);
  static const Color errorContainer = Color(0xFFFFCDD2);

  // Info colors
  static const Color info = Color(0xFF2196F3);
  static const Color infoLight = Color(0xFF64B5F6);
  static const Color infoDark = Color(0xFF1565C0);
  static const Color infoContainer = Color(0xFFBBDEFB);
}
```

### Dark Theme Colors

```dart
// lib/core/themes/dark_theme.dart
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import 'arabic_text_theme.dart';

ThemeData buildDarkTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      tertiary: AppColors.tertiary,
      surface: Color(0xFF121212),
      surfaceVariant: Color(0xFF1E1E1E),
      background: Color(0xFF000000),
      onPrimary: Color(0xFFFFFFFF),
      onSecondary: Color(0xFF000000),
      onSurface: Color(0xFFE1E1E1),
      onBackground: Color(0xFFFFFFFF),
      error: SemanticColors.error,
      onError: Color(0xFFFFFFFF),
    ),
    textTheme: ArabicTextTheme.buildTextTheme(),
    scaffoldBackgroundColor: const Color(0xFF000000),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF121212),
      foregroundColor: Color(0xFFFFFFFF),
      elevation: 0,
    ),
    cardTheme: CardTheme(
      color: const Color(0xFF1E1E1E),
      elevation: AppComponents.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppComponents.cardCornerRadius),
      ),
    ),
  );
}
```

---

## 5. Component Library

### Button Components

```dart
// lib/shared/components/buttons/primary_button.dart
import 'package:flutter/material.dart';
import '../../constants/app_dimensions.dart';
import '../../constants/app_colors.dart';
import '../arabic_text.dart';

class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isEnabled;
  final IconData? icon;
  final double? width;
  final double? height;

  const PrimaryButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.icon,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final buttonText = ArabicText(
      text,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
    );

    return SizedBox(
      width: width ?? double.infinity,
      height: height ?? AppComponents.buttonHeightMedium,
      child: ElevatedButton(
        onPressed: isEnabled && !isLoading ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: isEnabled ? AppColors.primary : AppColors.onSurfaceVariant,
          foregroundColor: isEnabled ? AppColors.onPrimary : AppColors.textDisabled,
          elevation: isEnabled ? 2 : 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppComponents.buttonCornerRadius),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppComponents.buttonHorizontalPadding,
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : icon != null
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: 20),
                      const SizedBox(width: 8),
                      buttonText,
                    ],
                  )
                : buttonText,
      ),
    );
  }
}
```

### Input Field Component

```dart
// lib/shared/components/forms/arabic_text_field.dart
import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_dimensions.dart';
import '../arabic_text.dart';

class ArabicTextField extends StatelessWidget {
  final String label;
  final String? hint;
  final String? value;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;
  final bool enabled;
  final bool obscureText;
  final TextInputType? keyboardType;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onTap;
  final int maxLines;

  const ArabicTextField({
    super.key,
    required this.label,
    this.hint,
    this.value,
    this.onChanged,
    this.validator,
    this.enabled = true,
    this.obscureText = false,
    this.keyboardType,
    this.prefixIcon,
    this.suffixIcon,
    this.onTap,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ArabicText(
          label,
          style: Theme.of(context).textTheme.labelMedium,
        ),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: value,
          onChanged: onChanged,
          validator: validator,
          enabled: enabled,
          obscureText: obscureText,
          keyboardType: keyboardType,
          maxLines: maxLines,
          onTap: onTap,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontFamily: 'NotoSansArabic',
              color: AppColors.textHint,
            ),
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, color: AppColors.textSecondary)
                : null,
            suffixIcon: suffixIcon != null
                ? Icon(suffixIcon, color: AppColors.textSecondary)
                : null,
            filled: true,
            fillColor: enabled ? AppColors.background : AppColors.surfaceVariant,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppComponents.inputFieldPadding,
              vertical: AppComponents.inputFieldPadding - 4,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                AppComponents.inputFieldCornerRadius,
              ),
              borderSide: const BorderSide(color: AppColors.outline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                AppComponents.inputFieldCornerRadius,
              ),
              borderSide: const BorderSide(color: AppColors.outline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                AppComponents.inputFieldCornerRadius,
              ),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                AppComponents.inputFieldCornerRadius,
              ),
              borderSide: const BorderSide(color: AppColors.error),
            ),
          ),
          textDirection: TextDirection.rtl,
          style: TextStyle(
            fontFamily: 'NotoSansArabic',
            color: enabled ? AppColors.textPrimary : AppColors.textDisabled,
          ),
        ),
      ],
    );
  }
}
```

### Card Component

```dart
// lib/shared/components/cards/info_card.dart
import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_dimensions.dart';
import '../arabic_text.dart';

class InfoCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? content;
  final List<Widget>? actions;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final IconData? icon;

  const InfoCard({
    super.key,
    required this.title,
    this.subtitle,
    this.content,
    this.actions,
    this.onTap,
    this.backgroundColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: AppComponents.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppComponents.cardCornerRadius),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppComponents.cardCorner: Padding(
         Radius),
        child padding: const EdgeInsets.all(AppComponents.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: AppColors.primary),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ArabicText(
                          title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 4),
                          ArabicText(
                            subtitle!,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              if (content != null) ...[
                const SizedBox(height: 16),
                content!,
              ],
              if (actions != null && actions!.isNotEmpty) ...[
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: actions!,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
```

---

## 6. Layout Patterns

### RTL-Safe Layout

```dart
// lib/shared/components/layout/responsive_scaffold.dart
import 'package:flutter/material.dart';
import '../../constants/app_dimensions.dart';
import '../arabic_text.dart';

class ResponsiveScaffold extends StatelessWidget {
  final String title;
  final List<Widget>? actions;
  final Widget body;
  final Widget? drawer;
  final Widget? bottomNavigationBar;
  final FloatingActionButton? floatingActionButton;

  const ResponsiveScaffold({
    super.key,
    required this.title,
    this.actions,
    required this.body,
    this.drawer,
    this.bottomNavigationBar,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: ArabicText(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          ),
          actions: actions,
          elevation: AppComponents.appBarElevation,
        ),
        drawer: drawer,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.screenPadding),
            child: body,
          ),
        ),
        bottomNavigationBar: bottomNavigationBar,
        floatingActionButton: floatingActionButton,
      ),
    );
  }
}
```

### Data Table (RTL Optimized)

```dart
// lib/shared/components/tables/data_table.dart
import 'package:flutter/material.dart';
import '../../constants/app_dimensions.dart';
import '../arabic_text.dart';

class ArabicDataTable extends StatelessWidget {
  final List<String> columns;
  final List<List<Widget>> rows;
  final bool sortable;
  final Function(int columnIndex)? onSort;

  const ArabicDataTable({
    super.key,
    required this.columns,
    required this.rows,
    this.sortable = false,
    this.onSort,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: MaterialStateProperty.all(
          AppColors.surfaceVariant,
        ),
        headingTextStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        dataRowColor: MaterialStateProperty.resolveWith<Color>(
          (Set<MaterialState> states) {
            return AppColors.background;
          },
        ),
        dividerThickness: 1,
        columnSpacing: AppDimensions.lg,
        horizontalMargin: AppDimensions.md,
        rows: List.generate(
          rows.length,
          (rowIndex) => DataRow(
            cells: List.generate(
              columns.length,
              (colIndex) => DataCell(
                rows[rowIndex][colIndex],
              ),
            ),
          ),
        ),
        columns: columns
            .map(
              (column) => DataColumn(
                label: Expanded(
                  child: ArabicText(
                    column,
                    textAlign: TextAlign.right,
                  ),
                ),
                onSort: sortable && onSort != null
                    ? (columnIndex, ascending) => onSort!(columnIndex)
                    : null,
              ),
            )
            .toList(),
      ),
    );
  }
}
```

---

## 7. Icon System

### Custom Icon Set

```dart
// lib/core/constants/app_icons.dart
class AppIcons {
  // Business Icons
  static const IconData business = Icons.business;
  static const IconData store = Icons.store;
  static const IconData warehouse = Icons.warehouse;
  static const IconData restaurant = Icons.restaurant;
  static const IconData pharmacy = Icons.medication;
  static const IconData clinic = Icons.local_hospital;

  // Navigation Icons (RTL-flipped)
  static const IconData back = Icons.arrow_back; // Will be flipped
  static const IconData forward = Icons.arrow_forward; // Will be flipped

  // Action Icons
  static const IconData add = Icons.add;
  static const IconData edit = Icons.edit;
  static const IconData delete = Icons.delete;
  static const IconData save = Icons.save;
  static const IconData cancel = Icons.cancel;

  // Status Icons
  static const IconData check = Icons.check;
  static const IconData pending = Icons.hourglass_empty;
  static const IconData error = Icons.error;
  static const IconData warning = Icons.warning;
  static const IconData info = Icons.info;

  // Sync Icons
  static const IconData sync = Icons.sync;
  static const IconData cloud = Icons.cloud;
  static const IconData cloudOff = Icons.cloud_off;
  static const IconData download = Icons.download;
  static const IconData upload = Icons.upload;

  // Customer Icons
  static const IconData customer = Icons.person;
  static const IconData customerGroup = Icons.group;
  static const IconData supplier = Icons.local_shipping;

  // Product Icons
  static const IconData product = Icons.inventory;
  static const IconData category = Icons.category;
  static const IconData barcode = Icons.qr_code;

  // Financial Icons
  static const IconData money = Icons.attach_money;
  static const IconData invoice = Icons.receipt;
  static const IconData payment = Icons.payment;
  static const IconData expense = Icons.money_off;

  // Report Icons
  static const IconData report = Icons.analytics;
  static const IconData chart = Icons.bar_chart;
  static const IconData table = Icons.table_chart;
}
```

### Icon Button Component

```dart
// lib/shared/components/buttons/icon_button.dart
import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_dimensions.dart';

class ArabicIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color? color;
  final double? size;
  final bool flipForRTL;

  const ArabicIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.color,
    this.size,
    this.flipForRTL = true,
  });

  @override
  Widget build(BuildContext context) {
    Widget iconWidget = Icon(
      icon,
      color: color ?? AppColors.onSurface,
      size: size ?? 24,
    );

    // Flip navigation icons for RTL
    if (flipForRTL &&
        (icon == Icons.arrow_back || icon == Icons.arrow_forward)) {
      iconWidget = Transform.rotate(
        angle: 3.14159, // 180 degrees
        child: iconWidget,
      );
    }

    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: iconWidget,
      iconSize: size ?? 24,
      constraints: const BoxConstraints(
        minWidth: AppDimensions.xl,
        minHeight: AppDimensions.xl,
      ),
    );
  }
}
```

---

## 8. Animation System

### Page Transitions

```dart
// lib/core/animations/page_transitions.dart
import 'package:flutter/material.dart';

class ArabicPageTransition extends PageRouteBuilder {
  final Widget page;
  final Duration duration;

  ArabicPageTransition({
    required this.page,
    this.duration = const Duration(milliseconds: 300),
  });

  @override
  Duration get transitionDuration => duration;

  @override
  Duration get reverseTransitionDuration => duration;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return FadeTransition(
      opacity: animation,
      child: page,
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(1.0, 0.0), // Slide from right (RTL)
        end: Offset.zero,
      ).animate(animation),
      child: FadeTransition(
        opacity: animation,
        child: child,
      ),
    );
  }
}
```

### Micro-Interactions

```dart
// lib/core/animations/tap_animation.dart
import 'package:flutter/material.dart';

class TapAnimation extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Duration duration;

  const TapAnimation({
    super.key,
    required this.child,
    this.onTap,
    this.duration = const Duration(milliseconds: 150),
  });

  @override
  State<TapAnimation> createState() => _TapAnimationState();
}

class _TapAnimationState extends State<TapAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _controller.forward().then((_) {
          _controller.reverse();
          widget.onTap?.call();
        });
      },
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: widget.child,
      ),
    );
  }
}
```

---

## 9. Accessibility

### Accessibility Labels

```dart
// lib/core/constants/accessibility_labels.dart
class AL {
  // Navigation
  static const String backButton = 'زر الرجوع';
  static const String menuButton = 'زر القائمة';
  static const String searchButton = 'زر البحث';
  static const String settingsButton = 'زر الإعدادات';

  // Actions
  static const String addButton = 'زر الإضافة';
  static const String editButton = 'زر التعديل';
  static const String deleteButton = 'زر الحذف';
  static const String saveButton = 'زر الحفظ';
  static const String cancelButton = 'زر الإلغاء';

  // Form Fields
  static String emailField = 'حقل البريد الإلكتروني';
  static String passwordField = 'حقل كلمة المرور';
  static String nameField = 'حقل الاسم';
  static String phoneField = 'حقل رقم الهاتف';

  // Lists
  static String customersList = 'قائمة العملاء';
  static String productsList = 'قائمة المنتجات';
  static String invoicesList = 'قائمة الفواتير';

  // Status
  static String loadingState = 'جاري التحميل';
  static String emptyState = 'لا توجد بيانات';
  static String errorState = 'حدث خطأ';
  static String syncPending = 'في انتظار المزامنة';
  static String syncComplete = 'تمت المزامنة';
}
```

### Accessibility Widget

```dart
// lib/shared/widgets/accessible_widget.dart
import 'package:flutter/material.dart';

class AccessibleWidget extends StatelessWidget {
  final Widget child;
  final String semanticLabel;
  final String? hint;
  final bool checked;

  const AccessibleWidget({
    super.key,
    required this.child,
    required this.semanticLabel,
    this.hint,
    this.checked = false,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      hint: hint,
      checked: checked,
      child: ExcludeSemantics(
        excluding: false,
        child: child,
      ),
    );
  }
}
```

---

## 10. Customization Tokens

### Organization Branding

```dart
// lib/core/constants/brand_tokens.dart
class BrandTokens {
  // Primary brand colors
  static const Color defaultPrimary = Color(0xFF2D7A3E);
  static const Color defaultSecondary = Color(0xFFFFB300);

  // Logo settings
  static const String logoPath = 'assets/images/logo.png';
  static const String logoWidth = '150';
  static const String logoHeight = '40';

  // Typography scale
  static const double baseFontSize = 16.0;
  static const double scaleFactor = 1.25;

  // Spacing scale
  static const double baseSpacing = 8.0;
  static const List<double> spacingScale = [0, 4, 8, 12, 16, 24, 32, 48, 64];

  // Border radius
  static const double smallRadius = 4.0;
  static const double mediumRadius = 8.0;
  static const double largeRadius = 12.0;

  // Elevation
  static const double lowElevation = 2.0;
  static const double mediumElevation = 4.0;
  static const double highElevation = 8.0;
}
```

### Theme Customization

```dart
// lib/core/themes/custom_theme.dart
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class ThemeCustomizer {
  static ThemeData createCustomTheme({
    required Color primaryColor,
    Color? secondaryColor,
    String? fontFamily,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        secondary: secondaryColor ?? AppColors.secondary,
      ),
      textTheme: ArabicTextTheme.buildTextTheme().copyWith(
        displayLarge: ArabicTextTheme.buildTextTheme().displayLarge?.copyWith(
          fontFamily: fontFamily,
        ),
      ),
      // Apply customizations to components
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      // ... more customizations
    );
  }
}
```

---

## 11. Design System Documentation

### Component Documentation Template

```markdown
# Button Component

## Usage
```dart
PrimaryButton(
  text: 'إضافة عميل',
  onPressed: () => addCustomer(),
)
```

## Props
- `text` (String): Button label
- `onPressed` (Function?): Callback when tapped
- `isLoading` (bool): Show loading spinner
- `isEnabled` (bool): Button enabled state
- `icon` (IconData?): Optional leading icon

## Variants
- Primary (default)
- Secondary
- Outline
- Text

## Accessibility
- Semantics: Includes button label
- Keyboard: Full keyboard navigation
- Screen Reader: Announces button text

## Design Tokens
- Height: 48px (medium)
- Padding: 24px horizontal
- Border Radius: 8px
- Font: Noto Sans Arabic, Medium, 14px
```

---

## 12. Implementation Guide

### Building a Screen

```dart
// lib/features/customers/presentation/screens/customer_form_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/components/forms/arabic_text_field.dart';
import '../../../../shared/components/buttons/primary_button.dart';
import '../../../../shared/components/layout/responsive_scaffold.dart';
import '../../../../shared/widgets/arabic_text.dart';

class CustomerFormScreen extends ConsumerStatefulWidget {
  @override
  _CustomerFormScreenState createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends ConsumerState<CustomerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      title: 'إضافة عميل جديد',
      actions: [
        ArabicIconButton(
          icon: AppIcons.save,
          onPressed: _saveCustomer,
          tooltip: AL.saveButton,
        ),
      ],
      body: Form(
        key: _formKey,
        child: ListView(
          children: [
            ArabicTextField(
              label: 'اسم العميل',
              controller: _nameController,
              validator: (value) {
                if (value?.isEmpty ?? true) {
                  return 'الاسم مطلوب';
                }
                return null;
              },
            ),
            const SizedBox(height: AppDimensions.formFieldSpacing),
            ArabicTextField(
              label: 'البريد الإلكتروني',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: AppDimensions.formFieldSpacing),
            ArabicTextField(
              label: 'رقم الهاتف',
              controller: _phoneController,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: AppDimensions.xxxl),
            PrimaryButton(
              text: 'حفظ',
              onPressed: _saveCustomer,
              icon: AppIcons.save,
            ),
          ],
        ),
      ),
    );
  }

  void _saveCustomer() {
    if (_formKey.currentState?.validate() ?? false) {
      // Save logic
    }
  }
}
```

---

## 13. Testing Design Components

### Golden Tests

```dart
// test/design_system/buttons/primary_button_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import '../../../../lib/shared/components/buttons/primary_button.dart';

void main() {
  group('PrimaryButton Golden Tests', () {
    testGoldens('default state', (tester) async {
      await tester.pumpWidgetBuilder(
        PrimaryButton(
          text: 'إضافة عميل',
          onPressed: () {},
        ),
      );
      await screenMatchesGolden(tester, 'primary_button_default');
    });

    testGoldens('loading state', (tester) async {
      await tester.pumpWidgetBuilder(
        PrimaryButton(
          text: 'إضافة عميل',
          onPressed: () {},
          isLoading: true,
        ),
      );
      await screenMatchesGolden(tester, 'primary_button_loading');
    });
  });
}
```

---

## 14. Figma Design Tokens Export

### Token Structure

```json
{
  "colors": {
    "primary": {
      "value": "#2D7A3E",
      "type": "color",
      "description": "Iraqi flag green"
    },
    "secondary": {
      "value": "#FFB300",
      "type": "color",
      "description": "Iraqi flag gold"
    }
  },
  "typography": {
    "font-family": {
      "arabic": {
        "value": "NotoSansArabic",
        "type": "fontFamily"
      },
      "english": {
        "value": "Roboto",
        "type": "fontFamily"
      }
    },
    "font-size": {
      "display-large": {
        "value": "57",
        "type": "fontSizes"
      },
      "headline-large": {
        "value": "32",
        "type": "fontSizes"
      }
    }
  },
  "spacing": {
    "xs": {
      "value": "4",
      "type": "spacing"
    },
    "sm": {
      "value": "8",
      "type": "spacing"
    },
    "md": {
      "value": "12",
      "type": "spacing"
    }
  }
}
```

---

## 15. Conclusion

OmniCore MENA's Arabic-first design system provides:

1. **Comprehensive Design Tokens**: Colors, typography, spacing, and more
2. **Arabic Typography**: Noto Sans Arabic with proper RTL support
3. **RTL-Native Components**: Built specifically for right-to-left reading
4. **Cultural Sensitivity**: Iraqi-inspired colors and design patterns
5. **Accessibility First**: WCAG 2.1 AA compliant with semantic labels
6. **Component Library**: Reusable, customizable components
7. **Customization Support**: Design tokens enable multi-tenant branding
8. **Performance Optimized**: Lightweight assets and efficient rendering
9. **Documentation**: Complete component documentation with examples
10. **Testing**: Golden tests ensure visual consistency

The design system ensures a consistent, accessible, and culturally appropriate user experience across all OmniCore MENA applications.

**Next Steps**: Proceed to Deliverable #16 - Screen-by-Screen UX Specifications

---

## Appendix: File Structure

```
design_system/
├── tokens/
│   ├── colors.json
│   ├── typography.json
│   ├── spacing.json
│   ├── shadows.json
│   └── component_dimensions.json
├── components/
│   ├── buttons/
│   ├── forms/
│   ├── cards/
│   ├── navigation/
│   └── feedback/
├── icons/
│   └── custom_icons.svg
└── docs/
    ├── component_guidelines.md
    ├── accessibility_guide.md
    └── customization_guide.md
```
