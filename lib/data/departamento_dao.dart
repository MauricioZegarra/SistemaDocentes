import 'package:sqflite/sqflite.dart';
import '../db/app_database.dart';
import '../models/departamento.dart';

class DepartamentoDao {
  Future<Database> get _db async => await AppDatabase.instance.database;

  Future<int> insertarDepartamento(Departamento dpto) async {
    final db = await _db;
    final nuevo = Departamento(
      codigo: dpto.codigo,
      nombre: dpto.nombre,
      estado: 'A',
    );
    return await db.insert('departamentos', nuevo.toMap());
  }

  Future<int> actualizarDepartamento(Departamento dpto) async {
    final db = await _db;
    return await db.update(
      'departamentos',
      dpto.toMap(),
      where: 'id = ?',
      whereArgs: [dpto.id],
    );
  }

  Future<int> eliminarLogico(int id) async {
    final db = await _db;
    return await db.update(
      'departamentos',
      {'estado': '*'},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> cambiarEstado(int id, String nuevoEstado) async {
    final db = await _db;
    return await db.update(
      'departamentos',
      {'estado': nuevoEstado},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Departamento>> obtenerDepartamentos({String filtro = ''}) async {
    final db = await _db;

    String where = "estado != '*'";
    List<String> whereArgs = [];

    if (filtro.isNotEmpty) {
      where += " AND (codigo LIKE ? OR nombre LIKE ?)";
      whereArgs = ['%$filtro%', '%$filtro%'];
    }

    final result = await db.query(
      'departamentos',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'nombre COLLATE NOCASE',
    );

    return result.map((e) => Departamento.fromMap(e)).toList();
  }

  Future<Departamento?> obtenerPorId(int id) async {
    final db = await _db;
    final result = await db.query(
      'departamentos',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isNotEmpty) return Departamento.fromMap(result.first);
    return null;
  }

  Future<List<Departamento>> obtenerActivos({String filtro = ''}) async {
    final db = await _db;

    String where = "estado = 'A'";
    List<String> args = [];

    if (filtro.isNotEmpty) {
      where += " AND (codigo LIKE ? OR nombre LIKE ?)";
      args = ['%$filtro%', '%$filtro%'];
    }

    final result = await db.query(
      'departamentos',
      where: where,
      whereArgs: args,
      orderBy: 'nombre COLLATE NOCASE',
    );

    return result.map((e) => Departamento.fromMap(e)).toList();
  }

  Future<List<Departamento>> obtenerEliminados() async {
    final db = await _db;
    final result = await db.query(
      'departamentos',
      where: "estado = '*'",
      orderBy: 'nombre COLLATE NOCASE',
    );

    return result.map((e) => Departamento.fromMap(e)).toList();
  }
}
