import 'package:flutter/material.dart';
import '../../data/docente_dao.dart';
import '../../models/docente.dart';
import '../../models/categoria.dart';
import '../../models/regimen.dart';
import '../../models/departamento.dart';

import '../seleccion/seleccionar_categoria_screen.dart';
import '../seleccion/seleccionar_regimen_screen.dart';
import '../seleccion/seleccionar_departamento_screen.dart';

class DocenteFormScreen extends StatefulWidget {
  final Docente? docente;

  const DocenteFormScreen({super.key, this.docente});

  @override
  State<DocenteFormScreen> createState() => _DocenteFormScreenState();
}

class _DocenteFormScreenState extends State<DocenteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codigoCtrl = TextEditingController();
  final _nombreCtrl = TextEditingController();

  final DocenteDao _dao = DocenteDao();

  Categoria? _categoriaSel;
  Regimen? _regimenSel;
  Departamento? _departamentoSel;

  bool _guardando = false;

  @override
  void initState() {
    super.initState();

    if (widget.docente != null) {
      _codigoCtrl.text = widget.docente!.codigo;
      _nombreCtrl.text = widget.docente!.nombre;
      // Por ahora solo usamos los códigos para mantener compatibilidad.
      // Los nombres completos se seleccionan de nuevo desde las pantallas de selección.
    }
  }

  @override
  void dispose() {
    _codigoCtrl.dispose();
    _nombreCtrl.dispose();
    super.dispose();
  }

  // =====================================
  // SELECCIONES
  // =====================================

  Future<void> _seleccionarCategoria() async {
    final result = await Navigator.push<Categoria>(
      context,
      MaterialPageRoute(builder: (_) => const SeleccionarCategoriaScreen()),
    );
    if (result != null) {
      setState(() {
        _categoriaSel = result;
      });
    }
  }

  Future<void> _seleccionarRegimen() async {
    final result = await Navigator.push<Regimen>(
      context,
      MaterialPageRoute(builder: (_) => const SeleccionarRegimenScreen()),
    );
    if (result != null) {
      setState(() {
        _regimenSel = result;
      });
    }
  }

  Future<void> _seleccionarDepartamento() async {
    final result = await Navigator.push<Departamento>(
      context,
      MaterialPageRoute(builder: (_) => const SeleccionarDepartamentoScreen()),
    );
    if (result != null) {
      setState(() {
        _departamentoSel = result;
      });
    }
  }

  // =====================================
  // GUARDAR / CANCELAR
  // =====================================

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    if (_categoriaSel == null ||
        _regimenSel == null ||
        _departamentoSel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Seleccione categoría, régimen y departamento'),
        ),
      );
      return;
    }

    setState(() => _guardando = true);

    final docenteNuevo = Docente(
      id: widget.docente?.id,
      codigo: _codigoCtrl.text.trim(),
      nombre: _nombreCtrl.text.trim(),
      categoriaCodigo: _categoriaSel!.codigo,
      regimenCodigo: _regimenSel!.codigo,
      departamentoCodigo: _departamentoSel!.codigo,
      estado: widget.docente?.estado ?? 'A',
    );

    try {
      if (widget.docente == null) {
        await _dao.insertarDocente(docenteNuevo);
      } else {
        await _dao.actualizarDocente(docenteNuevo);
      }

      Navigator.pop(context, true);
    } catch (e) {
      debugPrint("Error al guardar docente: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ocurrió un error al guardar')),
      );
    } finally {
      if (mounted) {
        setState(() => _guardando = false);
      }
    }
  }

  void _cancelar() {
    Navigator.pop(context, false);
  }

  String _textoCategoria() {
    if (_categoriaSel != null) {
      return "${_categoriaSel!.codigo} - ${_categoriaSel!.nombre}";
    }
    return "Seleccionar Categoría";
  }

  String _textoRegimen() {
    if (_regimenSel != null) {
      return "${_regimenSel!.codigo} - ${_regimenSel!.nombre}";
    }
    return "Seleccionar Régimen";
  }

  String _textoDepartamento() {
    if (_departamentoSel != null) {
      return "${_departamentoSel!.codigo} - ${_departamentoSel!.nombre}";
    }
    return "Seleccionar Departamento";
  }

  // =====================================
  // UI
  // =====================================

  @override
  Widget build(BuildContext context) {
    final esEditar = widget.docente != null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(esEditar ? "Modificar Docente" : "Nuevo Docente"),
        backgroundColor: const Color(0xFF0A6DFF),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _codigoCtrl,
                  decoration: const InputDecoration(
                    labelText: "Código",
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v == null || v.isEmpty
                      ? "Ingrese código del docente"
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nombreCtrl,
                  decoration: const InputDecoration(
                    labelText: "Nombre del docente",
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v == null || v.isEmpty
                      ? "Ingrese nombre del docente"
                      : null,
                ),
                const SizedBox(height: 16),

                // Botones de selección
                _buildSelectorButton(
                  texto: _textoCategoria(),
                  onTap: _guardando ? () {} : _seleccionarCategoria,
                ),
                const SizedBox(height: 10),
                _buildSelectorButton(
                  texto: _textoRegimen(),
                  onTap: _guardando ? () {} : _seleccionarRegimen,
                ),
                const SizedBox(height: 10),
                _buildSelectorButton(
                  texto: _textoDepartamento(),
                  onTap: _guardando ? () {} : _seleccionarDepartamento,
                ),

                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _guardando ? null : _cancelar,
                        child: const Text("Cancelar"),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0A6DFF),
                        ),
                        onPressed: _guardando ? null : _guardar,
                        child: Text(_guardando ? "Guardando..." : "Guardar"),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectorButton({
    required String texto,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onTap,
        child: Align(alignment: Alignment.centerLeft, child: Text(texto)),
      ),
    );
  }
}
