import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/auth_gate.dart';
import 'screens/public_validation_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ValidacaoIdentidadeApp());
}

class ValidacaoIdentidadeApp extends StatelessWidget {
  const ValidacaoIdentidadeApp({super.key});

  @override
  Widget build(BuildContext context) {
    final validationToken = Uri.base.queryParameters['token'];

    return MaterialApp(
      title: 'Validação de Identidade',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: validationToken == null || validationToken.isEmpty
          ? AuthGate()
          : PublicValidationScreen(token: validationToken),
    );
  }
}
