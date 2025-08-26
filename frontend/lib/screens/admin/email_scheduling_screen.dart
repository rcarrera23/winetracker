import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/email_service.dart';
import '../../services/email_scheduling_service.dart';
import '../../utils/email_templates.dart';

class EmailSchedulingScreen extends StatefulWidget {
  const EmailSchedulingScreen({Key? key}) : super(key: key);

  @override
  State<EmailSchedulingScreen> createState() => _EmailSchedulingScreenState();
}

class _EmailSchedulingScreenState extends State<EmailSchedulingScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  
  // Datos de programación
  List<Map<String, dynamic>> _scheduledEmails = [];
  List<Map<String, dynamic>> _emailCampaigns = [];
  List<Map<String, dynamic>> _automatedFlows = [];
  
  // Filtros
  String _selectedStatus = 'all';
  String _selectedType = 'all';
  DateTime _startDate = DateTime.now().subtract(Duration(days: 7));
  DateTime _endDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadSchedulingData();
  }

  Future<void> _loadSchedulingData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Cargar emails programados
      final scheduled = await EmailSchedulingService.getScheduledEmails();
      
      // Cargar campañas de email
      final campaigns = await EmailSchedulingService.getEmailCampaigns();
      
      // Cargar flujos automatizados
      final flows = await EmailSchedulingService.getAutomatedFlows();

      setState(() {
        _scheduledEmails = scheduled;
        _emailCampaigns = campaigns;
        _automatedFlows = flows;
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
        title: Text('⏰ Programación Automática de Emails'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _loadSchedulingData,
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
                      
                      // Resumen de programación
                      _buildSchedulingSummary(),
                      
                      SizedBox(height: 24),
                      
                      // Emails programados
                      _buildScheduledEmails(),
                      
                      SizedBox(height: 24),
                      
                      // Campañas de email
                      _buildEmailCampaigns(),
                      
                      SizedBox(height: 24),
                      
                      // Flujos automatizados
                      _buildAutomatedFlows(),
                      
                      SizedBox(height: 32),
                    ],
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateSchedulingDialog(),
        icon: Icon(Icons.schedule),
        label: Text('Programar Email'),
        backgroundColor: Colors.green,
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
            'Error cargando programación',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(_errorMessage!, style: TextStyle(color: Colors.grey)),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadSchedulingData,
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
                      DropdownMenuItem(value: 'scheduled', child: Text('Programado')),
                      DropdownMenuItem(value: 'sent', child: Text('Enviado')),
                      DropdownMenuItem(value: 'failed', child: Text('Fallido')),
                      DropdownMenuItem(value: 'cancelled', child: Text('Cancelado')),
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
                    value: _selectedType,
                    decoration: InputDecoration(
                      labelText: 'Tipo',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem(value: 'all', child: Text('Todos los tipos')),
                      DropdownMenuItem(value: 'one_time', child: Text('Una vez')),
                      DropdownMenuItem(value: 'recurring', child: Text('Recurrente')),
                      DropdownMenuItem(value: 'campaign', child: Text('Campaña')),
                      DropdownMenuItem(value: 'automated', child: Text('Automático')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedType = value;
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

  Widget _buildSchedulingSummary() {
    final totalScheduled = _scheduledEmails.length;
    final totalCampaigns = _emailCampaigns.length;
    final totalFlows = _automatedFlows.length;
    final activeScheduled = _scheduledEmails.where((e) => e['status'] == 'scheduled').length;

    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            title: 'Emails Programados',
            value: totalScheduled.toString(),
            icon: Icons.schedule,
            color: Colors.blue,
            subtitle: '$activeScheduled activos',
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: _buildSummaryCard(
            title: 'Campañas Activas',
            value: totalCampaigns.toString(),
            icon: Icons.campaign,
            color: Colors.green,
            subtitle: 'En ejecución',
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: _buildSummaryCard(
            title: 'Flujos Automáticos',
            value: totalFlows.toString(),
            icon: Icons.auto_awesome,
            color: Colors.purple,
            subtitle: 'Configurados',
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

  Widget _buildScheduledEmails() {
    final filteredEmails = _scheduledEmails.where((email) {
      if (_selectedStatus != 'all' && email['status'] != _selectedStatus) return false;
      if (_selectedType != 'all' && email['type'] != _selectedType) return false;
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
                  '📧 Emails Programados',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () => _showCreateSchedulingDialog(),
                  child: Text('Programar Nuevo'),
                ),
              ],
            ),
            SizedBox(height: 16),
            
            if (filteredEmails.isEmpty)
              Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Column(
                    children: [
                      Icon(Icons.schedule, size: 64, color: Colors.grey.shade400),
                      SizedBox(height: 16),
                      Text(
                        'No hay emails programados',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Programa tu primer email automático',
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
                itemCount: filteredEmails.length,
                itemBuilder: (context, index) {
                  final email = filteredEmails[index];
                  return _buildScheduledEmailCard(email);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduledEmailCard(Map<String, dynamic> email) {
    final status = email['status'] ?? '';
    final type = email['type'] ?? '';
    final scheduledDate = email['scheduled_date'] != null 
        ? DateTime.parse(email['scheduled_date']) 
        : null;
    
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
                      email['subject'] ?? 'Sin asunto',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      email['recipient_count']?.toString() ?? '0',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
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
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getTypeColor(type).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getTypeDisplayName(type),
                      style: TextStyle(
                        color: _getTypeColor(type),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          SizedBox(height: 16),
          
          Row(
            children: [
              Icon(Icons.access_time, size: 16, color: Colors.grey.shade600),
              SizedBox(width: 8),
              Text(
                scheduledDate != null 
                    ? DateFormat('dd/MM/yyyy HH:mm').format(scheduledDate)
                    : 'Fecha no definida',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),
              
              Spacer(),
              
              if (status == 'scheduled') ...[
                TextButton.icon(
                  onPressed: () => _editScheduledEmail(email),
                  icon: Icon(Icons.edit, size: 16),
                  label: Text('Editar'),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
                SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _cancelScheduledEmail(email),
                  icon: Icon(Icons.cancel, size: 16),
                  label: Text('Cancelar'),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    foregroundColor: Colors.red,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmailCampaigns() {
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
                  '📢 Campañas de Email',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showCreateCampaignDialog(),
                  icon: Icon(Icons.add),
                  label: Text('Nueva Campaña'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            
            if (_emailCampaigns.isEmpty)
              Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Column(
                    children: [
                      Icon(Icons.campaign, size: 64, color: Colors.grey.shade400),
                      SizedBox(height: 16),
                      Text(
                        'No hay campañas configuradas',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Crea tu primera campaña de email marketing',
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
                itemCount: _emailCampaigns.length,
                itemBuilder: (context, index) {
                  final campaign = _emailCampaigns[index];
                  return _buildCampaignCard(campaign);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCampaignCard(Map<String, dynamic> campaign) {
    final status = campaign['status'] ?? '';
    final progress = campaign['progress'] ?? 0.0;
    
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
                  color: _getCampaignStatusColor(status).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getCampaignStatusIcon(status),
                  color: _getCampaignStatusColor(status),
                  size: 20,
                ),
              ),
              
              SizedBox(width: 16),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      campaign['name'] ?? 'Sin nombre',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      campaign['description'] ?? 'Sin descripción',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getCampaignStatusColor(status),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _getCampaignStatusDisplayName(status),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          
          SizedBox(height: 16),
          
          // Barra de progreso
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Progreso',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  Text(
                    '${(progress * 100).toInt()}%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(
                  _getCampaignStatusColor(status),
                ),
              ),
            ],
          ),
          
          SizedBox(height: 16),
          
          Row(
            children: [
              Icon(Icons.people, size: 16, color: Colors.grey.shade600),
              SizedBox(width: 8),
              Text(
                '${campaign['target_audience'] ?? 0} destinatarios',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),
              
              Spacer(),
              
              if (status == 'active') ...[
                TextButton.icon(
                  onPressed: () => _pauseCampaign(campaign),
                  icon: Icon(Icons.pause, size: 16),
                  label: Text('Pausar'),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ] else if (status == 'paused') ...[
                TextButton.icon(
                  onPressed: () => _resumeCampaign(campaign),
                  icon: Icon(Icons.play_arrow, size: 16),
                  label: Text('Reanudar'),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    foregroundColor: Colors.green,
                  ),
                ),
              ],
              
              SizedBox(width: 8),
              
              TextButton.icon(
                onPressed: () => _viewCampaignDetails(campaign),
                icon: Icon(Icons.visibility, size: 16),
                label: Text('Ver'),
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

  Widget _buildAutomatedFlows() {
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
                  '🔄 Flujos Automáticos',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showCreateFlowDialog(),
                  icon: Icon(Icons.add),
                  label: Text('Nuevo Flujo'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            
            if (_automatedFlows.isEmpty)
              Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Column(
                    children: [
                      Icon(Icons.auto_awesome, size: 64, color: Colors.grey.shade400),
                      SizedBox(height: 16),
                      Text(
                        'No hay flujos automatizados',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Configura flujos automáticos basados en eventos',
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
                itemCount: _automatedFlows.length,
                itemBuilder: (context, index) {
                  final flow = _automatedFlows[index];
                  return _buildFlowCard(flow);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFlowCard(Map<String, dynamic> flow) {
    final status = flow['status'] ?? '';
    final trigger = flow['trigger'] ?? '';
    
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
                  color: _getFlowStatusColor(status).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getFlowStatusIcon(status),
                  color: _getFlowStatusColor(status),
                  size: 20,
                ),
              ),
              
              SizedBox(width: 16),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      flow['name'] ?? 'Sin nombre',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Disparado por: ${_getTriggerDisplayName(trigger)}',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getFlowStatusColor(status),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _getFlowStatusDisplayName(status),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          
          SizedBox(height: 16),
          
          Row(
            children: [
              Icon(Icons.email, size: 16, color: Colors.grey.shade600),
              SizedBox(width: 8),
              Text(
                '${flow['email_count'] ?? 0} emails enviados',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),
              
              Spacer(),
              
              if (status == 'active') ...[
                TextButton.icon(
                  onPressed: () => _deactivateFlow(flow),
                  icon: Icon(Icons.pause, size: 16),
                  label: Text('Desactivar'),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    foregroundColor: Colors.orange,
                  ),
                ),
              ] else ...[
                TextButton.icon(
                  onPressed: () => _activateFlow(flow),
                  icon: Icon(Icons.play_arrow, size: 16),
                  label: Text('Activar'),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    foregroundColor: Colors.green,
                  ),
                ),
              ],
              
              SizedBox(width: 8),
              
              TextButton.icon(
                onPressed: () => _editFlow(flow),
                icon: Icon(Icons.edit, size: 16),
                label: Text('Editar'),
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
      case 'scheduled':
        return Colors.blue;
      case 'sent':
        return Colors.green;
      case 'failed':
        return Colors.red;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'scheduled':
        return Icons.schedule;
      case 'sent':
        return Icons.check_circle;
      case 'failed':
        return Icons.error;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.schedule;
    }
  }

  String _getStatusDisplayName(String status) {
    switch (status) {
      case 'scheduled':
        return 'Programado';
      case 'sent':
        return 'Enviado';
      case 'failed':
        return 'Fallido';
      case 'cancelled':
        return 'Cancelado';
      default:
        return status;
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'one_time':
        return Colors.blue;
      case 'recurring':
        return Colors.orange;
      case 'campaign':
        return Colors.green;
      case 'automated':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  String _getTypeDisplayName(String type) {
    switch (type) {
      case 'one_time':
        return 'Una vez';
      case 'recurring':
        return 'Recurrente';
      case 'campaign':
        return 'Campaña';
      case 'automated':
        return 'Automático';
      default:
        return type;
    }
  }

  Color _getCampaignStatusColor(String status) {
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

  IconData _getCampaignStatusIcon(String status) {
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
        return Icons.campaign;
    }
  }

  String _getCampaignStatusDisplayName(String status) {
    switch (status) {
      case 'active':
        return 'Activa';
      case 'paused':
        return 'Pausada';
      case 'completed':
        return 'Completada';
      case 'draft':
        return 'Borrador';
      default:
        return status;
    }
  }

  Color _getFlowStatusColor(String status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'inactive':
        return Colors.grey;
      case 'draft':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getFlowStatusIcon(String status) {
    switch (status) {
      case 'active':
        return Icons.auto_awesome;
      case 'inactive':
        return Icons.pause;
      case 'draft':
        return Icons.edit;
      default:
        return Icons.auto_awesome;
    }
  }

  String _getFlowStatusDisplayName(String status) {
    switch (status) {
      case 'active':
        return 'Activo';
      case 'inactive':
        return 'Inactivo';
      case 'draft':
        return 'Borrador';
      default:
        return status;
    }
  }

  String _getTriggerDisplayName(String trigger) {
    switch (trigger) {
      case 'user_registration':
        return 'Registro de usuario';
      case 'first_purchase':
        return 'Primera compra';
      case 'order_confirmation':
        return 'Confirmación de pedido';
      case 'shipping_update':
        return 'Actualización de envío';
      case 'order_delivered':
        return 'Pedido entregado';
      case 'abandoned_cart':
        return 'Carrito abandonado';
      case 'review_reminder':
        return 'Recordatorio de review';
      case 'birthday':
        return 'Cumpleaños';
      case 'inactivity':
        return 'Inactividad';
      default:
        return trigger;
    }
  }

  // ============================================================================
  // 🚀 ACCIONES DE USUARIO
  // ============================================================================

  void _showCreateSchedulingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CreateSchedulingDialog(
        onCreated: (success) {
          if (success) {
            _loadSchedulingData();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('✅ Email programado exitosamente'),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
      ),
    );
  }

  void _showCreateCampaignDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CreateCampaignDialog(
        onCreated: (success) {
          if (success) {
            _loadSchedulingData();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('✅ Campaña creada exitosamente'),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
      ),
    );
  }

  void _showCreateFlowDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CreateFlowDialog(
        onCreated: (success) {
          if (success) {
            _loadSchedulingData();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('✅ Flujo automatizado creado exitosamente'),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
      ),
    );
  }

  void _editScheduledEmail(Map<String, dynamic> email) {
    // TODO: Implementar edición de email programado
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Editar email próximamente')),
    );
  }

  void _cancelScheduledEmail(Map<String, dynamic> email) {
    // TODO: Implementar cancelación de email programado
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Cancelar email próximamente')),
    );
  }

  void _pauseCampaign(Map<String, dynamic> campaign) {
    // TODO: Implementar pausa de campaña
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Pausar campaña próximamente')),
    );
  }

  void _resumeCampaign(Map<String, dynamic> campaign) {
    // TODO: Implementar reanudación de campaña
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Reanudar campaña próximamente')),
    );
  }

  void _viewCampaignDetails(Map<String, dynamic> campaign) {
    // TODO: Implementar vista de detalles de campaña
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Ver detalles próximamente')),
    );
  }

  void _deactivateFlow(Map<String, dynamic> flow) {
    // TODO: Implementar desactivación de flujo
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Desactivar flujo próximamente')),
    );
  }

  void _activateFlow(Map<String, dynamic> flow) {
    // TODO: Implementar activación de flujo
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Activar flujo próximamente')),
    );
  }

  void _editFlow(Map<String, dynamic> flow) {
    // TODO: Implementar edición de flujo
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Editar flujo próximamente')),
    );
  }
}

// ============================================================================
// 📝 DIÁLOGO DE CREACIÓN DE PROGRAMACIÓN DE EMAILS
// ============================================================================

class CreateSchedulingDialog extends StatefulWidget {
  final Function(bool) onCreated;

  const CreateSchedulingDialog({
    Key? key,
    required this.onCreated,
  }) : super(key: key);

  @override
  State<CreateSchedulingDialog> createState() => _CreateSchedulingDialogState();
}

class _CreateSchedulingDialogState extends State<CreateSchedulingDialog> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  
  // Controllers
  final _subjectController = TextEditingController();
  final _recipientsController = TextEditingController();
  final _notesController = TextEditingController();
  
  // Variables de estado
  String _selectedTemplate = '';
  String _selectedType = 'one_time';
  DateTime _selectedDate = DateTime.now().add(Duration(hours: 1));
  TimeOfDay _selectedTime = TimeOfDay.now().add(Duration(hours: 1));
  List<String> _availableTemplates = [];
  List<String> _availableTypes = [
    'one_time',
    'recurring',
    'campaign',
  ];

  @override
  void initState() {
    super.initState();
    _loadTemplates();
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _recipientsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadTemplates() async {
    try {
      // Cargar plantillas disponibles
      final templates = await EmailService.getEmailTemplates();
      setState(() {
        _availableTemplates = templates.map((t) => t['name'] as String).toList();
        if (_availableTemplates.isNotEmpty) {
          _selectedTemplate = _availableTemplates.first;
        }
      });
    } catch (e) {
      print('Error cargando plantillas: $e');
      // Usar plantillas de ejemplo
      setState(() {
        _availableTemplates = [
          'order_confirmation',
          'shipping_update',
          'review_reminder',
          'special_offer',
          'welcome_email',
        ];
        _selectedTemplate = _availableTemplates.first;
      });
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _selectedTime.hour,
          _selectedTime.minute,
        );
      });
    }
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
        _selectedDate = DateTime(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  Future<void> _createScheduling() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final emailData = {
        'subject': _subjectController.text.trim(),
        'template_id': _selectedTemplate,
        'type': _selectedType,
        'scheduled_date': _selectedDate.toIso8601String(),
        'recipients': _recipientsController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        'notes': _notesController.text.trim(),
        'status': 'scheduled',
      };

      final success = await EmailSchedulingService.scheduleEmail(emailData);
      
      if (success) {
        widget.onCreated(true);
        Navigator.of(context).pop();
      } else {
        throw Exception('Error al programar el email');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 600,
        padding: EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.schedule, size: 32, color: Colors.blue),
                  SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      '📧 Programar Nuevo Email',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close),
                  ),
                ],
              ),
              
              SizedBox(height: 24),
              
              // Asunto del email
              TextFormField(
                controller: _subjectController,
                decoration: InputDecoration(
                  labelText: 'Asunto del Email *',
                  hintText: 'Ej: Confirmación de tu pedido #WT001',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.subject),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El asunto es obligatorio';
                  }
                  return null;
                },
              ),
              
              SizedBox(height: 16),
              
              // Plantilla
              DropdownButtonFormField<String>(
                value: _selectedTemplate.isNotEmpty ? _selectedTemplate : null,
                decoration: InputDecoration(
                  labelText: 'Plantilla *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.template),
                ),
                items: _availableTemplates.map((template) {
                  return DropdownMenuItem(
                    value: template,
                    child: Text(template.replaceAll('_', ' ').toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedTemplate = value;
                    });
                  }
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Selecciona una plantilla';
                  }
                  return null;
                },
              ),
              
              SizedBox(height: 16),
              
              // Tipo de programación
              DropdownButtonFormField<String>(
                value: _selectedType,
                decoration: InputDecoration(
                  labelText: 'Tipo de Programación *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.repeat),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'one_time',
                    child: Text('Una vez'),
                  ),
                  DropdownMenuItem(
                    value: 'recurring',
                    child: Text('Recurrente'),
                  ),
                  DropdownMenuItem(
                    value: 'campaign',
                    child: Text('Campaña'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedType = value;
                    });
                  }
                },
              ),
              
              SizedBox(height: 16),
              
              // Fecha y hora
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _selectDate,
                      child: Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade400),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today, color: Colors.grey.shade600),
                            SizedBox(width: 12),
                            Text(
                              'Fecha: ${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                              style: TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  
                  SizedBox(width: 16),
                  
                  Expanded(
                    child: InkWell(
                      onTap: _selectTime,
                      child: Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade400),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.access_time, color: Colors.grey.shade600),
                            SizedBox(width: 12),
                            Text(
                              'Hora: ${_selectedTime.format(context)}',
                              style: TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 16),
              
              // Destinatarios
              TextFormField(
                controller: _recipientsController,
                decoration: InputDecoration(
                  labelText: 'Destinatarios *',
                  hintText: 'email1@ejemplo.com, email2@ejemplo.com',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.people),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Los destinatarios son obligatorios';
                  }
                  final emails = value.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty);
                  if (emails.isEmpty) {
                    return 'Ingresa al menos un email válido';
                  }
                  return null;
                },
              ),
              
              SizedBox(height: 16),
              
              // Notas adicionales
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: 'Notas Adicionales',
                  hintText: 'Información adicional sobre este envío...',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.note),
                ),
                maxLines: 3,
              ),
              
              SizedBox(height: 24),
              
              // Botones de acción
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                    child: Text('Cancelar'),
                  ),
                  SizedBox(width: 16),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _createScheduling,
                    icon: _isLoading 
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(Icons.schedule),
                    label: Text(_isLoading ? 'Programando...' : 'Programar Email'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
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
}

// ============================================================================
// 📢 DIÁLOGO DE CREACIÓN DE CAMPAÑAS DE EMAIL
// ============================================================================

class CreateCampaignDialog extends StatefulWidget {
  final Function(bool) onCreated;

  const CreateCampaignDialog({
    Key? key,
    required this.onCreated,
  }) : super(key: key);

  @override
  State<CreateCampaignDialog> createState() => _CreateCampaignDialogState();
}

class _CreateCampaignDialogState extends State<CreateCampaignDialog> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  
  // Controllers
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _subjectController = TextEditingController();
  final _targetAudienceController = TextEditingController();
  
  // Variables de estado
  String _selectedTemplate = '';
  String _selectedStatus = 'draft';
  String _selectedAudienceType = 'all_users';
  DateTime _startDate = DateTime.now().add(Duration(days: 1));
  DateTime _endDate = DateTime.now().add(Duration(days: 30));
  List<String> _availableTemplates = [];
  List<String> _availableAudienceTypes = [
    'all_users',
    'new_users',
    'active_users',
    'inactive_users',
    'premium_users',
    'custom_segment',
  ];

  @override
  void initState() {
    super.initState();
    _loadTemplates();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _subjectController.dispose();
    _targetAudienceController.dispose();
    super.dispose();
  }

  Future<void> _loadTemplates() async {
    try {
      // Cargar plantillas disponibles
      final templates = await EmailService.getEmailTemplates();
      setState(() {
        _availableTemplates = templates.map((t) => t['name'] as String).toList();
        if (_availableTemplates.isNotEmpty) {
          _selectedTemplate = _availableTemplates.first;
        }
      });
    } catch (e) {
      print('Error cargando plantillas: $e');
      // Usar plantillas de ejemplo
      setState(() {
        _availableTemplates = [
          'special_offer',
          'newsletter',
          'product_launch',
          'seasonal_promotion',
          'loyalty_reward',
        ];
        _selectedTemplate = _availableTemplates.first;
      });
    }
  }

  Future<void> _selectStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate.add(Duration(days: 1));
        }
      });
    }
  }

  Future<void> _selectEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate,
      firstDate: _startDate,
      lastDate: DateTime.now().add(Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  Future<void> _createCampaign() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final campaignData = {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'subject': _subjectController.text.trim(),
        'template_id': _selectedTemplate,
        'status': _selectedStatus,
        'audience_type': _selectedAudienceType,
        'target_audience': int.tryParse(_targetAudienceController.text) ?? 0,
        'start_date': _startDate.toIso8601String(),
        'end_date': _endDate.toIso8601String(),
        'created_at': DateTime.now().toIso8601String(),
      };

      final success = await EmailSchedulingService.createEmailCampaign(campaignData);
      
      if (success) {
        widget.onCreated(true);
        Navigator.of(context).pop();
      } else {
        throw Exception('Error al crear la campaña');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 700,
        padding: EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.campaign, size: 32, color: Colors.green),
                  SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      '📢 Nueva Campaña de Email',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close),
                  ),
                ],
              ),
              
              SizedBox(height: 24),
              
              // Información básica
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Nombre de la Campaña *',
                        hintText: 'Ej: Ofertas de Verano 2024',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.campaign),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'El nombre es obligatorio';
                        }
                        return null;
                      },
                    ),
                  ),
                  
                  SizedBox(width: 16),
                  
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedStatus,
                      decoration: InputDecoration(
                        labelText: 'Estado Inicial *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.play_circle),
                      ),
                      items: [
                        DropdownMenuItem(value: 'draft', child: Text('Borrador')),
                        DropdownMenuItem(value: 'active', child: Text('Activa')),
                        DropdownMenuItem(value: 'paused', child: Text('Pausada')),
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
                ],
              ),
              
              SizedBox(height: 16),
              
              // Descripción
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'Descripción de la Campaña',
                  hintText: 'Describe el objetivo y contenido de esta campaña...',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
                maxLines: 3,
              ),
              
              SizedBox(height: 16),
              
              // Asunto y plantilla
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _subjectController,
                      decoration: InputDecoration(
                        labelText: 'Asunto del Email *',
                        hintText: 'Ej: 🔥 20% OFF en Vinos Tintos',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.subject),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'El asunto es obligatorio';
                        }
                        return null;
                      },
                    ),
                  ),
                  
                  SizedBox(width: 16),
                  
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedTemplate.isNotEmpty ? _selectedTemplate : null,
                      decoration: InputDecoration(
                        labelText: 'Plantilla *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.template),
                      ),
                      items: _availableTemplates.map((template) {
                        return DropdownMenuItem(
                          value: template,
                          child: Text(template.replaceAll('_', ' ').toUpperCase()),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedTemplate = value;
                          });
                        }
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Selecciona una plantilla';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 16),
              
              // Audiencia objetivo
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedAudienceType,
                      decoration: InputDecoration(
                        labelText: 'Tipo de Audiencia *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.people),
                      ),
                      items: [
                        DropdownMenuItem(value: 'all_users', child: Text('Todos los usuarios')),
                        DropdownMenuItem(value: 'new_users', child: Text('Usuarios nuevos')),
                        DropdownMenuItem(value: 'active_users', child: Text('Usuarios activos')),
                        DropdownMenuItem(value: 'inactive_users', child: Text('Usuarios inactivos')),
                        DropdownMenuItem(value: 'premium_users', child: Text('Usuarios premium')),
                        DropdownMenuItem(value: 'custom_segment', child: Text('Segmento personalizado')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedAudienceType = value;
                          });
                        }
                      },
                    ),
                  ),
                  
                  SizedBox(width: 16),
                  
                  Expanded(
                    child: TextFormField(
                      controller: _targetAudienceController,
                      decoration: InputDecoration(
                        labelText: 'Audiencia Estimada',
                        hintText: 'Número aproximado de destinatarios',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.numbers),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 16),
              
              // Fechas de la campaña
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _selectStartDate,
                      child: Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade400),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today, color: Colors.grey.shade600),
                            SizedBox(width: 12),
                            Text(
                              'Inicio: ${_startDate.day}/${_startDate.month}/${_startDate.year}',
                              style: TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  
                  SizedBox(width: 16),
                  
                  Expanded(
                    child: InkWell(
                      onTap: _selectEndDate,
                      child: Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade400),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.event_busy, color: Colors.grey.shade600),
                            SizedBox(width: 12),
                            Text(
                              'Fin: ${_endDate.day}/${_endDate.month}/${_endDate.year}',
                              style: TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 24),
              
              // Botones de acción
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                    child: Text('Cancelar'),
                  ),
                  SizedBox(width: 16),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _createCampaign,
                    icon: _isLoading 
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(Icons.campaign),
                    label: Text(_isLoading ? 'Creando...' : 'Crear Campaña'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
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
} 

// ============================================================================
// 🔄 DIÁLOGO DE CREACIÓN DE FLUJOS AUTOMATIZADOS
// ============================================================================

class CreateFlowDialog extends StatefulWidget {
  final Function(bool) onCreated;

  const CreateFlowDialog({
    Key? key,
    required this.onCreated,
  }) : super(key: key);

  @override
  State<CreateFlowDialog> createState() => _CreateFlowDialogState();
}

class _CreateFlowDialogState extends State<CreateFlowDialog> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  
  // Controllers
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  // Variables de estado
  String _selectedTrigger = 'user_registration';
  String _selectedStatus = 'draft';
  List<Map<String, dynamic>> _flowSteps = [];
  List<String> _availableTemplates = [];
  List<String> _availableTriggers = [
    'user_registration',
    'first_purchase',
    'order_confirmation',
    'shipping_update',
    'order_delivered',
    'abandoned_cart',
    'review_reminder',
    'birthday',
    'inactivity',
  ];

  @override
  void initState() {
    super.initState();
    _loadTemplates();
    _addDefaultStep();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadTemplates() async {
    try {
      // Cargar plantillas disponibles
      final templates = await EmailService.getEmailTemplates();
      setState(() {
        _availableTemplates = templates.map((t) => t['name'] as String).toList();
      });
    } catch (e) {
      print('Error cargando plantillas: $e');
      // Usar plantillas de ejemplo
      setState(() {
        _availableTemplates = [
          'welcome',
          'order_confirmation',
          'shipping_update',
          'review_reminder',
          'special_offer',
          'birthday_greeting',
        ];
      });
    }
  }

  void _addDefaultStep() {
    setState(() {
      _flowSteps.add({
        'delay': 0,
        'template': _availableTemplates.isNotEmpty ? _availableTemplates.first : '',
        'delay_unit': 'hours',
      });
    });
  }

  void _addStep() {
    setState(() {
      _flowSteps.add({
        'delay': 24,
        'template': _availableTemplates.isNotEmpty ? _availableTemplates.first : '',
        'delay_unit': 'hours',
      });
    });
  }

  void _removeStep(int index) {
    if (_flowSteps.length > 1) {
      setState(() {
        _flowSteps.removeAt(index);
      });
    }
  }

  void _updateStep(int index, String field, dynamic value) {
    setState(() {
      _flowSteps[index][field] = value;
    });
  }

  Future<void> _createFlow() async {
    if (!_formKey.currentState!.validate()) return;
    if (_flowSteps.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Debes agregar al menos un paso al flujo'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final flowData = {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'trigger': _selectedTrigger,
        'status': _selectedStatus,
        'steps': _flowSteps,
        'created_at': DateTime.now().toIso8601String(),
      };

      final success = await EmailSchedulingService.createAutomatedFlow(flowData);
      
      if (success) {
        widget.onCreated(true);
        Navigator.of(context).pop();
      } else {
        throw Exception('Error al crear el flujo automatizado');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 800,
        padding: EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome, size: 32, color: Colors.purple),
                  SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      '🔄 Nuevo Flujo Automatizado',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close),
                  ),
                ],
              ),
              
              SizedBox(height: 24),
              
              // Información básica
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Nombre del Flujo *',
                        hintText: 'Ej: Flujo de Bienvenida',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.auto_awesome),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'El nombre es obligatorio';
                        }
                        return null;
                      },
                    ),
                  ),
                  
                  SizedBox(width: 16),
                  
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedStatus,
                      decoration: InputDecoration(
                        labelText: 'Estado Inicial *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.play_circle),
                      ),
                      items: [
                        DropdownMenuItem(value: 'draft', child: Text('Borrador')),
                        DropdownMenuItem(value: 'active', child: Text('Activo')),
                        DropdownMenuItem(value: 'inactive', child: Text('Inactivo')),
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
                ],
              ),
              
              SizedBox(height: 16),
              
              // Descripción
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'Descripción del Flujo',
                  hintText: 'Describe cuándo y por qué se activa este flujo...',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
                maxLines: 2,
              ),
              
              SizedBox(height: 16),
              
              // Trigger del flujo
              DropdownButtonFormField<String>(
                value: _selectedTrigger,
                decoration: InputDecoration(
                  labelText: 'Evento Disparador *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.bolt),
                ),
                items: [
                  DropdownMenuItem(value: 'user_registration', child: Text('Registro de usuario')),
                  DropdownMenuItem(value: 'first_purchase', child: Text('Primera compra')),
                  DropdownMenuItem(value: 'order_confirmation', child: Text('Confirmación de pedido')),
                  DropdownMenuItem(value: 'shipping_update', child: Text('Actualización de envío')),
                  DropdownMenuItem(value: 'order_delivered', child: Text('Pedido entregado')),
                  DropdownMenuItem(value: 'abandoned_cart', child: Text('Carrito abandonado')),
                  DropdownMenuItem(value: 'review_reminder', child: Text('Recordatorio de review')),
                  DropdownMenuItem(value: 'birthday', child: Text('Cumpleaños')),
                  DropdownMenuItem(value: 'inactivity', child: Text('Inactividad')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedTrigger = value;
                    });
                  }
                },
              ),
              
              SizedBox(height: 24),
              
              // Pasos del flujo
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '📋 Pasos del Flujo',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _addStep,
                    icon: Icon(Icons.add),
                    label: Text('Agregar Paso'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 16),
              
              // Lista de pasos
              Container(
                constraints: BoxConstraints(maxHeight: 300),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _flowSteps.length,
                  itemBuilder: (context, index) {
                    final step = _flowSteps[index];
                    return _buildFlowStepCard(index, step);
                  },
                ),
              ),
              
              SizedBox(height: 24),
              
              // Botones de acción
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                    child: Text('Cancelar'),
                  ),
                  SizedBox(width: 16),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _createFlow,
                    icon: _isLoading 
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(Icons.auto_awesome),
                    label: Text(_isLoading ? 'Creando...' : 'Crear Flujo'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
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

  Widget _buildFlowStepCard(int index, Map<String, dynamic> step) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Paso ${index + 1}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
                ),
              ),
              
              Spacer(),
              
              if (_flowSteps.length > 1)
                IconButton(
                  onPressed: () => _removeStep(index),
                  icon: Icon(Icons.delete, color: Colors.red),
                  tooltip: 'Eliminar paso',
                ),
            ],
          ),
          
          SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: step['delay']?.toString() ?? '0',
                  decoration: InputDecoration(
                    labelText: 'Retraso',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.timer),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    _updateStep(index, 'delay', int.tryParse(value) ?? 0);
                  },
                ),
              ),
              
              SizedBox(width: 16),
              
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: step['delay_unit'] ?? 'hours',
                  decoration: InputDecoration(
                    labelText: 'Unidad',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem(value: 'minutes', child: Text('Minutos')),
                    DropdownMenuItem(value: 'hours', child: Text('Horas')),
                    DropdownMenuItem(value: 'days', child: Text('Días')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      _updateStep(index, 'delay_unit', value);
                    }
                  },
                ),
              ),
              
              SizedBox(width: 16),
              
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<String>(
                  value: step['template']?.isNotEmpty == true ? step['template'] : null,
                  decoration: InputDecoration(
                    labelText: 'Plantilla de Email *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.email),
                  ),
                  items: _availableTemplates.map((template) {
                    return DropdownMenuItem(
                      value: template,
                      child: Text(template.replaceAll('_', ' ').toUpperCase()),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      _updateStep(index, 'template', value);
                    }
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Selecciona una plantilla';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
} 