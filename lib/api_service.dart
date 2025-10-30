import 'dart:convert';
import 'package:http/http.dart' as http;
import 'product.dart';

const String API_BASE_URL = 'http://miapiunach.somee.com';

class ApiService {
  Future<List<Producto>> getProductos() async {
    final url = Uri.parse('$API_BASE_URL/api/Productos');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        return jsonList.map((json) => Producto.fromJson(json)).toList();
      } else {
        throw Exception('Error al cargar productos. Código: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Fallo al conectar con la API: $e');
    }
  }

  Future<bool> createProducto(Producto producto) async {
    final url = Uri.parse('$API_BASE_URL/api/Productos');
    final jsonBody = jsonEncode(producto.toJson());

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonBody,
      );
      // Acepta 200 (OK) o 201 (Created) para la creación exitosa.
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateProducto(Producto producto) async {
    final url = Uri.parse('$API_BASE_URL/api/Productos/${producto.id}');
    final jsonBody = jsonEncode(producto.toJson());

    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonBody,
      );
      // El PUT debe devolver 200 según la documentación de la API.
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteProducto(String id) async {
    final url = Uri.parse('$API_BASE_URL/api/Productos/$id');

    try {
      final response = await http.delete(url);
      // El DELETE debe devolver 200 según la documentación de la API.
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}