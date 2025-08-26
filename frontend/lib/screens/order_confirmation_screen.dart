import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/order.dart';
import '../services/order_service.dart';
import '../services/push_notification_service.dart';

class OrderConfirmationScreen extends StatefulWidget {
  final String orderId;
  final String orderNumber;
  final double totalAmount;
  final Map<String, dynamic>? orderDetails;
  
  const OrderConfirmationScreen({
    Key? key,
    required this.orderId,
    required this.orderNumber,
    required this.totalAmount,
    this.orderDetails,
  }) : super(key: key);

  @override
  State<OrderConfirmationScreen> createState() => _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState extends State<OrderConfirmationScreen> {
  bool _isLoading = false;
  Map<String, dynamic>? _orderDetails;
  List<Map<String, dynamic>> _orderItems = [];
  Map<String, dynamic>? _shippingInfo;
  Map<String, dynamic>? _paymentInfo;
  Map<String, dynamic>? _appliedCoupon; // Agregar cupón aplicado
  double _calculatedTotal = 0.0;
  double _subtotal = 0.0;
  double _discountAmount = 0.0;
  double _shippingCost = 0.0;
  double _taxes = 0.0;

  @override
  void initState() {
    super.initState();
    _loadOrderDetails();
    _sendConfirmationNotification();
  }

  Future<void> _loadOrderDetails() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Usar datos básicos proporcionados
      setState(() {
        _orderDetails = widget.orderDetails ?? {};
        _orderItems = List<Map<String, dynamic>>.from(widget.orderDetails?['items'] ?? []);
        _shippingInfo = widget.orderDetails?['shipping_address'] ?? {};
        _paymentInfo = {
          'method': widget.orderDetails?['payment_method'] ?? 'N/A',
          'status': 'pending',
        };
        
        // Cargar cupón aplicado
        _appliedCoupon = widget.orderDetails?['applied_coupon'];
        
        // Calcular totales
        _calculateOrderTotals();
        
        _isLoading = false;
      });
    } catch (e) {
      print('❌ Error cargando detalles del pedido: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _calculateOrderTotals() {
    // Calcular subtotal
    _subtotal = _orderItems.fold(0.0, (sum, item) {
      final totalPrice = (item['total_price'] ?? 0.0).toDouble();
      return sum + totalPrice;
    });
    
    // Costo de envío
    _shippingCost = 5.99; // Costo fijo por ahora
    
    // Impuestos (21%)
    _taxes = _subtotal * 0.21;
    
    // Descuento del cupón
    _discountAmount = _appliedCoupon?['discount_amount'] ?? 0.0;
    
    // Total final
    _calculatedTotal = _subtotal + _shippingCost + _taxes - _discountAmount;
    
    print('🔍 Debug - Subtotal: $_subtotal, Envío: $_shippingCost, Impuestos: $_taxes, Descuento: $_discountAmount, Total: $_calculatedTotal');
  }

  Future<void> _sendConfirmationNotification() async {
    try {
      // Por ahora, solo log de confirmación
      // La notificación se enviará cuando se implemente el sistema completo
      print('📱 Notificación de confirmación del pedido ${widget.orderNumber}');
    } catch (e) {
      print('⚠️ Error enviando notificación: $e');
    }
  }

  void _copyOrderNumber() {
    Clipboard.setData(ClipboardData(text: widget.orderNumber));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('📋 Número de pedido copiado al portapapeles'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _shareOrder() {
    // Aquí se implementaría la funcionalidad de compartir
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('📤 Funcionalidad de compartir próximamente'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _downloadInvoice() {
    // Aquí se implementaría la descarga de factura
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('📄 Descarga de factura próximamente'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  // Traducir estados al español
  String _getStatusInSpanish(String status) {
    final statusMap = {
      'pending': 'Pendiente',
      'confirmed': 'Confirmado',
      'processing': 'En Procesamiento',
      'shipped': 'Enviado',
      'delivered': 'Entregado',
      'cancelled': 'Cancelado',
    };
    return statusMap[status.toLowerCase()] ?? status;
  }

  String _getPaymentStatusInSpanish(String status) {
    final statusMap = {
      'pending': 'Pendiente',
      'paid': 'Pagado',
      'failed': 'Fallido',
      'refunded': 'Reembolsado',
      'processing': 'Procesando',
    };
    return statusMap[status.toLowerCase()] ?? status;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Confirmación del Pedido'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _shareOrder,
            icon: Icon(Icons.share),
            tooltip: 'Compartir pedido',
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Header de confirmación
                  _buildConfirmationHeader(),
                  
                  // Información del pedido
                  _buildOrderInfoSection(),
                  
                  // Items del pedido
                  _buildOrderItemsSection(),
                  
                  // Información de envío
                  _buildShippingSection(),
                  
                  // Información de pago
                  _buildPaymentSection(),
                  
                  // Cupón y notas
                  _buildCouponAndNotesSection(),
                  
                  // Resumen de costos
                  _buildCostSummarySection(),
                  
                  // Próximos pasos
                  _buildNextStepsSection(),
                  
                  // Botones de acción
                  _buildActionButtons(),
                  
                  SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  Widget _buildConfirmationHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.green.shade400, Colors.green.shade700],
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_circle,
              size: 48,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 16),
          Text(
            '¡Pedido Confirmado!',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text(
            'Tu pedido ha sido procesado exitosamente',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.9),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Número: ${widget.orderNumber}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(height: 8),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Total: \$${_calculatedTotal.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderInfoSection() {
    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.receipt_long, color: Colors.green, size: 24),
              SizedBox(width: 12),
              Text(
                'Información del Pedido',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          
          _buildInfoRow('ID del Pedido:', widget.orderId, isCopyable: true),
          _buildInfoRow('Número:', widget.orderNumber, isCopyable: true),
          _buildInfoRow('Fecha:', _formatDate(DateTime.now())),
          _buildInfoRow('Estado:', _getStatusInSpanish('confirmed'), valueColor: Colors.green),
          _buildInfoRow('Total:', '\$${_calculatedTotal.toStringAsFixed(2)}', valueColor: Colors.green, isBold: true),
        ],
      ),
    );
  }

  Widget _buildOrderItemsSection() {
    if (_orderItems.isEmpty) return SizedBox.shrink();
    
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.shopping_bag, color: Colors.blue, size: 24),
              SizedBox(width: 12),
              Text(
                'Productos del Pedido',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          
          ..._orderItems.map((item) => _buildOrderItemCard(item)).toList(),
        ],
      ),
    );
  }

  Widget _buildOrderItemCard(Map<String, dynamic> item) {
    // Debug: imprimir información del item
    print('🔍 Debug - Construyendo item: $item');
    
    final wineName = item['wine_name'] ?? 'Vino';
    final quantity = item['quantity'] ?? 1;
    final winePrice = (item['wine_price'] ?? 0.0).toDouble();
    final totalPrice = (item['total_price'] ?? 0.0).toDouble();
    
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.purple.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.wine_bar,
              color: Colors.purple,
              size: 30,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  wineName,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Cantidad: $quantity',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Precio: \$${winePrice.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${totalPrice.toStringAsFixed(2)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.green.shade700,
                ),
              ),
              Text(
                '(\$${winePrice.toStringAsFixed(2)} × $quantity)',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildShippingSection() {
    if (_shippingInfo == null || _shippingInfo!.isEmpty) return SizedBox.shrink();
    
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.local_shipping, color: Colors.orange, size: 24),
              SizedBox(width: 12),
              Text(
                'Información de Envío',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          
          _buildInfoRow('Nombre:', _shippingInfo!['name'] ?? 'N/A'),
          _buildInfoRow('Dirección:', _shippingInfo!['address'] ?? 'N/A'),
          _buildInfoRow('Ciudad:', _shippingInfo!['city'] ?? 'N/A'),
          _buildInfoRow('Provincia:', _shippingInfo!['state'] ?? 'N/A'),
          _buildInfoRow('Código Postal:', _shippingInfo!['postal_code'] ?? 'N/A'),
          _buildInfoRow('País:', _shippingInfo!['country'] ?? 'N/A'),
          if (_shippingInfo!['phone'] != null && _shippingInfo!['phone'].isNotEmpty)
            _buildInfoRow('Teléfono:', _shippingInfo!['phone']),
          if (_shippingInfo!['email'] != null && _shippingInfo!['email'].isNotEmpty)
            _buildInfoRow('Email:', _shippingInfo!['email']),
        ],
      ),
    );
  }

  Widget _buildPaymentSection() {
    if (_paymentInfo == null || _paymentInfo!.isEmpty) return SizedBox.shrink();
    
    final methodNames = {
      'credit_card': 'Tarjeta de Crédito',
      'debit_card': 'Tarjeta de Débito',
      'paypal': 'PayPal',
      'bank_transfer': 'Transferencia Bancaria',
      'cash_on_delivery': 'Contra Entrega',
      'creditCard': 'Tarjeta de Crédito',
      'debitCard': 'Tarjeta de Débito',
      'bankTransfer': 'Transferencia Bancaria',
      'cash': 'Efectivo',
    };
    
    final statusColors = {
      'pending': Colors.orange,
      'completed': Colors.green,
      'failed': Colors.red,
      'processing': Colors.blue,
    };
    
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.payment, color: Colors.indigo, size: 24),
              SizedBox(width: 12),
              Text(
                'Información de Pago',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          
          _buildInfoRow('Método:', methodNames[_paymentInfo!['method']] ?? 'N/A'),
          _buildInfoRow(
            'Estado:', 
            _getPaymentStatusInSpanish(_paymentInfo!['status'] ?? 'pending'),
            valueColor: statusColors[_paymentInfo!['status']] ?? Colors.grey,
          ),
        ],
      ),
    );
  }

  Widget _buildCouponAndNotesSection() {
    final hasCoupon = _appliedCoupon != null;
    final hasNotes = _orderDetails?['notes'] != null && 
                     _orderDetails!['notes'].toString().isNotEmpty;
    
    if (!hasCoupon && !hasNotes) return SizedBox.shrink();
    
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.local_offer, color: Colors.amber, size: 24),
              SizedBox(width: 12),
              Text(
                'Cupón y Notas',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          
          if (hasCoupon) ...[
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Cupón Aplicado: ${_appliedCoupon!['code']}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade800,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    _appliedCoupon!['message'] ?? 'Descuento aplicado',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.green.shade700,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Ahorro: \$${_discountAmount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade800,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
          ],
          
          if (hasNotes)
            _buildInfoRow('Notas:', _orderDetails!['notes']),
        ],
      ),
    );
  }

  Widget _buildCostSummarySection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calculate, color: Colors.green, size: 24),
              SizedBox(width: 12),
              Text(
                'Resumen de Costos',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade800,
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          
          _buildSummaryRow('Subtotal:', '\$${_subtotal.toStringAsFixed(2)}'),
          _buildSummaryRow('Envío:', '\$${_shippingCost.toStringAsFixed(2)}'),
          _buildSummaryRow('Impuestos:', '\$${_taxes.toStringAsFixed(2)}'),
          
          // Mostrar cupón aplicado si existe
          if (_appliedCoupon != null) ...[
            SizedBox(height: 8),
            _buildSummaryRow(
              'Cupón ${_appliedCoupon!['code']}:', 
              '-\$${_discountAmount.toStringAsFixed(2)}',
              isDiscount: true,
            ),
          ],
          
          Divider(height: 24, color: Colors.green.shade200),
          _buildSummaryRow('Total:', '\$${_calculatedTotal.toStringAsFixed(2)}', isTotal: true),
        ],
      ),
    );
  }

  Widget _buildNextStepsSection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.timeline, color: Colors.blue, size: 24),
              SizedBox(width: 12),
              Text(
                'Próximos Pasos',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade800,
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          
          _buildStepItem(
            icon: Icons.email,
            title: 'Email de Confirmación',
            description: 'Recibirás un email con todos los detalles del pedido',
            color: Colors.blue,
          ),
          
          SizedBox(height: 16),
          
          _buildStepItem(
            icon: Icons.local_shipping,
            title: 'Preparación del Envío',
            description: 'Tu pedido será preparado y enviado en 1-2 días hábiles',
            color: Colors.orange,
          ),
          
          SizedBox(height: 16),
          
          _buildStepItem(
            icon: Icons.track_changes,
            title: 'Seguimiento del Envío',
            description: 'Recibirás actualizaciones sobre el estado de tu envío',
            color: Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _buildStepItem({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Container(
      margin: EdgeInsets.all(16),
      child: Column(
        children: [
          // Botón principal - Ver mis pedidos
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pushNamed('/my-orders');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
              ),
              icon: Icon(Icons.list_alt, size: 24),
              label: Text(
                'Ver Mis Pedidos',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          
          SizedBox(height: 16),
          
          // Botones secundarios
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _downloadInvoice,
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: Colors.blue),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: Icon(Icons.download, color: Colors.blue),
                  label: Text(
                    'Descargar Factura',
                    style: TextStyle(color: Colors.blue),
                  ),
                ),
              ),
              
              SizedBox(width: 16),
              
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pushNamed('/wines');
                  },
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: Colors.purple),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: Icon(Icons.wine_bar, color: Colors.purple),
                  label: Text(
                    'Seguir Comprando',
                    style: TextStyle(color: Colors.purple),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? valueColor, bool isBold = false, bool isCopyable = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    style: TextStyle(
                      fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                      color: valueColor ?? Colors.black87,
                    ),
                  ),
                ),
                if (isCopyable)
                  IconButton(
                    onPressed: _copyOrderNumber,
                    icon: Icon(Icons.copy, size: 18, color: Colors.blue),
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false, bool isDiscount = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
              color: isDiscount ? Colors.red.shade800 : Colors.green.shade800,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 18 : 14,
              color: isDiscount ? Colors.red.shade800 : Colors.green.shade800,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  // Método para obtener el total real calculado
  double get totalCalculated => _calculatedTotal;
} 