import '../../home/data/home_cache.dart';
import 'document_kind.dart';

/// Estado de un slot para la UI: el [DocKind] (siempre presente, lleno o no) +
/// el archivo guardado si existe. No es un DTO de [DocumentSlotRow] — agrega el
/// estado vacío, el path resuelto y el tamaño, que la fila de persistencia no
/// tiene.
class DocSlotView {
  const DocSlotView({
    required this.kind,
    required this.slotId,
    this.vehicleId,
    this.row,
    this.filePath,
    this.sizeBytes,
  });

  final DocKind kind;
  final String slotId;
  final String? vehicleId;
  final DocumentSlotRow? row;
  final String? filePath;
  final int? sizeBytes;

  bool get isFilled => row != null && filePath != null;
  bool get isPdf => row?.mimeType == 'application/pdf';
  DateTime? get capturedAt => row?.capturedAt;
}

/// Una sección "Vehículo" con su patente y sus 4 slots.
class VehicleSection {
  const VehicleSection({required this.vehicle, required this.slots});

  final DocumentVehicleRow vehicle;
  final List<DocSlotView> slots;

  int get filledCount => slots.where((s) => s.isFilled).length;

  /// Lo que se muestra como header de la sección: alias si lo cargó, si no la
  /// patente. La patente siempre va como dato mono debajo.
  String get displayName {
    final alias = vehicle.alias;
    return (alias != null && alias.isNotEmpty) ? alias : vehicle.patente;
  }
}

/// Vista completa de la pantalla Documentación.
class DocumentsView {
  const DocumentsView({
    required this.hasSession,
    required this.personal,
    required this.vehicles,
  });

  final bool hasSession;
  final List<DocSlotView> personal;
  final List<VehicleSection> vehicles;

  int get personalFilled => personal.where((s) => s.isFilled).length;
}

/// Patente que el cliente tiene asegurada (del cache de Home) y todavía no
/// agregó a Documentación — se ofrece como atajo al sumar un vehículo.
class VehicleSuggestion {
  const VehicleSuggestion({required this.patente, required this.label});

  final String patente;

  /// Etiqueta humana del auto (p. ej. "Toyota Corolla") si el backend la trae.
  final String label;
}
