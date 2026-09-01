import 'package:flutter_test/flutter_test.dart';
import 'package:giroz_erp/app.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await sl.reset();
    await initDependencies();
  });

  testWidgets('App boots to login screen', (tester) async {
    await tester.pumpWidget(const GirozErpApp());
    // Wait past AuthRestoring; logo float animation — avoid pumpAndSettle.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Remember me'), findsOneWidget);
  });
}
