import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/wine.dart';
import '../services/admin_order_service.dart';

class CreateOrderDialog extends StatefulWidget {
  final List<User> customers;
  final List<Wine> products;
  final VoidCallback onOrderCreated;

  const CreateOrderDialog({
    Key? key,
    required this.customers,
    required this.products,
    required this.onOrderCreated,
  }) : super(key: key);

  @override
  State<CreateOrderDialog> createState() => _CreateOrderDialogState();
}

class _CreateOrderDialogState extends State<CreateOrderDialog> {
  User? _selectedCustomer;
  final List<Map<String, dynamic>> _orderItems = [];
  final TextEditingController _notesController = TextEditingController();
  String _selectedStatus = 'pending';
  bool _isCreating = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _addProduct() {
    showDialog(
      context: context,
      builder: (context) => _AddProductDialog(
        products: widget.products,
        onProductAdded: (product, quantity) {
          setState(() {
            _orderItems.add({
              'wine_id': product.id,
              'wine_name': product.name,
              'price': product.price,
              'quantity': quantity,
              'total_price': product.price * quantity,
            });
          });
        },
      ),
    );
  }

  void _removeProduct(int index) {
    setState(() {
      _orderItems.removeAt(index);
    });
  }

  void _updateProductQuantity(int index, int newQuantity) {
    if (newQuantity > 0) {
      setState(() {
        final item = _orderItems[index];
        item['quantity'] = newQuantity;
        item['total_price'] = item['price'] * newQuantity;
      });
    }
  }

  double get _totalAmount {
    return _orderItems.fold(0.0, (sum, item) => sum + (item['total_price'] as double));
  }

  Future<void> _createOrder() async {
    if (_selectedCustomer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor selecciona un cliente')),
      );
      return;
    }

    if (_orderItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor agrega al menos un producto')),
      );
      return;
    }

    // Validar items
    final validation = AdminOrderService.validateOrderItems(_orderItems);
    if (!validation['isValid']) {
      final errors = validation['errors'] as List<String>;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Errores de validación:\n${errors.join('\n')}')),
      );
      return;
    }

    setState(() {
      _isCreating = true;
    });

    try {
      final result = await AdminOrderService.createOrder(
        customerId: _selectedCustomer!.id,
        items: _orderItems,
        totalAmount: _totalAmount,
        notes: _notesController.text.trim(),
        status: _selectedStatus,
      );

      if (result['error'] == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Orden creada exitosamente')),
        );
        widget.onOrderCreated();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${result['error']}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al crear la orden: $e')),
      );
    } finally {
      setState(() {
        _isCreating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Crear Nueva Orden',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            
            const Divider(),
            
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Selección de cliente
                    _buildCustomerSelection(),
                    
                    const SizedBox(height: 16),
                    
                    // Estado de la orden
                    _buildStatusSelection(),
                    
                    const SizedBox(height: 16),
                    
                    // Productos de la orden
                    _buildOrderItems(),
                    
                    const SizedBox(height: 16),
                    
                    // Notas
                    _buildNotesSection(),
                    
                    const SizedBox(height: 16),
                    
                    // Total
                    _buildTotalSection(),
                  ],
                ),
              ),
            ),
            
            const Divider(),
            
            // Botones de acción
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Cliente *',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<User>(
          value: _selectedCustomer,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            hintText: 'Selecciona un cliente',
          ),
          items: widget.customers.map((customer) {
            return DropdownMenuItem(
              value: customer,
              child: Text('${customer.firstName} ${customer.lastName} (${customer.email})'),
            );
          }).toList(),
          onChanged: (User? value) {
            setState(() {
              _selectedCustomer = value;
            });
          },
        ),
      ],
    );
  }

  Widget _buildStatusSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Estado de la orden',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedStatus,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          items: [
            'pending',
            'processing',
            'completed',
            'cancelled',
          ].map((status) => DropdownMenuItem(
            value: status,
            child: Text(_getStatusText(status)),
          )).toList(),
          onChanged: (String? value) {
            setState(() {
              _selectedStatus = value ?? _selectedStatus;
            });
          },
        ),
      ],
    );
  }

  Widget _buildOrderItems() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Productos de la orden *',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            ElevatedButton.icon(
              onPressed: _addProduct,
              icon: const Icon(Icons.add),
              label: const Text('Agregar producto'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[800],
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 8),
        
        if (_orderItems.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text(
                'No hay productos en la orden',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _orderItems.length,
            itemBuilder: (context, index) {
              final item = _orderItems[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(item['wine_name']),
                  subtitle: Text('\$${item['price']} c/u'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => _updateProductQuantity(index, item['quantity'] - 1),
                        icon: const Icon(Icons.remove),
                        iconSize: 20,
                      ),
                      Text(
                        '${item['quantity']}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: () => _updateProductQuantity(index, item['quantity'] + 1),
                        icon: const Icon(Icons.add),
                        iconSize: 20,
                      ),
                      IconButton(
                        onPressed: () => _removeProduct(index),
                        icon: const Icon(Icons.delete, color: Colors.red),
                        iconSize: 20,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildNotesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Notas (opcional)',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _notesController,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            hintText: 'Agregar notas sobre la orden...',
          ),
          maxLines: 3,
        ),
      ],
    );
  }

  Widget _buildTotalSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Total de la orden:',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '\$${_totalAmount.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.red[800],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: _isCreating ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: _isCreating ? null : _createOrder,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red[800],
            foregroundColor: Colors.white,
          ),
          child: _isCreating
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Crear Orden'),
        ),
      ],
    );
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pendiente';
      case 'processing':
        return 'En proceso';
      case 'completed':
        return 'Completada';
      case 'cancelled':
        return 'Cancelada';
      default:
        return status;
    }
  }
}

class _AddProductDialog extends StatefulWidget {
  final List<Wine> products;
  final Function(Wine product, int quantity) onProductAdded;

  const _AddProductDialog({
    required this.products,
    required this.onProductAdded,
  });

  @override
  State<_AddProductDialog> createState() => _AddProductDialogState();
}

class _AddProductDialogState extends State<_AddProductDialog> {
  Wine? _selectedProduct;
  int _quantity = 1;
  String _searchQuery = '';

  List<Wine> get _filteredProducts {
    if (_searchQuery.isEmpty) return widget.products;
    return widget.products.where((product) =>
      (product.name?.toLowerCase() ?? '').contains(_searchQuery.toLowerCase()) ||
      (product.winery?.toLowerCase() ?? '').contains(_searchQuery.toLowerCase())
    ).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.6,
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Agregar Producto',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            
            const Divider(),
            
            // Búsqueda
            TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Buscar productos...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Lista de productos
            Expanded(
              child: _filteredProducts.isEmpty
                  ? const Center(
                      child: Text('No se encontraron productos'),
                    )
                  : ListView.builder(
                      itemCount: _filteredProducts.length,
                      itemBuilder: (context, index) {
                        final product = _filteredProducts[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.red[100],
                            child: Text(
                              (product.name?.isNotEmpty == true ? product.name![0] : '?').toUpperCase(),
                              style: TextStyle(
                                color: Colors.red[800],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(product.name ?? 'Sin nombre'),
                          subtitle: Text('${product.winery ?? 'Sin bodega'} - \$${product.price}'),
                          trailing: ElevatedButton(
                            onPressed: () {
                              _selectedProduct = product;
                              _showQuantityDialog();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red[800],
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Agregar'),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showQuantityDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Cantidad de ${_selectedProduct!.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () {
                    if (_quantity > 1) {
                      setState(() {
                        _quantity--;
                      });
                    }
                  },
                  icon: const Icon(Icons.remove),
                ),
                Text(
                  '$_quantity',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _quantity++;
                    });
                  },
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Total: \$${(_selectedProduct!.price * _quantity).toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
              widget.onProductAdded(_selectedProduct!, _quantity);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[800],
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }
} 