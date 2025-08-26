import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/order.dart';
import '../services/order_service.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../services/email_service.dart';
import '../services/discount_service.dart';
import 'order_confirmation_screen.dart';

class CheckoutStepScreen extends StatefulWidget {
  final List<Map<String, dynamic>>? initialItems;
  
  const CheckoutStepScreen({
    Key? key,
    this.initialItems,
  }) : super(key: key);

  @override
  State<CheckoutStepScreen> createState() => _CheckoutStepScreenState();
}

class _CheckoutStepScreenState extends State<CheckoutStepScreen> {
  int _currentStep = 0;
  bool _isLoading = false;
  String? _errorMessage;
  
  // Datos del checkout
  Map<String, dynamic> _shippingAddress = {};
  Map<String, dynamic> _billingAddress = {};
  Map<String, dynamic> _paymentInfo = {};
  String _selectedShippingMethod = 'standard';
  String? _couponCode;
  String? _notes;
  bool _sameAsShipping = true;
  
  // Cupón aplicado
  Map<String, dynamic>? _appliedCoupon;
  
  // Resumen del pedido
  Map<String, dynamic>? _checkoutSummary;
  List<Map<String, dynamic>> _checkoutItems = [];
  
  @override
  void initState() {
    super.initState();
    _initializeCheckout();
  }

  Future<void> _initializeCheckout() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = await UserService.getCurrentUserProfile();
      if (user == null) {
        setState(() {
          _errorMessage = 'Usuario no autenticado';
          _isLoading = false;
        });
        return;
      }

      final result = await OrderService.initiateCheckout(
        userId: user.id.toString(),
        items: widget.initialItems,
      );

      if (result != null && result['success'] == true) {
        _checkoutItems = List<Map<String, dynamic>>.from(result['items'] ?? []);
        final summary = await OrderService.getCheckoutSummary(
          items: _checkoutItems,
          shippingMethod: _selectedShippingMethod,
          couponCode: _couponCode,
        );
        setState(() {
          _checkoutSummary = summary;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = result?['error'] ?? 'Error iniciando checkout';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _updateCheckoutSummary() async {
    if (_checkoutItems.isNotEmpty) {
      final summary = await OrderService.getCheckoutSummary(
        items: _checkoutItems,
        shippingMethod: _selectedShippingMethod,
        couponCode: _couponCode,
      );
      setState(() {
        _checkoutSummary = summary;
      });
    }
  }

  void _nextStep() {
    if (_currentStep < 3) {
      setState(() {
        _currentStep++;
      });
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  /// Validar y aplicar cupón
  Future<void> _validateAndApplyCoupon() async {
    if (_couponCode == null || _couponCode!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Por favor ingresa un código de cupón'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Calcular subtotal para validar cupón
      final subtotal = _checkoutItems.fold<double>(0.0, (sum, item) {
        final price = (item['wine_price'] ?? 0.0).toDouble();
        final quantity = (item['quantity'] ?? 1);
        return sum + (price * quantity);
      });

      print('🎫 Validando cupón: $_couponCode para monto: \$${subtotal.toStringAsFixed(2)}');

      // Intentar validar con el backend primero
      Map<String, dynamic>? result;
      try {
        result = await DiscountService.validateCouponPublic(
          code: _couponCode!,
          orderAmount: subtotal,
        );
      } catch (e) {
        print('⚠️ Error con backend, usando cupones de prueba: $e');
        // Si falla el backend, usar cupones de prueba
        result = DiscountService.validateTestCoupon(
          code: _couponCode!,
          orderAmount: subtotal,
        );
      }

      if (result != null && result!['is_valid'] == true) {
        setState(() {
          _appliedCoupon = {
            'code': _couponCode,
            'discount_amount': result!['discount_amount'] ?? 0.0,
            'final_amount': result!['final_amount'] ?? 0.0,
            'message': result!['message'] ?? 'Cupón aplicado exitosamente',
            'coupon': result!['coupon'] ?? {},
          };
        });

        // Actualizar resumen del checkout
        await _updateCheckoutSummary();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Cupón aplicado: ${result!['message']}'),
            backgroundColor: Colors.green,
          ),
        );

        print('🎫 Cupón aplicado exitosamente: ${_appliedCoupon}');
      } else {
        final errorMessage = result?['error'] ?? 'Cupón inválido o expirado';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ $errorMessage'),
            backgroundColor: Colors.red,
          ),
        );
        print('❌ Error validando cupón: $errorMessage');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error validando cupón: $e'),
          backgroundColor: Colors.red,
        ),
      );
      print('❌ Error validando cupón: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Remover cupón aplicado
  void _removeCoupon() {
    setState(() {
      _appliedCoupon = null;
      _couponCode = null;
    });
    
    // Actualizar resumen del checkout
    _updateCheckoutSummary();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Cupón removido'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  Future<void> _processCheckout() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await OrderService.processCheckout(
        shippingAddress: _shippingAddress,
        paymentInfo: _paymentInfo,
        shippingMethod: _selectedShippingMethod,
        couponCode: _couponCode,
        notes: _notes,
        sameAsShipping: _sameAsShipping,
        billingAddress: _billingAddress,
      );

      if (result != null && result['success'] == true) {
        // Enviar email de confirmación automáticamente
        await _sendOrderConfirmationEmail(result);
        
        // Mostrar confirmación
        _showOrderConfirmation(result);
      } else {
        setState(() {
          _errorMessage = result?['error'] ?? 'Error procesando checkout';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _sendOrderConfirmationEmail(Map<String, dynamic> result) async {
    try {
      // Obtener información del usuario actual
      final user = await UserService.getCurrentUserProfile();
      if (user == null) {
        print('⚠️ No se pudo obtener información del usuario para enviar email');
        return;
      }

      // Obtener email del usuario (usar email de la dirección de envío si está disponible)
      final customerEmail = _shippingAddress['email'] ?? user.email;
      final customerName = _shippingAddress['name'] ?? '${user.firstName} ${user.lastName}'.trim();

      // Enviar email de confirmación
      final emailResult = await EmailService.sendOrderConfirmationEmail(
        customerEmail: customerEmail,
        customerName: customerName,
        orderNumber: result['order_number'] ?? '',
        orderId: result['order_id'] ?? '',
        totalAmount: (result['total_amount'] ?? 0.0).toDouble(),
        orderItems: _checkoutItems,
        shippingAddress: _shippingAddress,
        paymentInfo: _paymentInfo,
        shippingMethod: _selectedShippingMethod,
        couponCode: _couponCode,
        discountAmount: _checkoutSummary?['discount'] ?? 0.0,
      );

      if (emailResult != null && emailResult['success'] == true) {
        print('📧 Email de confirmación enviado exitosamente');
        // Mostrar mensaje de éxito
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('📧 Email de confirmación enviado a $customerEmail'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      } else {
        print('⚠️ Error enviando email de confirmación: ${emailResult?['error']}');
        // Mostrar mensaje de advertencia
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('⚠️ Email de confirmación no pudo ser enviado'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      print('❌ Error enviando email de confirmación: $e');
      // No mostrar error al usuario para no interrumpir el flujo
    }
  }

  void _showOrderConfirmation(Map<String, dynamic> result) {
    // Generar número de pedido si no viene del backend
    final String orderNumber = result['order_number'] ?? _generateOrderNumber();
    
    // Preparar items con estructura completa y precios correctos
    final List<Map<String, dynamic>> formattedItems = _checkoutItems.map((item) {
      // Asegurar que los precios se pasen correctamente
      final winePrice = (item['wine_price'] ?? item['price'] ?? 0.0).toDouble();
      final quantity = (item['quantity'] ?? 1);
      final totalPrice = winePrice * quantity;
      
      return {
        'wine_id': item['wine_id'] ?? '',
        'wine_name': item['wine_name'] ?? 'Vino',
        'quantity': quantity,
        'wine_price': winePrice,
        'total_price': totalPrice,
      };
    }).toList();

    // Calcular total real basado en los items formateados
    final double calculatedTotal = formattedItems.fold(0.0, (sum, item) {
      return sum + (item['total_price'] ?? 0.0);
    });

    print('🔍 Debug - Items formateados: $formattedItems');
    print('🔍 Debug - Total calculado: $calculatedTotal');
    print('🔍 Debug - Número de pedido: $orderNumber');

    // Navegar directamente a la pantalla de confirmación
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => OrderConfirmationScreen(
          orderId: result['order_id'] ?? _generateOrderId(),
          orderNumber: orderNumber,
          totalAmount: calculatedTotal,
          orderDetails: {
            'items': formattedItems,
            'shipping_address': _shippingAddress,
            'payment_method': _paymentInfo['method'],
            'shipping_method': _selectedShippingMethod,
            'coupon_code': _couponCode,
            'applied_coupon': _appliedCoupon, // Agregar cupón completo aplicado
            'notes': _notes,
          },
        ),
      ),
    );
  }

  // Generar ID de pedido único
  String _generateOrderId() {
    return 'ORD-${DateTime.now().millisecondsSinceEpoch}';
  }

  // Generar número de pedido único
  String _generateOrderNumber() {
    final now = DateTime.now();
    final year = now.year.toString().substring(2);
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    final random = (DateTime.now().millisecondsSinceEpoch % 10000).toString().padLeft(4, '0');
    return 'WT-$year$month$day-$random';
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: FontWeight.w500)),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _checkoutItems.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('Checkout')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: Text('Checkout')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red),
              SizedBox(height: 16),
              Text(_errorMessage!, style: TextStyle(fontSize: 16)),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: _initializeCheckout,
                child: Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Checkout'),
        backgroundColor: const Color(0xFF8B0000),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF8B0000).withOpacity(0.05),
              const Color(0xFFB22222).withOpacity(0.05),
              Colors.white,
            ],
          ),
        ),
        child: Column(
          children: [
            // Barra de progreso
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    const Color(0xFF8B0000).withOpacity(0.1),
                    const Color(0xFFB22222).withOpacity(0.1),
                  ],
                ),
              ),
              child: Row(
                children: [
                  for (int i = 0; i < 4; i++)
                    Expanded(
                      child: Container(
                        height: 4,
                        margin: EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: i <= _currentStep 
                              ? const Color(0xFF8B0000) 
                              : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            
            // Contenido principal
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Pasos del checkout
                    _buildCurrentStep(),
                    
                    SizedBox(height: 24),
                    
                    // Resumen del pedido
                    if (_checkoutSummary != null) _buildOrderSummary(),
                  ],
                ),
              ),
            ),
            
            // Botones de navegación
            _buildNavigationButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildShippingAddressStep();
      case 1:
        return _buildShippingMethodStep();
      case 2:
        return _buildPaymentStep();
      case 3:
        return _buildReviewStep();
      default:
        return Container();
    }
  }

  Widget _buildShippingAddressStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader(
          icon: Icons.location_on,
          title: 'Dirección de Envío',
          subtitle: '¿Dónde quieres recibir tu pedido?',
        ),
        
        SizedBox(height: 24),
        
        _buildAddressForm(_shippingAddress, 'shipping'),
        
        SizedBox(height: 16),
        
        Row(
          children: [
            Checkbox(
              value: _sameAsShipping,
              onChanged: (value) {
                setState(() {
                  _sameAsShipping = value ?? true;
                  if (_sameAsShipping) {
                    _billingAddress = Map.from(_shippingAddress);
                  }
                });
              },
            ),
            Text('Usar la misma dirección para facturación'),
          ],
        ),
        
        if (!_sameAsShipping) ...[
          SizedBox(height: 24),
          _buildAddressForm(_billingAddress, 'billing'),
        ],
      ],
    );
  }

  Widget _buildShippingMethodStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader(
          icon: Icons.local_shipping,
          title: 'Método de Envío',
          subtitle: 'Elige cómo quieres recibir tu pedido',
        ),
        
        SizedBox(height: 24),
        
        FutureBuilder<List<Map<String, dynamic>>>(
          future: OrderService.getAvailableShippingMethods(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }
            
            final methods = snapshot.data ?? [];
            return Column(
              children: methods.map((method) => _buildShippingMethodCard(method)).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildPaymentStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader(
          icon: Icons.payment,
          title: 'Información de Pago',
          subtitle: 'Completa los datos de tu método de pago',
        ),
        
        SizedBox(height: 24),
        
        _buildPaymentMethodSelector(),
        
        SizedBox(height: 16),
        
        _buildPaymentForm(),
      ],
    );
  }

  Widget _buildReviewStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader(
          icon: Icons.rate_review,
          title: 'Revisar Pedido',
          subtitle: 'Confirma todos los detalles antes de finalizar',
        ),
        
        SizedBox(height: 24),
        
        // Cupón y notas
        _buildCouponAndNotesSection(),
        
        SizedBox(height: 24),
        
        _buildReviewSection(),
      ],
    );
  }

  Widget _buildStepHeader({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF8B0000).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFF8B0000), size: 24),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAddressForm(Map<String, dynamic> address, String type) {
    final isShipping = type == 'shipping';
    final title = isShipping ? 'Dirección de Envío' : 'Dirección de Facturación';
    
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            
            _buildTextField(
              label: 'Nombre completo',
              value: address['name'] ?? '',
              onChanged: (value) => address['name'] = value,
              icon: Icons.person,
            ),
            
            SizedBox(height: 16),
            
            _buildTextField(
              label: 'Dirección',
              value: address['address'] ?? '',
              onChanged: (value) => address['address'] = value,
              icon: Icons.home,
            ),
            
            SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    label: 'Ciudad',
                    value: address['city'] ?? '',
                    onChanged: (value) => address['city'] = value,
                    icon: Icons.location_city,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(
                    label: 'Provincia/Estado',
                    value: address['state'] ?? '',
                    onChanged: (value) => address['state'] = value,
                    icon: Icons.map,
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    label: 'Código postal',
                    value: address['postal_code'] ?? '',
                    onChanged: (value) => address['postal_code'] = value,
                    icon: Icons.markunread_mailbox,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(
                    label: 'País',
                    value: address['country'] ?? '',
                    onChanged: (value) => address['country'] = value,
                    icon: Icons.flag,
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    label: 'Email',
                    value: address['email'] ?? '',
                    onChanged: (value) => address['email'] = value,
                    icon: Icons.email,
                    keyboardType: TextInputType.emailAddress,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(
                    label: 'Teléfono',
                    value: address['phone'] ?? '',
                    onChanged: (value) => address['phone'] = value,
                    icon: Icons.phone,
                    keyboardType: TextInputType.phone,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String value,
    required Function(String) onChanged,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      initialValue: value,
      onChanged: onChanged,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
    );
  }

  Widget _buildShippingMethodCard(Map<String, dynamic> method) {
    final isSelected = _selectedShippingMethod == method['id'];
    
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: isSelected ? const Color(0xFF8B0000).withOpacity(0.1) : Colors.white,
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedShippingMethod = method['id'];
          });
          _updateCheckoutSummary();
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF8B0000).withOpacity(0.2) : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  method['icon'] ?? '🚚',
                  style: TextStyle(fontSize: 20),
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      method['name'] ?? 'Método de envío',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      method['description'] ?? '',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${(method['price'] ?? 0.0).toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: const Color(0xFF8B0000),
                    ),
                  ),
                  Text(
                    method['estimated_days'] ?? '',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentMethodSelector() {
    final methods = [
      {'id': 'credit_card', 'name': 'Tarjeta de Crédito', 'icon': '💳'},
      {'id': 'debit_card', 'name': 'Tarjeta de Débito', 'icon': '💳'},
      {'id': 'paypal', 'name': 'PayPal', 'icon': '🔵'},
      {'id': 'bank_transfer', 'name': 'Transferencia Bancaria', 'icon': '🏦'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Método de Pago',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 12),
        
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: methods.map((method) {
            final isSelected = _paymentInfo['method'] == method['id'];
            return InkWell(
              onTap: () {
                setState(() {
                  _paymentInfo['method'] = method['id'];
                  _paymentInfo.clear();
                  _paymentInfo['method'] = method['id'];
                });
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF8B0000).withOpacity(0.2) : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? const Color(0xFF8B0000) : Colors.grey.shade300,
                    width: 2,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(method['icon'] ?? '', style: TextStyle(fontSize: 20)),
                    SizedBox(width: 8),
                    Text(
                      method['name'] ?? '',
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildPaymentForm() {
    final method = _paymentInfo['method'];
    
    if (method == null) {
      return Container();
    }

    switch (method) {
      case 'credit_card':
      case 'debit_card':
        return _buildCreditCardForm();
      case 'paypal':
        return _buildPayPalForm();
      case 'bank_transfer':
        return _buildBankTransferForm();
      default:
        return Container();
    }
  }

  Widget _buildCreditCardForm() {
    return Card(
      elevation: 0,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información de Tarjeta',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            
            _buildTextField(
              label: 'Número de tarjeta',
              value: _paymentInfo['card_number'] ?? '',
              onChanged: (value) => _paymentInfo['card_number'] = value,
              icon: Icons.credit_card,
              keyboardType: TextInputType.number,
            ),
            
            SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    label: 'Mes (MM)',
                    value: _paymentInfo['expiry_month'] ?? '',
                    onChanged: (value) => _paymentInfo['expiry_month'] = value,
                    icon: Icons.calendar_today,
                    keyboardType: TextInputType.number,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(
                    label: 'Año (YYYY)',
                    value: _paymentInfo['expiry_year'] ?? '',
                    onChanged: (value) => _paymentInfo['expiry_year'] = value,
                    icon: Icons.calendar_today,
                    keyboardType: TextInputType.number,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(
                    label: 'CVV',
                    value: _paymentInfo['cvv'] ?? '',
                    onChanged: (value) => _paymentInfo['cvv'] = value,
                    icon: Icons.security,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPayPalForm() {
    return Card(
      elevation: 0,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información de PayPal',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            
            _buildTextField(
              label: 'Email de PayPal',
              value: _paymentInfo['email'] ?? '',
              onChanged: (value) => _paymentInfo['email'] = value,
              icon: Icons.email,
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBankTransferForm() {
    return Card(
      elevation: 0,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información Bancaria',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            
            _buildTextField(
              label: 'Número de cuenta',
              value: _paymentInfo['account_number'] ?? '',
              onChanged: (value) => _paymentInfo['account_number'] = value,
              icon: Icons.account_balance,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Dirección de envío
        _buildReviewCard(
          title: 'Dirección de Envío',
          icon: Icons.location_on,
          content: _buildAddressReview(_shippingAddress),
        ),
        
        SizedBox(height: 16),
        
        // Método de envío
        _buildReviewCard(
          title: 'Método de Envío',
          icon: Icons.local_shipping,
          content: _buildShippingMethodReview(),
        ),
        
        SizedBox(height: 16),
        
        // Método de pago
        _buildReviewCard(
          title: 'Método de Pago',
          icon: Icons.payment,
          content: _buildPaymentMethodReview(),
        ),
        
        SizedBox(height: 16),
        
        // Cupón y notas
        if (_couponCode != null || _notes != null)
          _buildReviewCard(
            title: 'Información Adicional',
            icon: Icons.info,
            content: _buildAdditionalInfoReview(),
          ),
      ],
    );
  }

  Widget _buildReviewCard({
    required String title,
    required IconData icon,
    required Widget content,
  }) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFF8B0000)),
                SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            content,
          ],
        ),
      ),
    );
  }

  Widget _buildAddressReview(Map<String, dynamic> address) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${address['name'] ?? 'N/A'}'),
        Text('${address['address'] ?? 'N/A'}'),
        Text('${address['city'] ?? 'N/A'}, ${address['state'] ?? 'N/A'} ${address['postal_code'] ?? 'N/A'}'),
        Text('${address['country'] ?? 'N/A'}'),
        if (address['phone'] != null && address['phone'].isNotEmpty)
          Text('Tel: ${address['phone']}'),
        if (address['email'] != null && address['email'].isNotEmpty)
          Text('Email: ${address['email']}'),
      ],
    );
  }

  Widget _buildShippingMethodReview() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: OrderService.getAvailableShippingMethods(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Text('Cargando...');
        }
        
        final methods = snapshot.data ?? [];
        final selectedMethod = methods.firstWhere(
          (m) => m['id'] == _selectedShippingMethod,
          orElse: () => {},
        );
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${selectedMethod['name'] ?? 'Método seleccionado'}'),
            Text('${selectedMethod['description'] ?? ''}'),
            Text(
              '\$${(selectedMethod['price'] ?? 0.0).toStringAsFixed(2)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF8B0000),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPaymentMethodReview() {
    final methodNames = {
      'credit_card': 'Tarjeta de Crédito',
      'debit_card': 'Tarjeta de Débito',
      'paypal': 'PayPal',
      'bank_transfer': 'Transferencia Bancaria',
    };
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${methodNames[_paymentInfo['method']] ?? 'Método seleccionado'}'),
        if (_paymentInfo['method'] == 'credit_card' || _paymentInfo['method'] == 'debit_card') ...[
          Text('Tarjeta terminada en ${_paymentInfo['card_number']?.toString().substring(_paymentInfo['card_number'].toString().length - 4) ?? 'N/A'}'),
          Text('Expira: ${_paymentInfo['expiry_month'] ?? 'N/A'}/${_paymentInfo['expiry_year'] ?? 'N/A'}'),
        ],
        if (_paymentInfo['method'] == 'paypal')
          Text('Email: ${_paymentInfo['email'] ?? 'N/A'}'),
        if (_paymentInfo['method'] == 'bank_transfer')
          Text('Cuenta: ${_paymentInfo['account_number'] ?? 'N/A'}'),
      ],
    );
  }

  Widget _buildAdditionalInfoReview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_couponCode != null) ...[
          Text('Cupón aplicado: $_couponCode'),
          SizedBox(height: 8),
        ],
        if (_notes != null && _notes!.isNotEmpty) ...[
          Text('Notas: $_notes'),
        ],
      ],
    );
  }

  Widget _buildCouponAndNotesSection() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información Adicional',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            
            // Campo de cupón con validación
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: _couponCode,
                    onChanged: (value) {
                      setState(() {
                        _couponCode = value.isEmpty ? null : value;
                      });
                    },
                    decoration: InputDecoration(
                      labelText: 'Código de cupón (opcional)',
                      prefixIcon: Icon(Icons.local_offer, color: const Color(0xFF8B0000)),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      hintText: 'Ingresa tu código de descuento',
                    ),
                  ),
                ),
                SizedBox(width: 16),
                ElevatedButton(
                  onPressed: _couponCode != null && _couponCode!.isNotEmpty 
                      ? _validateAndApplyCoupon 
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B0000),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text('Validar'),
                ),
              ],
            ),
            
            // Mostrar información del cupón si está aplicado
            if (_appliedCoupon != null) ...[
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Cupón aplicado: ${_appliedCoupon!['code']}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade800,
                            ),
                          ),
                          Text(
                            'Descuento: \$${_appliedCoupon!['discount_amount']?.toStringAsFixed(2) ?? '0.00'}',
                            style: TextStyle(
                              color: Colors.green.shade700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _removeCoupon,
                      icon: Icon(Icons.close, color: Colors.green.shade700, size: 20),
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints(),
                    ),
                  ],
                ),
              ),
            ],
            
            SizedBox(height: 16),
            
            // Campo de notas
            TextFormField(
              initialValue: _notes,
              onChanged: (value) => _notes = value.isEmpty ? null : value,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Notas adicionales (opcional)',
                prefixIcon: Icon(Icons.note, color: const Color(0xFF8B0000)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
                hintText: 'Instrucciones especiales, preferencias de entrega...',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary() {
    if (_checkoutSummary == null) return Container();
    
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: const Color(0xFF8B0000).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Resumen del Pedido',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF8B0000),
              ),
            ),
            SizedBox(height: 16),
            
            _buildSummaryRow('Subtotal:', '\$${_checkoutSummary!['subtotal']?.toStringAsFixed(2) ?? '0.00'}'),
            _buildSummaryRow('Envío:', '\$${_checkoutSummary!['shipping']?.toStringAsFixed(2) ?? '0.00'}'),
            
            // Mostrar descuento del cupón si está aplicado
            if (_appliedCoupon != null)
              _buildSummaryRow('Descuento (${_appliedCoupon!['code']}):', '-\$${_appliedCoupon!['discount_amount']?.toStringAsFixed(2) ?? '0.00'}', color: Colors.green),
            
            // Mostrar descuento del backend si existe
            if (_checkoutSummary!['discount'] != null && _checkoutSummary!['discount'] > 0 && _appliedCoupon == null)
              _buildSummaryRow('Descuento:', '-\$${_checkoutSummary!['discount']?.toStringAsFixed(2) ?? '0.00'}', color: Colors.green),
            
            _buildSummaryRow('Impuestos:', '\$${_checkoutSummary!['taxes']?.toStringAsFixed(2) ?? '0.00'}'),
            
            Divider(height: 24),
            
            _buildSummaryRow(
              'Total:',
              '\$${_checkoutSummary!['total']?.toStringAsFixed(2) ?? '0.00'}',
              isTotal: true,
            ),
            
            SizedBox(height: 8),
            
            Text(
              '${_checkoutSummary!['item_count'] ?? 0} productos • ${_checkoutSummary!['total_quantity'] ?? 0} unidades',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false, Color? color}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 18 : 14,
              color: color ?? (isTotal ? const Color(0xFF8B0000) : Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
      ),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: _previousStep,
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: const Color(0xFF8B0000)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Anterior',
                  style: TextStyle(color: const Color(0xFF8B0000)),
                ),
              ),
            ),
          
          if (_currentStep > 0) SizedBox(width: 16),
          
          Expanded(
            child: ElevatedButton(
              onPressed: _currentStep == 3 ? _processCheckout : _nextStep,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8B0000),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 16),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isLoading
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(_currentStep == 3 ? 'Confirmar Pedido' : 'Siguiente'),
            ),
          ),
        ],
      ),
    );
  }
} 