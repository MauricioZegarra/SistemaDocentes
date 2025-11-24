import 'package:flutter/material.dart';
import '../../data/categoria_dao.dart';
import '../../models/categoria.dart';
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

  @override
  void initState() {
    super.initState();
    _cargarCategorias();
  }

  Future<void> _cargarCategorias() async {
    try {
      setState(() => _cargando = true);

      final data = await _dao.obtenerCategorias(
        filtro: _buscarCtrl.text.trim(),
      );

      setState(() {
        _categorias = data;
        _cargando = false;
      });
    } catch (e) {
      setState(() => _cargando = false);
      debugPrint("Error cargando categorías: $e");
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
        return const Color(0xFF0A6DFF);
      case 'I':
        return Colors.grey;
      case '*':
        return Colors.red;
      default:
        return Colors.black;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // ← IMPORTANTE
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF0A6DFF),
        onPressed: _nuevo,
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _header(),
            const SizedBox(height: 12),
            _searchBar(),
            const SizedBox(height: 12),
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
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _categorias.length,
                      itemBuilder: (_, i) => _categoriaCard(_categorias[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0A6DFF), Color(0xFF1FA0FF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(Icons.arrow_back, color: Colors.white, size: 26),
          ),
          const Spacer(),
          const Text(
            "Categorias de Docentes",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(flex: 2),
        ],
      ),
    );
  }

  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: TextField(
          controller: _buscarCtrl,
          onChanged: (v) => _cargarCategorias(),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: "Buscar categoría por código o nombre",
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ),
    );
  }

  Widget _categoriaCard(Categoria c) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F3),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  c.nombre,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Color(0xFF00A5A5),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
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
          const SizedBox(height: 6),
          Text(
            "Código: ${c.codigo}",
            style: TextStyle(color: Colors.grey.shade700),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _btn("Modificar", const Color(0xFF0A6DFF), () => _editar(c)),
              const SizedBox(width: 8),
              _btn(
                c.estado == 'A' ? "Inactivar" : "Reactivar",
                Colors.grey.shade700,
                () => _cambiarEstado(c),
              ),
              const SizedBox(width: 8),
              _btn("Eliminar", Colors.red.shade700, () => _eliminar(c)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _btn(String text, Color color, VoidCallback onTap) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      onPressed: onTap,
      child: Text(text, style: const TextStyle(fontSize: 12)),
    );
  }
}
