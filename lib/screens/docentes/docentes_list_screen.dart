import 'package:flutter/material.dart';
import '../../data/docente_dao.dart';
import '../../models/docente.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_widgets.dart';
import '../papelera/papelera_screen.dart';
import 'docente_form_screen.dart';

enum OrdenDocentes { az, za }

class DocentesListScreen extends StatefulWidget {
  const DocentesListScreen({super.key});

  @override
  State<DocentesListScreen> createState() => _DocentesListScreenState();
}

class _DocentesListScreenState extends State<DocentesListScreen> {
  final DocenteDao _dao = DocenteDao();
  final TextEditingController _buscarCtrl = TextEditingController();

  List<Docente> _lista = [];
  bool _cargando = true;

  // Nuevo: orden actual
  OrdenDocentes _ordenActual = OrdenDocentes.az;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    try {
      setState(() => _cargando = true);

      List<Docente> data = await _dao.obtenerDocentes(
        filtro: _buscarCtrl.text.trim(),
      );

      // --- ORDENAMIENTO ---
      data.sort(
        (a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()),
      );

      if (_ordenActual == OrdenDocentes.za) {
        data = data.reversed.toList();
      }

      setState(() {
        _lista = data;
        _cargando = false;
      });
    } catch (e) {
      debugPrint("Error al cargar docentes: $e");
      setState(() => _cargando = false);
    }
  }

  Future<void> _nuevo() async {
    final ok = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DocenteFormScreen()),
    );
    if (ok == true) _cargar();
  }

  Future<void> _editar(Docente d) async {
    final ok = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DocenteFormScreen(docente: d)),
    );
    if (ok == true) _cargar();
  }

  Future<void> _cambiarEstado(Docente d) async {
    final nuevo = d.estado == 'A' ? 'I' : 'A';
    await _dao.cambiarEstado(d.id!, nuevo);
    _cargar();
  }

  Future<void> _eliminar(Docente d) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar Docente"),
        content: Text("¿Marcar como ELIMINADO (*) al docente '${d.nombre}'?"),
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
      await _dao.eliminarLogico(d.id!);
      _cargar();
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
              "Docentes",
              conBack: true,
              onBack: () => Navigator.pop(context),
            ),

            // --- FILTROS + PAPELERA ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Filtro A-Z / Z-A
                  PopupMenuButton<OrdenDocentes>(
                    icon: const Icon(Icons.sort, color: AppColores.primario),
                    onSelected: (v) {
                      setState(() => _ordenActual = v);
                      _cargar();
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: OrdenDocentes.az,
                        child: Text("Ordenar A → Z"),
                      ),
                      PopupMenuItem(
                        value: OrdenDocentes.za,
                        child: Text("Ordenar Z → A"),
                      ),
                    ],
                  ),

                  // Botón Papelera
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
                      ).then((_) => _cargar());
                    },
                  ),
                ],
              ),
            ),

            barraBusqueda(
              controlador: _buscarCtrl,
              onChanged: (_) => _cargar(),
              hint: "Buscar por código o nombre",
            ),

            Expanded(
              child: _cargando
                  ? const Center(child: CircularProgressIndicator())
                  : _lista.isEmpty
                  ? const Center(
                      child: Text(
                        "No hay docentes registrados",
                        style: TextStyle(fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: _lista.length,
                      itemBuilder: (_, i) => _cardDocente(_lista[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardDocente(Docente d) {
    return cardBase(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(d.nombre, style: AppTextStyles.tituloCard)),
              CircleAvatar(
                radius: 18,
                backgroundColor: _colorEstado(d.estado),
                child: Text(
                  d.estado,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),
          Text("Código: ${d.codigo}", style: AppTextStyles.textoSecundario),
          Text(
            "Categoría: ${d.categoriaCodigo}",
            style: AppTextStyles.textoSecundario,
          ),
          Text(
            "Régimen: ${d.regimenCodigo}",
            style: AppTextStyles.textoSecundario,
          ),
          Text(
            "Departamento: ${d.departamentoCodigo}",
            style: AppTextStyles.textoSecundario,
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              botonAccion("Modificar", AppColores.primario, () => _editar(d)),
              const SizedBox(width: 8),
              botonAccion(
                d.estado == 'A' ? "Inactivar" : "Reactivar",
                AppColores.inactivo,
                () => _cambiarEstado(d),
              ),
              const SizedBox(width: 8),
              botonAccion("Eliminar", AppColores.peligro, () => _eliminar(d)),
            ],
          ),

          const SizedBox(height: 6),
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.info_outline),
            label: const Text("Detalles"),
          ),
        ],
      ),
    );
  }
}
