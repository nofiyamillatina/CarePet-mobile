import 'package:flutter/material.dart';

import '../../core/carepet_design.dart';

class CarePetHeader extends StatelessWidget {
  const CarePetHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.eyebrow,
    this.onBack,
  });

  final String title;
  final String? subtitle;
  final String? eyebrow;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: CarePetColors.ink,
    padding: EdgeInsets.fromLTRB(
      20,
      MediaQuery.paddingOf(context).top + 14,
      20,
      18,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (onBack != null) ...[
          Material(
            color: CarePetColors.prussian,
            borderRadius: BorderRadius.circular(CarePetStyle.pillRadius),
            child: InkWell(
              onTap: onBack,
              borderRadius: BorderRadius.circular(CarePetStyle.pillRadius),
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(
                  Icons.chevron_left_rounded,
                  color: CarePetColors.white,
                  size: 22,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (eyebrow != null) ...[
                Text(
                  eyebrow!,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: CarePetColors.denim,
                  ),
                ),
                const SizedBox(height: 2),
              ],
              Text(
                title,
                style: const TextStyle(
                  fontSize: 23,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                  color: CarePetColors.white,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: const TextStyle(
                    fontSize: 13,
                    color: CarePetColors.denim,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: CarePetColors.prussian,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: CarePetColors.dusk.withValues(alpha: .65),
            ),
          ),
          child: const Icon(
            Icons.pets_rounded,
            color: CarePetColors.white,
            size: 22,
          ),
        ),
      ],
    ),
  );
}
