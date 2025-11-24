import 'package:flutter/material.dart';
import '../../data/regimen_dao.dart';
import '../../models/regimen.dart';

class RegimenFormScreen extends StatefulWidget {
  final Regimen? regimen;

  const RegimenFormScreen({super.key, this.regimen});

  @override
  State<RegimenFormScreen> createState() => _RegimenFormScreenState();
}

class _RegimenFormScreenState extends State<RegimenFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _codigoController = TextEditingController();
  final _nombreController = TextEditingController();

  final RegimenDao _dao = RegimenDao();

  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    if (widget.regimen != null) {
      _codigoController.text = widget.regimen!.codigo;
      _nombreController.text = widget.regimen!.nombre;
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    if (widget.regimen == null) {
      await _dao.insertar(
        Regimen(
          codigo: _codigoController.text.trim(),
          nombre: _nombreController.text.trim(),
          estado: 'A',
        ),
      );
    } else {
      await _dao.actualizar(
        Regimen(
          id: widget.regimen!.id,
          codigo: _codigoController.text.trim(),
          nombre: _nombreController.text.trim(),
          estado: widget.regimen!.estado,
        ),
      );
    }

    Navigator.pop(context, true);
  }

  void _cancelar() => Navigator.pop(context, false);

  @override
  Widget build(BuildContext context) {
    final esEditar = widget.regimen != null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A6DFF),
        title: Text(esEditar ? "Modificar Régimen" : "Nuevo Régimen"),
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
                validator: (v) =>
                    v!.isEmpty ? "Ingrese un código de régimen" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: "Nombre del régimen",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v!.isEmpty ? "Ingrese un nombre de régimen" : null,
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
    );
  }
}
