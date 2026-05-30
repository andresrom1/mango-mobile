import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../core/theme/mango_tokens.dart';

/// Abre un bottom sheet para elegir de dónde sacar el documento y devuelve la
/// ruta del archivo elegido (o null si se cancela). Soporta foto de cámara,
/// imagen de galería y archivo (PDF o imagen) del almacenamiento.
Future<String?> pickDocumentSource(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: context.colors.inkSoft,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => const _SourceSheet(),
  );
}

class _SourceSheet extends StatelessWidget {
  const _SourceSheet();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: c.hairlineStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Agregar documento',
              style: TextStyle(
                fontFamily: MangoFonts.display,
                fontSize: 24,
                color: c.paper,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 16),
            _SourceRow(
              icon: Icons.photo_camera_outlined,
              label: 'Tomar foto',
              onTap: () => _pickImage(context, ImageSource.camera),
            ),
            _SourceRow(
              icon: Icons.photo_library_outlined,
              label: 'Elegir de la galería',
              onTap: () => _pickImage(context, ImageSource.gallery),
            ),
            _SourceRow(
              icon: Icons.description_outlined,
              label: 'Subir archivo (PDF o imagen)',
              onTap: () => _pickFile(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    final x = await ImagePicker().pickImage(source: source, imageQuality: 85);
    if (context.mounted) Navigator.of(context).pop(x?.path);
  }

  Future<void> _pickFile(BuildContext context) async {
    final res = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png', 'heic', 'webp'],
    );
    if (context.mounted) Navigator.of(context).pop(res?.files.single.path);
  }
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 22, color: c.mango),
            const SizedBox(width: 16),
            Text(
              label,
              style: TextStyle(
                fontFamily: MangoFonts.ui,
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: c.paper,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
