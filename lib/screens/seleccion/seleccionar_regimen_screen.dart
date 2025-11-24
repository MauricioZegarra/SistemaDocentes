import 'package:flutter/material.dart';
import '../../data/regimen_dao.dart';
import '../../models/regimen.dart';

class SeleccionarRegimenScreen extends StatefulWidget {
  const SeleccionarRegimenScreen({super.key});

  @override
  State<SeleccionarRegimenScreen> createState() =>
      _SeleccionarRegimenScreenState();
}

class _SeleccionarRegimenScreenState extends State<SeleccionarRegimenScreen> {
  final RegimenDao _dao = RegimenDao();
  final TextEditingController _buscarCtrl = TextEditingController();

  List<Regimen> _lista = [];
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
      debugPrint("ERROR cargando regimenes activos: $e");
      setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // ← Fix crítico
      appBar: AppBar(
        title: const Text("Seleccionar Régimen"),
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
                  hintText: "Buscar régimen...",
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
                      "No hay regímenes activos",
                      style: TextStyle(fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    itemCount: _lista.length,
                    itemBuilder: (_, i) {
                      final r = _lista[i];
                      return ListTile(
                        title: Text(r.nombre),
                        subtitle: Text("Código: ${r.codigo}"),
                        onTap: () => Navigator.pop(context, r),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
