class Categoria {
  const Categoria({required this.id, required this.nombre, this.descripcion});

  final int id;
  final String nombre;
  final String? descripcion;

  /// Lee el JSON de la API: `{ "id": 1, "nombre": "...", "descripcion": "..." }`.
  factory Categoria.fromJson(Map<String, dynamic> json) => Categoria(
    id: json['id'] as int,
    nombre: json['nombre'] as String,
    descripcion: json['descripcion'] as String?,
  );
}
