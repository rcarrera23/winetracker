import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/email_service.dart';
import '../../services/ab_testing_service.dart';
import '../../utils/email_templates.dart';
import 'ab_testing_reports_screen.dart';

class ABTestingScreen extends StatefulWidget {
  const ABTestingScreen({Key? key}) : super(key: key);

  @override
  State<ABTestingScreen> createState() => _ABTestingScreenState();
}

class _ABTestingScreenState extends State<ABTestingScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  
  // Datos de A/B Testing
  List<Map<String, dynamic>> _abTests = [];
  List<Map<String, dynamic>> _activeTests = [];
  List<Map<String, dynamic>> _completedTests = [];
  
  // Filtros
  String _selectedStatus = 'all';
  String _selectedMetric = 'all';
  DateTime _startDate = DateTime.now().subtract(Duration(days: 30));
  DateTime _endDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadABTestingData();
  }

  Future<void> _loadABTestingData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Cargar todos los tests A/B
      final allTests = await ABTestingService.getABTests();
      
      // Cargar tests activos
      final activeTests = await ABTestingService.getActiveABTests();
      
      // Cargar tests completados
      final completedTests = await ABTestingService.getCompletedABTests();

      setState(() {
        _abTests = allTests;
        _activeTests = activeTests;
        _completedTests = completedTests;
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
        title: Text('📊 A/B Testing - Optimización de Campañas'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _loadABTestingData,
            icon: Icon(Icons.refresh),
            tooltip: 'Actualizar datos',
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => ABTestingReportsScreen(),
                ),
              );
            },
            icon: Icon(Icons.analytics),
            tooltip: 'Reportes Avanzados',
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
                      // Filtros
                      _buildFilters(),
                      
                      SizedBox(height: 24),
                      
                      // Resumen de A/B Testing
                      _buildABTestingSummary(),
                      
                      SizedBox(height: 16),
                      
                      // Botón para reportes generales
                      Center(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => ABTestingReportsScreen(),
                              ),
                            );
                          },
                          icon: Icon(Icons.analytics),
                          label: Text('📊 Ver Reportes Avanzados'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                            textStyle: TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                      
                      SizedBox(height: 24),
                      
                      // Tests activos
                      _buildActiveTests(),
                      
                      SizedBox(height: 24),
                      
                      // Tests completados
                      _buildCompletedTests(),
                      
                      SizedBox(height: 32),
                    ],
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateABTestDialog(),
        icon: Icon(Icons.science),
        label: Text('Nuevo Test A/B'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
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
            'Error cargando A/B Testing',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(_errorMessage!, style: TextStyle(color: Colors.grey)),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadABTestingData,
            child: Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '🔍 Filtros',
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
                    value: _selectedStatus,
                    decoration: InputDecoration(
                      labelText: 'Estado',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem(value: 'all', child: Text('Todos los estados')),
                      DropdownMenuItem(value: 'active', child: Text('Activo')),
                      DropdownMenuItem(value: 'paused', child: Text('Pausado')),
                      DropdownMenuItem(value: 'completed', child: Text('Completado')),
                      DropdownMenuItem(value: 'draft', child: Text('Borrador')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedStatus = value;
                        });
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
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildABTestingSummary() {
    final totalTests = _abTests.length;
    final activeTests = _activeTests.length;
    final completedTests = _completedTests.length;
    final winningTests = _completedTests.where((t) => t['winner'] != null).length;

    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            title: 'Tests A/B Totales',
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
            subtitle: 'Resultados finales',
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: _buildSummaryCard(
            title: 'Tests Ganadores',
            value: winningTests.toString(),
            icon: Icons.emoji_events,
            color: Colors.amber,
            subtitle: 'Con ganador definido',
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String subtitle,
  }) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 32),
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
                fontSize: 16,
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
      ),
    );
  }

  Widget _buildActiveTests() {
    final filteredTests = _activeTests.where((test) {
      if (_selectedStatus != 'all' && test['status'] != _selectedStatus) return false;
      if (_selectedMetric != 'all' && test['primary_metric'] != _selectedMetric) return false;
      return true;
    }).toList();

    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '🔄 Tests A/B Activos',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showCreateABTestDialog(),
                  icon: Icon(Icons.add),
                  label: Text('Nuevo Test'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            
            if (filteredTests.isEmpty)
              Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Column(
                    children: [
                      Icon(Icons.science, size: 64, color: Colors.grey.shade400),
                      SizedBox(height: 16),
                      Text(
                        'No hay tests A/B activos',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Crea tu primer test para optimizar campañas',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: filteredTests.length,
                itemBuilder: (context, index) {
                  final test = filteredTests[index];
                  return _buildActiveTestCard(test);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveTestCard(Map<String, dynamic> test) {
    final status = test['status'] ?? '';
    final primaryMetric = test['primary_metric'] ?? '';
    final progress = test['progress'] ?? 0.0;
    final variantA = test['variant_a'] ?? {};
    final variantB = test['variant_b'] ?? {};
    
    return Container(
      margin: EdgeInsets.only(bottom: 16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header del test
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _getStatusColor(status).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getStatusIcon(status),
                  color: _getStatusColor(status),
                  size: 20,
                ),
              ),
              
              SizedBox(width: 16),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      test['name'] ?? 'Sin nombre',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      test['description'] ?? 'Sin descripción',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getStatusColor(status),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _getStatusDisplayName(status),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          
          SizedBox(height: 20),
          
          // Métrica principal y progreso
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Métrica Principal',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      _getMetricDisplayName(primaryMetric),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ],
                ),
              ),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Progreso del Test',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '${(progress * 100).toInt()}%',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Muestra Objetivo',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '${test['target_sample_size'] ?? 0}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          SizedBox(height: 16),
          
          // Barra de progreso
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
          ),
          
          SizedBox(height: 20),
          
          // Variantes A y B
          Row(
            children: [
              Expanded(
                child: _buildVariantCard(
                  'Variante A',
                  variantA,
                  Colors.blue,
                  test['variant_a_stats'] ?? {},
                ),
              ),
              
              SizedBox(width: 16),
              
              Expanded(
                child: _buildVariantCard(
                  'Variante B',
                  variantB,
                  Colors.green,
                  test['variant_b_stats'] ?? {},
                ),
              ),
            ],
          ),
          
          SizedBox(height: 20),
          
          // Acciones del test
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.access_time, size: 16, color: Colors.grey.shade600),
                  SizedBox(width: 8),
                  Text(
                    'Iniciado: ${_formatDate(test['start_date'])}',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              
              Row(
                children: [
                  if (status == 'active') ...[
                    TextButton.icon(
                      onPressed: () => _pauseABTest(test),
                      icon: Icon(Icons.pause, size: 16),
                      label: Text('Pausar'),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                    ),
                    SizedBox(width: 8),
                  ] else if (status == 'paused') ...[
                    TextButton.icon(
                      onPressed: () => _resumeABTest(test),
                      icon: Icon(Icons.play_arrow, size: 16),
                      label: Text('Reanudar'),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        foregroundColor: Colors.green,
                      ),
                    ),
                    SizedBox(width: 8),
                  ],
                  
                  TextButton.icon(
                    onPressed: () => _viewABTestDetails(test),
                    icon: Icon(Icons.visibility, size: 16),
                    label: Text('Ver Detalles'),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  ),
                  
                  SizedBox(width: 8),
                  
                  TextButton.icon(
                    onPressed: () => _viewABTestReport(test),
                    icon: Icon(Icons.analytics, size: 16),
                    label: Text('Reporte'),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      foregroundColor: Colors.deepPurple,
                    ),
                  ),
                  
                  SizedBox(width: 8),
                  
                  ElevatedButton.icon(
                    onPressed: () => _endABTest(test),
                    icon: Icon(Icons.stop, size: 16),
                    label: Text('Finalizar Test'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVariantCard(String title, Map<String, dynamic> variant, Color color, Map<String, dynamic> stats) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: color,
            ),
          ),
          SizedBox(height: 8),
          Text(
            variant['subject'] ?? 'Sin asunto',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 12),
          
          // Estadísticas de la variante
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Enviados',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      '${stats['sent'] ?? 0}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Aperturas',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      '${stats['opens'] ?? 0}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Clics',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      '${stats['clicks'] ?? 0}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedTests() {
    final filteredTests = _completedTests.where((test) {
      if (_selectedStatus != 'all' && test['status'] != _selectedStatus) return false;
      if (_selectedMetric != 'all' && test['primary_metric'] != _selectedMetric) return false;
      return true;
    }).toList();

    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '🏆 Tests A/B Completados',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            
            if (filteredTests.isEmpty)
              Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Column(
                    children: [
                      Icon(Icons.emoji_events, size: 64, color: Colors.grey.shade400),
                      SizedBox(height: 16),
                      Text(
                        'No hay tests A/B completados',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Los tests completados aparecerán aquí',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: filteredTests.length,
                itemBuilder: (context, index) {
                  final test = filteredTests[index];
                  return _buildCompletedTestCard(test);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletedTestCard(Map<String, dynamic> test) {
    final winner = test['winner'];
    final primaryMetric = test['primary_metric'] ?? '';
    final improvement = test['improvement'] ?? 0.0;
    
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: winner != null ? Colors.amber.shade100 : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  winner != null ? Icons.emoji_events : Icons.science,
                  color: winner != null ? Colors.amber.shade700 : Colors.grey.shade700,
                  size: 20,
                ),
              ),
              
              SizedBox(width: 16),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      test['name'] ?? 'Sin nombre',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      winner != null 
                          ? 'Ganador: Variante ${winner == 'A' ? 'A' : 'B'}'
                          : 'Sin ganador definido',
                      style: TextStyle(
                        color: winner != null ? Colors.green.shade600 : Colors.grey.shade600,
                        fontSize: 14,
                        fontWeight: winner != null ? FontWeight.w500 : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
              
              if (winner != null && improvement > 0)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '+${improvement.toStringAsFixed(1)}%',
                    style: TextStyle(
                      color: Colors.green.shade700,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          
          SizedBox(height: 16),
          
          Row(
            children: [
              Icon(Icons.trending_up, size: 16, color: Colors.grey.shade600),
              SizedBox(width: 8),
              Text(
                'Métrica: ${_getMetricDisplayName(primaryMetric)}',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),
              
              Spacer(),
              
              TextButton.icon(
                onPressed: () => _viewABTestResults(test),
                icon: Icon(Icons.analytics, size: 16),
                label: Text('Ver Resultados'),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================================
  // 🔧 MÉTODOS AUXILIARES
  // ============================================================================

  Color _getStatusColor(String status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'paused':
        return Colors.orange;
      case 'completed':
        return Colors.blue;
      case 'draft':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'active':
        return Icons.play_circle;
      case 'paused':
        return Icons.pause_circle;
      case 'completed':
        return Icons.check_circle;
      case 'draft':
        return Icons.edit;
      default:
        return Icons.science;
    }
  }

  String _getStatusDisplayName(String status) {
    switch (status) {
      case 'active':
        return 'Activo';
      case 'paused':
        return 'Pausado';
      case 'completed':
        return 'Completado';
      case 'draft':
        return 'Borrador';
      default:
        return status;
    }
  }

  String _getMetricDisplayName(String metric) {
    switch (metric) {
      case 'open_rate':
        return 'Tasa de Apertura';
      case 'click_rate':
        return 'Tasa de Clic';
      case 'conversion_rate':
        return 'Tasa de Conversión';
      case 'revenue':
        return 'Ingresos';
      default:
        return metric;
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'Fecha no definida';
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return 'Fecha inválida';
    }
  }

  // ============================================================================
  // 🚀 ACCIONES DE USUARIO
  // ============================================================================

  void _showCreateABTestDialog() {
    // TODO: Implementar diálogo de creación de test A/B
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Crear test A/B próximamente')),
    );
  }

  void _pauseABTest(Map<String, dynamic> test) {
    // TODO: Implementar pausa de test A/B
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Pausar test próximamente')),
    );
  }

  void _resumeABTest(Map<String, dynamic> test) {
    // TODO: Implementar reanudación de test A/B
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Reanudar test próximamente')),
    );
  }

  void _endABTest(Map<String, dynamic> test) {
    // TODO: Implementar finalización de test A/B
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Finalizar test próximamente')),
    );
  }

  void _viewABTestDetails(Map<String, dynamic> test) {
    // TODO: Implementar vista de detalles de test A/B
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Ver detalles próximamente')),
    );
  }

  void _viewABTestResults(Map<String, dynamic> test) {
    // TODO: Implementar vista de resultados de test A/B
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Ver resultados próximamente')),
    );
  }

  void _viewABTestReport(Map<String, dynamic> test) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ABTestingReportsScreen(
          testId: test['id'],
        ),
      ),
    );
  }
} 