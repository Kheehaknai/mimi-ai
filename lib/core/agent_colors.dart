import 'package:flutter/material.dart';

/// MIMI AI 配色（抹茶绿 + 咖啡棕），由 ThemeData 的 extensions 注入。
///
/// 浅色 / 深色模式，遵循 Apple 原生系统设计。
/// v2 重设计：补充阴影层级（shadowSm/Md/Lg）、文字三档、按压填充、
/// 次级区分隔背景，并保留全部旧字段以保证向后兼容。
class AgentColors extends ThemeExtension<AgentColors> {
  // ── Text ──
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textDisabled;
  final Color onPrimary;

  // ── Backgrounds ──
  final Color _background;
  final Color surface;
  final Color surfaceSecondary;
  final Color bgSubtle;
  final Color primarySurface;
  final Color cardBackground;
  final Color fillTertiary;

  // ── Brand / Accent ──
  final Color primary;
  final Color primaryHover;
  final Color brandSoft;

  // ── Functional ──
  final Color success;
  final Color warning;
  final Color error;

  // ── Dividers & borders ──
  final Color divider;

  // ── Overlay scrim ──
  final Color drawerScrim;

  // ── Elevation / shadow ──
  final Color shadowColor;
  final List<BoxShadow> shadowSm;
  final List<BoxShadow> shadowMd;
  final List<BoxShadow> shadowLg;

  Color get background => _background;
  Color get inputBg => bgSubtle;
  Color get chipBg => primarySurface;
  Color get chipBorder => divider;
  Color get navBg => surface;
  Color get cardBg => cardBackground;
  Color get iconBtnBg => primarySurface;
  Color get groupBg => surfaceSecondary;

  const AgentColors._({
    required Color background,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textDisabled,
    required this.onPrimary,
    required this.surface,
    required this.surfaceSecondary,
    required this.bgSubtle,
    required this.primarySurface,
    required this.cardBackground,
    required this.fillTertiary,
    required this.primary,
    required this.primaryHover,
    required this.brandSoft,
    required this.success,
    required this.warning,
    required this.error,
    required this.divider,
    required this.drawerScrim,
    required this.shadowColor,
    required this.shadowSm,
    required this.shadowMd,
    required this.shadowLg,
  }) : _background = background;

  /// MIMI AI 浅色主题：抹茶绿 + 咖啡棕（配色由项目负责人指定）。
  /// 对比度（WCAG）：textPrimary/背景 10.6:1、textSecondary 7.3:1、
  /// 白字/primary 5.7:1、primary/背景 5.2:1。
  factory AgentColors.light() => const AgentColors._(
    background: Color(0xFFF6F6F1), // 奶油白
    textPrimary: Color(0xFF582F0E), // 咖啡深棕
    textSecondary: Color(0xFF6D4930), // 咖啡棕
    textTertiary: Color(0xFF8B5E34), // 浅咖啡
    textDisabled: Color(0xFFA28463), // 仅用于禁用/提示文字
    onPrimary: Color(0xFFFFFFFF),
    surface: Color(0xFFFCFBF7),
    surfaceSecondary: Color(0xFFEAE7E0),
    bgSubtle: Color(0xFFEAE7E0),
    primarySurface: Color(0xFFEAE7E0),
    cardBackground: Color(0xFFF6F6F1),
    fillTertiary: Color(0x14582F0E),
    primary: Color(0xFF606C38), // 中绿
    primaryHover: Color(0xFF373D20), // 深绿
    brandSoft: Color(0x59ADC178), // 抹茶浅绿（半透明）
    success: Color(0xFF4F7A2A),
    warning: Color(0xFF9A6200),
    error: Color(0xFFB3402A),
    divider: Color(0x33582F0E),
    drawerScrim: Color(0x61000000),
    shadowColor: Color(0x1A582F0E),
    shadowSm: <BoxShadow>[],
    shadowMd: <BoxShadow>[],
    shadowLg: <BoxShadow>[],
  );

  /// MIMI AI 深色主题：深抹茶底 + 奶油文字。
  factory AgentColors.dark() => const AgentColors._(
    background: Color(0xFF1D2013),
    textPrimary: Color(0xFFF0ECE0),
    textSecondary: Color(0xFFCBC3A6),
    textTertiary: Color(0xFFA39B7E),
    textDisabled: Color(0x66F0ECE0),
    onPrimary: Color(0xFFFFFFFF),
    surface: Color(0xFF262B18),
    surfaceSecondary: Color(0xFF32381F),
    bgSubtle: Color(0xFF2A2F1B),
    primarySurface: Color(0xFF353C22),
    cardBackground: Color(0xFF262B18),
    fillTertiary: Color(0x1FF0ECE0),
    primary: Color(0xFF6B7A45),
    primaryHover: Color(0xFF8FA05F),
    brandSoft: Color(0x2AADC178),
    success: Color(0xFF8FB35A),
    warning: Color(0xFFE0B04A),
    error: Color(0xFFE57A64),
    divider: Color(0x33F0ECE0),
    drawerScrim: Color(0x61000000),
    shadowColor: Color(0x80000000),
    shadowSm: <BoxShadow>[],
    shadowMd: <BoxShadow>[],
    shadowLg: <BoxShadow>[],
  );

  static AgentColors of(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Theme.of(context).extension<AgentColors>() ??
        (brightness == Brightness.dark
            ? AgentColors.dark()
            : AgentColors.light());
  }

  @override
  AgentColors copyWith({
    Color? background,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textDisabled,
    Color? onPrimary,
    Color? surface,
    Color? surfaceSecondary,
    Color? bgSubtle,
    Color? primarySurface,
    Color? cardBackground,
    Color? fillTertiary,
    Color? primary,
    Color? primaryHover,
    Color? brandSoft,
    Color? success,
    Color? warning,
    Color? error,
    Color? divider,
    Color? drawerScrim,
    Color? shadowColor,
    List<BoxShadow>? shadowSm,
    List<BoxShadow>? shadowMd,
    List<BoxShadow>? shadowLg,
  }) {
    return AgentColors._(
      background: background ?? _background,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      textDisabled: textDisabled ?? this.textDisabled,
      onPrimary: onPrimary ?? this.onPrimary,
      surface: surface ?? this.surface,
      surfaceSecondary: surfaceSecondary ?? this.surfaceSecondary,
      bgSubtle: bgSubtle ?? this.bgSubtle,
      primarySurface: primarySurface ?? this.primarySurface,
      cardBackground: cardBackground ?? this.cardBackground,
      fillTertiary: fillTertiary ?? this.fillTertiary,
      primary: primary ?? this.primary,
      primaryHover: primaryHover ?? this.primaryHover,
      brandSoft: brandSoft ?? this.brandSoft,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      divider: divider ?? this.divider,
      drawerScrim: drawerScrim ?? this.drawerScrim,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowSm: shadowSm ?? this.shadowSm,
      shadowMd: shadowMd ?? this.shadowMd,
      shadowLg: shadowLg ?? this.shadowLg,
    );
  }

  @override
  AgentColors lerp(ThemeExtension<AgentColors>? other, double t) {
    if (other is! AgentColors) return this;
    return AgentColors._(
      background: Color.lerp(_background, other._background, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSecondary:
          Color.lerp(surfaceSecondary, other.surfaceSecondary, t)!,
      bgSubtle: Color.lerp(bgSubtle, other.bgSubtle, t)!,
      primarySurface: Color.lerp(primarySurface, other.primarySurface, t)!,
      cardBackground: Color.lerp(cardBackground, other.cardBackground, t)!,
      fillTertiary: Color.lerp(fillTertiary, other.fillTertiary, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryHover: Color.lerp(primaryHover, other.primaryHover, t)!,
      brandSoft: Color.lerp(brandSoft, other.brandSoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      drawerScrim: Color.lerp(drawerScrim, other.drawerScrim, t)!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
      shadowSm: BoxShadow.lerpList(shadowSm, other.shadowSm, t)!,
      shadowMd: BoxShadow.lerpList(shadowMd, other.shadowMd, t)!,
      shadowLg: BoxShadow.lerpList(shadowLg, other.shadowLg, t)!,
    );
  }
}
