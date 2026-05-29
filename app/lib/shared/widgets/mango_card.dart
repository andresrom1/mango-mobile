import 'package:flutter/material.dart';

import '../../core/theme/mango_colors.dart';

/// Card NOIR genérico: superficie `inkSoft` + hairline + radio editorial.
///
/// Slots: [header] siempre visible, [body] opcional (visible cuando
/// [expanded] es true). El consumer maneja el estado de expansión — este
/// atom solo anima la transición.
class MangoCard extends StatelessWidget {
  const MangoCard({
    super.key,
    required this.header,
    this.body,
    this.expanded = true,
    this.onTap,
    this.padding = const EdgeInsets.fromLTRB(18, 16, 18, 16),
    this.accentBorder = false,
  });

  final Widget header;
  final Widget? body;
  final bool expanded;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  /// Si true, el borde se pinta con `mango` en lugar de `hairline`. Útil
  /// para destacar la primera card del stack.
  final bool accentBorder;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.inkSoft,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: accentBorder ? c.mango : c.hairline,
              width: accentBorder ? 1.2 : 1,
            ),
          ),
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              header,
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: (expanded && body != null)
                    ? Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: body,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
