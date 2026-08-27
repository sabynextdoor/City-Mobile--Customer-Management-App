import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ─── Brand ────────────────────────────────────
  static const Color primary = Color(0xFF4F46E5);
  static const Color primaryLight = Color(0xFF6366F1);
  static const Color primaryDark = Color(0xFF4338CA);
  static const Color primarySurface = Color(0xFFEEF2FF);
  static const Color primaryGlow = Color(0x1A4F46E5);

  // ─── Accent ───────────────────────────────────
  static const Color accent = Color(0xFF14B8A6);
  static const Color accentLight = Color(0xFF2DD4BF);
  static const Color accentSurface = Color(0xFFECFDF5);

  // ─── Semantic ─────────────────────────────────
  static const Color success = Color(0xFF16A34A);
  static const Color successLight = Color(0xFF22C55E);
  static const Color successSurface = Color(0xFFF0FDF4);

  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFBBF24);
  static const Color warningSurface = Color(0xFFFFFBEB);

  static const Color danger = Color(0xFFDC2626);
  static const Color dangerLight = Color(0xFFEF4444);
  static const Color dangerSurface = Color(0xFFFEF2F2);

  static const Color info = Color(0xFF0EA5E9);
  static const Color infoLight = Color(0xFF38BDF8);
  static const Color infoSurface = Color(0xFFF0F9FF);

  // ─── Light Theme ──────────────────────────────
  static const Color background = Color(0xFFF6F7FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);
  static const Color card = Color(0xFFFFFFFF);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color textInverse = Color(0xFFFFFFFF);

  static const Color border = Color(0xFFE2E8F0);
  static const Color borderLight = Color(0xFFF1F5F9);
  static const Color divider = Color(0xFFE2E8F0);

  static const Color shadow = Color(0x0A000000);
  static const Color shimmerBase = Color(0xFFE2E8F0);
  static const Color shimmerHighlight = Color(0xFFF1F5F9);

  // ─── Dark Theme ───────────────────────────────
  static const Color darkBackground = Color(0xFF0B1020);
  static const Color darkSurface = Color(0xFF111827);
  static const Color darkSurfaceVariant = Color(0xFF1E293B);
  static const Color darkCard = Color(0xFF151F33);
  static const Color darkElevated = Color(0xFF1E293B);

  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkTextMuted = Color(0xFF64748B);

  static const Color darkBorder = Color(0xFF1E293B);
  static const Color darkBorderLight = Color(0xFF334155);
  static const Color darkDivider = Color(0xFF1E293B);

  static const Color darkShadow = Color(0x33000000);
  static const Color darkShimmerBase = Color(0xFF1E293B);
  static const Color darkShimmerHighlight = Color(0xFF334155);

  // ─── Gradients ────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft, end: Alignment.bottomRight,
    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft, end: Alignment.bottomRight,
    colors: [Color(0xFF14B8A6), Color(0xFF0EA5E9)],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft, end: Alignment.bottomRight,
    colors: [Color(0xFF16A34A), Color(0xFF059669)],
  );

  static const LinearGradient darkGradient = LinearGradient(
    begin: Alignment.topCenter, end: Alignment.bottomCenter,
    colors: [Color(0xFF0B1020), Color(0xFF111827)],
  );

  // ─── App Icon Gradient ────────────────────────
  static const LinearGradient iconGradient = LinearGradient(
    begin: Alignment.topLeft, end: Alignment.bottomRight,
    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
  );

  // ─── Helper ───────────────────────────────────
  static Color statusColor(String status) {
    switch (status) {
      case 'Completed': return success;
      case 'Cancelled': return danger;
      case 'In Service': return info;
      case 'Ready': return warning;
      case 'Received': return primary;
      default: return textMuted;
    }
  }

  static Color statusSurface(String status) {
    switch (status) {
      case 'Completed': return successSurface;
      case 'Cancelled': return dangerSurface;
      case 'In Service': return infoSurface;
      case 'Ready': return warningSurface;
      case 'Received': return primarySurface;
      default: return surfaceVariant;
    }
  }

  static Color paymentColor(String status) {
    switch (status) {
      case 'Paid': return success;
      case 'Partial': return warning;
      case 'Pending': return danger;
      default: return textMuted;
    }
  }
}
