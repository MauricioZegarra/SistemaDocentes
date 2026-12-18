import 'package:flutter/material.dart';

class AppColores {
  static const primario = Color(0xFF0066FF);
  static const primarioClaro = Color(0xFF4DB8FF);
  static const acento = Color(0xFF00C4B4);
  static const peligro = Color(0xFFFF4E4E);
  static const inactivo = Color(0xFF7A7A7A);
  static const fondo = Color(0xFFF6F7FB);
  static const textoPrincipal = Color(0xFF1A1A1A);
  static const textoSecundario = Color(0xFF555555);
}

class AppTextStyles {
  static const tituloHeader = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );

  static const tituloCard = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColores.primario,
  );

  static const textoSecundario = TextStyle(
    fontSize: 14,
    color: AppColores.textoSecundario,
  );

  static const textoFiltro = TextStyle(
    fontSize: 13,
    color: AppColores.textoSecundario,
    fontWeight: FontWeight.w500,
  );
}

class AppTheme {
  static ThemeData get temaPrincipal {
    return ThemeData(
      primaryColor: AppColores.primario,
      scaffoldBackgroundColor: AppColores.fondo,
      fontFamily: 'Roboto',
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColores.primario,
        primary: AppColores.primario,
        secondary: AppColores.acento,
      ),
      useMaterial3: false,
    );
  }
}
