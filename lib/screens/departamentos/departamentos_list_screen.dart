import 'package:flutter/material.dart';
import '../../data/departamento_dao.dart';
import '../../models/departamento.dart';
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

  @override
  void initState() {
    super.initState();
    _cargarDepartamentos();
  }

  Future<void> _cargarDepartamentos() async {
    try {
      setState(() => _cargando = true);

      final data = await _dao.obtenerDepartamentos(
        filtro: _busquedaController.text.trim(),
      );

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
        content: Text('¿Eliminar (marcar *) el departamento "${d.nombre}"?'),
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
        onPressed: _nuevoDepartamento,
        child: const Icon(Icons.add, size: 32),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _header(),
            const SizedBox(height: 10),
            _searchField(),
            const SizedBox(height: 10),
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
                      padding: const EdgeInsets.symmetric(horizontal: 16),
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

  Widget _header() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0A6DFF), Color(0xFF1FA0FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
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
            "Departamentos\nAcadémicos",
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

  Widget _searchField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              blurRadius: 6,
              color: Colors.black.withOpacity(0.15),
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: TextField(
          controller: _busquedaController,
          onChanged: (v) => _cargarDepartamentos(),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: "Buscar por código o nombre",
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }

  Widget _departamentoCard(Departamento d) {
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
                  d.nombre,
                  style: const TextStyle(
                    color: Color(0xFF00A5A5),
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              CircleAvatar(
                radius: 18,
                backgroundColor: _colorEstado(d.estado),
                child: Text(
                  d.estado,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 5),
          Text(
            "Código: ${d.codigo}",
            style: TextStyle(color: Colors.grey.shade700),
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              _btn(
                "Modificar",
                const Color(0xFF0A6DFF),
                () => _editarDepartamento(d),
              ),
              const SizedBox(width: 8),

              _btn(
                d.estado == 'A' ? "Inactivar" : "Reactivar",
                Colors.grey.shade700,
                () => _cambiarEstado(d),
              ),
              const SizedBox(width: 8),

              _btn("Eliminar", Colors.red.shade700, () => _eliminar(d)),
            ],
          ),

          const SizedBox(height: 10),

          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.list_alt),
            label: const Text("Detalles (lista de docentes)"),
          ),
        ],
      ),
    );
  }

  Widget _btn(String text, Color color, VoidCallback onTap) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      onPressed: onTap,
      child: Text(text, style: const TextStyle(fontSize: 12)),
    );
  }
}
