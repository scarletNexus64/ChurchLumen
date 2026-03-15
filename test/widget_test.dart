import 'package:flutter_test/flutter_test.dart';
import 'package:photizon_mobile/app/routes/app_routes.dart';

void main() {
  test('core routes stay defined', () {
    expect(AppRoutes.splash, isNotEmpty);
    expect(AppRoutes.home, isNotEmpty);
    expect(AppRoutes.donate, isNotEmpty);
    expect(AppRoutes.testimonies, isNotEmpty);
    expect(AppRoutes.commissions, isNotEmpty);
  });
}
