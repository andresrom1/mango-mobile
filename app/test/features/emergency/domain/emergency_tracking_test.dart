import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/features/emergency/domain/emergency_tracking.dart';

void main() {
  final json = {
    'ok': true,
    'estado': 2,
    'token': 'abc123',
    'tracking_url': 'https://mango.broker/track/abc123',
    'update_secret': 'secreto-de-escritura',
    'expires_at': '2026-05-31T18:00:00-03:00',
  };

  test('fromJson parsea token, url, secret y expires_at', () {
    final t = EmergencyTracking.fromJson(json);
    expect(t.token, 'abc123');
    expect(t.trackingUrl, 'https://mango.broker/track/abc123');
    expect(t.updateSecret, 'secreto-de-escritura');
    expect(t.expiresAt, DateTime.parse('2026-05-31T18:00:00-03:00'));
  });

  test('round-trip toJson/fromJson preserva los campos', () {
    final t = EmergencyTracking.fromJson(json);
    final back = EmergencyTracking.fromJson(t.toJson());
    expect(back.token, t.token);
    expect(back.trackingUrl, t.trackingUrl);
    expect(back.updateSecret, t.updateSecret);
    expect(back.expiresAt, t.expiresAt);
  });

  test('isExpired según now', () {
    final t = EmergencyTracking.fromJson(json);
    expect(t.isExpired(now: DateTime.parse('2026-05-31T17:59:00-03:00')), isFalse);
    expect(t.isExpired(now: DateTime.parse('2026-05-31T18:00:01-03:00')), isTrue);
  });
}
