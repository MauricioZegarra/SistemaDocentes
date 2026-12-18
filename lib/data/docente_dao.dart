import 'package:sqflite/sqflite.dart';
import '../db/app_database.dart';
import '../models/docente.dart';

class DocenteDao {
  Future<Database> get _db async => await AppDatabase.instance.database;

  // Adición: estado por defecto A
  Future<int> insertarDocente(Docente docente) async {
    final db = await _db;
    final nuevo = Docente(
      codigo: docente.codigo,
      nombre: docente.nombre,
      categoriaCodigo: docente.categoriaCodigo,
      regimenCodigo: docente.regimenCodigo,
      departamentoCodigo: docente.departamentoCodigo,
      estado: 'A',
    );
    return await db.insert('docentes', nuevo.toMap());
  }

  // Modificación
  Future<int> actualizarDocente(Docente docente) async {
    final db = await _db;
    return await db.update(
      'docentes',
      docente.toMap(),
      where: 'id = ?',
      whereArgs: [docente.id],
    );
  }

  // Eliminación lógica: estado = '*'
  Future<int> eliminarLogico(int id) async {
    final db = await _db;
    return await db.update(
      'docentes',
      {'estado': '*'},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Cambiar estado A <-> I
  Future<int> cambiarEstado(int id, String nuevoEstado) async {
    final db = await _db;
    return await db.update(
      'docentes',
      {'estado': nuevoEstado},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Listar docentes (no eliminados) con filtro opcional
  Future<List<Docente>> obtenerDocentes({String filtro = ''}) async {
    final db = await _db;

    String where = "estado != '*'";
    List<String> args = [];

    if (filtro.isNotEmpty) {
      where += " AND (codigo LIKE ? OR nombre LIKE ?)";
      args = ['%$filtro%', '%$filtro%'];
    }

    final result = await db.query(
      'docentes',
      where: where,
      whereArgs: args,
      orderBy: 'nombre COLLATE NOCASE', // orden por nombre
    );

    return result.map((e) => Docente.fromMap(e)).toList();
  }

  Future<Docente?> obtenerPorId(int id) async {
    final db = await _db;
    final result = await db.query('docentes', where: 'id = ?', whereArgs: [id]);
    if (result.isNotEmpty) return Docente.fromMap(result.first);
    return null;
  }

  Future<List<Docente>> obtenerEliminados() async {
    final db = await _db;
    final result = await db.query(
      'docentes',
      where: "estado = '*'",
      orderBy: 'nombre COLLATE NOCASE',
    );

    return result.map((e) => Docente.fromMap(e)).toList();
  }
}
