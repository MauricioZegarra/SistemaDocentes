import 'package:flutter/material.dart';
import '../../data/regimen_dao.dart';
import '../../models/regimen.dart';

// Importar diseño
import '../../theme/app_theme.dart';
import '../../widgets/ui_widgets.dart';

import '../papelera/papelera_screen.dart';
import 'regimen_form_screen.dart';

enum OrdenRegimen { az, za }

class RegimenListScreen extends StatefulWidget {
  const RegimenListScreen({super.key});

  @override
  State<RegimenListScreen> createState() => _RegimenListScreenState();
}

class _RegimenListScreenState extends State<RegimenListScreen> {
  final RegimenDao _dao = RegimenDao();
  final TextEditingController _buscarCtrl = TextEditingController();

  List<Regimen> _regimenes = [];
  bool _cargando = true;

  // Nuevo: orden seleccionado
  OrdenRegimen _ordenActual = OrdenRegimen.az;

  @override
  void initState() {
    super.initState();
    _cargarRegimenes();
  }

  Future<void> _cargarRegimenes() async {
    try {
      setState(() => _cargando = true);

      List<Regimen> data = await _dao.obtener(filtro: _buscarCtrl.text.trim());

      // Orden alfabético
      data.sort(
        (a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()),
      );

      if (_ordenActual == OrdenRegimen.za) {
        data = data.reversed.toList();
      }

      setState(() {
        _regimenes = data;
        _cargando = false;
      });
    } catch (e) {
      debugPrint("ERROR cargando regímenes: $e");
      setState(() => _cargando = false);
    }
  }

  Future<void> _nuevo() async {
    final ok = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RegimenFormScreen()),
    );
    if (ok == true) _cargarRegimenes();
  }

  Future<void> _editar(Regimen r) async {
    final ok = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RegimenFormScreen(regimen: r)),
    );
    if (ok == true) _cargarRegimenes();
  }

  Future<void> _cambiarEstado(Regimen r) async {
    final nuevo = r.estado == 'A' ? 'I' : 'A';
    await _dao.cambiarEstado(r.id!, nuevo);
    _cargarRegimenes();
  }

  Future<void> _eliminar(Regimen r) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar Régimen"),
        content: Text("¿Marcar como eliminado (*) a '${r.nombre}'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Eliminar"),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await _dao.eliminarLogico(r.id!);
      _cargarRegimenes();
    }
  }

  Color _colorEstado(String e) {
    switch (e) {
      case 'A':
        return AppColores.primario;
      case 'I':
        return AppColores.inactivo;
      case '*':
        return AppColores.peligro;
      default:
        return Colors.black;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColores.fondo,

      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColores.primario,
        onPressed: _nuevo,
        child: const Icon(Icons.add, size: 30),
      ),

      body: SafeArea(
        child: Column(
          children: [
            encabezadoGradiente(
              "Régimen de Docentes",
              conBack: true,
              onBack: () => Navigator.pop(context),
            ),

            // FILTROS + PAPELERA
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  PopupMenuButton<OrdenRegimen>(
                    icon: const Icon(Icons.sort, color: AppColores.primario),
                    onSelected: (v) {
                      setState(() => _ordenActual = v);
                      _cargarRegimenes();
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: OrdenRegimen.az,
                        child: Text("Ordenar A → Z"),
                      ),
                      PopupMenuItem(
                        value: OrdenRegimen.za,
                        child: Text("Ordenar Z → A"),
                      ),
                    ],
                  ),

                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    color: AppColores.peligro,
                    tooltip: "Papelera",
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PapeleraScreen(),
                        ),
                      ).then((_) => _cargarRegimenes());
                    },
                  ),
                ],
              ),
            ),

            barraBusqueda(
              controlador: _buscarCtrl,
              onChanged: (_) => _cargarRegimenes(),
              hint: "Buscar régimen por código o nombre",
            ),

            Expanded(
              child: _cargando
                  ? const Center(child: CircularProgressIndicator())
                  : _regimenes.isEmpty
                  ? const Center(
                      child: Text(
                        "No hay regímenes registrados",
                        style: TextStyle(fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      itemCount: _regimenes.length,
                      itemBuilder: (_, i) => _cardRegimen(_regimenes[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardRegimen(Regimen r) {
    return cardBase(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(r.nombre, style: AppTextStyles.tituloCard)),
              CircleAvatar(
                radius: 18,
                backgroundColor: _colorEstado(r.estado),
                child: Text(
                  r.estado,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),
          Text("Código: ${r.codigo}", style: AppTextStyles.textoSecundario),

          const SizedBox(height: 14),

          Row(
            children: [
              botonAccion("Modificar", AppColores.primario, () => _editar(r)),
              const SizedBox(width: 8),
              botonAccion(
                r.estado == 'A' ? "Inactivar" : "Reactivar",
                AppColores.inactivo,
                () => _cambiarEstado(r),
              ),
              const SizedBox(width: 8),
              botonAccion("Eliminar", AppColores.peligro, () => _eliminar(r)),
            ],
          ),
        ],
      ),
    );
  }
}
