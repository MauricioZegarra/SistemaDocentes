import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/home/gestion_docentes_home.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestión de Docentes',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.temaPrincipal,
      home: const GestionDocentesHome(),
    );
  }
}
