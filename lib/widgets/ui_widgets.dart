import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

Widget encabezadoGradiente(
  String titulo, {
  bool conBack = false,
  VoidCallback? onBack,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
    width: double.infinity,
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [AppColores.primario, AppColores.primarioClaro],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: Row(
      children: [
        if (conBack)
          GestureDetector(
            onTap: onBack,
            child: const Icon(Icons.arrow_back, color: Colors.white, size: 26),
          ),
        if (conBack) const SizedBox(width: 8),
        Expanded(
          child: Text(
            titulo,
            textAlign: TextAlign.center,
            style: AppTextStyles.tituloHeader,
          ),
        ),
        if (conBack) const SizedBox(width: 34), // para balancear el icono
      ],
    ),
  );
}

Widget barraBusqueda({
  required TextEditingController controlador,
  required void Function(String) onChanged,
  String hint = "Buscar...",
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controlador,
        onChanged: onChanged,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search, color: AppColores.primario),
          hintText: hint,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    ),
  );
}

Widget cardBase({required Widget child}) {
  return Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.08),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: child,
  );
}

Widget botonAccion(String texto, Color color, VoidCallback onTap) {
  return Expanded(
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 3,
      ),
      onPressed: onTap,
      child: Text(
        texto,
        style: const TextStyle(
          fontSize: 13,
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
