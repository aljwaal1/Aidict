import 'package:flutter_test/flutter_test.dart';

import '../tools/test_local_voice.dart' as checks;

void main() {
  test(
    'Device voice selection avoids network and stops after navigation',
    checks.main,
  );
}
