import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/product_management_service.dart';

class StockAdjustmentDialog extends StatefulWidget {
  final Map<String, dynamic> product;
  final Function()? onStockUpdated;

  const StockAdjustmentDialog({
    Key? key,
    required this.product,
    this.onStockUpdated,
  }) : super(key: key);

  @override
  State<StockAdjustmentDialog> createState() => _StockAdjustmentDialogState();
}

class _StockAdjustmentDialogState extends State<StockAdjustmentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _notesController = TextEditingController();
  
  String _selectedReason = 'sale';
  bool _isLoading = false;
  String? _errorMessage;

  // Razones predefinidas para ajustes de stock
  static const Map<String, String> _stockReasons = {
    'sale': 'Venta',
    'purchase': 'Compra/Reposición',
    'loss': 'Pérdida/Daño',
    'adjustment': 'Ajuste de Inventario',
    'return': 'Devolución',
    'transfer': 'Transferencia',
    'other': 'Otro',
  };

  @override
  void initState() {
    super.initState();
    // Pre-llenar con stock actual
    _quantityController.text = '0';
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitAdjustment() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final quantity = int.parse(_quantityController.text);
      final reason = _stockReasons[_selectedReason] ?? _selectedReason;
      
      final result = await ProductManagementService.adjustStock(
        productId: widget.product['id'],
        quantity: quantity,
        reason: reason,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
      );

      if (mounted) {
        Navigator.of(context).pop(result);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              quantity > 0 
                ? 'Stock aumentado en $quantity unidades'
                : 'Stock reducido en ${quantity.abs()} unidades',
            ),
            backgroundColor: Colors.green,
          ),
        );

        // Callback para refrescar la lista
        widget.onStockUpdated?.call();
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error ajustando stock: $e';
        _isLoading = false;
      });
    }
  }

  String _getCurrentStockText() {
    final currentStock = widget.product['stock'] ?? 0;
    return 'Stock actual: $currentStock unidades';
  }

  String _getNewStockText() {
    try {
      final currentStock = widget.product['stock'] ?? 0;
      final adjustment = int.parse(_quantityController.text);
      final newStock = currentStock + adjustment;
      return 'Nuevo stock: $newStock unidades';
    } catch (e) {
      return 'Nuevo stock: --';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 500,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  const Icon(Icons.inventory, color: Color(0xFF8B0000), size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Ajustar Stock',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          widget.product['name'] ?? 'Producto',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Información del producto
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getCurrentStockText(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Categoría: ${widget.product['category'] ?? 'N/A'}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      Text(
                        'Precio: \$${(widget.product['price'] ?? 0).toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Formulario de ajuste
              Row(
                children: [
                  // Cantidad
                  Expanded(
                    child: TextFormField(
                      controller: _quantityController,
                      decoration: const InputDecoration(
                        labelText: 'Cantidad a ajustar',
                        hintText: 'Ej: +5 o -3',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.add_circle_outline),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^[+-]?\d*')),
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Ingresa una cantidad';
                        }
                        if (value == '0' || value == '+0' || value == '-0') {
                          return 'La cantidad no puede ser 0';
                        }
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {}); // Para actualizar el preview
                      },
                    ),
                  ),
                  
                  const SizedBox(width: 16),
                  
                  // Razón
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedReason,
                      decoration: const InputDecoration(
                        labelText: 'Razón del ajuste',
                        border: OutlineInputBorder(),
                      ),
                      items: _stockReasons.entries.map((entry) {
                        return DropdownMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedReason = value!;
                        });
                      },
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Preview del nuevo stock
              if (_quantityController.text.isNotEmpty && _quantityController.text != '0')
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: Colors.blue, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        _getNewStockText(),
                        style: const TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              
              const SizedBox(height: 16),
              
              // Notas
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notas (opcional)',
                  hintText: 'Agregar comentarios sobre el ajuste...',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.note),
                ),
                maxLines: 3,
                maxLength: 200,
              ),
              
              const SizedBox(height: 24),
              
              // Mensaje de error
              if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),
              
              const SizedBox(height: 24),
              
              // Botones de acción
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                    child: const Text('Cancelar'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _submitAdjustment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B0000),
                      foregroundColor: Colors.white,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text('Aplicar Ajuste'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
} 