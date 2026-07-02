import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:auth/data/repositories/auth_repository.dart';
import 'package:auth/data/services/auth_api_service.dart';
import 'package:auth/ui/features/login/view_models/login_view_model.dart';
import 'package:auth/ui/features/login/views/login_screen.dart';

Widget _wrap() => MaterialApp(
      home: ChangeNotifierProvider(
        create: (_) => LoginViewModel(
          authRepository: AuthRepository(api: AuthApiService()),
        ),
        child: const LoginScreen(),
      ),
    );

void main() {
  testWidgets('renders login and toggles password visibility', (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(500, 1200);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_wrap());

    expect(find.text('Bem-vindo de volta'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Entrar'), findsOneWidget);

    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
  });

  testWidgets('validates empty credentials', (tester) async {
    await tester.pumpWidget(_wrap());

    await tester.enterText(find.byType(TextField).at(0), '');
    await tester.enterText(find.byType(TextField).at(1), '');
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pump();

    expect(find.text('Preencha e-mail e senha.'), findsOneWidget);
  });
}
