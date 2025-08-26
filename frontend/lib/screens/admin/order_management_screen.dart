import 'package:flutter/material.dart';
import '../../models/order.dart';
import '../../models/user.dart';
import '../../models/wine.dart';
import '../../services/admin_order_service.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/create_order_dialog.dart';
import '../../widgets/order_details_dialog.dart';

class OrderManagementScreen extends StatefulWidget {
  const OrderManagementScreen({Key? key}) : super(key: key);

  @override
  State<OrderManagementScreen> createState() => _OrderManagementScreenState();
}

class _OrderManagementScreenState extends State<OrderManagementScreen> {
  List<Order> _orders = [];
  List<User> _customers = [];
  List<Wine> _products = [];
  
  int _currentPage = 1;
  int _totalOrders = 0;
  int _ordersPerPage = 20;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMoreOrders = true;
  
  String _selectedStatus = '';
  String _searchQuery = '';
  
  Map<String, dynamic> _stats = {};
  
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
    _loadStats();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData({bool resetPage = false}) async {
    if (resetPage) {
      _currentPage = 1;
      _hasMoreOrders = true;
    }

    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final ordersResult = await AdminOrderService.getOrders(
        page: _currentPage,
        limit: _ordersPerPage,
        status: _selectedStatus.isNotEmpty ? _selectedStatus : null,
        searchQuery: _searchQuery.isNotEmpty ? _searchQuery : null,
      );

      if (ordersResult['orders'] != null) {
        final ordersData = ordersResult['orders'] as List<dynamic>;
        final newOrders = ordersData.map((order) => Order.fromJson(order)).toList();
        
        if (resetPage) {
          _orders = newOrders;
        } else {
          _orders.addAll(newOrders);
        }
        
        _totalOrders = ordersResult['total'] ?? 0;
        _hasMoreOrders = newOrders.length == _ordersPerPage;
      }

      // Cargar clientes y productos si no están cargados
      if (_customers.isEmpty) {
        _customers = await AdminOrderService.getCustomers();
      }
      
      if (_products.isEmpty) {
        _products = await AdminOrderService.getAvailableProducts();
      }

    } catch (e) {
      print('❌ OrderManagementScreen._loadData - Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar órdenes: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadStats() async {
    try {
      final stats = await AdminOrderService.getOrderStats();
      setState(() {
        _stats = stats;
      });
    } catch (e) {
      print('❌ OrderManagementScreen._loadStats - Error: $e');
    }
  }

  Future<void> _loadMoreOrders() async {
    if (_isLoadingMore || !_hasMoreOrders) return;

    setState(() {
      _isLoadingMore = true;
    });

    _currentPage++;
    await _loadData();

    setState(() {
      _isLoadingMore = false;
    });
  }

  Future<void> _refreshData() async {
    await _loadData(resetPage: true);
    await _loadStats();
  }

  void _filterByStatus(String? status) {
    setState(() {
      _selectedStatus = status ?? '';
    });
    _loadData(resetPage: true);
  }

  void _searchOrders() {
    setState(() {
      _searchQuery = _searchController.text.trim();
    });
    _loadData(resetPage: true);
  }

  void _clearFilters() {
    setState(() {
      _selectedStatus = '';
      _searchQuery = '';
      _searchController.clear();
    });
    _loadData(resetPage: true);
  }

  void _showCreateOrderDialog() {
    showDialog(
      context: context,
      builder: (context) => CreateOrderDialog(
        customers: _customers,
        products: _products,
        onOrderCreated: () {
          Navigator.of(context).pop();
          _refreshData();
        },
      ),
    );
  }

  void _showOrderDetails(Order order) {
    showDialog(
      context: context,
      builder: (context) => OrderDetailsDialog(order: order),
    );
  }

  Future<void> _updateOrderStatus(Order order, String newStatus) async {
    try {
      final result = await AdminOrderService.updateOrderStatus(
        orderId: order.id,
        newStatus: newStatus,
      );

      if (result['error'] == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Estado de orden actualizado exitosamente')),
        );
        _refreshData();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${result['error']}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al actualizar orden: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Órdenes'),
        backgroundColor: Colors.red[800],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtros y búsqueda
          _buildFiltersSection(),
          
          // Estadísticas
          _buildStatsSection(),
          
          // Lista de órdenes
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _orders.isEmpty
                    ? const Center(
                        child: Text('No hay órdenes para mostrar'),
                      )
                    : _buildOrdersList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateOrderDialog,
        backgroundColor: Colors.red[800],
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFiltersSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Column(
        children: [
          // Búsqueda
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Buscar órdenes...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onSubmitted: (_) => _searchOrders(),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _searchOrders,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[800],
                  foregroundColor: Colors.white,
                ),
                child: const Text('Buscar'),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Filtros
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedStatus.isEmpty ? null : _selectedStatus,
                  decoration: InputDecoration(
                    labelText: 'Filtrar por estado',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('Todos los estados')),
                    const DropdownMenuItem(value: 'pending', child: Text('Pendiente')),
                    const DropdownMenuItem(value: 'processing', child: Text('En proceso')),
                    const DropdownMenuItem(value: 'completed', child: Text('Completada')),
                    const DropdownMenuItem(value: 'cancelled', child: Text('Cancelada')),
                  ],
                  onChanged: _filterByStatus,
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _clearFilters,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[600],
                  foregroundColor: Colors.white,
                ),
                child: const Text('Limpiar'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              'Total Órdenes',
              '${_stats['total_orders'] ?? 0}',
              Icons.shopping_cart,
              Colors.blue,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildStatCard(
              'Pendientes',
              '${_stats['pending_orders'] ?? 0}',
              Icons.pending,
              Colors.orange,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildStatCard(
              'Completadas',
              '${_stats['completed_orders'] ?? 0}',
              Icons.check_circle,
              Colors.green,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildStatCard(
              'Ingresos',
              '\$${(_stats['total_revenue'] ?? 0.0).toStringAsFixed(2)}',
              Icons.attach_money,
              Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrdersList() {
    return ListView.builder(
      itemCount: _orders.length + (_hasMoreOrders ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _orders.length) {
          return _buildLoadMoreButton();
        }
        
        final order = _orders[index];
        return _buildOrderCard(order);
      },
    );
  }

  Widget _buildOrderCard(Order order) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(order.status.name),
          child: Icon(
            _getStatusIcon(order.status.name),
            color: Colors.white,
          ),
        ),
        title: Text(
          'Orden #${order.id.substring(0, 8)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Cliente: ${order.userId}'),
            Text('Total: \$${order.totalAmount.toStringAsFixed(2)}'),
            Text('Estado: ${_getStatusText(order.status.name)}'),
            Text('Fecha: ${_formatDate(order.createdAt)}'),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'view') {
              _showOrderDetails(order);
            } else if (value == 'update_status') {
              _showStatusUpdateDialog(order);
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'view',
              child: Row(
                children: [
                  Icon(Icons.visibility),
                  SizedBox(width: 8),
                  Text('Ver detalles'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'update_status',
              child: Row(
                children: [
                  Icon(Icons.edit),
                  SizedBox(width: 8),
                  Text('Cambiar estado'),
                ],
              ),
            ),
          ],
        ),
        onTap: () => _showOrderDetails(order),
      ),
    );
  }

  Widget _buildLoadMoreButton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ElevatedButton(
          onPressed: _isLoadingMore ? null : _loadMoreOrders,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red[800],
            foregroundColor: Colors.white,
          ),
          child: _isLoadingMore
              ? const CircularProgressIndicator(color: Colors.white)
              : const Text('Cargar más órdenes'),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.pending;
      case 'processing':
        return Icons.sync;
      case 'completed':
        return Icons.check_circle;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pendiente';
      case 'processing':
        return 'En proceso';
      case 'completed':
        return 'Completada';
      case 'cancelled':
        return 'Cancelada';
      default:
        return status;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showStatusUpdateDialog(Order order) {
    String newStatus = order.status.name;
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Actualizar estado de orden #${order.id.substring(0, 8)}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: newStatus,
              decoration: const InputDecoration(labelText: 'Nuevo estado'),
              items: [
                'pending',
                'processing',
                'completed',
                'cancelled',
              ].map((status) => DropdownMenuItem(
                value: status,
                child: Text(_getStatusText(status)),
              )).toList(),
              onChanged: (value) {
                newStatus = value ?? newStatus;
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: 'Notas (opcional)',
                hintText: 'Agregar notas sobre el cambio de estado',
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _updateOrderStatus(order, newStatus);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[800],
              foregroundColor: Colors.white,
            ),
            child: const Text('Actualizar'),
          ),
        ],
      ),
    );
  }
} 