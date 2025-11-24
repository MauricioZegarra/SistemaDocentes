import 'package:flutter/material.dart';
import '../../data/departamento_dao.dart';
import '../../models/departamento.dart';

class SeleccionarDepartamentoScreen extends StatefulWidget {
  const SeleccionarDepartamentoScreen({super.key});

  @override
  State<SeleccionarDepartamentoScreen> createState() =>
      _SeleccionarDepartamentoScreenState();
}

class _SeleccionarDepartamentoScreenState
    extends State<SeleccionarDepartamentoScreen> {
  final DepartamentoDao _dao = DepartamentoDao();
  final TextEditingController _buscarCtrl = TextEditingController();

  List<Departamento> _lista = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    try {
      setState(() => _cargando = true);

      final data = await _dao.obtenerActivos(filtro: _buscarCtrl.text.trim());

      setState(() {
        _lista = data;
        _cargando = false;
      });
    } catch (e) {
      debugPrint("ERROR cargando departamentos activos: $e");
      setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // ← arreglo crítico
      appBar: AppBar(
        title: const Text("Seleccionar Departamento"),
        backgroundColor: const Color(0xFF0A6DFF),
      ),
      body: Column(
        children: [
          // campo de búsqueda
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
                  hintText: "Buscar departamento...",
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(14),
                ),
              ),
            ),
          ),

          // listado
          Expanded(
            child: _cargando
                ? const Center(child: CircularProgressIndicator())
                : _lista.isEmpty
                ? const Center(
                    child: Text(
                      "No hay departamentos activos",
                      style: TextStyle(fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    itemCount: _lista.length,
                    itemBuilder: (_, i) {
                      final d = _lista[i];
                      return ListTile(
                        title: Text(d.nombre),
                        subtitle: Text("Código: ${d.codigo}"),
                        onTap: () => Navigator.pop(context, d),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
