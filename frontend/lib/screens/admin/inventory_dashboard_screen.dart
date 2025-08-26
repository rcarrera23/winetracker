import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/inventory_service.dart';
import '../../models/wine.dart';

class InventoryDashboardScreen extends StatefulWidget {
  @override
  _InventoryDashboardScreenState createState() => _InventoryDashboardScreenState();
}

class _InventoryDashboardScreenState extends State<InventoryDashboardScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  String? _errorMessage;
  
  // Datos del dashboard
  Map<String, dynamic>? _overviewData;
  List<Map<String, dynamic>>? _lowStockAlerts;
  List<Map<String, dynamic>>? _turnoverData;
  
  // Filtros
  int _selectedPeriod = 30;
  int _stockThreshold = 10;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadDashboardData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Cargar datos en paralelo
      final results = await Future.wait([
        InventoryService.getInventoryOverview(),
        InventoryService.getLowStockAlerts(threshold: _stockThreshold),
        InventoryService.getInventoryTurnover(periodDays: _selectedPeriod),
      ]);

      setState(() {
        _overviewData = results[0];
        
        // Casting seguro de tipos para evitar errores de JavaScript
        final lowStockData = results[1]['alerts'];
        if (lowStockData is List) {
          _lowStockAlerts = lowStockData.cast<Map<String, dynamic>>();
        } else {
          _lowStockAlerts = [];
        }
        
        final turnoverData = results[2]['turnover_data'];
        if (turnoverData is List) {
          _turnoverData = turnoverData.cast<Map<String, dynamic>>();
        } else {
          _turnoverData = [];
        }
        
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error cargando datos: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Dashboard de Inventario',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Color(0xFF8B0000),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadDashboardData,
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: Color(0xFF8B0000)))
          : _errorMessage != null
              ? _buildErrorWidget()
              : _buildDashboardContent(),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red),
          SizedBox(height: 16),
          Text(
            'Error al cargar datos',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(_errorMessage!),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadDashboardData,
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF8B0000),
              foregroundColor: Colors.white,
            ),
            child: Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardContent() {
    return Column(
      children: [
        // Filtros superiores
        _buildFiltersSection(),
        
        // Contenido principal con tabs
        Expanded(
          child: Column(
            children: [
              // Tabs
              Container(
                color: Colors.grey.shade100,
                child: TabBar(
                  controller: _tabController,
                  labelColor: Color(0xFF8B0000),
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: Color(0xFF8B0000),
                  tabs: [
                    Tab(icon: Icon(Icons.dashboard), text: 'Vista General'),
                    Tab(icon: Icon(Icons.warning), text: 'Alertas'),
                    Tab(icon: Icon(Icons.analytics), text: 'Análisis'),
                  ],
                ),
              ),
              
              // Contenido de los tabs
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildOverviewTab(),
                    _buildAlertsTab(),
                    _buildAnalyticsTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFiltersSection() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Período de Análisis',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                DropdownButton<int>(
                  value: _selectedPeriod,
                  isExpanded: true,
                  items: [
                    DropdownMenuItem(value: 7, child: Text('7 días')),
                    DropdownMenuItem(value: 30, child: Text('30 días')),
                    DropdownMenuItem(value: 90, child: Text('90 días')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedPeriod = value!;
                    });
                    _loadDashboardData();
                  },
                ),
              ],
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Umbral de Stock',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                DropdownButton<int>(
                  value: _stockThreshold,
                  isExpanded: true,
                  items: [
                    DropdownMenuItem(value: 5, child: Text('5 unidades')),
                    DropdownMenuItem(value: 10, child: Text('10 unidades')),
                    DropdownMenuItem(value: 20, child: Text('20 unidades')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _stockThreshold = value!;
                    });
                    _loadDashboardData();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    if (_overviewData == null) return Center(child: Text('No hay datos disponibles'));
    
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Métricas principales
          _buildMetricsGrid(),
          SizedBox(height: 24),
          
          // Gráfico de productos más vendidos
          _buildTopSellingChart(),
          SizedBox(height: 24),
          
          // Resumen de inventario
          _buildInventorySummary(),
        ],
      ),
    );
  }

  Widget _buildMetricsGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildMetricCard(
          'Total Productos',
          '${_overviewData!['total_products']}',
          Icons.inventory,
          Color(0xFF8B0000),
        ),
        _buildMetricCard(
          'Stock Bajo',
          '${_overviewData!['low_stock_products']}',
          Icons.warning,
          Color(0xFFFF8C00),
        ),
        _buildMetricCard(
          'Sin Stock',
          '${_overviewData!['out_of_stock_products']}',
          Icons.error,
          Color(0xFFDC143C),
        ),
        _buildMetricCard(
          'Valor Total',
          '\$${_overviewData!['total_inventory_value'].toStringAsFixed(2)}',
          Icons.attach_money,
          Color(0xFF228B22),
        ),
      ],
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      padding: EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 32, color: color),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTopSellingChart() {
    final topProducts = _overviewData!['top_selling_products'] as List;
    if (topProducts.isEmpty) return SizedBox.shrink();
    
    return Container(
      height: 300,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Productos Más Vendidos (Últimos 30 días)',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          Expanded(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: topProducts.fold(0.0, (max, product) => 
                  (product['total_sold'] ?? 0.0) > max ? (product['total_sold'] ?? 0.0) : max),
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() >= topProducts.length) return Text('');
                        final product = topProducts[value.toInt()];
                        return Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text(
                            product['name'].toString().substring(0, 
                              product['name'].toString().length > 8 ? 8 : product['name'].toString().length),
                            style: TextStyle(fontSize: 10),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: TextStyle(fontSize: 10),
                        );
                      },
                    ),
                  ),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(
                  topProducts.length,
                  (index) => BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: (topProducts[index]['total_sold'] ?? 0.0).toDouble(),
                        color: Color(0xFF8B0000),
                        width: 20,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInventorySummary() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Resumen de Inventario',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildSummaryItem(
                  'Productos Activos',
                  '${_overviewData!['total_products']}',
                  Icons.check_circle,
                  Colors.green,
                ),
              ),
              Expanded(
                child: _buildSummaryItem(
                  'Necesita Atención',
                  '${_overviewData!['low_stock_products'] + _overviewData!['out_of_stock_products']}',
                  Icons.warning,
                  Colors.orange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon, Color color) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Icon(icon, size: 24, color: color),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAlertsTab() {
    if (_lowStockAlerts == null || _lowStockAlerts!.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, size: 64, color: Colors.green),
            SizedBox(height: 16),
            Text(
              '¡Excelente! No hay alertas de stock',
              style: TextStyle(fontSize: 18, color: Colors.green),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: _lowStockAlerts!.length,
      itemBuilder: (context, index) {
        final alert = _lowStockAlerts![index];
        return _buildAlertCard(alert);
      },
    );
  }

  Widget _buildAlertCard(Map<String, dynamic> alert) {
    final isCritical = alert['alert_level'] == 'CRÍTICO';
    
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCritical ? Colors.red : Colors.orange,
          width: 2,
        ),
      ),
      child: ListTile(
        leading: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isCritical ? Colors.red.shade100 : Colors.orange.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            isCritical ? Icons.error : Icons.warning,
            color: isCritical ? Colors.red : Colors.orange,
          ),
        ),
        title: Text(
          alert['name'],
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Stock actual: ${alert['current_stock']} unidades'),
            Text('Nivel: ${alert['alert_level']}'),
          ],
        ),
        trailing: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isCritical ? Colors.red : Colors.orange,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            alert['alert_level'],
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnalyticsTab() {
    if (_turnoverData == null || _turnoverData!.isEmpty) {
      return Center(child: Text('No hay datos de análisis disponibles'));
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Gráfico de rotación
          _buildTurnoverChart(),
          SizedBox(height: 24),
          
          // Lista de productos por categoría
          _buildCategoryList(),
        ],
      ),
    );
  }

  Widget _buildTurnoverChart() {
    final categories = {'A': 0, 'B': 0, 'C': 0};
    for (var product in _turnoverData!) {
      final category = product['category'] ?? 'C';
      categories[category] = (categories[category] ?? 0) + 1;
    }

    return Container(
      height: 300,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Distribución por Categoría ABC',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          Expanded(
            child: PieChart(
              PieChartData(
                sections: [
                  PieChartSectionData(
                    color: Color(0xFF8B0000),
                    value: categories['A']?.toDouble() ?? 0,
                    title: 'A (${categories['A']})',
                    radius: 60,
                    titleStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  PieChartSectionData(
                    color: Color(0xFFB22222),
                    value: categories['B']?.toDouble() ?? 0,
                    title: 'B (${categories['B']})',
                    radius: 60,
                    titleStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  PieChartSectionData(
                    color: Color(0xFFDC143C),
                    value: categories['C']?.toDouble() ?? 0,
                    title: 'C (${categories['C']})',
                    radius: 60,
                    titleStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
                centerSpaceRadius: 40,
                sectionsSpace: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryList() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Leyenda de Categorías',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          _buildCategoryItem('A', 'Alta rotación (>1.0)', Color(0xFF8B0000)),
          _buildCategoryItem('B', 'Rotación media (0.5-1.0)', Color(0xFFB22222)),
          _buildCategoryItem('C', 'Baja rotación (<0.5)', Color(0xFFDC143C)),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(String category, String description, Color color) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          SizedBox(width: 12),
          Text(
            '$category: $description',
            style: TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }
} 