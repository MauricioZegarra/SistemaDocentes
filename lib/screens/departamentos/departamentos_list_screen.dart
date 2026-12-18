import 'package:flutter/material.dart';
import '../../data/departamento_dao.dart';
import '../../models/departamento.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_widgets.dart';
import '../papelera/papelera_screen.dart';
import 'departamento_form_screen.dart';

class DepartamentosListScreen extends StatefulWidget {
  const DepartamentosListScreen({super.key});

  @override
  State<DepartamentosListScreen> createState() =>
      _DepartamentosListScreenState();
}

class _DepartamentosListScreenState extends State<DepartamentosListScreen> {
  final DepartamentoDao _dao = DepartamentoDao();
  final TextEditingController _busquedaController = TextEditingController();

  List<Departamento> _departamentos = [];
  bool _cargando = true;

  // Nuevo: orden actual
  OrdenLista _ordenActual = OrdenLista.az;

  @override
  void initState() {
    super.initState();
    _cargarDepartamentos();
  }

  Future<void> _cargarDepartamentos() async {
    try {
      setState(() => _cargando = true);

      List<Departamento> data = await _dao.obtenerDepartamentos(
        filtro: _busquedaController.text.trim(),
      );

      data.sort(
        (a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()),
      );

      if (_ordenActual == OrdenLista.za) {
        data = data.reversed.toList();
      }

      setState(() {
        _departamentos = data;
        _cargando = false;
      });
    } catch (e) {
      debugPrint("ERROR cargando departamentos: $e");
      setState(() => _cargando = false);
    }
  }

  Future<void> _nuevoDepartamento() async {
    final ok = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DepartamentoFormScreen()),
    );
    if (ok == true) _cargarDepartamentos();
  }

  Future<void> _editarDepartamento(Departamento d) async {
    final ok = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DepartamentoFormScreen(departamento: d),
      ),
    );
    if (ok == true) _cargarDepartamentos();
  }

  Future<void> _cambiarEstado(Departamento d) async {
    final nuevo = d.estado == 'A' ? 'I' : 'A';
    await _dao.cambiarEstado(d.id!, nuevo);
    _cargarDepartamentos();
  }

  Future<void> _eliminar(Departamento d) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text(
          '¿Marcar como eliminado (*) el departamento "${d.nombre}"?',
        ),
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
      _cargarDepartamentos();
    }
  }

  Color _colorEstado(String estado) {
    switch (estado) {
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

  void _abrirPapelera() async {
    final ok = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PapeleraScreen()),
    );
    if (ok == true) _cargarDepartamentos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColores.fondo,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColores.primario,
        onPressed: _nuevoDepartamento,
        child: const Icon(Icons.add, size: 32),
      ),
      body: SafeArea(
        child: Column(
          children: [
            encabezadoGradiente(
              "Departamentos Académicos",
              conBack: true,
              onBack: () => Navigator.pop(context),
            ),

            // 🔎 BUSCADOR
            barraBusqueda(
              controlador: _busquedaController,
              onChanged: (_) => _cargarDepartamentos(),
              hint: "Buscar por código o nombre",
            ),

            // 🧰 FILTROS + PAPELERA
            filaFiltrosYPapelera(
              ordenActual: _ordenActual,
              onOrdenChanged: (nuevoOrden) {
                setState(() => _ordenActual = nuevoOrden);
                _cargarDepartamentos();
              },
              onTapPapelera: _abrirPapelera,
            ),

            // LISTA
            Expanded(
              child: _cargando
                  ? const Center(child: CircularProgressIndicator())
                  : _departamentos.isEmpty
                  ? const Center(
                      child: Text(
                        "No hay departamentos registrados",
                        style: TextStyle(fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: _departamentos.length,
                      itemBuilder: (_, i) =>
                          _departamentoCard(_departamentos[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _departamentoCard(Departamento d) {
    return cardBase(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Nombre + Estado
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

          const SizedBox(height: 14),

          Row(
            children: [
              botonAccion(
                "Modificar",
                AppColores.primario,
                () => _editarDepartamento(d),
              ),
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

          const SizedBox(height: 8),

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
