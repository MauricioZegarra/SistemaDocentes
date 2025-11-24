import 'package:flutter/material.dart';
import '../../data/regimen_dao.dart';
import '../../models/regimen.dart';
import 'regimen_form_screen.dart';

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

  @override
  void initState() {
    super.initState();
    _cargarRegimenes();
  }

  // ===========================
  // CARGA DE DATOS
  // ===========================
  Future<void> _cargarRegimenes() async {
    try {
      setState(() => _cargando = true);

      final data = await _dao.obtener(filtro: _buscarCtrl.text.trim());

      setState(() {
        _regimenes = data;
        _cargando = false;
      });
    } catch (e) {
      debugPrint("ERROR cargando régimen: $e");
      setState(() => _cargando = false);
    }
  }

  // ===========================
  // ACCIONES CRUD
  // ===========================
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
    final nuevoEstado = r.estado == 'A' ? 'I' : 'A';
    await _dao.cambiarEstado(r.id!, nuevoEstado);
    _cargarRegimenes();
  }

  Future<void> _eliminar(Regimen r) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar Régimen"),
        content: Text("¿Marcar como eliminado a '${r.nombre}'?"),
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

  // ===========================
  // UI
  // ===========================
  Color _colorEstado(String e) {
    switch (e) {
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
      backgroundColor: Colors.white, // ← FIX CRÍTICO
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF0A6DFF),
        onPressed: _nuevo,
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _header(),
            const SizedBox(height: 10),
            _searchBar(),
            const SizedBox(height: 10),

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
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _regimenes.length,
                      itemBuilder: (_, i) => _card(_regimenes[i]),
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
      padding: const EdgeInsets.symmetric(vertical: 14),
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
            "Régimen de Docentes",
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
          onChanged: (v) => _cargarRegimenes(),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: "Buscar por código o nombre",
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ),
    );
  }

  Widget _card(Regimen r) {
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
                  r.nombre,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Color(0xFF00A5A5),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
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

          const SizedBox(height: 6),
          Text(
            "Código: ${r.codigo}",
            style: TextStyle(color: Colors.grey.shade700),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              _btn("Modificar", const Color(0xFF0A6DFF), () => _editar(r)),
              const SizedBox(width: 6),
              _btn(
                r.estado == 'A' ? "Inactivar" : "Reactivar",
                Colors.grey.shade700,
                () => _cambiarEstado(r),
              ),
              const SizedBox(width: 6),
              _btn("Eliminar", Colors.red.shade700, () => _eliminar(r)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _btn(String text, Color color, VoidCallback action) {
    return Expanded(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: action,
        child: Text(text, style: const TextStyle(fontSize: 13)),
      ),
    );
  }
}
