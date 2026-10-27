import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/network/api_exception.dart';
import 'package:venturo_skeleton/app/core/network/api_result.dart';
import 'package:venturo_skeleton/app/global_widgets/buttons/app_button.dart';
import 'package:venturo_skeleton/app/modules/auth/login/bindings/login_binding.dart';
import 'package:venturo_skeleton/app/modules/auth/login/views/login_view.dart';
import 'package:venturo_skeleton/app/routes/app_routes.dart';
import 'package:venturo_skeleton/app/shared/models/user_model.dart';
import 'package:venturo_skeleton/app/shared/repositories/auth_repository.dart';

const _user = UserModel(
  id: 1,
  username: 'demo',
  email: 'demo@example.test',
  firstName: 'Demo',
  lastName: 'User',
);
const _homeMarker = 'home page';

/// Records the credentials it receives and answers with [result].
class FakeAuthRepository extends Fake implements AuthRepository {
  ApiResult<UserModel> result = const ApiResult.success(_user);
  final List<(String, String)> logins = [];

  @override
  Future<ApiResult<UserModel>> login({
    required String username,
    required String password,
  }) async {
    logins.add((username, password));
    return result;
  }
}

void main() {
  late FakeAuthRepository repository;

  setUp(() {
    Get.testMode = true;
    repository =
        Get.put<AuthRepository>(FakeAuthRepository()) as FakeAuthRepository;
  });
  tearDown(Get.reset);

  testWidgets('signs in with the form values and opens home', (tester) async {
    await _pumpLogin(tester);
    await _submit(tester);

    expect(repository.logins, [('emilys', 'emilyspass')]);
    expect(find.text(_homeMarker), findsOneWidget);
    expect(find.text('Welcome back, Demo!'), findsOneWidget);
    await _finishSnackbar(tester);
  });

  testWidgets('stays on login and shows the error message', (tester) async {
    repository.result = const ApiResult.failure(
      ApiException(message: 'Invalid credentials'),
    );
    await _pumpLogin(tester);
    await _submit(tester);

    expect(find.byType(LoginView), findsOneWidget);
    expect(find.text('Invalid credentials'), findsOneWidget);
    await _finishSnackbar(tester);
  });

  testWidgets('does not call the repository when the form is invalid', (
    tester,
  ) async {
    await _pumpLogin(tester);
    await tester.enterText(find.byType(TextField).first, '');
    await _submit(tester);

    expect(find.text('Username is required'), findsOneWidget);
    expect(repository.logins, isEmpty);
  });
}

Future<void> _pumpLogin(WidgetTester tester) async {
  await tester.pumpWidget(
    GetMaterialApp(
      initialRoute: Routes.login,
      getPages: [
        GetPage(
          name: Routes.login,
          page: () => const LoginView(),
          binding: LoginBinding(),
        ),
        GetPage(
          name: Routes.home,
          page: () => const Scaffold(body: Text(_homeMarker)),
        ),
      ],
    ),
  );
  await tester.pumpAndSettle();
}

/// Taps sign in and lets the request, the route change and the snackbar
/// entrance finish. Not pumpAndSettle: it would also run the snackbar out.
Future<void> _submit(WidgetTester tester) async {
  await tester.tap(find.byType(AppButton));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

/// AppSnackbar stays up for 3 s; let it close so no timer is left pending.
Future<void> _finishSnackbar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
}
