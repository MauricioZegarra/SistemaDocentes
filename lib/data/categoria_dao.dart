import 'package:sqflite/sqflite.dart';
import '../db/app_database.dart';
import '../models/categoria.dart';

class CategoriaDao {
  Future<Database> get _db async => await AppDatabase.instance.database;

  // Insertar nueva categoría
  Future<int> insertarCategoria(Categoria categoria) async {
    final db = await _db;
    final nueva = Categoria(
      codigo: categoria.codigo,
      nombre: categoria.nombre,
      estado: 'A', // default
    );
    return await db.insert('categorias', nueva.toMap());
  }

  // Actualizar categoría
  Future<int> actualizarCategoria(Categoria categoria) async {
    final db = await _db;
    return await db.update(
      'categorias',
      categoria.toMap(),
      where: 'id = ?',
      whereArgs: [categoria.id],
    );
  }

  // Eliminar lógico
  Future<int> eliminarLogico(int id) async {
    final db = await _db;
    return await db.update(
      'categorias',
      {'estado': '*'},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Cambiar A <-> I
  Future<int> cambiarEstado(int id, String nuevoEstado) async {
    final db = await _db;
    return await db.update(
      'categorias',
      {'estado': nuevoEstado},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // =====================================================
  // LISTAR TODAS (excepto eliminadas)
  // =====================================================
  Future<List<Categoria>> obtenerCategorias({String filtro = ''}) async {
    final db = await _db;

    String where = "estado != '*'";
    List<String> args = [];

    if (filtro.isNotEmpty) {
      where += " AND (codigo LIKE ? OR nombre LIKE ?)";
      args = ['%$filtro%', '%$filtro%'];
    }

    final result = await db.query(
      'categorias',
      where: where,
      whereArgs: args,
      orderBy: 'nombre COLLATE NOCASE',
    );

    return result.map((e) => Categoria.fromMap(e)).toList();
  }

  // =====================================================
  // LISTAR SOLO ACTIVAS (para selección en Docentes)
  // =====================================================
  Future<List<Categoria>> obtenerActivas({String filtro = ''}) async {
    final db = await _db;

    String where = "estado = 'A'";
    List<String> args = [];

    if (filtro.isNotEmpty) {
      where += " AND (codigo LIKE ? OR nombre LIKE ?)";
      args = ['%$filtro%', '%$filtro%'];
    }

    final result = await db.query(
      'categorias',
      where: where,
      whereArgs: args,
      orderBy: 'nombre COLLATE NOCASE',
    );

    return result.map((e) => Categoria.fromMap(e)).toList();
  }

  // Obtener por ID
  Future<Categoria?> obtenerPorId(int id) async {
    final db = await _db;

    final result = await db.query(
      'categorias',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (result.isNotEmpty) {
      return Categoria.fromMap(result.first);
    }

    return null;
  }

  Future<List<Categoria>> obtenerEliminados() async {
    final db = await _db;
    final result = await db.query(
      'categorias',
      where: "estado = '*'",
      orderBy: 'nombre COLLATE NOCASE',
    );
    return result.map((e) => Categoria.fromMap(e)).toList();
  }
}
