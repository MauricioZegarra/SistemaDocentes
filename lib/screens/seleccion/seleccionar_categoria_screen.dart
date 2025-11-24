import 'package:flutter/material.dart';
import '../../data/categoria_dao.dart';
import '../../models/categoria.dart';

class SeleccionarCategoriaScreen extends StatefulWidget {
  const SeleccionarCategoriaScreen({super.key});

  @override
  State<SeleccionarCategoriaScreen> createState() =>
      _SeleccionarCategoriaScreenState();
}

class _SeleccionarCategoriaScreenState
    extends State<SeleccionarCategoriaScreen> {
  final CategoriaDao _dao = CategoriaDao();
  final TextEditingController _buscarCtrl = TextEditingController();

  List<Categoria> _lista = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    try {
      setState(() => _cargando = true);

      final data = await _dao.obtenerActivas(filtro: _buscarCtrl.text.trim());

      setState(() {
        _lista = data;
        _cargando = false;
      });
    } catch (e) {
      debugPrint("ERROR cargando categorías activas: $e");
      setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // ← PREVENCIÓN DE PANTALLA ROSA
      appBar: AppBar(
        title: const Text("Seleccionar Categoría"),
        backgroundColor: const Color(0xFF0A6DFF),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.10),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _buscarCtrl,
                onChanged: (v) => _cargar(),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: "Buscar categoría...",
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(14),
                ),
              ),
            ),
          ),

          Expanded(
            child: _cargando
                ? const Center(child: CircularProgressIndicator())
                : _lista.isEmpty
                ? const Center(
                    child: Text(
                      "No hay categorías activas",
                      style: TextStyle(fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    itemCount: _lista.length,
                    itemBuilder: (_, i) {
                      final c = _lista[i];
                      return ListTile(
                        title: Text(c.nombre),
                        subtitle: Text("Código: ${c.codigo}"),
                        onTap: () => Navigator.pop(context, c),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
