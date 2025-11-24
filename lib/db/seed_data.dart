import 'package:sqflite/sqflite.dart';

class SeedData {
  static Future<void> run(Database db) async {
    // ===========================================================
    // CATEGORÍA DE DOCENTE (PDF)
    // ===========================================================
    final categorias = [
      ['CAT01', 'Ordinario'],
      ['CAT02', 'Extraordinario'],
      ['CAT03', 'Contratado'],
    ];

    for (var c in categorias) {
      await db.insert('categorias', {
        'codigo': c[0],
        'nombre': c[1],
        'estado': 'A',
      });
    }

    // ===========================================================
    // RÉGIMEN DE DOCENTE (PDF)
    // ===========================================================
    final regimenes = [
      ['REG01', 'Principal'],
      ['REG02', 'Asociado'],
      ['REG03', 'Auxiliar'],
    ];

    for (var r in regimenes) {
      await db.insert('regimen', {
        'codigo': r[0],
        'nombre': r[1],
        'estado': 'A',
      });
    }

    // ===========================================================
    // DEPARTAMENTOS ACADÉMICOS (PDF)
    // ===========================================================
    final departamentos = [
      ['DEP01', 'Ingeniería Industrial'],
      ['DEP02', 'Ingeniería de Sistemas e Informática'],
      ['DEP03', 'Educación'],
      ['DEP04', 'Ingeniería Electrónica'],
      ['DEP05', 'Ingeniería Mecánica'],
      ['DEP06', 'Ingeniería Mecatrónica'],
      ['DEP07', 'Adminstración'],
      ['DEP08', 'Contabilidad'],
      ['DEP09', 'Arquitectura'],
      ['DEP10', 'Ingeniería Civil'],
      ['DEP11', 'Ingeniería de Minas'],
      ['DEP12', 'Química'],
      ['DEP13', 'Física'],
      ['DEP14', 'Matemática'],
      ['DEP15', 'Biología'],
    ];

    for (var d in departamentos) {
      await db.insert('departamentos', {
        'codigo': d[0],
        'nombre': d[1],
        'estado': 'A',
      });
    }

    // ===========================================================
    // DOCENTES — 150 REGISTROS DINÁMICOS Y VALIDOS
    // ===========================================================
    final nombresBase = [
      "Juan Pérez",
      "María López",
      "Carlos Gómez",
      "Ana Torres",
      "Luis Ramírez",
      "Sofía Medina",
      "José Salazar",
      "Carmen Aguilar",
      "Miguel Castillo",
      "Patricia Ramos",
      "Jorge Rivas",
      "Daniela Torres",
      "Ricardo Cáceres",
      "Lucía Valdez",
      "Pedro Sandoval",
      "Elena Farfán",
      "Oscar Vilca",
      "Yolanda Torres",
      "Víctor Quispe",
      "Celia Vargas",
    ];

    int contador = 1;

    for (var nombre in nombresBase) {
      for (int i = 0; i < 7; i++) {
        await db.insert('docentes', {
          'codigo': 'DOC${contador.toString().padLeft(3, '0')}',
          'nombre': '$nombre $i',

          // Categoría SOLO según PDF
          'categoriaCodigo': categorias[i % categorias.length][0],

          // Régimen SOLO según PDF
          'regimenCodigo': regimenes[i % regimenes.length][0],

          // Departamento real
          'departamentoCodigo': departamentos[i % departamentos.length][0],

          'estado': 'A',
        });

        contador++;
      }
    }
  }
}
