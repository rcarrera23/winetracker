import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/ab_testing_service.dart';
import '../../services/email_service.dart';

class ABTestingReportsScreen extends StatefulWidget {
  final String? testId;
  
  const ABTestingReportsScreen({
    Key? key,
    this.testId,
  }) : super(key: key);

  @override
  State<ABTestingReportsScreen> createState() => _ABTestingReportsScreenState();
}

class _ABTestingReportsScreenState extends State<ABTestingReportsScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  
  // Datos del reporte
  Map<String, dynamic>? _reportData;
  Map<String, dynamic>? _testDetails;
  List<Map<String, dynamic>> _performanceData = [];
  List<Map<String, dynamic>> _conversionFunnel = [];
  
  // Filtros y configuración
  String _selectedPeriod = 'last_30_days';
  String _selectedMetric = 'all';
  DateTime _startDate = DateTime.now().subtract(Duration(days: 30));
  DateTime _endDate = DateTime.now();
  bool _includeRawData = false;
  String _exportFormat = 'pdf';

  @override
  void initState() {
    super.initState();
    _loadReportData();
  }

  Future<void> _loadReportData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (widget.testId != null) {
        // Cargar datos específicos del test
        final testResults = await ABTestingService.getABTestResults(widget.testId!);
        final testAnalysis = await ABTestingService.getABTestAnalysis(widget.testId!);
        
        setState(() {
          _testDetails = testResults;
          _reportData = testAnalysis;
          _isLoading = false;
        });
      } else {
        // Cargar reporte general
        final report = await ABTestingService.getABTestingReport(
          period: _selectedPeriod,
          metric: _selectedMetric == 'all' ? null : _selectedMetric,
          startDate: _startDate,
          endDate: _endDate,
        );
        
        setState(() {
          _reportData = report;
          _isLoading = false;
        });
      }
      
      // Cargar datos de rendimiento
      await _loadPerformanceData();
      
    } catch (e) {
      setState(() {
        _errorMessage = 'Error cargando reporte: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadPerformanceData() async {
    try {
      // Simular datos de rendimiento para desarrollo
      setState(() {
        _performanceData = _getMockPerformanceData();
        _conversionFunnel = _getMockConversionFunnel();
      });
    } catch (e) {
      print('Error cargando datos de rendimiento: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('📊 Reportes Avanzados - A/B Testing'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _loadReportData,
            icon: Icon(Icons.refresh),
            tooltip: 'Actualizar datos',
          ),
          IconButton(
            onPressed: _exportReport,
            icon: Icon(Icons.download),
            tooltip: 'Exportar reporte',
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _buildErrorView()
              : SingleChildScrollView(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Filtros y configuración
                      _buildFiltersSection(),
                      
                      SizedBox(height: 24),
                      
                      // Resumen ejecutivo
                      _buildExecutiveSummary(),
                      
                      SizedBox(height: 24),
                      
                      // Métricas de rendimiento
                      _buildPerformanceMetrics(),
                      
                      SizedBox(height: 24),
                      
                      // Gráficos de rendimiento
                      _buildPerformanceCharts(),
                      
                      SizedBox(height: 24),
                      
                      // Análisis de conversión
                      _buildConversionAnalysis(),
                      
                      SizedBox(height: 24),
                      
                      // Comparación de variantes
                      _buildVariantsComparison(),
                      
                      SizedBox(height: 24),
                      
                      // Insights y recomendaciones
                      _buildInsightsAndRecommendations(),
                      
                      SizedBox(height: 32),
                    ],
                  ),
                ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red),
          SizedBox(height: 16),
          Text(
            'Error cargando reporte',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(_errorMessage!, style: TextStyle(color: Colors.grey)),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadReportData,
            child: Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '🔍 Filtros y Configuración',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedPeriod,
                    decoration: InputDecoration(
                      labelText: 'Período',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem(value: 'last_7_days', child: Text('Últimos 7 días')),
                      DropdownMenuItem(value: 'last_30_days', child: Text('Últimos 30 días')),
                      DropdownMenuItem(value: 'last_90_days', child: Text('Últimos 90 días')),
                      DropdownMenuItem(value: 'custom', child: Text('Personalizado')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedPeriod = value;
                        });
                        if (value != 'custom') {
                          _loadReportData();
                        }
                      }
                    },
                  ),
                ),
                
                SizedBox(width: 16),
                
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedMetric,
                    decoration: InputDecoration(
                      labelText: 'Métrica Principal',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem(value: 'all', child: Text('Todas las métricas')),
                      DropdownMenuItem(value: 'open_rate', child: Text('Tasa de Apertura')),
                      DropdownMenuItem(value: 'click_rate', child: Text('Tasa de Clic')),
                      DropdownMenuItem(value: 'conversion_rate', child: Text('Tasa de Conversión')),
                      DropdownMenuItem(value: 'revenue', child: Text('Ingresos')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedMetric = value;
                        });
                        _loadReportData();
                      }
                    },
                  ),
                ),
                
                SizedBox(width: 16),
                
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _exportFormat,
                    decoration: InputDecoration(
                      labelText: 'Formato de Exportación',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem(value: 'pdf', child: Text('PDF')),
                      DropdownMenuItem(value: 'excel', child: Text('Excel')),
                      DropdownMenuItem(value: 'csv', child: Text('CSV')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _exportFormat = value;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 16),
            
            Row(
              children: [
                Checkbox(
                  value: _includeRawData,
                  onChanged: (value) {
                    setState(() {
                      _includeRawData = value ?? false;
                    });
                  },
                ),
                Text('Incluir datos raw en exportación'),
                
                Spacer(),
                
                ElevatedButton.icon(
                  onPressed: _exportReport,
                  icon: Icon(Icons.download),
                  label: Text('Exportar Reporte'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExecutiveSummary() {
    final totalTests = _reportData?['total_tests'] ?? 0;
    final activeTests = _reportData?['active_tests'] ?? 0;
    final completedTests = _reportData?['completed_tests'] ?? 0;
    final averageImprovement = _reportData?['average_improvement'] ?? 0.0;
    
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '📋 Resumen Ejecutivo',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20),
            
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    title: 'Tests Totales',
                    value: totalTests.toString(),
                    icon: Icons.science,
                    color: Colors.deepPurple,
                    subtitle: 'Todos los tests creados',
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildSummaryCard(
                    title: 'Tests Activos',
                    value: activeTests.toString(),
                    icon: Icons.play_circle,
                    color: Colors.green,
                    subtitle: 'En ejecución',
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildSummaryCard(
                    title: 'Tests Completados',
                    value: completedTests.toString(),
                    icon: Icons.check_circle,
                    color: Colors.blue,
                    subtitle: 'Con resultados',
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildSummaryCard(
                    title: 'Mejora Promedio',
                    value: '${averageImprovement.toStringAsFixed(1)}%',
                    icon: Icons.trending_up,
                    color: Colors.amber,
                    subtitle: 'Incremento promedio',
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 20),
            
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.lightbulb, color: Colors.blue.shade600, size: 24),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Insight Clave',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Los tests con asuntos que incluyen emojis y ofertas específicas muestran un 23% más de tasa de apertura en promedio.',
                          style: TextStyle(color: Colors.blue.shade600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String subtitle,
  }) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 32),
          ),
          SizedBox(height: 16),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 4),
          Text(
            subtitle,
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

  Widget _buildPerformanceMetrics() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '📈 Métricas de Rendimiento',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20),
            
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    title: 'Tasa de Apertura',
                    value: '24.8%',
                    change: '+5.2%',
                    isPositive: true,
                    icon: Icons.mail_open,
                    color: Colors.blue,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildMetricCard(
                    title: 'Tasa de Clic',
                    value: '8.3%',
                    change: '+2.1%',
                    isPositive: true,
                    icon: Icons.touch_app,
                    color: Colors.green,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildMetricCard(
                    title: 'Tasa de Conversión',
                    value: '3.2%',
                    change: '+0.8%',
                    isPositive: true,
                    icon: Icons.shopping_cart,
                    color: Colors.orange,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildMetricCard(
                    title: 'Ingresos por Email',
                    value: '\$2.45',
                    change: '+12.3%',
                    isPositive: true,
                    icon: Icons.attach_money,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String change,
    required bool isPositive,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isPositive ? Colors.green.shade100 : Colors.red.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  change,
                  style: TextStyle(
                    color: isPositive ? Colors.green.shade700 : Colors.red.shade700,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceCharts() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '📊 Gráficos de Rendimiento',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20),
            
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 300,
                    child: _buildLineChart(),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Container(
                    height: 300,
                    child: _buildBarChart(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLineChart() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Evolución de Métricas',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 16),
        Expanded(
          child: LineChart(
            LineChartData(
              gridData: FlGridData(show: true),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                  ),
                ),
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              borderData: FlBorderData(show: true),
              lineBarsData: [
                LineChartBarData(
                  spots: [
                    FlSpot(0, 20),
                    FlSpot(1, 22),
                    FlSpot(2, 25),
                    FlSpot(3, 24),
                    FlSpot(4, 28),
                    FlSpot(5, 26),
                    FlSpot(6, 30),
                  ],
                  isCurved: true,
                  color: Colors.blue,
                  barWidth: 3,
                  dotData: FlDotData(show: true),
                ),
                LineChartBarData(
                  spots: [
                    FlSpot(0, 8),
                    FlSpot(1, 9),
                    FlSpot(2, 10),
                    FlSpot(3, 9),
                    FlSpot(4, 11),
                    FlSpot(5, 10),
                    FlSpot(6, 12),
                  ],
                  isCurved: true,
                  color: Colors.green,
                  barWidth: 3,
                  dotData: FlDotData(show: true),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBarChart() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Comparación de Variantes',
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
              maxY: 100,
              barTouchData: BarTouchData(enabled: false),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                  ),
                ),
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              borderData: FlBorderData(show: true),
              barGroups: [
                BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 65, color: Colors.blue)]),
                BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 78, color: Colors.green)]),
                BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 45, color: Colors.orange)]),
                BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 82, color: Colors.purple)]),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConversionAnalysis() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '🔄 Análisis de Conversión',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20),
            
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 300,
                    child: _buildFunnelChart(),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: [
                      _buildFunnelStep('Emails Enviados', 1000, 100, Colors.blue),
                      SizedBox(height: 16),
                      _buildFunnelStep('Emails Abiertos', 248, 24.8, Colors.green),
                      SizedBox(height: 16),
                      _buildFunnelStep('Clics', 83, 8.3, Colors.orange),
                      SizedBox(height: 16),
                      _buildFunnelStep('Conversiones', 32, 3.2, Colors.red),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFunnelChart() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Embudo de Conversión',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 16),
        Expanded(
          child: CustomPaint(
            size: Size.infinite,
            painter: FunnelPainter(),
          ),
        ),
      ],
    );
  }

  Widget _buildFunnelStep(String title, int count, double percentage, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '$count ($percentage%)',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVariantsComparison() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '⚖️ Comparación de Variantes',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20),
            
            Row(
              children: [
                Expanded(
                  child: _buildVariantComparisonCard(
                    title: 'Variante A',
                    color: Colors.blue,
                    stats: {
                      'sent': 500,
                      'opens': 125,
                      'clicks': 42,
                      'conversions': 15,
                      'open_rate': 25.0,
                      'click_rate': 8.4,
                      'conversion_rate': 3.0,
                    },
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildVariantComparisonCard(
                    title: 'Variante B',
                    color: Colors.green,
                    stats: {
                      'sent': 500,
                      'opens': 148,
                      'clicks': 58,
                      'conversions': 22,
                      'open_rate': 29.6,
                      'click_rate': 11.6,
                      'conversion_rate': 4.4,
                    },
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 20),
            
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.emoji_events, color: Colors.amber.shade600, size: 24),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ganador: Variante B',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.amber.shade700,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'La Variante B muestra una mejora del 18.4% en tasa de apertura y 46.7% en tasa de conversión con una significancia estadística del 95%.',
                          style: TextStyle(color: Colors.amber.shade600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVariantComparisonCard(String title, Color color, Map<String, dynamic> stats) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 20),
          
          _buildComparisonRow('Enviados', stats['sent'].toString(), ''),
          _buildComparisonRow('Aperturas', stats['opens'].toString(), '${stats['open_rate']}%'),
          _buildComparisonRow('Clics', stats['clicks'].toString(), '${stats['click_rate']}%'),
          _buildComparisonRow('Conversiones', stats['conversions'].toString(), '${stats['conversion_rate']}%'),
        ],
      ),
    );
  }

  Widget _buildComparisonRow(String label, String value, String percentage) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          Row(
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (percentage.isNotEmpty) ...[
                SizedBox(width: 8),
                Text(
                  percentage,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInsightsAndRecommendations() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '💡 Insights y Recomendaciones',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20),
            
            Row(
              children: [
                Expanded(
                  child: _buildInsightCard(
                    title: 'Asuntos con Emojis',
                    description: 'Los asuntos que incluyen emojis relevantes muestran un 23% más de tasa de apertura.',
                    icon: Icons.emoji_emotions,
                    color: Colors.blue,
                    priority: 'Alta',
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildInsightCard(
                    title: 'Ofertas Específicas',
                    description: 'Incluir porcentajes específicos de descuento aumenta la tasa de conversión en un 18%.',
                    icon: Icons.local_offer,
                    color: Colors.green,
                    priority: 'Media',
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildInsightCard(
                    title: 'Urgencia y Escasez',
                    description: 'Crear sensación de urgencia mejora el rendimiento en un 15%.',
                    icon: Icons.timer,
                    color: Colors.orange,
                    priority: 'Media',
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 20),
            
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.recommend, color: Colors.green.shade600, size: 24),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Recomendación Principal',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade700,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Implementar la Variante B como estándar para futuras campañas de ofertas, ya que ha demostrado un rendimiento superior consistente.',
                          style: TextStyle(color: Colors.green.shade600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInsightCard({
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required String priority,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getPriorityColor(priority).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  priority,
                  style: TextStyle(
                    color: _getPriorityColor(priority),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            description,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'alta':
        return Colors.red;
      case 'media':
        return Colors.orange;
      case 'baja':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  List<Map<String, dynamic>> _getMockPerformanceData() {
    return [
      {'date': '2024-01-01', 'open_rate': 22.5, 'click_rate': 7.8, 'conversion_rate': 2.9},
      {'date': '2024-01-02', 'open_rate': 24.1, 'click_rate': 8.2, 'conversion_rate': 3.1},
      {'date': '2024-01-03', 'open_rate': 23.8, 'click_rate': 8.0, 'conversion_rate': 3.0},
      {'date': '2024-01-04', 'open_rate': 25.3, 'click_rate': 8.5, 'conversion_rate': 3.2},
      {'date': '2024-01-05', 'open_rate': 26.7, 'click_rate': 8.9, 'conversion_rate': 3.4},
    ];
  }

  List<Map<String, dynamic>> _getMockConversionFunnel() {
    return [
      {'step': 'Emails Enviados', 'count': 1000, 'percentage': 100.0},
      {'step': 'Emails Abiertos', 'count': 248, 'percentage': 24.8},
      {'step': 'Clics', 'count': 83, 'percentage': 8.3},
      {'step': 'Conversiones', 'count': 32, 'percentage': 3.2},
    ];
  }

  void _exportReport() {
    // TODO: Implementar exportación de reporte
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Exportando reporte en formato $_exportFormat...'),
        backgroundColor: Colors.green,
      ),
    );
  }
}

// ============================================================================
// 🎨 PAINTER PERSONALIZADO PARA EL EMBUDO
// ============================================================================

class FunnelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue.shade300
      ..style = PaintingStyle.fill;

    final path = Path();
    
    // Dibujar embudo simple
    path.moveTo(size.width * 0.1, 0);
    path.lineTo(size.width * 0.9, 0);
    path.lineTo(size.width * 0.8, size.height * 0.25);
    path.lineTo(size.width * 0.2, size.height * 0.25);
    path.close();
    
    path.moveTo(size.width * 0.2, size.height * 0.25);
    path.lineTo(size.width * 0.8, size.height * 0.25);
    path.lineTo(size.width * 0.7, size.height * 0.5);
    path.lineTo(size.width * 0.3, size.height * 0.5);
    path.close();
    
    path.moveTo(size.width * 0.3, size.height * 0.5);
    path.lineTo(size.width * 0.7, size.height * 0.5);
    path.lineTo(size.width * 0.6, size.height * 0.75);
    path.lineTo(size.width * 0.4, size.height * 0.75);
    path.close();
    
    path.moveTo(size.width * 0.4, size.height * 0.75);
    path.lineTo(size.width * 0.6, size.height * 0.75);
    path.lineTo(size.width * 0.5, size.height);
    path.lineTo(size.width * 0.5, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
} 