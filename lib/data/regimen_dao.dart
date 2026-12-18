import 'package:sqflite/sqflite.dart';
import '../db/app_database.dart';
import '../models/regimen.dart';

class RegimenDao {
  Future<Database> get _db async => await AppDatabase.instance.database;

  Future<int> insertar(Regimen r) async {
    final db = await _db;
    final nuevo = Regimen(codigo: r.codigo, nombre: r.nombre, estado: 'A');
    return await db.insert('regimen', nuevo.toMap());
  }

  Future<int> actualizar(Regimen r) async {
    final db = await _db;
    return await db.update(
      'regimen',
      r.toMap(),
      where: 'id = ?',
      whereArgs: [r.id],
    );
  }

  Future<int> eliminarLogico(int id) async {
    final db = await _db;
    return await db.update(
      'regimen',
      {'estado': '*'},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> cambiarEstado(int id, String nuevo) async {
    final db = await _db;
    return await db.update(
      'regimen',
      {'estado': nuevo},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Regimen>> obtener({String filtro = ''}) async {
    final db = await _db;

    String where = "estado != '*'";
    List<String> args = [];

    if (filtro.isNotEmpty) {
      where += " AND (codigo LIKE ? OR nombre LIKE ?)";
      args = ['%$filtro%', '%$filtro%'];
    }

    final result = await db.query(
      'regimen',
      where: where,
      whereArgs: args,
      orderBy: 'nombre COLLATE NOCASE',
    );

    return result.map((e) => Regimen.fromMap(e)).toList();
  }

  Future<Regimen?> obtenerPorId(int id) async {
    final db = await _db;
    final result = await db.query('regimen', where: 'id = ?', whereArgs: [id]);
    if (result.isNotEmpty) return Regimen.fromMap(result.first);
    return null;
  }

  Future<List<Regimen>> obtenerActivos({String filtro = ''}) async {
    final db = await _db;
    String where = "estado = 'A'";
    List<String> args = [];

    if (filtro.isNotEmpty) {
      where += " AND (codigo LIKE ? OR nombre LIKE ?)";
      args = ['%$filtro%', '%$filtro%'];
    }

    final result = await db.query(
      'regimen',
      where: where,
      whereArgs: args,
      orderBy: 'nombre COLLATE NOCASE',
    );

    return result.map((e) => Regimen.fromMap(e)).toList();
  }

  Future<List<Regimen>> obtenerEliminados() async {
    final db = await _db;
    final result = await db.query(
      'regimen',
      where: "estado = '*'",
      orderBy: 'nombre COLLATE NOCASE',
    );
    return result.map((e) => Regimen.fromMap(e)).toList();
  }
}
