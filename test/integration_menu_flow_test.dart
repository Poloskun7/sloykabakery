import 'package:flutter_test/flutter_test.dart';

import '../integration_test/menu_flow_test.dart' as menu_flow;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  menu_flow.registerMenuFlowTests();
}
