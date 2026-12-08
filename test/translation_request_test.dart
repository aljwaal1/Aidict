import 'package:flutter_test/flutter_test.dart';

import '../tools/test_translation_request.dart' as checks;

void main() {
  test(
    'Translation uses the submitted source, target, text, and mode',
    checks.main,
  );
}
