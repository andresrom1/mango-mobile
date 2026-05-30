import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../core/theme/mango_tokens.dart';
import '../domain/documents_view.dart';

/// Visor full-screen de un documento guardado. Imagen con pinch-zoom
/// (photo_view) o PDF (pdfx). Acciones de reemplazar y eliminar en el AppBar.
class DocumentViewerScreen extends StatefulWidget {
  const DocumentViewerScreen({
    super.key,
    required this.slot,
    required this.onReplace,
    required this.onDelete,
  });

  final DocSlotView slot;

  /// Devuelve true si efectivamente reemplazó/eliminó (para cerrar el visor).
  final Future<bool> Function() onReplace;
  final Future<bool> Function() onDelete;

  @override
  State<DocumentViewerScreen> createState() => _DocumentViewerScreenState();
}

class _DocumentViewerScreenState extends State<DocumentViewerScreen> {
  PdfControllerPinch? _pdf;

  @override
  void initState() {
    super.initState();
    if (widget.slot.isPdf && widget.slot.filePath != null) {
      _pdf = PdfControllerPinch(
        document: PdfDocument.openFile(widget.slot.filePath!),
      );
    }
  }

  @override
  void dispose() {
    _pdf?.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete() async {
    final c = context.colors;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.inkSoft,
        title: Text(
          'Eliminar documento',
          style: TextStyle(fontFamily: MangoFonts.ui, color: c.paper),
        ),
        content: Text(
          'Se va a borrar de este dispositivo. No lo guardamos en ningún lado, '
          'así que no se puede recuperar.',
          style: TextStyle(fontFamily: MangoFonts.ui, fontSize: 13, color: c.paperDim),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Cancelar', style: TextStyle(color: c.paperDim)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('Eliminar', style: TextStyle(color: c.bad)),
          ),
        ],
      ),
    );
    if ((ok ?? false) && await widget.onDelete() && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _replace() async {
    if (await widget.onReplace() && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final slot = widget.slot;
    return Scaffold(
      backgroundColor: c.ink,
      appBar: AppBar(
        backgroundColor: c.ink,
        foregroundColor: c.paper,
        title: Text(
          slot.kind.title,
          style: TextStyle(fontFamily: MangoFonts.ui, fontSize: 16, color: c.paper),
        ),
        actions: [
          IconButton(
            tooltip: 'Reemplazar',
            icon: const Icon(Icons.sync),
            onPressed: _replace,
          ),
          IconButton(
            tooltip: 'Eliminar',
            icon: Icon(Icons.delete_outline, color: c.bad),
            onPressed: _confirmDelete,
          ),
        ],
      ),
      body: _body(c),
    );
  }

  Widget _body(MangoColors c) {
    final path = widget.slot.filePath;
    if (path == null) {
      return Center(
        child: Text(
          'No se encontró el archivo.',
          style: TextStyle(fontFamily: MangoFonts.ui, color: c.paperDim),
        ),
      );
    }
    if (_pdf != null) {
      return PdfViewPinch(controller: _pdf!);
    }
    return PhotoView(
      imageProvider: FileImage(File(path)),
      backgroundDecoration: BoxDecoration(color: c.ink),
      minScale: PhotoViewComputedScale.contained,
      maxScale: PhotoViewComputedScale.covered * 3,
    );
  }
}
