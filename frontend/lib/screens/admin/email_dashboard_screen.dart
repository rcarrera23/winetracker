import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/email_service.dart';
import '../../services/auth_service.dart';
import '../../utils/email_templates.dart';
import 'email_template_editor_screen.dart';
import 'email_scheduling_screen.dart';
import 'ab_testing_screen.dart';

class EmailDashboardScreen extends StatefulWidget {
  const EmailDashboardScreen({Key? key}) : super(key: key);

  @override
  State<EmailDashboardScreen> createState() => _EmailDashboardScreenState();
}

class _EmailDashboardScreenState extends State<EmailDashboardScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  
  // Datos del dashboard
  Map<String, dynamic>? _emailStats;
  List<Map<String, dynamic>> _emailTemplates = [];
  List<Map<String, dynamic>> _recentEmails = [];
  List<Map<String, dynamic>> _emailPerformance = [];
  
  // Filtros
  String _selectedPeriod = '7d';
  String _selectedEmailType = 'all';
  DateTime _startDate = DateTime.now().subtract(Duration(days: 7));
  DateTime _endDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Cargar estadísticas de emails
      final stats = await EmailService.getEmailStats(
        period: _selectedPeriod,
        emailType: _selectedEmailType == 'all' ? null : _selectedEmailType,
      );

      // Cargar plantillas de email
      final templates = await EmailService.getEmailTemplates();

      // Cargar emails recientes (simulado por ahora)
      final recentEmails = _getMockRecentEmails();

      // Cargar datos de rendimiento (simulado por ahora)
      final performance = _getMockEmailPerformance();

      setState(() {
        _emailStats = stats;
        _emailTemplates = templates;
        _recentEmails = recentEmails;
        _emailPerformance = performance;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error cargando datos: $e';
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> _getMockRecentEmails() {
    return [
      {
        'id': 'email_001',
        'type': 'order_confirmation',
        'customer_email': 'cliente1@email.com',
        'customer_name': 'Juan Pérez',
        'subject': '🎉 ¡Tu pedido #WT001 ha sido confirmado!',
        'status': 'sent',
        'sent_at': DateTime.now().subtract(Duration(hours: 2)),
        'opened': true,
        'clicked': false,
      },
      {
        'id': 'email_002',
        'type': 'shipping_update',
        'customer_email': 'cliente2@email.com',
        'customer_name': 'María García',
        'subject': '📦 Actualización de tu envío #WT002',
        'status': 'sent',
        'sent_at': DateTime.now().subtract(Duration(hours: 4)),
        'opened': true,
        'clicked': true,
      },
      {
        'id': 'email_003',
        'type': 'review_reminder',
        'customer_email': 'cliente3@email.com',
        'customer_name': 'Carlos López',
        'subject': '⭐ ¿Cómo fue tu experiencia con el pedido #WT003?',
        'status': 'sent',
        'sent_at': DateTime.now().subtract(Duration(hours: 6)),
        'opened': false,
        'clicked': false,
      },
      {
        'id': 'email_004',
        'type': 'special_offer',
        'customer_email': 'cliente4@email.com',
        'customer_name': 'Ana Martínez',
        'subject': '🔥 20% OFF en Vinos Tintos - ¡No te lo pierdas!',
        'status': 'sent',
        'sent_at': DateTime.now().subtract(Duration(hours: 8)),
        'opened': true,
        'clicked': true,
      },
    ];
  }

  List<Map<String, dynamic>> _getMockEmailPerformance() {
    return [
      {'type': 'order_confirmation', 'sent': 45, 'opened': 38, 'clicked': 12, 'rate': 84.4},
      {'type': 'shipping_update', 'sent': 32, 'opened': 28, 'clicked': 18, 'rate': 87.5},
      {'type': 'review_reminder', 'sent': 28, 'opened': 15, 'clicked': 8, 'rate': 53.6},
      {'type': 'special_offer', 'sent': 67, 'opened': 42, 'clicked': 23, 'rate': 62.7},
      {'type': 'welcome', 'sent': 23, 'opened': 20, 'clicked': 15, 'rate': 87.0},
    ];
  }

  void _onPeriodChanged(String? period) {
    if (period != null) {
      setState(() {
        _selectedPeriod = period;
      });
      _loadDashboardData();
    }
  }

  void _onEmailTypeChanged(String? emailType) {
    if (emailType != null) {
      setState(() {
        _selectedEmailType = emailType;
      });
      _loadDashboardData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('📧 Dashboard de Emails'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _loadDashboardData,
            icon: Icon(Icons.refresh),
            tooltip: 'Actualizar datos',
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
                      
                      // Métricas principales
                      _buildMainMetrics(),
                      
                      SizedBox(height: 24),
                      
                      // Gráficos de rendimiento
                      _buildPerformanceCharts(),
                      
                      SizedBox(height: 24),
                      
                      // Plantillas de email
                      _buildEmailTemplates(),
                      
                      SizedBox(height: 24),
                      
                      // Programación automática
                      _buildAutomationSection(),
                      
                      SizedBox(height: 24),
                      
                      // A/B Testing
                      _buildABTestingSection(),
                      
                      SizedBox(height: 24),
                      
                      // Emails recientes
                      _buildRecentEmails(),
                      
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
            'Error cargando dashboard',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(_errorMessage!, style: TextStyle(color: Colors.grey)),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadDashboardData,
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
              'Filtros',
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
                      DropdownMenuItem(value: '1d', child: Text('Últimas 24h')),
                      DropdownMenuItem(value: '7d', child: Text('Últimos 7 días')),
                      DropdownMenuItem(value: '30d', child: Text('Últimos 30 días')),
                      DropdownMenuItem(value: '90d', child: Text('Últimos 90 días')),
                    ],
                    onChanged: _onPeriodChanged,
                  ),
                ),
                
                SizedBox(width: 16),
                
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedEmailType,
                    decoration: InputDecoration(
                      labelText: 'Tipo de Email',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem(value: 'all', child: Text('Todos los tipos')),
                      DropdownMenuItem(value: 'order_confirmation', child: Text('Confirmación de Pedido')),
                      DropdownMenuItem(value: 'shipping_update', child: Text('Actualización de Envío')),
                      DropdownMenuItem(value: 'review_reminder', child: Text('Recordatorio de Review')),
                      DropdownMenuItem(value: 'special_offer', child: Text('Oferta Especial')),
                      DropdownMenuItem(value: 'welcome', child: Text('Bienvenida')),
                    ],
                    onChanged: _onEmailTypeChanged,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainMetrics() {
    final stats = _emailStats ?? {};
    final totalSent = stats['total_sent'] ?? 0;
    final totalOpened = stats['total_opened'] ?? 0;
    final totalClicked = stats['total_clicked'] ?? 0;
    final openRate = totalSent > 0 ? (totalOpened / totalSent * 100) : 0.0;
    final clickRate = totalOpened > 0 ? (totalClicked / totalOpened * 100) : 0.0;

    return Row(
      children: [
        Expanded(
          child: _buildMetricCard(
            title: 'Emails Enviados',
            value: totalSent.toString(),
            icon: Icons.send,
            color: Colors.blue,
            subtitle: 'Total del período',
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: _buildMetricCard(
            title: 'Tasa de Apertura',
            value: '${openRate.toStringAsFixed(1)}%',
            icon: Icons.visibility,
            color: Colors.green,
            subtitle: '${totalOpened} de ${totalSent}',
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: _buildMetricCard(
            title: 'Tasa de Clic',
            value: '${clickRate.toStringAsFixed(1)}%',
            icon: Icons.touch_app,
            color: Colors.orange,
            subtitle: '${totalClicked} de ${totalOpened}',
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard({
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

  Widget _buildPerformanceCharts() {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Card(
            elevation: 2,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '📊 Rendimiento por Tipo de Email',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 16),
                  SizedBox(
                    height: 300,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: 100,
                        barTouchData: BarTouchData(enabled: false),
                        titlesData: FlTitlesData(
                          show: true,
                          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final types = ['Confirmación', 'Envío', 'Review', 'Oferta', 'Bienvenida'];
                                if (value.toInt() < types.length) {
                                  return Padding(
                                    padding: EdgeInsets.only(top: 8),
                                    child: Text(
                                      types[value.toInt()],
                                      style: TextStyle(fontSize: 10),
                                    ),
                                  );
                                }
                                return Text('');
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 40,
                              getTitlesWidget: (value, meta) {
                                return Text('${value.toInt()}%', style: TextStyle(fontSize: 10));
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        barGroups: _emailPerformance.asMap().entries.map((entry) {
                          final index = entry.key;
                          final data = entry.value;
                          return BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: data['rate'].toDouble(),
                                color: _getEmailTypeColor(data['type']),
                                width: 20,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        
        SizedBox(width: 16),
        
        Expanded(
          child: Card(
            elevation: 2,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '📈 Distribución de Emails',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 16),
                  SizedBox(
                    height: 300,
                    child: PieChart(
                      PieChartData(
                        sections: _emailPerformance.map((data) {
                          final color = _getEmailTypeColor(data['type']);
                                                     final percentage = (data['sent'] / _emailPerformance.fold<int>(0, (sum, item) => sum + (item['sent'] as int))) * 100;
                          
                          return PieChartSectionData(
                            color: color,
                            value: data['sent'].toDouble(),
                            title: '${percentage.toStringAsFixed(1)}%',
                            radius: 80,
                            titleStyle: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          );
                        }).toList(),
                        centerSpaceRadius: 40,
                        sectionsSpace: 2,
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 16),
                  
                  // Leyenda
                  ..._emailPerformance.map((data) {
                    final color = _getEmailTypeColor(data['type']);
                    final typeName = _getEmailTypeDisplayName(data['type']);
                    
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
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              typeName,
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                          Text(
                            '${data['sent']}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmailTemplates() {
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
                  '📝 Plantillas de Email',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () async {
                        final result = await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => EmailTemplateEditorScreen(),
                          ),
                        );
                        if (result == true) {
                          // Recargar datos si se creó/actualizó una plantilla
                          _loadDashboardData();
                        }
                      },
                      icon: Icon(Icons.add),
                      label: Text('Nueva Plantilla'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final result = await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => EmailTemplateEditorScreen(),
                          ),
                        );
                        if (result == true) {
                          // Recargar datos si se creó/actualizó una plantilla
                          _loadDashboardData();
                        }
                      },
                      icon: Icon(Icons.edit),
                      label: Text('Editar Plantillas'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 16),
            
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: _emailTemplates.length,
              itemBuilder: (context, index) {
                final template = _emailTemplates[index];
                return _buildTemplateCard(template);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAutomationSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '⏰ Programación Automática',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.schedule,
                          size: 48,
                          color: Colors.blue.shade600,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Emails Programados',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Programa emails para envío futuro',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.blue.shade600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => EmailSchedulingScreen(),
                              ),
                            );
                          },
                          icon: Icon(Icons.schedule),
                          label: Text('Gestionar'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade600,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                SizedBox(width: 16),
                
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.campaign,
                          size: 48,
                          color: Colors.green.shade600,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Campañas de Email',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade700,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Crea y gestiona campañas masivas',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.green.shade600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => EmailSchedulingScreen(),
                              ),
                            );
                          },
                          icon: Icon(Icons.campaign),
                          label: Text('Gestionar'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade600,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                SizedBox(width: 16),
                
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.purple.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.purple.shade200),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          size: 48,
                          color: Colors.purple.shade600,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Flujos Automáticos',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.purple.shade700,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Configura flujos basados en eventos',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.purple.shade600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => EmailSchedulingScreen(),
                              ),
                            );
                          },
                          icon: Icon(Icons.auto_awesome),
                          label: Text('Gestionar'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple.shade600,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildABTestingSection() {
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
                  '📊 A/B Testing - Optimización de Campañas',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ABTestingScreen(),
                      ),
                    );
                  },
                  icon: Icon(Icons.science),
                  label: Text('Gestionar A/B Testing'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.deepPurple.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.deepPurple.shade200),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.science,
                          size: 48,
                          color: Colors.deepPurple.shade600,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Tests A/B Activos',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple.shade700,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Optimiza tus campañas con pruebas científicas',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.deepPurple.shade600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => ABTestingScreen(),
                              ),
                            );
                          },
                          icon: Icon(Icons.science),
                          label: Text('Ver Tests'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple.shade600,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                SizedBox(width: 16),
                
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.amber.shade200),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.emoji_events,
                          size: 48,
                          color: Colors.amber.shade600,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Tests Completados',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber.shade700,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Analiza resultados y aplica mejoras',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.amber.shade600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => ABTestingScreen(),
                              ),
                            );
                          },
                          icon: Icon(Icons.analytics),
                          label: Text('Ver Resultados'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber.shade600,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                SizedBox(width: 16),
                
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.trending_up,
                          size: 48,
                          color: Colors.green.shade600,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Insights de Optimización',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade700,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Descubre patrones y mejores prácticas',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.green.shade600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => ABTestingScreen(),
                              ),
                            );
                          },
                          icon: Icon(Icons.lightbulb),
                          label: Text('Ver Insights'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade600,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTemplateCard(Map<String, dynamic> template) {
    final isActive = template['is_active'] ?? false;
    final category = template['category'] ?? 'general';
    
    return InkWell(
      onTap: () async {
        final result = await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => EmailTemplateEditorScreen(template: template),
          ),
        );
        if (result == true) {
          // Recargar datos si se actualizó la plantilla
          _loadDashboardData();
        }
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isActive ? Colors.green.shade50 : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive ? Colors.green.shade200 : Colors.grey.shade300,
          ),
        ),
        child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getCategoryColor(category).withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _getCategoryIcon(category),
              color: _getCategoryColor(category),
              size: 20,
            ),
          ),
          
          SizedBox(width: 16),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  template['name'] ?? 'Plantilla',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  template['description'] ?? '',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  template['subject'] ?? '',
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          
          Column(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isActive ? Colors.green : Colors.grey,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isActive ? 'Activa' : 'Inactiva',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: 8),
              Text(
                _getCategoryDisplayName(category),
                style: TextStyle(
                  color: _getCategoryColor(category),
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecentEmails() {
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
                  '📧 Emails Recientes',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // Aquí se abriría la vista completa de emails
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Vista completa próximamente')),
                    );
                  },
                  child: Text('Ver Todos'),
                ),
              ],
            ),
            SizedBox(height: 16),
            
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: _recentEmails.length,
              itemBuilder: (context, index) {
                final email = _recentEmails[index];
                return _buildEmailCard(email);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailCard(Map<String, dynamic> email) {
    final type = email['type'] ?? '';
    final status = email['status'] ?? '';
    final isOpened = email['opened'] ?? false;
    final isClicked = email['clicked'] ?? false;
    
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getEmailTypeColor(type).withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _getEmailTypeIcon(type),
              color: _getEmailTypeColor(type),
              size: 20,
            ),
          ),
          
          SizedBox(width: 16),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  email['customer_name'] ?? 'Cliente',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  email['subject'] ?? '',
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      email['customer_email'] ?? '',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                    Spacer(),
                    Text(
                      _formatRelativeTime(email['sent_at']),
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          Column(
            children: [
              // Estado del email
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor(status),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _getStatusDisplayName(status),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              
              SizedBox(height: 8),
              
              // Indicadores de engagement
              Row(
                children: [
                  Icon(
                    Icons.visibility,
                    size: 16,
                    color: isOpened ? Colors.green : Colors.grey,
                  ),
                  SizedBox(width: 4),
                  Icon(
                    Icons.touch_app,
                    size: 16,
                    color: isClicked ? Colors.blue : Colors.grey,
                  ),
                ],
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

  Color _getEmailTypeColor(String type) {
    switch (type) {
      case 'order_confirmation':
        return Colors.green;
      case 'shipping_update':
        return Colors.orange;
      case 'review_reminder':
        return Colors.yellow.shade700;
      case 'special_offer':
        return Colors.red;
      case 'welcome':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData _getEmailTypeIcon(String type) {
    switch (type) {
      case 'order_confirmation':
        return Icons.check_circle;
      case 'shipping_update':
        return Icons.local_shipping;
      case 'review_reminder':
        return Icons.star;
      case 'special_offer':
        return Icons.local_offer;
      case 'welcome':
        return Icons.waving_hand;
      default:
        return Icons.email;
    }
  }

  String _getEmailTypeDisplayName(String type) {
    switch (type) {
      case 'order_confirmation':
        return 'Confirmación';
      case 'shipping_update':
        return 'Envío';
      case 'review_reminder':
        return 'Review';
      case 'special_offer':
        return 'Oferta';
      case 'welcome':
        return 'Bienvenida';
      default:
        return type;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'orders':
        return Colors.green;
      case 'shipping':
        return Colors.orange;
      case 'reviews':
        return Colors.yellow.shade700;
      case 'promotions':
        return Colors.red;
      case 'onboarding':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'orders':
        return Icons.shopping_cart;
      case 'shipping':
        return Icons.local_shipping;
      case 'reviews':
        return Icons.star;
      case 'promotions':
        return Icons.local_offer;
      case 'onboarding':
        return Icons.person_add;
      default:
        return Icons.category;
    }
  }

  String _getCategoryDisplayName(String category) {
    switch (category) {
      case 'orders':
        return 'Pedidos';
      case 'shipping':
        return 'Envíos';
      case 'reviews':
        return 'Reviews';
      case 'promotions':
        return 'Promociones';
      case 'onboarding':
        return 'Bienvenida';
      default:
        return category;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'sent':
        return Colors.green;
      case 'delivered':
        return Colors.blue;
      case 'failed':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _getStatusDisplayName(String status) {
    switch (status) {
      case 'sent':
        return 'Enviado';
      case 'delivered':
        return 'Entregado';
      case 'failed':
        return 'Fallido';
      case 'pending':
        return 'Pendiente';
      default:
        return status;
    }
  }

  String _formatRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h';
    } else {
      return '${difference.inDays}d';
    }
  }
} 