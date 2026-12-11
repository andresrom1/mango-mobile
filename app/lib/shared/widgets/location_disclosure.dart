import 'package:flutter/material.dart';

import '../../core/theme/mango_colors.dart';
import '../../core/theme/mango_tokens.dart';

Future<bool> showLocationDisclosure(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String description,
  required String detailTitle,
  required String detail,
  required String note,
  required String acceptLabel,
}) async {
  return await showDialog<bool>(
        context: context,
        builder: (context) {
          final colors = context.colors;
          final text = TextStyle(
            fontFamily: MangoFonts.ui,
            fontSize: 16,
            color: colors.paper,
            height: 1.5,
          );
          return AlertDialog(
            insetPadding: const EdgeInsets.all(20),
            backgroundColor: colors.ink,
            scrollable: true,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: ExcludeSemantics(
                    child: CircleAvatar(
                      radius: 36,
                      backgroundColor: colors.mango.withValues(alpha: 0.12),
                      child: Icon(icon, color: colors.mango, size: 36),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: text.copyWith(
                      fontFamily: MangoFonts.display,
                      fontSize: 24,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(description, style: text),
                const SizedBox(height: 12),
                Divider(color: colors.hairlineStrong),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(
                      child: Icon(Icons.shield_outlined, color: colors.mango),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            detailTitle,
                            style: text.copyWith(fontWeight: FontWeight.w600),
                          ),
                          Text(detail, style: text),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(note, style: text),
              ],
            ),
            actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            actions: [
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    backgroundColor: colors.mango,
                    foregroundColor: MangoColors.dark.ink,
                  ),
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(acceptLabel),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    foregroundColor: colors.paper,
                  ),
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Ahora no'),
                ),
              ),
            ],
          );
        },
      ) ??
      false;
}
