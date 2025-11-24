import 'package:flutter/material.dart';
import '../../data/departamento_dao.dart';
import '../../models/departamento.dart';

class DepartamentoFormScreen extends StatefulWidget {
  final Departamento? departamento;

  const DepartamentoFormScreen({super.key, this.departamento});

  @override
  State<DepartamentoFormScreen> createState() => _DepartamentoFormScreenState();
}

class _DepartamentoFormScreenState extends State<DepartamentoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codigoController = TextEditingController();
  final _nombreController = TextEditingController();
  final DepartamentoDao _dao = DepartamentoDao();

  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    if (widget.departamento != null) {
      _codigoController.text = widget.departamento!.codigo;
      _nombreController.text = widget.departamento!.nombre;
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    if (widget.departamento == null) {
      await _dao.insertarDepartamento(
        Departamento(
          codigo: _codigoController.text.trim(),
          nombre: _nombreController.text.trim(),
          estado: 'A',
        ),
      );
    } else {
      await _dao.actualizarDepartamento(
        Departamento(
          id: widget.departamento!.id,
          codigo: _codigoController.text.trim(),
          nombre: _nombreController.text.trim(),
          estado: widget.departamento!.estado,
        ),
      );
    }

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final esEditar = widget.departamento != null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A6DFF),
        title: Text(esEditar ? "Modificar Departamento" : "Nuevo Departamento"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _codigoController,
                decoration: const InputDecoration(
                  labelText: "Código",
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? "Ingrese un código" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: "Nombre del departamento",
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? "Ingrese un nombre" : null,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text("Cancelar"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0A6DFF),
                      ),
                      onPressed: _guardar,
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
