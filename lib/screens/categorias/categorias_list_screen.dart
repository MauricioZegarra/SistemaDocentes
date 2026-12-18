import 'package:flutter/material.dart';
import '../../data/categoria_dao.dart';
import '../../models/categoria.dart';

// NUEVOS IMPORTS DE DISEÑO
import '../../theme/app_theme.dart';
import '../../widgets/ui_widgets.dart';

import 'categoria_form_screen.dart';

class CategoriasListScreen extends StatefulWidget {
  const CategoriasListScreen({super.key});

  @override
  State<CategoriasListScreen> createState() => _CategoriasListScreenState();
}

class _CategoriasListScreenState extends State<CategoriasListScreen> {
  final CategoriaDao _dao = CategoriaDao();
  final TextEditingController _buscarCtrl = TextEditingController();

  List<Categoria> _categorias = [];
  bool _cargando = true;

  // NUEVO: estado de orden actual
  OrdenLista _ordenActual = OrdenLista.az;

  @override
  void initState() {
    super.initState();
    _cargarCategorias();
  }

  Future<void> _cargarCategorias() async {
    try {
      setState(() => _cargando = true);

      List<Categoria> data = await _dao.obtenerCategorias(
        filtro: _buscarCtrl.text.trim(),
      );

      // Orden A-Z por nombre
      data.sort(
        (a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()),
      );

      // Si es Z-A (orden invertido)
      if (_ordenActual == OrdenLista.za) {
        data = data.reversed.toList();
      }

      setState(() {
        _categorias = data;
        _cargando = false;
      });
    } catch (e) {
      debugPrint("ERROR cargando categorías: $e");
      setState(() => _cargando = false);
    }
  }

  Future<void> _nuevo() async {
    final ok = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CategoriaFormScreen()),
    );
    if (ok == true) _cargarCategorias();
  }

  Future<void> _editar(Categoria c) async {
    final ok = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CategoriaFormScreen(categoria: c)),
    );
    if (ok == true) _cargarCategorias();
  }

  Future<void> _cambiarEstado(Categoria c) async {
    final nuevo = c.estado == 'A' ? 'I' : 'A';
    await _dao.cambiarEstado(c.id!, nuevo);
    _cargarCategorias();
  }

  Future<void> _eliminar(Categoria c) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar categoría"),
        content: Text("¿Deseas marcar como eliminada '${c.nombre}'?"),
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
      await _dao.eliminarLogico(c.id!);
      _cargarCategorias();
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

  // TODO: cuando tengamos la pantalla de Papelera Global,
  // aquí haremos el Navigator.push hacia ella.
  void _abrirPapelera() {
    // Ejemplo futuro:
    // final ok = await Navigator.push(
    //   context,
    //   MaterialPageRoute(builder: (_) => const TrashScreen()),
    // );
    // if (ok == true) _cargarCategorias();
    debugPrint("Papelera presionada (pendiente implementación)");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColores.fondo,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColores.primario,
        onPressed: _nuevo,
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Column(
          children: [
            encabezadoGradiente(
              "Categorías de Docentes",
              conBack: true,
              onBack: () => Navigator.pop(context),
            ),

            // BUSCADOR
            barraBusqueda(
              controlador: _buscarCtrl,
              onChanged: (_) => _cargarCategorias(),
              hint: "Buscar categoría por código o nombre",
            ),

            // FILTROS + PAPELERA
            filaFiltrosYPapelera(
              ordenActual: _ordenActual,
              onOrdenChanged: (nuevoOrden) {
                setState(() {
                  _ordenActual = nuevoOrden;
                });
                _cargarCategorias();
              },
              onTapPapelera: _abrirPapelera,
            ),

            // LISTA
            Expanded(
              child: _cargando
                  ? const Center(child: CircularProgressIndicator())
                  : _categorias.isEmpty
                  ? const Center(
                      child: Text(
                        "No hay categorías registradas",
                        style: TextStyle(fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: _categorias.length,
                      itemBuilder: (_, i) => _categoriaCard(_categorias[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoriaCard(Categoria c) {
    return cardBase(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(c.nombre, style: AppTextStyles.tituloCard)),
              CircleAvatar(
                radius: 18,
                backgroundColor: _colorEstado(c.estado),
                child: Text(
                  c.estado,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text("Código: ${c.codigo}", style: AppTextStyles.textoSecundario),
          const SizedBox(height: 14),
          Row(
            children: [
              botonAccion("Modificar", AppColores.primario, () => _editar(c)),
              const SizedBox(width: 8),
              botonAccion(
                c.estado == 'A' ? "Inactivar" : "Reactivar",
                AppColores.inactivo,
                () => _cambiarEstado(c),
              ),
              const SizedBox(width: 8),
              botonAccion("Eliminar", AppColores.peligro, () => _eliminar(c)),
            ],
          ),
        ],
      ),
    );
  }
}
