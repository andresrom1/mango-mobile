import '../../home/domain/pas.dart';
import '../domain/claim_report.dart';

/// Estados posibles de la pantalla "Tuve un Siniestro" (spec v2 §4.2).
///
/// `ClaimInitial` y `ClaimSubmitting` corresponden al Estado A del spec;
/// `ClaimNotified` al Estado B (lock 48hs). `ClaimNoPas` es el fallback
/// cuando el cliente no tiene PAS asignado (sin slider, solo 911 + pasos).
sealed class ClaimState {
  const ClaimState();
}

/// Estado A: pantalla inicial con slider activo.
class ClaimInitial extends ClaimState {
  const ClaimInitial({required this.pas, this.lastError});

  final Pas pas;

  /// Mensaje del último intento fallido — se muestra como snackbar.
  final String? lastError;
}

/// Estado A en transición: el slider quedó completado y estamos enviando.
class ClaimSubmitting extends ClaimState {
  const ClaimSubmitting({required this.pas});

  final Pas pas;
}

/// Estado B: ya avisamos al PAS, el slider desaparece (lock 48hs).
class ClaimNotified extends ClaimState {
  const ClaimNotified({required this.report});

  final ClaimReport report;
}

/// El cliente no tiene PAS asignado (sin pólizas linkeadas, o 422 del backend).
/// Mostramos instrucciones + 911 pero sin slider.
class ClaimNoPas extends ClaimState {
  const ClaimNoPas();
}
