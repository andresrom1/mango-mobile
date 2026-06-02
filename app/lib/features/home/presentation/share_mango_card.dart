import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/config/env_config.dart';
import '../../../core/theme/mango_colors.dart';
import '../../../shared/widgets/widgets.dart';

/// Card "Compartir MANGO" (feature 4.7) — último ítem del feed de Home.
///
/// Crecimiento de boca en boca, sin programa de afiliación: no hay recompensas,
/// no se trackea quién comparte ni con quién, y el mensaje es fijo (sin campo de
/// edición en la app). La app no fabrica el momento de recomendación; solo está
/// lista, sin fricción, cuando el cliente quiere correr la voz. Copys canónicos
/// del spec v3.0 §4.7.
class ShareMangoCard extends StatelessWidget {
  const ShareMangoCard({super.key, this.fullWidth = true});

  /// Si false, el botón "Compartir" no ocupa todo el ancho de la card
  /// (se alinea a la izquierda con un ancho acotado). Usado por el Home v2.
  final bool fullWidth;

  /// Mensaje por defecto **fijo** que se comparte (al amigo — sobre la
  /// experiencia, no sobre MANGO). El link lleva el UTM genérico de canal.
  static String get shareMessage =>
      'Tengo mi auto asegurado en MANGO. Coticé en minutos y, cuando lo '
      'necesito, hablo con un productor de verdad, no con un 0800. La App me avisa si '
      'se hay tormenta y tengo los papeles del auto siempre a mano. '
      'Te paso la app por si te sirve: ${EnvConfig.appShareUrl}';

  /// Abre el share sheet nativo con el mensaje fijo. Compartido entre la card
  /// del Home y el botón "Compartir" del Perfil.
  static Future<void> share() async {
    await SharePlus.instance.share(ShareParams(text: shareMessage));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MangoCard(
      onTap: share,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Pasá el dato',
            style: Theme.of(context).textTheme.displaySmall,
          ),
          const SizedBox(height: 8),
          Text(
            'MANGO es nuevo y crece de boca en boca. Si te está cuidando bien, '
            'contale a quien quieras.',
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(color: c.paperDim),
          ),
          const SizedBox(height: 18),
          if (fullWidth)
            MangoButton(
              label: 'Compartir',
              icon: Icons.share_rounded,
              onTap: share,
            )
          else
            Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 180),
                child: MangoButton(
                  label: 'Compartir',
                  icon: Icons.share_rounded,
                  height: 46,
                  onTap: share,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
