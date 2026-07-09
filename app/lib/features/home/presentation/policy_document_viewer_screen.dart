import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../core/theme/mango_tokens.dart';
import '../domain/policy_document.dart';

/// Visor full-screen de un documento de póliza descargado desde su URL R2
/// firmada. Reusa los widgets de pdfx (igual que el visor de slots offline),
/// pero es de **solo lectura**: el PDF vive en el backend, no en el dispositivo,
/// así que no hay reemplazar/eliminar — solo ver y compartir/guardar.
///
/// La URL firmada expira ~15 min (doc v3 §1.3): se baja al abrir, no se cachea.
class PolicyDocumentViewerScreen extends StatefulWidget {
  const PolicyDocumentViewerScreen({super.key, required this.document});

  final PolicyDocument document;

  @override
  State<PolicyDocumentViewerScreen> createState() =>
      _PolicyDocumentViewerScreenState();
}

class _PolicyDocumentViewerScreenState
    extends State<PolicyDocumentViewerScreen> {
  PdfControllerPinch? _pdf;
  Uint8List? _bytes;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _pdf?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      // Dio "pelado": la URL es absoluta y firmada, no lleva el baseUrl ni el
      // Bearer del backend (los enviaría a R2 sin necesidad).
      final res = await Dio().get<List<int>>(
        widget.document.url,
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = Uint8List.fromList(res.data!);
      final pdf = PdfControllerPinch(document: PdfDocument.openData(bytes));
      if (!mounted) return;
      setState(() {
        _bytes = bytes;
        _pdf = pdf;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _failed = true);
    }
  }

  Future<void> _share() async {
    final bytes = _bytes;
    if (bytes == null) return;
    final kind = widget.document.kind;
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            bytes,
            mimeType: 'application/pdf',
            name: '${kind.wire}.pdf',
          ),
        ],
        fileNameOverrides: ['${kind.label}.pdf'],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.ink,
      appBar: AppBar(
        backgroundColor: c.ink,
        foregroundColor: c.paper,
        title: Text(
          widget.document.kind.label,
          style:
              TextStyle(fontFamily: MangoFonts.ui, fontSize: 16, color: c.paper),
        ),
        actions: [
          if (_bytes != null)
            IconButton(
              tooltip: 'Compartir o guardar',
              icon: const Icon(Icons.ios_share_rounded),
              onPressed: _share,
            ),
        ],
      ),
      body: _body(c),
    );
  }

  Widget _body(MangoColors c) {
    if (_failed) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Text(
            'No pudimos abrir el documento. Probá de nuevo en un momento.',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: MangoFonts.ui, color: c.paperDim),
          ),
        ),
      );
    }
    if (_pdf == null) {
      return Center(
        child: CircularProgressIndicator(color: c.mango, strokeWidth: 2),
      );
    }
    return PdfViewPinch(controller: _pdf!);
  }
}
