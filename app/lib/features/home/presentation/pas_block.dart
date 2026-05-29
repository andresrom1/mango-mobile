import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../core/theme/mango_tokens.dart';
import '../../../shared/widgets/widgets.dart';
import '../domain/pas.dart';

/// Bloque único del PAS — un cliente tiene un solo PAS asignado (spec v2 §1).
/// CTAs `tel:` y `wa.me/` con `url_launcher`.
class PasBlock extends StatelessWidget {
  const PasBlock({super.key, required this.pas});

  final Pas pas;

  Future<void> _call() async {
    final uri = Uri(scheme: 'tel', path: pas.phone);
    await launchUrl(uri);
  }

  Future<void> _whatsapp() async {
    final uri = Uri.parse('https://wa.me/${pas.waMePhone}');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: c.inkSofter,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'TU PRODUCTOR',
            style: TextStyle(
              fontFamily: MangoFonts.mono,
              fontSize: 10.5,
              color: c.paperDim,
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: c.inkSoft,
                backgroundImage:
                    pas.avatarUrl == null ? null : NetworkImage(pas.avatarUrl!),
                child: pas.avatarUrl == null
                    ? Text(
                        pas.name.isEmpty ? '?' : pas.name.characters.first,
                        style: TextStyle(
                          fontFamily: MangoFonts.display,
                          color: c.paper,
                          fontSize: 20,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(pas.name,
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      'Mat. ${pas.matricula}',
                      style: TextStyle(
                        fontFamily: MangoFonts.mono,
                        fontSize: 11,
                        color: c.paperDim,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: MangoButton(
                  label: 'Llamar',
                  icon: Icons.call_rounded,
                  variant: MangoButtonVariant.outline,
                  height: 44,
                  onTap: _call,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: MangoButton(
                  label: 'WhatsApp',
                  icon: Icons.chat_rounded,
                  height: 44,
                  onTap: _whatsapp,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
