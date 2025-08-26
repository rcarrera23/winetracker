import 'package:flutter/material.dart';
import '../../services/discount_service.dart';
import '../../models/user.dart';
import '../../services/auth_service.dart';

class CouponManagementScreen extends StatefulWidget {
  const CouponManagementScreen({super.key});

  @override
  State<CouponManagementScreen> createState() => _CouponManagementScreenState();
}

class _CouponManagementScreenState extends State<CouponManagementScreen> {
  List<Map<String, dynamic>> _coupons = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _selectedStatus = 'all';
  String _selectedType = 'all';

  @override
  void initState() {
    super.initState();
    _loadCoupons();
  }

  /// Cargar cupones desde el backend
  Future<void> _loadCoupons() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Intentar cargar desde el backend
      final backendCoupons = await DiscountService.getCoupons();
      if (backendCoupons.isNotEmpty) {
        setState(() {
          _coupons = backendCoupons;
        });
      } else {
        // Si no hay cupones en el backend, usar los de prueba
        final testCoupons = DiscountService.getTestCoupons();
        setState(() {
          _coupons = testCoupons;
        });
      }
    } catch (e) {
      print('⚠️ Error cargando cupones del backend: $e');
      // Usar cupones de prueba como fallback
      final testCoupons = DiscountService.getTestCoupons();
      setState(() {
        _coupons = testCoupons;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> get _filteredCoupons {
    return _coupons.where((coupon) {
      final matchesSearch = _searchQuery.isEmpty ||
          coupon['code'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
          coupon['name'].toString().toLowerCase().contains(_searchQuery.toLowerCase());
      
      final matchesStatus = _selectedStatus == 'all' ||
          (_selectedStatus == 'active' && (coupon['is_active'] ?? false)) ||
          (_selectedStatus == 'inactive' && !(coupon['is_active'] ?? false));
      
      final matchesType = _selectedType == 'all' ||
          coupon['discount_type'] == _selectedType;
      
      return matchesSearch && matchesStatus && matchesType;
    }).toList();
  }

  void _showCreateCouponDialog() {
    showDialog(
      context: context,
      builder: (context) => const CreateCouponDialog(),
    ).then((_) => _loadCoupons());
  }

  void _showEditCouponDialog(Map<String, dynamic> coupon) {
    showDialog(
      context: context,
      builder: (context) => EditCouponDialog(coupon: coupon),
    ).then((_) => _loadCoupons());
  }

  Future<void> _toggleCouponStatus(Map<String, dynamic> coupon) async {
    try {
      final updatedCoupon = Map<String, dynamic>.from(coupon);
      updatedCoupon['is_active'] = !(coupon['is_active'] ?? false);
      
      // Intentar actualizar en el backend
      await DiscountService.updateCoupon(
        couponId: coupon['id'] ?? '',
        isActive: updatedCoupon['is_active'],
      );
      
      // Actualizar localmente
      setState(() {
        final index = _coupons.indexWhere((c) => c['id'] == coupon['id']);
        if (index != -1) {
          _coupons[index] = updatedCoupon;
        }
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Estado del cupón actualizado'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error actualizando cupón: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _deleteCoupon(String couponId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Estás seguro de que quieres eliminar este cupón?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        // Intentar eliminar del backend
        final result = await DiscountService.deleteCoupon(couponId);
        
        if (result != null && result['success'] == true) {
          // Eliminar localmente solo si el backend confirma la eliminación
          setState(() {
            _coupons.removeWhere((c) => c['id'] == couponId);
          });
        } else {
          throw Exception(result?['error'] ?? 'Error desconocido');
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cupón eliminado'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error eliminando cupón: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Cupones'),
        backgroundColor: const Color(0xFF8B0000),
        foregroundColor: Colors.white,
        actions: [
          // Botón de refresh
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadCoupons,
            tooltip: 'Recargar cupones',
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showCreateCouponDialog,
            tooltip: 'Crear cupón',
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF8B0000),
              Color(0xFFB22222),
              Colors.white,
            ],
            stops: [0.0, 0.3, 1.0],
          ),
        ),
        child: Column(
          children: [
            _buildFilters(),
            Expanded(
              child: _buildCouponsList(),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateCouponDialog,
        backgroundColor: const Color(0xFF8B0000),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          // Búsqueda
          TextField(
            onChanged: (value) => setState(() => _searchQuery = value),
            decoration: InputDecoration(
              labelText: 'Buscar cupones',
              prefixIcon: const Icon(Icons.search, color: Color(0xFF8B0000)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
            ),
          ),
          const SizedBox(height: 16),
          // Filtros
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedStatus,
                  decoration: const InputDecoration(
                    labelText: 'Estado',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('Todos')),
                    DropdownMenuItem(value: 'active', child: Text('Activos')),
                    DropdownMenuItem(value: 'inactive', child: Text('Inactivos')),
                  ],
                  onChanged: (value) => setState(() => _selectedStatus = value!),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Tipo',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('Todos')),
                    DropdownMenuItem(value: 'percentage', child: Text('Porcentaje')),
                    DropdownMenuItem(value: 'fixed', child: Text('Monto fijo')),
                  ],
                  onChanged: (value) => setState(() => _selectedType = value!),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCouponsList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadCoupons,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (_filteredCoupons.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_offer, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isNotEmpty || _selectedStatus != 'all' || _selectedType != 'all'
                  ? 'No se encontraron cupones con los filtros aplicados'
                  : 'No hay cupones disponibles',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            if (_searchQuery.isEmpty && _selectedStatus == 'all' && _selectedType == 'all')
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: ElevatedButton(
                  onPressed: _showCreateCouponDialog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B0000),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Crear primer cupón'),
                ),
              ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredCoupons.length,
      itemBuilder: (context, index) {
        final coupon = _filteredCoupons[index];
        return _buildCouponCard(coupon);
      },
    );
  }

  Widget _buildCouponCard(Map<String, dynamic> coupon) {
    final isActive = coupon['is_active'] ?? false;
    final discountType = coupon['discount_type'] ?? 'unknown';
    // Convertir string a double para discount_value
    final discountValue = double.tryParse(coupon['discount_value']?.toString() ?? '0') ?? 0.0;
    // Convertir string a double para min_order_amount
    final minAmount = double.tryParse(coupon['min_order_amount']?.toString() ?? '0') ?? 0.0;
    final validUntil = coupon['valid_until'];
    final isExpired = validUntil != null && DateTime.now().isAfter(DateTime.parse(validUntil));

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive && !isExpired 
              ? const Color(0xFF8B0000).withOpacity(0.3)
              : Colors.grey.shade300,
        ),
      ),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: isActive && !isExpired 
              ? const Color(0xFF8B0000).withOpacity(0.2)
              : Colors.grey.shade300,
          child: Icon(
            Icons.local_offer,
            color: isActive && !isExpired 
                ? const Color(0xFF8B0000)
                : Colors.grey.shade600,
          ),
        ),
        title: Text(
          coupon['code'] ?? 'Sin código',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isActive && !isExpired 
                ? const Color(0xFF8B0000)
                : Colors.grey.shade600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              coupon['name'] ?? 'Sin nombre',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: discountType == 'percentage' 
                        ? Colors.blue.shade100 
                        : Colors.green.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    discountType == 'percentage' 
                        ? '${discountValue.toStringAsFixed(0)}%'
                        : '\$${discountValue.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: discountType == 'percentage' 
                          ? Colors.blue.shade700 
                          : Colors.green.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: isActive && !isExpired 
                        ? Colors.green.shade100 
                        : Colors.red.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isActive && !isExpired ? 'Activo' : 'Inactivo',
                    style: TextStyle(
                      fontSize: 12,
                      color: isActive && !isExpired 
                          ? Colors.green.shade700 
                          : Colors.red.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: () => _showEditCouponDialog(coupon),
              icon: const Icon(Icons.edit, color: Color(0xFF8B0000)),
            ),
            IconButton(
              onPressed: () => _toggleCouponStatus(coupon),
              icon: Icon(
                isActive ? Icons.pause : Icons.play_arrow,
                color: isActive ? Colors.orange : Colors.green,
              ),
            ),
            IconButton(
              onPressed: () => _deleteCoupon(coupon['id'] ?? ''),
              icon: const Icon(Icons.delete, color: Colors.red),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (coupon['description']?.isNotEmpty == true) ...[
                  Text(
                    'Descripción:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  Text(coupon['description'] ?? ''),
                  const SizedBox(height: 12),
                ],
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoItem(
                        'Monto mínimo:',
                        '\$${minAmount.toStringAsFixed(2)}',
                        Icons.attach_money,
                      ),
                    ),
                    Expanded(
                      child: _buildInfoItem(
                        'Tipo:',
                        discountType == 'percentage' ? 'Porcentaje' : 'Monto fijo',
                        Icons.category,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoItem(
                        'Estado:',
                        isActive && !isExpired ? 'Activo' : 'Inactivo',
                        isActive && !isExpired ? Icons.check_circle : Icons.cancel,
                        color: isActive && !isExpired ? Colors.green : Colors.red,
                      ),
                    ),
                    if (validUntil != null)
                      Expanded(
                        child: _buildInfoItem(
                          'Válido hasta:',
                          _formatDate(validUntil),
                          Icons.calendar_today,
                          color: isExpired ? Colors.red : Colors.green,
                        ),
                      ),
                  ],
                ),
                if (coupon['usage_limit'] != null) ...[
                  const SizedBox(height: 12),
                  _buildInfoItem(
                    'Límite de uso:',
                    '${coupon['usage_limit']} veces',
                    Icons.people,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, IconData icon, {Color? color}) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: color ?? Colors.grey.shade600,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: color ?? Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}

class CreateCouponDialog extends StatefulWidget {
  const CreateCouponDialog({super.key});

  @override
  State<CreateCouponDialog> createState() => _CreateCouponDialogState();
}

class _CreateCouponDialogState extends State<CreateCouponDialog> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedType = 'percentage';
  final _discountValueController = TextEditingController();
  final _minOrderAmountController = TextEditingController();
  final _maxDiscountAmountController = TextEditingController();
  final _usageLimitController = TextEditingController();
  DateTime? _validFrom;
  DateTime? _validUntil;
  bool _isActive = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _discountValueController.dispose();
    _minOrderAmountController.dispose();
    _maxDiscountAmountController.dispose();
    _usageLimitController.dispose();
    super.dispose();
  }

  Future<void> _createCoupon() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final result = await DiscountService.createCoupon(
        code: _codeController.text.trim(),
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim().isEmpty 
            ? null 
            : _descriptionController.text.trim(),
        discountType: _selectedType,
        discountValue: double.parse(_discountValueController.text),
        minOrderAmount: _minOrderAmountController.text.isEmpty 
            ? 0.0 
            : double.parse(_minOrderAmountController.text),
        maxDiscountAmount: _maxDiscountAmountController.text.isEmpty 
            ? null 
            : double.parse(_maxDiscountAmountController.text),
        usageLimit: _usageLimitController.text.isEmpty 
            ? null 
            : int.parse(_usageLimitController.text),
        validUntil: _validUntil,
        isActive: _isActive,
      );

      if (result != null) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cupón creado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error creando cupón: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Crear Nuevo Cupón'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _codeController,
                decoration: const InputDecoration(
                  labelText: 'Código del cupón *',
                  hintText: 'Ej: DESCUENTO20',
                ),
                validator: (value) {
                  if (value?.trim().isEmpty ?? true) {
                    return 'El código es requerido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre del cupón *',
                  hintText: 'Ej: Descuento del 20%',
                ),
                validator: (value) {
                  if (value?.trim().isEmpty ?? true) {
                    return 'El nombre es requerido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción (opcional)',
                  hintText: 'Descripción del cupón',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedType,
                      decoration: const InputDecoration(
                        labelText: 'Tipo de descuento *',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'percentage',
                          child: Text('Porcentaje'),
                        ),
                        DropdownMenuItem(
                          value: 'fixed',
                          child: Text('Monto fijo'),
                        ),
                      ],
                      onChanged: (value) => setState(() => _selectedType = value!),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _discountValueController,
                      decoration: InputDecoration(
                        labelText: _selectedType == 'percentage' ? 'Porcentaje *' : 'Monto *',
                        hintText: _selectedType == 'percentage' ? '20' : '10.00',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Requerido';
                        }
                        final num = double.tryParse(value!);
                        if (num == null || num <= 0) {
                          return 'Valor inválido';
                        }
                        if (_selectedType == 'percentage' && num > 100) {
                          return 'Máx 100%';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _minOrderAmountController,
                      decoration: const InputDecoration(
                        labelText: 'Monto mínimo',
                        hintText: '0.00',
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  if (_selectedType == 'percentage')
                    Expanded(
                      child: TextFormField(
                        controller: _maxDiscountAmountController,
                        decoration: const InputDecoration(
                          labelText: 'Descuento máximo',
                          hintText: 'Sin límite',
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _usageLimitController,
                      decoration: const InputDecoration(
                        labelText: 'Límite de uso',
                        hintText: 'Sin límite',
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: SwitchListTile(
                      title: const Text('Activo'),
                      value: _isActive,
                      onChanged: (value) => setState(() => _isActive = value),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextButton.icon(
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (date != null) {
                          setState(() => _validUntil = date);
                        }
                      },
                      icon: const Icon(Icons.calendar_today),
                      label: Text(_validUntil == null 
                          ? 'Fecha de expiración'
                          : 'Expira: ${_validUntil!.day}/${_validUntil!.month}/${_validUntil!.year}'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _createCoupon,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF8B0000),
            foregroundColor: Colors.white,
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Crear Cupón'),
        ),
      ],
    );
  }
}

class EditCouponDialog extends StatefulWidget {
  final Map<String, dynamic> coupon;
  
  const EditCouponDialog({super.key, required this.coupon});

  @override
  State<EditCouponDialog> createState() => _EditCouponDialogState();
}

class _EditCouponDialogState extends State<EditCouponDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codeController;
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late String _selectedType;
  late final TextEditingController _discountValueController;
  late final TextEditingController _minOrderAmountController;
  late final TextEditingController _maxDiscountAmountController;
  late final TextEditingController _usageLimitController;
  DateTime? _validUntil;
  late bool _isActive;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(text: widget.coupon['code'] ?? '');
    _nameController = TextEditingController(text: widget.coupon['name'] ?? '');
    _descriptionController = TextEditingController(text: widget.coupon['description'] ?? '');
    _selectedType = widget.coupon['discount_type'] ?? 'percentage';
    _discountValueController = TextEditingController(
      text: (widget.coupon['discount_value'] ?? 0.0).toString(),
    );
    _minOrderAmountController = TextEditingController(
      text: (widget.coupon['min_order_amount'] ?? 0.0).toString(),
    );
    _maxDiscountAmountController = TextEditingController(
      text: (widget.coupon['max_discount_amount'] ?? '').toString(),
    );
    _usageLimitController = TextEditingController(
      text: (widget.coupon['usage_limit'] ?? '').toString(),
    );
    _isActive = widget.coupon['is_active'] ?? false;
    
    if (widget.coupon['valid_until'] != null) {
      try {
        _validUntil = DateTime.parse(widget.coupon['valid_until']);
      } catch (e) {
        print('Error parseando fecha: $e');
      }
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _discountValueController.dispose();
    _minOrderAmountController.dispose();
    _maxDiscountAmountController.dispose();
    _usageLimitController.dispose();
    super.dispose();
  }

  Future<void> _updateCoupon() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final result = await DiscountService.updateCoupon(
        couponId: widget.coupon['id'] ?? '',
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim().isEmpty 
            ? null 
            : _descriptionController.text.trim(),
        discountType: _selectedType,
        discountValue: double.parse(_discountValueController.text),
        minOrderAmount: _minOrderAmountController.text.isEmpty 
            ? 0.0 
            : double.parse(_minOrderAmountController.text),
        maxDiscountAmount: _maxDiscountAmountController.text.isEmpty 
            ? null 
            : double.parse(_maxDiscountAmountController.text),
        usageLimit: _usageLimitController.text.isEmpty 
            ? null 
            : int.parse(_usageLimitController.text),
        validUntil: _validUntil,
        isActive: _isActive,
      );

      if (result != null) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cupón actualizado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error actualizando cupón: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Editar Cupón'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _codeController,
                decoration: const InputDecoration(
                  labelText: 'Código del cupón',
                ),
                enabled: false, // No se puede editar el código
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre del cupón *',
                ),
                validator: (value) {
                  if (value?.trim().isEmpty ?? true) {
                    return 'El nombre es requerido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción (opcional)',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedType,
                      decoration: const InputDecoration(
                        labelText: 'Tipo de descuento *',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'percentage',
                          child: Text('Porcentaje'),
                        ),
                        DropdownMenuItem(
                          value: 'fixed',
                          child: Text('Monto fijo'),
                        ),
                      ],
                      onChanged: (value) => setState(() => _selectedType = value!),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _discountValueController,
                      decoration: InputDecoration(
                        labelText: _selectedType == 'percentage' ? 'Porcentaje *' : 'Monto *',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Requerido';
                        }
                        final num = double.tryParse(value!);
                        if (num == null || num <= 0) {
                          return 'Valor inválido';
                        }
                        if (_selectedType == 'percentage' && num > 100) {
                          return 'Máx 100%';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _minOrderAmountController,
                      decoration: const InputDecoration(
                        labelText: 'Monto mínimo',
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  if (_selectedType == 'percentage')
                    Expanded(
                      child: TextFormField(
                        controller: _maxDiscountAmountController,
                        decoration: const InputDecoration(
                          labelText: 'Descuento máximo',
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _usageLimitController,
                      decoration: const InputDecoration(
                        labelText: 'Límite de uso',
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: SwitchListTile(
                      title: const Text('Activo'),
                      value: _isActive,
                      onChanged: (value) => setState(() => _isActive = value),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextButton.icon(
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _validUntil ?? DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (date != null) {
                          setState(() => _validUntil = date);
                        }
                      },
                      icon: const Icon(Icons.calendar_today),
                      label: Text(_validUntil == null 
                          ? 'Fecha de expiración'
                          : 'Expira: ${_validUntil!.day}/${_validUntil!.month}/${_validUntil!.year}'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _updateCoupon,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF8B0000),
            foregroundColor: Colors.white,
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Actualizar Cupón'),
        ),
      ],
    );
  }
} 