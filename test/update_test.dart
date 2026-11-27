import 'package:flutter_test/flutter_test.dart';
import 'package:quitvaping/core/update/app_update_service.dart';

void main() {
  test('version compare', () {
    expect(isVersionLower('1.0.0', '1.1.0'), true);
    expect(isVersionLower('1.1.0+3', '1.1.0'), false);
    expect(isVersionLower('1.10.0', '1.9.9'), false);
    expect(isVersionLower('1.0', '1.0.1'), true);
  });
}
