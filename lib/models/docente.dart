class Docente {
  int? id;
  String codigo;
  String nombre;
  String categoriaCodigo;
  String regimenCodigo;
  String departamentoCodigo;
  String estado; // A, I, *

  Docente({
    this.id,
    required this.codigo,
    required this.nombre,
    required this.categoriaCodigo,
    required this.regimenCodigo,
    required this.departamentoCodigo,
    required this.estado,
  });

  factory Docente.fromMap(Map<String, dynamic> json) => Docente(
    id: json['id'] as int?,
    codigo: json['codigo'] as String,
    nombre: json['nombre'] as String,
    categoriaCodigo: json['categoriaCodigo'] as String,
    regimenCodigo: json['regimenCodigo'] as String,
    departamentoCodigo: json['departamentoCodigo'] as String,
    estado: json['estado'] as String,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'codigo': codigo,
    'nombre': nombre,
    'categoriaCodigo': categoriaCodigo,
    'regimenCodigo': regimenCodigo,
    'departamentoCodigo': departamentoCodigo,
    'estado': estado,
  };
}
