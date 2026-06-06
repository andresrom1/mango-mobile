import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mango_mobile/features/auth/application/auth_controller.dart';
import 'package:mango_mobile/features/auth/domain/auth_state.dart';
import 'package:mango_mobile/features/auth/domain/auth_user.dart';
import 'package:mango_mobile/features/claim/application/claim_controller.dart';
import 'package:mango_mobile/features/claim/application/claim_state.dart';
import 'package:mango_mobile/features/claim/data/claim_api.dart';
import 'package:mango_mobile/features/claim/domain/claim_report.dart';
import 'package:mango_mobile/features/home/application/home_controller.dart';
import 'package:mango_mobile/features/home/domain/home_bundle.dart';
import 'package:mango_mobile/features/home/domain/pas.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Regresión del fallo silencioso reportado: si el Home conoce un PAS (Estado A)
/// pero `POST /siniestro` responde 422 NO_PAS_ASSIGNED, el flujo NO debe mutar a
/// "sin PAS" en silencio. Tiene que quedarse en Estado A con el error a la vista
/// (que la pantalla muestra como snackbar) y conservar el botón de llamada.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('submit con NO_PAS_ASSIGNED no falla en silencio: Estado A + error', () async {
    final container = ProviderContainer(
      overrides: [
        authControllerProvider.overrideWith(_FakeAuth.new),
        homeControllerProvider.overrideWith(_FakeHome.new),
        claimApiProvider.overrideWithValue(_NoPasApi()),
      ],
    );
    addTearDown(container.dispose);

    // El Home tiene que estar resuelto antes de que el claim lea su PAS.
    await container.read(homeControllerProvider.future);
    final built = await container.read(claimControllerProvider.future);
    expect(built, isA<ClaimInitial>());

    await container.read(claimControllerProvider.notifier).submit();

    final state = container.read(claimControllerProvider).value;
    expect(state, isA<ClaimInitial>(), reason: 'no debe saltar a ClaimNoPas en silencio');
    expect((state! as ClaimInitial).pas.name, 'Andrés Romero');
    expect((state as ClaimInitial).lastError, isNotNull);
    expect(state.lastError, contains('Productor'));
  });
}

class _FakeAuth extends AuthController {
  @override
  AuthState build() =>
      const AuthAuthenticated(user: AuthUser(name: 'Dev', email: 'dev@mango.test'));
}

class _FakeHome extends HomeController {
  @override
  Future<HomeBundle> build() async => const HomeBundle(
        pas: pas,
        polizasPropias: [],
        riesgosCompartidos: [],
      );

  static const pas =
      Pas(id: 1, name: 'Andrés Romero', matricula: '88.241', phone: '+5491100000000');
}

/// API falsa que simula el 422 NO_PAS_ASSIGNED del backend.
class _NoPasApi extends ClaimApi {
  _NoPasApi() : super(Dio());

  @override
  Future<ClaimReport> reportClaim() async {
    final req = RequestOptions(path: '/siniestro');
    throw DioException(
      requestOptions: req,
      response: Response(
        requestOptions: req,
        statusCode: 422,
        data: {'code': 'NO_PAS_ASSIGNED', 'message': 'Sin PAS'},
      ),
    );
  }
}
