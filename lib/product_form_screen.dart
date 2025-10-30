import 'package:flutter/material.dart';
import 'product.dart';
import 'api_service.dart';

class ProductFormScreen extends StatefulWidget {
  final Producto? product;
  final bool isEditing;

  const ProductFormScreen({
    super.key,
    this.product,
    required this.isEditing,
  });

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();

  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _precioController = TextEditingController();
  final TextEditingController _existenciaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.isEditing && widget.product != null) {
      _nombreController.text = widget.product!.nombre;
      _precioController.text = widget.product!.precio.toString();
      _existenciaController.text = widget.product!.existencia.toString();
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _precioController.dispose();
    _existenciaController.dispose();
    super.dispose();
  }

  void _saveProduct() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final String id = widget.isEditing ? widget.product!.id : '';
    final String fechaRegistro = widget.isEditing ? widget.product!.fechaRegistro : '';

    final Producto productToSave = Producto(
      id: id, 
      nombre: _nombreController.text,
      precio: double.tryParse(_precioController.text) ?? 0.0,
      existencia: int.tryParse(_existenciaController.text) ?? 0,
      fechaRegistro: fechaRegistro, 
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(widget.isEditing ? 'Actualizando producto...' : 'Guardando producto...')),
    );

    bool success;
    if (widget.isEditing) {
      success = await _apiService.updateProducto(productToSave);
    } else {
      success = await _apiService.createProducto(productToSave);
    }

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.isEditing ? 'Producto actualizado con éxito!' : 'Producto creado con éxito!'), backgroundColor: Colors.green),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.isEditing ? 'Error al actualizar el producto.' : 'Error al crear el producto.'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _deleteProduct() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmar Eliminación'),
          content: Text('¿Está seguro de que desea eliminar ${widget.product!.nombre}?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Eliminando producto...')),
      );

      final success = await _apiService.deleteProducto(widget.product!.id);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Producto eliminado con éxito!'), backgroundColor: Colors.green),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al eliminar el producto.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Editar Producto' : 'Crear Nuevo Producto'),
        backgroundColor: Colors.blueAccent,
        // La opción de eliminar aparece solo cuando se está editando
        actions: widget.isEditing
            ? <Widget>[
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.white),
                  onPressed: _deleteProduct,
                )
              ]
            : null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(labelText: 'Nombre del Producto'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, ingrese el nombre.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _precioController,
                decoration: const InputDecoration(labelText: 'Precio'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (double.tryParse(value ?? '') == null) {
                    return 'Ingrese un precio válido.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _existenciaController,
                decoration: const InputDecoration(labelText: 'Existencia'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (int.tryParse(value ?? '') == null) {
                    return 'Ingrese un número entero para la existencia.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: _saveProduct,
                icon: const Icon(Icons.save),
                label: Text(widget.isEditing ? 'Guardar Cambios' : 'Guardar Producto Nuevo'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}