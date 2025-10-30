import 'package:flutter/material.dart';
import 'product.dart';
import 'api_service.dart';
import 'product_form_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late Future<List<Producto>> _productosFuture;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _productosFuture = _apiService.getProductos();
  }

  void _refreshProductsList() {
    setState(() {
      _productosFuture = _apiService.getProductos();
    });
  }

  void _navigateToAddProduct() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProductFormScreen(
          isEditing: false, 
          product: null,
        ),
      ),
    );

    if (result == true) {
      _refreshProductsList();
    }
  }

  void _navigateToEditProduct(Producto producto) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductFormScreen(
          isEditing: true,
          product: producto,
        ),
      ),
    );

    if (result == true) {
      _refreshProductsList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario de Productos'),
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshProductsList,
          ),
        ],
      ),
      body: FutureBuilder<List<Producto>>(
        future: _productosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay productos registrados.'));
          } else {
            final productos = snapshot.data!;
            return ListView.builder(
              itemCount: productos.length,
              itemBuilder: (context, index) {
                final producto = productos[index];
                return ListTile(
                  title: Text(producto.nombre, 
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Existencia: ${producto.existencia} | Precio: \$${producto.precio.toStringAsFixed(2)}'),
                  trailing: const Icon(Icons.edit),
                  onTap: () => _navigateToEditProduct(producto),
                );
              },
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddProduct,
        child: const Icon(Icons.add),
      ),
    );
  }
}