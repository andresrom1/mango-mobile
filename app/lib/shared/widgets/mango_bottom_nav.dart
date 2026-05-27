import 'package:flutter/material.dart';

import '../../core/theme/mango_colors.dart';
import '../../core/theme/mango_tokens.dart';

/// Item del bottom nav.
typedef MangoNavItem = ({IconData icon, String label});

/// Bottom navigation NOIR: hairline superior, 5 tabs, acento mango en el activo.
class MangoBottomNav extends StatelessWidget {
  const MangoBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<MangoNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.ink,
        border: Border(top: BorderSide(color: c.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              for (int i = 0; i < items.length; i++)
                Expanded(
                  child: _NavCell(
                    item: items[i],
                    selected: i == currentIndex,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavCell extends StatelessWidget {
  const _NavCell({required this.item, required this.selected, required this.onTap});

  final MangoNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final Color fg = selected ? c.mango : c.paperDim;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(item.icon, size: 22, color: fg),
          const SizedBox(height: 4),
          Text(
            item.label.toUpperCase(),
            style: TextStyle(
              fontFamily: MangoFonts.ui,
              fontSize: 9,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
