import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:intl/intl.dart';
import '../../services/auth_service.dart';
import '../../services/analytics_service.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({Key? key}) : super(key: key);

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final AuthService _authService = AuthService();

  Future<void> _logout() async {
    await _authService.logout();
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    }
  }
  Map<String, dynamic> _dashboardData = {};
  Map<String, dynamic> _salesStats = {};
  Map<String, dynamic> _revenueStats = {};
  Map<String, dynamic> _productStats = {};
  Map<String, dynamic> _customerStats = {};
  Map<String, dynamic> _orderStats = {};
  bool _isLoading = true;
  String? _errorMessage;
  
  // Variables para el selector de fechas
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  bool _isLoadingChart = false;

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
    _loadChartData(); // Cargar datos del gráfico con el rango inicial
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? pickedRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: const Color(0xFF8B0000),
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedRange != null) {
      setState(() {
        _startDate = pickedRange.start;
        _endDate = pickedRange.end;
      });
      await _loadChartData();
    }
  }

  Future<void> _loadChartData() async {
    setState(() {
      _isLoadingChart = true;
    });

    try {
      final days = _endDate.difference(_startDate).inDays + 1;
      final response = await AnalyticsService.getRevenueChart(
        startDate: _startDate,
        endDate: _endDate,
        days: days,
      );

      if (mounted && response != null) {
        setState(() {
          _dashboardData['revenue_chart'] = response;
          _isLoadingChart = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingChart = false;
        });
      }
    }
  }

  Map<String, dynamic> _getBestDay(List<dynamic> chartData) {
    if (chartData.isEmpty) return {'value': 0.0, 'date': ''};
    
    var bestDay = chartData[0];
    for (final day in chartData) {
      final currentValue = (day['value'] as num?)?.toDouble() ?? 0.0;
      final bestValue = (bestDay['value'] as num?)?.toDouble() ?? 0.0;
      if (currentValue > bestValue) {
        bestDay = day;
      }
    }
    return bestDay;
  }

  Future<void> _loadAnalytics() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      print('📊 AnalyticsScreen._loadAnalytics - Iniciando carga de datos');
      
      // Cargar todos los datos de analytics en paralelo
      final results = await Future.wait([
        AnalyticsService.getDashboardData(),
        AnalyticsService.getSalesStats(),
        AnalyticsService.getRevenueStats(),
        AnalyticsService.getProductStats(),
        AnalyticsService.getCustomerStats(),
        AnalyticsService.getOrderStats(),
      ]);

      setState(() {
        _dashboardData = results[0] ?? {};
        _salesStats = results[1] ?? {};
        _revenueStats = results[2] ?? {};
        _productStats = results[3] ?? {};
        _customerStats = results[4] ?? {};
        _orderStats = results[5] ?? {};
        _isLoading = false;
        
        print('📊 AnalyticsScreen._loadAnalytics - Datos cargados exitosamente');
        print('📊 Dashboard data keys: ${_dashboardData.keys.toList()}');
        print('📊 Sales stats keys: ${_salesStats.keys.toList()}');
      });
    } catch (e) {
      print('📊 AnalyticsScreen._loadAnalytics - Error: $e');
      setState(() {
        _errorMessage = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics Dashboard'),
        backgroundColor: const Color(0xFF8B0000),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAnalytics,
            tooltip: 'Actualizar',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Cerrar Sesión',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red.shade300,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _errorMessage!,
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadAnalytics,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Resumen general
                      _buildSummaryCards(),
                      const SizedBox(height: 24),
                      
                      // Gráficos y métricas
                      _buildChartsSection(),
                      const SizedBox(height: 24),
                      
                      // Productos más vendidos
                      _buildTopProductsSection(),
                      const SizedBox(height: 24),
                      
                      // Clientes principales
                      _buildTopCustomersSection(),
                      const SizedBox(height: 24),
                      
                      // Pedidos recientes
                      _buildRecentOrdersSection(),
                    ],
                  ),
                ),
    );
  }

  Widget _buildSummaryCards() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildMetricCard(
          title: 'Ventas Totales',
          value: '\$${_salesStats['total_sales']?.toString() ?? '0'}',
          icon: Icons.attach_money,
          color: Colors.green,
          change: '${_salesStats['sales_growth']?.toString() ?? '0'}%',
          isPositive: (_salesStats['sales_growth'] ?? 0) >= 0,
        ),
        _buildMetricCard(
          title: 'Pedidos',
          value: '${_salesStats['total_orders']?.toString() ?? '0'}',
          icon: Icons.shopping_bag,
          color: Colors.blue,
          change: '${_salesStats['order_growth']?.toString() ?? '0'}%',
          isPositive: (_salesStats['order_growth'] ?? 0) >= 0,
        ),
        _buildMetricCard(
          title: 'Clientes',
          value: '${_customerStats['total_customers']?.toString() ?? '0'}',
          icon: Icons.people,
          color: Colors.orange,
          change: '${_customerStats['customer_growth']?.toString() ?? '0'}%',
          isPositive: (_customerStats['customer_growth'] ?? 0) >= 0,
        ),
        _buildMetricCard(
          title: 'Productos',
          value: '${_productStats['total_products']?.toString() ?? '0'}',
          icon: Icons.inventory,
          color: Colors.purple,
          change: '${_productStats['product_growth']?.toString() ?? '0'}%',
          isPositive: (_productStats['product_growth'] ?? 0) >= 0,
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String change,
    required bool isPositive,
  }) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  isPositive ? Icons.trending_up : Icons.trending_down,
                  color: isPositive ? Colors.green : Colors.red,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  change,
                  style: TextStyle(
                    color: isPositive ? Colors.green : Colors.red,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartsSection() {
    final revenueChart = _dashboardData['revenue_chart'] as List? ?? [];
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '📊 Ingresos por Fecha',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Total en rojo
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8B0000), Color(0xFFDC143C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF8B0000).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.attach_money,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Total Vendido: \$${_revenueStats['monthly_revenue']?.toStringAsFixed(2) ?? '0.00'}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (revenueChart.isEmpty)
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.bar_chart,
                        size: 48,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'No hay datos de ingresos disponibles',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (_isLoadingChart)
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8B0000)),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Cargando datos del gráfico...',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              _buildRevenueChart(revenueChart),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueChart(List<dynamic> chartData) {
    if (chartData.isEmpty) return const SizedBox.shrink();
    
    // Encontrar el valor máximo para escalar el gráfico
    double maxValue = 0;
    double minValue = double.infinity;
    for (final item in chartData) {
      final value = (item['value'] as num?)?.toDouble() ?? 0;
      if (value > maxValue) maxValue = value;
      if (value < minValue) minValue = value;
    }
    
    if (maxValue == 0) maxValue = 1;
    if (minValue == double.infinity) minValue = 0;
    
    // Agregar padding al rango para mejor visualización
    final range = maxValue - minValue;
    maxValue += range * 0.1;
    minValue = minValue > 0 ? (minValue - range * 0.1).clamp(0, double.infinity) : 0;
    
    return Container(
      height: 280,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            const Color(0xFF8B0000).withOpacity(0.02),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
          BoxShadow(
            color: const Color(0xFF8B0000).withOpacity(0.05),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(
          color: Colors.grey.shade100,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header del gráfico
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 4,
                            height: 20,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF8B0000), Color(0xFFA52A2A)],
                              ),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Evolución de Ingresos',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey.shade800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ingresos diarios de pedidos completados',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade500,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              '${chartData.length} días en el período',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey.shade400,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                                    ],
              ),
            ],
              ),
              
              const SizedBox(height: 12),
              
              // Selector de fechas y estadísticas
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _selectDateRange,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.date_range,
                              size: 16,
                              color: Colors.grey.shade600,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${DateFormat('MMM dd').format(_startDate)} - ${DateFormat('MMM dd, yyyy').format(_endDate)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (chartData.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.amber.shade200),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.star,
                            size: 14,
                            color: Colors.amber.shade700,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Mejor día: \$${_getBestDay(chartData)['value'].toStringAsFixed(0)}',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.amber.shade800,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Área del gráfico
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      // Área principal del gráfico
                      SizedBox(
                        height: constraints.maxHeight - 60, // Reservar espacio para etiquetas
                        child: CustomPaint(
                          size: Size(constraints.maxWidth, constraints.maxHeight - 60),
                          painter: LineChartPainter(
                            chartData: chartData,
                            maxValue: maxValue,
                            minValue: minValue,
                            bestDay: _getBestDay(chartData),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 8),
                      
                      // Etiquetas de fecha
                      SizedBox(
                        height: 16,
                      child: Row(
                        children: chartData.asMap().entries.map<Widget>((entry) {
                          final item = entry.value;
                          final date = item['date'] as String? ?? '';
                          String formattedDate = date;
                          
                          // Formatear fecha más elegante
                          if (date.length >= 10) {
                            try {
                              final parts = date.split('-');
                              if (parts.length >= 3) {
                                final month = int.parse(parts[1]);
                                final day = int.parse(parts[2]);
                                final monthNames = [
                                  '', 'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
                                  'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'
                                ];
                                formattedDate = '${monthNames[month]} $day';
                              }
                            } catch (e) {
                              formattedDate = date.length > 5 ? date.substring(5) : date;
                            }
                          }
                          
                          return Expanded(
                            child: Center(
                              child: Text(
                                formattedDate,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopProductsSection() {
    final topProducts = _productStats['top_selling_products'] as List? ?? [];
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '🏆 Productos Más Vendidos',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (topProducts.isEmpty)
              Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No hay datos disponibles',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: topProducts.length,
                itemBuilder: (context, index) {
                  final product = topProducts[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFF8B0000),
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(product['name'] ?? 'Producto'),
                    subtitle: Text('${product['sales'] ?? 0} ventas'),
                    trailing: Text(
                      '\$${product['revenue']?.toString() ?? '0'}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopCustomersSection() {
    final topCustomers = _customerStats['top_customers'] as List? ?? [];
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '👥 Clientes Principales',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (topCustomers.isEmpty)
              Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.people_outline,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No hay datos disponibles',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: topCustomers.length,
                itemBuilder: (context, index) {
                  final customer = topCustomers[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue.shade100,
                      child: Text(
                        (customer['name'] ?? 'C')[0].toUpperCase(),
                        style: TextStyle(
                          color: Colors.blue.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(customer['name'] ?? 'Cliente'),
                    subtitle: Text('${customer['orders'] ?? 0} pedidos'),
                    trailing: Text(
                      '\$${customer['total_spent']?.toString() ?? '0'}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentOrdersSection() {
    final recentOrders = _dashboardData['recent_orders'] as List? ?? [];
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '🛒 Pedidos Recientes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (recentOrders.isEmpty)
              Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No hay pedidos recientes',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: recentOrders.length,
                itemBuilder: (context, index) {
                  final order = recentOrders[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.green.shade100,
                      child: Icon(
                        Icons.shopping_bag,
                        color: Colors.green.shade700,
                      ),
                    ),
                    title: Text('Pedido #${order['order_number'] ?? order['id']}'),
                    subtitle: Text(order['customer_name'] ?? 'Cliente'),
                    trailing: Text(
                      '\$${order['total_amount']?.toString() ?? '0'}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class LineChartPainter extends CustomPainter {
  final List<dynamic> chartData;
  final double maxValue;
  final double minValue;
  final Map<String, dynamic> bestDay;

  LineChartPainter({
    required this.chartData,
    required this.maxValue,
    required this.minValue,
    required this.bestDay,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (chartData.isEmpty) return;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final gradientPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF8B0000).withOpacity(0.3),
          const Color(0xFF8B0000).withOpacity(0.05),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final pointPaint = Paint()
      ..style = PaintingStyle.fill;

    final shadowPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.black.withOpacity(0.1)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    // Dibujar grid lines
    _drawGridLines(canvas, size);

    // Calcular puntos
    final points = <Offset>[];
    final gradientPoints = <Offset>[];
    
    for (int i = 0; i < chartData.length; i++) {
      final value = (chartData[i]['value'] as num?)?.toDouble() ?? 0;
      final x = (i / (chartData.length - 1)) * size.width;
      final y = size.height - ((value - minValue) / (maxValue - minValue)) * size.height;
      
      points.add(Offset(x, y));
      gradientPoints.add(Offset(x, y));
    }

    // Agregar puntos para cerrar el área del gradiente
    if (gradientPoints.isNotEmpty) {
      gradientPoints.add(Offset(gradientPoints.last.dx, size.height));
      gradientPoints.add(Offset(gradientPoints.first.dx, size.height));
    }

    // Dibujar área de gradiente
    if (gradientPoints.length > 2) {
      final gradientPath = Path();
      gradientPath.moveTo(gradientPoints.first.dx, gradientPoints.first.dy);
      
      for (int i = 1; i < gradientPoints.length - 2; i++) {
        gradientPath.lineTo(gradientPoints[i].dx, gradientPoints[i].dy);
      }
      
      gradientPath.lineTo(gradientPoints[gradientPoints.length - 2].dx, gradientPoints[gradientPoints.length - 2].dy);
      gradientPath.lineTo(gradientPoints.last.dx, gradientPoints.last.dy);
      gradientPath.close();
      
      canvas.drawPath(gradientPath, gradientPaint);
    }

    // Dibujar línea principal con sombra
    if (points.length > 1) {
      final path = Path();
      path.moveTo(points.first.dx, points.first.dy + 2); // Offset para sombra
      
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy + 2);
      }
      
      // Dibujar sombra
      paint.color = Colors.black.withOpacity(0.1);
      paint.strokeWidth = 3.5;
      canvas.drawPath(path, paint);
      
      // Dibujar línea principal
      final mainPath = Path();
      mainPath.moveTo(points.first.dx, points.first.dy);
      
      for (int i = 1; i < points.length; i++) {
        mainPath.lineTo(points[i].dx, points[i].dy);
      }
      
      paint.shader = LinearGradient(
        colors: [
          const Color(0xFF8B0000),
          const Color(0xFFA52A2A),
          const Color(0xFF8B0000),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
      paint.strokeWidth = 3.0;
      canvas.drawPath(mainPath, paint);
    }

    // Dibujar puntos
    for (int i = 0; i < points.length; i++) {
      final point = points[i];
      final item = chartData[i];
      final value = (item['value'] as num?)?.toDouble() ?? 0;
      final date = item['date'] as String? ?? '';
      final isBestDay = date == (bestDay['date'] as String? ?? '');
      
      // Determinar el tamaño del punto
      final pointRadius = isBestDay ? 8.0 : 6.0;
      final innerRadius = isBestDay ? 6.0 : 4.0;
      
      // Sombra del punto
      canvas.drawCircle(
        Offset(point.dx + 1, point.dy + 1),
        pointRadius,
        shadowPaint,
      );
      
      // Círculo exterior
      pointPaint.color = Colors.white;
      canvas.drawCircle(point, pointRadius, pointPaint);
      
      // Círculo interior con gradiente
      if (isBestDay) {
        // Punto especial para el mejor día
        pointPaint.shader = RadialGradient(
          colors: [
            Colors.amber.shade600,
            Colors.amber.shade700,
          ],
        ).createShader(Rect.fromCircle(center: point, radius: innerRadius));
        canvas.drawCircle(point, innerRadius, pointPaint);
        
        // Anillo dorado alrededor
        final ringPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.amber.shade400;
        canvas.drawCircle(point, pointRadius + 2, ringPaint);
      } else {
        // Punto normal
        pointPaint.shader = RadialGradient(
          colors: [
            const Color(0xFF8B0000),
            const Color(0xFFA52A2A),
          ],
        ).createShader(Rect.fromCircle(center: point, radius: innerRadius));
        canvas.drawCircle(point, innerRadius, pointPaint);
      }
      
      // Reset shader para próximo uso
      pointPaint.shader = null;
      
      // Tooltip con valor si es el mejor día o tiene ventas significativas
      if (isBestDay || value > 0) {
        final tooltipText = isBestDay 
            ? '⭐ \$${value.toStringAsFixed(0)}'
            : '\$${value.toStringAsFixed(0)}';
        _drawTooltip(canvas, point, tooltipText, isBestDay);
      }
    }
  }

  void _drawGridLines(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 1;

    // Líneas horizontales
    for (int i = 0; i <= 4; i++) {
      final y = (i / 4) * size.height;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }
  }

  void _drawTooltip(Canvas canvas, Offset point, String text, [bool isBestDay = false]) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    );
    
    textPainter.layout();
    
    final tooltipWidth = textPainter.width + 16;
    final tooltipHeight = textPainter.height + 8;
    
    final tooltipRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(point.dx, point.dy - 25),
        width: tooltipWidth,
        height: tooltipHeight,
      ),
      const Radius.circular(8),
    );
    
    final tooltipPaint = Paint()
      ..shader = LinearGradient(
        colors: isBestDay 
          ? [Colors.amber.shade600, Colors.amber.shade700]
          : [const Color(0xFF8B0000), const Color(0xFFA52A2A)],
      ).createShader(tooltipRect.outerRect);
    
    // Sombra del tooltip
    final shadowRect = RRect.fromRectAndRadius(
      tooltipRect.outerRect.translate(0, 2),
      const Radius.circular(8),
    );
    
    canvas.drawRRect(
      shadowRect,
      Paint()..color = Colors.black.withOpacity(0.2),
    );
    
    // Tooltip
    canvas.drawRRect(tooltipRect, tooltipPaint);
    
    // Texto
    textPainter.paint(
      canvas,
      Offset(
        point.dx - textPainter.width / 2,
        point.dy - 25 - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
} 