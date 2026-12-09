import 'package:flutter/material.dart';

abstract final class CarePetColors {
  /// Ink Black (#0D1B2A) — Top header banner, Primary CTA, main headings.
  static const ink = Color(0xFF0D1B2A);

  /// Prussian Blue (#1B263B) — Active header nav pill, pressed state.
  static const prussian = Color(0xFF1B263B);

  /// Dusk Blue (#415A77) — Selected service pill, selected slot card, text links.
  static const dusk = Color(0xFF415A77);

  /// Dusty Denim (#778DA9) — Subtitles, form labels, placeholders, muted text.
  static const denim = Color(0xFF778DA9);

  /// Alabaster Grey (#E0E1DD) — Main Scaffold backgroundColor.
  static const alabaster = Color(0xFFE0E1DD);

  /// Pure White (#FFFFFF) — Cards, input fields, available slots, secondary buttons.
  static const white = Color(0xFFFFFFFF);

  /// Soft Callout Tint (#E6EAF0 / #D6DCE5) — Info boxes & admin notes.
  static const softCallout = Color(0xFFE6EAF0);
  static const softCalloutAlt = Color(0xFFD6DCE5);

  /// Border Outline (#CBD5E1) — 1px border on cards, inputs, secondary buttons.
  static const border = Color(0xFFCBD5E1);

  /// Disabled/Full Slot (#ECEEEB) — Grooming slot with 0 remaining quota.
  static const disabledSlot = Color(0xFFECEEEB);
}

abstract final class CarePetStyle {
  static const pagePadding = EdgeInsets.fromLTRB(20, 16, 20, 28);
  static const cardRadius = 12.0;
  static const inputRadius = 10.0;
  static const buttonRadius = 10.0;
  static const pillRadius = 8.0;

  static BoxDecoration card({Color? color, Color? borderColor}) =>
      BoxDecoration(
        color: color ?? CarePetColors.white,
        borderRadius: BorderRadius.circular(cardRadius),
        border: Border.all(color: borderColor ?? CarePetColors.border),
        boxShadow: [
          BoxShadow(
            color: CarePetColors.ink.withValues(alpha: .04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      );

  static BoxDecoration callout({Color? color}) => BoxDecoration(
    color: color ?? CarePetColors.softCallout,
    borderRadius: BorderRadius.circular(cardRadius),
    border: Border.all(color: CarePetColors.softCalloutAlt),
  );
}
