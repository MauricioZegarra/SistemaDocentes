class Categoria {
  int? id;
  String codigo;
  String nombre;
  String estado;

  Categoria({
    this.id,
    required this.codigo,
    required this.nombre,
    required this.estado,
  });

  factory Categoria.fromMap(Map<String, dynamic> json) => Categoria(
    id: json['id'] as int?,
    codigo: json['codigo'] as String,
    nombre: json['nombre'] as String,
    estado: json['estado'] as String,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'codigo': codigo,
    'nombre': nombre,
    'estado': estado,
  };
}
