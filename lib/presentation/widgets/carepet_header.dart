import 'package:flutter/material.dart';

import '../../core/carepet_design.dart';

class CarePetHeader extends StatelessWidget {
  const CarePetHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.eyebrow,
    this.selectedTab,
    this.onSelectTab,
    this.onBack,
  });

  final String title;
  final String? subtitle;
  final String? eyebrow;
  final int? selectedTab;
  final ValueChanged<int>? onSelectTab;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final showTabs = selectedTab != null && onSelectTab != null;
    return Container(
      width: double.infinity,
      color: CarePetColors.ink,
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.paddingOf(context).top + 14,
        20,
        showTabs ? 14 : 18,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (onBack != null) ...[
                Material(
                  color: CarePetColors.prussian,
                  borderRadius: BorderRadius.circular(CarePetStyle.pillRadius),
                  child: InkWell(
                    onTap: onBack,
                    borderRadius: BorderRadius.circular(
                      CarePetStyle.pillRadius,
                    ),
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
                        fontSize: 24,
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
              if (showTabs)
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: CarePetColors.prussian,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.pets,
                    color: CarePetColors.white,
                    size: 22,
                  ),
                ),
            ],
          ),
          if (showTabs) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                _tabPill(index: 0, label: 'Beranda'),
                const SizedBox(width: 8),
                _tabPill(index: 1, label: 'Booking'),
                const SizedBox(width: 8),
                _tabPill(index: 2, label: 'Akun'),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _tabPill({required int index, required String label}) {
    final active = selectedTab == index;
    return Expanded(
      child: Material(
        color: active ? CarePetColors.prussian : Colors.transparent,
        borderRadius: BorderRadius.circular(CarePetStyle.pillRadius),
        child: InkWell(
          onTap: () => onSelectTab?.call(index),
          borderRadius: BorderRadius.circular(CarePetStyle.pillRadius),
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(CarePetStyle.pillRadius),
              border: active
                  ? Border.all(color: CarePetColors.dusk.withValues(alpha: .6))
                  : null,
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? CarePetColors.white : CarePetColors.denim,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
