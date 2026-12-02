import 'package:flutter_test/flutter_test.dart';
import 'package:sloykabakery/features/cafes/domain/cafe.dart';
import 'package:sloykabakery/features/cafes/presentation/widgets/cafes_map.dart';

void main() {
  final cafes = [
    Cafe(
      id: 1,
      address: 'Первый адрес',
      workTime: '',
      extra: '',
      latitude: 59.9,
      longitude: 30.3,
    ),
    Cafe(
      id: 2,
      address: 'Второй адрес',
      workTime: '',
      extra: '',
      latitude: 59.95,
      longitude: 30.32,
    ),
  ];
  test('Map overview includes every cafe as a blue pin', () {
    final uri = cafesMapUri(cafes, null);
    expect(uri.host, 'yandex.ru');
    expect(uri.path, '/map-widget/v1/');
    expect(uri.queryParameters['pt'], '30.3,59.9,pm2blm~30.32,59.95,pm2blm');
    expect(uri.queryParameters['z'], '11');
  });
  test('Selecting a cafe focuses its coordinates and shows only its pin', () {
    final uri = cafesMapUri(cafes, cafes.last);
    expect(uri.queryParameters['ll'], '30.32,59.95');
    expect(uri.queryParameters['pt'], '30.32,59.95,pm2blm');
    expect(uri.queryParameters['z'], '16');
  });
}
