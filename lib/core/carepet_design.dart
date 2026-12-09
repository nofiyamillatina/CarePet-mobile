import 'package:flutter/material.dart';

abstract final class CarePetColors {
  static const ink = Color(0xff0d1b2a);
  static const prussian = Color(0xff1b263b);
  static const dusk = Color(0xff415a77);
  static const denim = Color(0xff778da9);
  static const alabaster = Color(0xffe0e1dd);
  static const canvas = Color(0xfff1f2ef);
}

abstract final class CarePetStyle {
  static const pagePadding = EdgeInsets.fromLTRB(20, 16, 20, 28);
  static const cardRadius = 18.0;

  static BoxDecoration card({Color? color}) => BoxDecoration(
    color: color ?? CarePetColors.alabaster,
    borderRadius: BorderRadius.circular(cardRadius),
    border: Border.all(color: CarePetColors.denim.withValues(alpha: .28)),
    boxShadow: [
      BoxShadow(
        color: CarePetColors.ink.withValues(alpha: .06),
        blurRadius: 16,
        offset: const Offset(0, 6),
      ),
    ],
  );
}
