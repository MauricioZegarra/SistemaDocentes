import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Enum para manejar el orden de las listas (A-Z / Z-A)
enum OrdenLista { az, za }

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

/// Fila con:
/// - Izquierda: filtro de orden (A-Z / Z-A)
/// - Derecha: icono de papelera
Widget filaFiltrosYPapelera({
  required OrdenLista ordenActual,
  required ValueChanged<OrdenLista> onOrdenChanged,
  required VoidCallback onTapPapelera,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: Row(
      children: [
        // Filtro A-Z / Z-A
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.sort, size: 18, color: AppColores.primario),
              const SizedBox(width: 6),
              const Text("Ordenar:", style: AppTextStyles.textoFiltro),
              const SizedBox(width: 6),
              DropdownButton<OrdenLista>(
                value: ordenActual,
                underline: const SizedBox(),
                style: AppTextStyles.textoFiltro,
                items: const [
                  DropdownMenuItem(value: OrdenLista.az, child: Text("A - Z")),
                  DropdownMenuItem(value: OrdenLista.za, child: Text("Z - A")),
                ],
                onChanged: (nuevo) {
                  if (nuevo != null) onOrdenChanged(nuevo);
                },
              ),
            ],
          ),
        ),
        const Spacer(),
        // Icono de papelera
        InkWell(
          onTap: onTapPapelera,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.delete_outline,
              color: AppColores.peligro,
              size: 22,
            ),
          ),
        ),
      ],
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
