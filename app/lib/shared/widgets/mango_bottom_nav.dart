import 'package:flutter/material.dart';

import '../../core/theme/mango_colors.dart';
import '../../core/theme/mango_tokens.dart';

/// Item del bottom nav.
typedef MangoNavItem = ({IconData icon, String label});

/// Bottom navigation NOIR: hairline superior, tabs con acento mango en el
/// activo y un botón central de emergencia opcional (rojo, máxima
/// accesibilidad con el pulgar — "Necesito Ayuda", spec v2 §4.3).
///
/// Si [onCenterTap] está seteado, el botón central se inserta en el medio de
/// los tabs (para 4 tabs queda Inicio·Documentos · [SOS] · Siniestro·Alertas).
class MangoBottomNav extends StatelessWidget {
  const MangoBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.onCenterTap,
  });

  /// Rojo de emergencia (mismo que la banda 911).
  static const Color emergencyRed = Color(0xFFD92020);

  final List<MangoNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  /// Acción del botón central de emergencia. Si es null, no se renderiza.
  final VoidCallback? onCenterTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final mid = items.length ~/ 2;

    final cells = <Widget>[
      for (int i = 0; i < items.length; i++)
        Expanded(
          child: _NavCell(
            item: items[i],
            selected: i == currentIndex,
            onTap: () => onTap(i),
          ),
        ),
    ];
    if (onCenterTap != null) {
      cells.insert(mid, _CenterButton(onTap: onCenterTap!));
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.ink,
        border: Border(top: BorderSide(color: c.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(height: 60, child: Row(children: cells)),
      ),
    );
  }
}

/// Botón central de emergencia: círculo rojo con ícono SOS.
class _CenterButton extends StatelessWidget {
  const _CenterButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      child: Center(
        child: Material(
          color: MangoBottomNav.emergencyRed,
          shape: const CircleBorder(),
          elevation: 4,
          shadowColor: MangoBottomNav.emergencyRed.withValues(alpha: 0.5),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: const SizedBox(
              width: 48,
              height: 48,
              child: Icon(Icons.sos_rounded, color: Colors.white, size: 24),
            ),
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
