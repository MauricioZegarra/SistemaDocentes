import 'package:flutter/material.dart';
import '../../data/categoria_dao.dart';
import '../../models/categoria.dart';
import '../../theme/app_theme.dart';

class CategoriaFormScreen extends StatefulWidget {
  final Categoria? categoria;

  const CategoriaFormScreen({super.key, this.categoria});

  @override
  State<CategoriaFormScreen> createState() => _CategoriaFormScreenState();
}

class _CategoriaFormScreenState extends State<CategoriaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codigoCtrl = TextEditingController();
  final _nombreCtrl = TextEditingController();
  final CategoriaDao _dao = CategoriaDao();

  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    if (widget.categoria != null) {
      _codigoCtrl.text = widget.categoria!.codigo;
      _nombreCtrl.text = widget.categoria!.nombre;
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);

    final c = Categoria(
      id: widget.categoria?.id,
      codigo: _codigoCtrl.text.trim(),
      nombre: _nombreCtrl.text.trim(),
      estado: widget.categoria?.estado ?? 'A',
    );

    if (widget.categoria == null) {
      await _dao.insertarCategoria(c);
    } else {
      await _dao.actualizarCategoria(c);
    }

    setState(() => _guardando = false);
    Navigator.pop(context, true);
  }

  void _cancelar() => Navigator.pop(context, false);

  @override
  Widget build(BuildContext context) {
    final esEditar = widget.categoria != null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColores.primario,
        title: Text(esEditar ? "Modificar Categoría" : "Nueva Categoría"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _codigoCtrl,
                decoration: const InputDecoration(
                  labelText: "Código",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? "Ingrese el código" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nombreCtrl,
                decoration: const InputDecoration(
                  labelText: "Nombre de la categoría",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? "Ingrese el nombre" : null,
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
                        backgroundColor: AppColores.primario,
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
    );
  }
}
