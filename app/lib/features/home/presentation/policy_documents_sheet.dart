import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../core/theme/mango_tokens.dart';
import '../../../core/utils/mango_date.dart';
import '../../../shared/widgets/widgets.dart';
import '../data/polizas_repository.dart';
import '../domain/policy_document.dart';
import 'policy_document_viewer_screen.dart';

/// Abre el bottom sheet de documentación de una póliza. Pide los documentos al
/// momento (URLs firmadas que expiran ~15 min, doc v3 §1.3).
Future<void> showPolicyDocumentsSheet(
  BuildContext context, {
  required int polizaId,
  required String label,
}) {
  final c = context.colors;
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: c.inkSoft,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _PolicyDocumentsSheet(polizaId: polizaId, label: label),
  );
}

class _PolicyDocumentsSheet extends ConsumerStatefulWidget {
  const _PolicyDocumentsSheet({required this.polizaId, required this.label});

  final int polizaId;
  final String label;

  @override
  ConsumerState<_PolicyDocumentsSheet> createState() =>
      _PolicyDocumentsSheetState();
}

class _PolicyDocumentsSheetState extends ConsumerState<_PolicyDocumentsSheet> {
  late Future<List<PolicyDocument>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<PolicyDocument>> _load() =>
      ref.read(polizasRepositoryProvider).getDocumentos(widget.polizaId);

  void _retry() => setState(() => _future = _load());

  void _open(PolicyDocument doc) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PolicyDocumentViewerScreen(document: doc),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Overline('Documentación'),
            const SizedBox(height: 6),
            Text(
              widget.label,
              style: TextStyle(
                fontFamily: MangoFonts.display,
                fontSize: 22,
                color: c.paper,
              ),
            ),
            const SizedBox(height: 16),
            FutureBuilder<List<PolicyDocument>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const _SheetLoading();
                }
                if (snap.hasError) {
                  return _SheetError(onRetry: _retry);
                }
                final docs = snap.data ?? const [];
                if (docs.isEmpty) {
                  return const _SheetEmpty();
                }
                return _DocumentList(docs: docs, onOpen: _open);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DocumentList extends StatelessWidget {
  const _DocumentList({required this.docs, required this.onOpen});

  final List<PolicyDocument> docs;
  final void Function(PolicyDocument) onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < docs.length; i++) ...[
          _DocumentTile(doc: docs[i], onTap: () => onOpen(docs[i])),
          if (i < docs.length - 1) Divider(height: 1, color: c.hairline),
        ],
      ],
    );
  }
}

class _DocumentTile extends StatelessWidget {
  const _DocumentTile({required this.doc, required this.onTap});

  final PolicyDocument doc;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Icon(Icons.picture_as_pdf_outlined, size: 22, color: c.mango),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doc.kind.label,
                    style: TextStyle(
                      fontFamily: MangoFonts.ui,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: c.paper,
                    ),
                  ),
                  const SizedBox(height: 3),
                  MonoLine(fmtDateDots(doc.capturedAt), dim: true, size: 11),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 20, color: c.paperDim),
          ],
        ),
      ),
    );
  }
}

class _SheetLoading extends StatelessWidget {
  const _SheetLoading();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: CircularProgressIndicator(
          color: context.colors.mango,
          strokeWidth: 2,
        ),
      ),
    );
  }
}

class _SheetEmpty extends StatelessWidget {
  const _SheetEmpty();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Text(
        'Todavía no hay documentos cargados para esta póliza.',
        style: TextStyle(fontFamily: MangoFonts.ui, fontSize: 14, color: c.paperDim),
      ),
    );
  }
}

class _SheetError extends StatelessWidget {
  const _SheetError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'No pudimos traer la documentación.',
            style: TextStyle(fontFamily: MangoFonts.ui, fontSize: 14, color: c.paperDim),
          ),
          const SizedBox(height: 14),
          OutlinePill(label: 'Reintentar', onTap: onRetry),
        ],
      ),
    );
  }
}
