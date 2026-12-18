import 'package:flutter/material.dart';
import '../../data/categoria_dao.dart';
import '../../data/regimen_dao.dart';
import '../../data/departamento_dao.dart';
import '../../data/docente_dao.dart';

import '../../models/categoria.dart';
import '../../models/regimen.dart';
import '../../models/departamento.dart';
import '../../models/docente.dart';

class PapeleraScreen extends StatefulWidget {
  const PapeleraScreen({super.key});

  @override
  State<PapeleraScreen> createState() => _PapeleraScreenState();
}

class _PapeleraScreenState extends State<PapeleraScreen> {
  final CategoriaDao _categoriaDao = CategoriaDao();
  final RegimenDao _regimenDao = RegimenDao();
  final DepartamentoDao _departamentoDao = DepartamentoDao();
  final DocenteDao _docenteDao = DocenteDao();

  List<Categoria> _cat = [];
  List<Regimen> _reg = [];
  List<Departamento> _dep = [];
  List<Docente> _doc = [];

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargarEliminados();
  }

  Future<void> _cargarEliminados() async {
    setState(() => _loading = true);

    _cat = await _categoriaDao.obtenerEliminados();
    _reg = await _regimenDao.obtenerEliminados();
    _dep = await _departamentoDao.obtenerEliminados();
    _doc = await _docenteDao.obtenerEliminados();

    setState(() => _loading = false);
  }

  Future<void> _restaurarCategoria(Categoria c) async {
    await _categoriaDao.cambiarEstado(c.id!, "A");
    _cargarEliminados();
  }

  Future<void> _restaurarRegimen(Regimen r) async {
    await _regimenDao.cambiarEstado(r.id!, "A");
    _cargarEliminados();
  }

  Future<void> _restaurarDepartamento(Departamento d) async {
    await _departamentoDao.cambiarEstado(d.id!, "A");
    _cargarEliminados();
  }

  Future<void> _restaurarDocente(Docente d) async {
    await _docenteDao.cambiarEstado(d.id!, "A");
    _cargarEliminados();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Papelera"),
        backgroundColor: const Color(0xFFD32F2F),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _titulo("Categorías Eliminadas"),
                ..._cat.map(
                  (c) => _item(
                    title: c.nombre,
                    subtitle: "Código: ${c.codigo}",
                    onRestore: () => _restaurarCategoria(c),
                  ),
                ),
                _titulo("Regímenes Eliminados"),
                ..._reg.map(
                  (r) => _item(
                    title: r.nombre,
                    subtitle: "Código: ${r.codigo}",
                    onRestore: () => _restaurarRegimen(r),
                  ),
                ),
                _titulo("Departamentos Eliminados"),
                ..._dep.map(
                  (d) => _item(
                    title: d.nombre,
                    subtitle: "Código: ${d.codigo}",
                    onRestore: () => _restaurarDepartamento(d),
                  ),
                ),
                _titulo("Docentes Eliminados"),
                ..._doc.map(
                  (d) => _item(
                    title: d.nombre,
                    subtitle: "Código: ${d.codigo}",
                    onRestore: () => _restaurarDocente(d),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _titulo(String t) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(
        t,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Color(0xFFD32F2F),
        ),
      ),
    );
  }

  Widget _item({
    required String title,
    required String subtitle,
    required VoidCallback onRestore,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(title),
        subtitle: Text(subtitle),
        leading: const Icon(Icons.delete, color: Colors.red),
        trailing: IconButton(
          icon: const Icon(Icons.restore, color: Colors.green, size: 28),
          onPressed: onRestore,
        ),
      ),
    );
  }
}
