import 'package:http/http.dart' as http;
import 'product.dart';

class Producto {
  final String id;
  final String nombre;
  final double precio;
  final int existencia;
  final String fechaRegistro;

  Producto({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.existencia,
    required this.fechaRegistro,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    final precioValue = json['precio'];
    double parsedPrecio = 0.0;
    if (precioValue is num) {
      parsedPrecio = precioValue.toDouble();
    } else if (precioValue is String) {
      parsedPrecio = double.tryParse(precioValue) ?? 0.0;
    }

    return Producto(
      id: json['id'] as String? ?? '',
      nombre: json['nombre'] as String? ?? 'Sin Nombre',
      precio: parsedPrecio,
      existencia: json['existencia'] as int? ?? 0,
      fechaRegistro: json['fechaRegistro'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    // Para POST (Creación): Solo envía campos de datos puros.
    if (id.isEmpty) {
      return {
        'nombre': nombre,
        'precio': precio,
        'existencia': existencia,
      };
    } 
    // Para PUT (Edición): Envía el ID y los campos actualizables, excluyendo la fechaRegistro.
    else {
      return {
        'id': id, 
        'nombre': nombre,
        'precio': precio,
        'existencia': existencia,
      };
    }
  }
}