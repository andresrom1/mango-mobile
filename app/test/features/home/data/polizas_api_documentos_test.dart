import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/features/home/data/polizas_api.dart';
import 'package:mango_mobile/features/home/domain/policy_document.dart';

/// `GET /polizas/{id}/documentos` (doc v3 §1.3). Mockeamos el adapter de Dio
/// para devolver el shape real del contrato, sin tocar red.
void main() {
  PolizasApi apiReturning(Map<String, dynamic> body, {int status = 200}) {
    final dio = Dio(BaseOptions(baseUrl: 'https://test.local'))
      ..httpClientAdapter = _CannedAdapter(jsonEncode(body), status);
    return PolizasApi(dio);
  }

  test('parsea la lista de documentos por kind', () async {
    final api = apiReturning({
      'documentos': [
        {
          'kind': 'circulation-card',
          'url': 'https://r2/signed-1',
          'captured_at': '2026-06-19T12:00:00+00:00',
        },
        {
          'kind': 'poliza',
          'url': 'https://r2/signed-2',
          'captured_at': '2026-06-19T12:00:00+00:00',
        },
      ],
    });

    final docs = await api.fetchDocumentos(7);

    expect(docs, hasLength(2));
    expect(docs.first.kind, PolicyDocumentKind.circulationCard);
    expect(docs.first.url, 'https://r2/signed-1');
    expect(docs[1].kind, PolicyDocumentKind.poliza);
  });

  test('póliza vencida / sin docs → lista vacía', () async {
    final api = apiReturning({'documentos': <dynamic>[]});
    final docs = await api.fetchDocumentos(7);
    expect(docs, isEmpty);
  });
}

/// Adapter de Dio que devuelve siempre el mismo JSON, sin red.
class _CannedAdapter implements HttpClientAdapter {
  _CannedAdapter(this._body, this._status);

  final String _body;
  final int _status;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      _body,
      _status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
