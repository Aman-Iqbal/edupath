import 'package:flutter/material.dart';
 
class AppColors {
  // ── Brand Palette ──────────────────────────────────────────────────────────
  static const navy       = Color(0xFF060E24);   // Background
  static const navyMid    = Color(0xFF0D1B3E);   // Cards / surfaces
  static const navyLight  = Color(0xFF142550);   // Elevated cards
  static const blue       = Color(0xFF3E92CC);   // Primary accent
  static const blueLight  = Color(0xFF74B9FF);   // Highlight
  static const cyan       = Color(0xFF00D4FF);   // Glow / emphasis
  static const gold       = Color(0xFFFFD166);   // Warm accent
  static const mint       = Color(0xFF06D6A0);   // Success / positive
  static const coral      = Color(0xFFFF6B6B);   // Error / warning
  static const purple     = Color(0xFF9B5DE5);   // Career track 0
 
  // ── Career Track Colors ───────────────────────────────────────────────────
  static const trackColors = [
    Color(0xFF9B5DE5), // Tech     — purple
    Color(0xFF06D6A0), // Health   — mint
    Color(0xFF3E92CC), // Education— blue
    Color(0xFFFFD166), // Business — gold
    Color(0xFFFF6B6B), // Trades   — coral
  ];
 
  static const trackGradients = [
    [Color(0xFF9B5DE5), Color(0xFF5B21B6)],
    [Color(0xFF06D6A0), Color(0xFF059669)],
    [Color(0xFF3E92CC), Color(0xFF1D4ED8)],
    [Color(0xFFFFD166), Color(0xFFD97706)],
    [Color(0xFFFF6B6B), Color(0xFFDC2626)],
  ];
 
  // ── Gradients ─────────────────────────────────────────────────────────────
  static const bgGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF060E24), Color(0xFF0D1B3E), Color(0xFF060E24)],
  );
 
  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3E92CC), Color(0xFF9B5DE5)],
  );
 
  static const cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF142550), Color(0xFF0D1B3E)],
  );
 
  // ── Text ──────────────────────────────────────────────────────────────────
  static const textPrimary   = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFFB0C4DE);
  static const textMuted     = Color(0xFF6B7FA3);
  static const textHint      = Color(0xFF3D5A80);
}
