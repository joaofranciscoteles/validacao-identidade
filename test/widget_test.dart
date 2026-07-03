// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:validacao_identidade/screens/login_screen.dart';
import 'package:validacao_identidade/services/auth_service.dart';

void main() {
  testWidgets('exibe o formulário de autenticação', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: LoginScreen(authService: AuthService())),
    );

    expect(find.text('Entrar'), findsWidgets);
    expect(find.text('E-mail'), findsOneWidget);
    expect(find.text('Senha'), findsOneWidget);
    expect(find.text('Criar uma conta'), findsOneWidget);
  });
}
