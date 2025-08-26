import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/api_service.dart';

class CustomerManagementScreen extends StatefulWidget {
  const CustomerManagementScreen({Key? key}) : super(key: key);

  @override
  State<CustomerManagementScreen> createState() => _CustomerManagementScreenState();
}

class _CustomerManagementScreenState extends State<CustomerManagementScreen> {
  final AuthService _authService = AuthService();
  List<Map<String, dynamic>> _customers = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _selectedRole = 'all';
  String _selectedStatus = 'all';

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  Future<void> _loadCustomers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await ApiService.get('/users');
      if (response != null && response['users'] != null) {
        setState(() {
          _customers = List<Map<String, dynamic>>.from(response['users']);
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Error cargando clientes';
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

  List<Map<String, dynamic>> get _filteredCustomers {
    return _customers.where((customer) {
      bool roleMatch = _selectedRole == 'all' || customer['role'] == _selectedRole;
      bool statusMatch = _selectedStatus == 'all' || customer['is_active'] == (_selectedStatus == 'active');
      return roleMatch && statusMatch;
    }).toList();
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'admin':
        return Colors.red;
      case 'customer':
        return Colors.blue;
      case 'agent':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _getRoleText(String role) {
    switch (role) {
      case 'admin':
        return 'Administrador';
      case 'customer':
        return 'Cliente';
      case 'agent':
        return 'Agente';
      default:
        return role;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Clientes'),
        backgroundColor: const Color(0xFF8B0000),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadCustomers,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtros
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Text('Filtros: '),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: _selectedRole,
                  items: [
                    const DropdownMenuItem(value: 'all', child: Text('Todos los roles')),
                    const DropdownMenuItem(value: 'customer', child: Text('Clientes')),
                    const DropdownMenuItem(value: 'admin', child: Text('Administradores')),
                    const DropdownMenuItem(value: 'agent', child: Text('Agentes')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedRole = value!;
                    });
                  },
                ),
                const SizedBox(width: 16),
                DropdownButton<String>(
                  value: _selectedStatus,
                  items: [
                    const DropdownMenuItem(value: 'all', child: Text('Todos')),
                    const DropdownMenuItem(value: 'active', child: Text('Activos')),
                    const DropdownMenuItem(value: 'inactive', child: Text('Inactivos')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedStatus = value!;
                    });
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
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
                              onPressed: _loadCustomers,
                              child: const Text('Reintentar'),
                            ),
                          ],
                        ),
                      )
                    : _filteredCustomers.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.people_outline,
                                  size: 64,
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No hay clientes',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _filteredCustomers.length,
                            itemBuilder: (context, index) {
                              final customer = _filteredCustomers[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: _getRoleColor(customer['role'] ?? ''),
                                    child: Text(
                                      (customer['first_name'] ?? customer['email'] ?? 'U')[0].toUpperCase(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    '${customer['first_name'] ?? ''} ${customer['last_name'] ?? ''}'.trim().isEmpty
                                        ? customer['email'] ?? 'Usuario'
                                        : '${customer['first_name'] ?? ''} ${customer['last_name'] ?? ''}'.trim(),
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(customer['email'] ?? ''),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _getRoleColor(customer['role'] ?? '').withOpacity(0.2),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              _getRoleText(customer['role'] ?? ''),
                                              style: TextStyle(
                                                color: _getRoleColor(customer['role'] ?? ''),
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: (customer['is_active'] == true)
                                                  ? Colors.green.shade100
                                                  : Colors.red.shade100,
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              (customer['is_active'] == true) ? 'Activo' : 'Inactivo',
                                              style: TextStyle(
                                                color: (customer['is_active'] == true)
                                                    ? Colors.green
                                                    : Colors.red,
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (customer['created_at'] != null)
                                        Text(
                                          'Registrado: ${DateTime.parse(customer['created_at']).toString().split(' ')[0]}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                    ],
                                  ),
                                  trailing: PopupMenuButton<String>(
                                    onSelected: (value) {
                                      switch (value) {
                                        case 'view':
                                          _showCustomerDetails(customer);
                                          break;
                                        case 'edit':
                                          _showEditCustomerDialog(customer);
                                          break;
                                        case 'deactivate':
                                          _showDeactivateConfirmation(customer);
                                          break;
                                        case 'activate':
                                          _showActivateConfirmation(customer);
                                          break;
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
                                        value: 'edit',
                                        child: Row(
                                          children: [
                                            Icon(Icons.edit),
                                            SizedBox(width: 8),
                                            Text('Editar'),
                                          ],
                                        ),
                                      ),
                                      if (customer['is_active'] == true)
                                        const PopupMenuItem(
                                          value: 'deactivate',
                                          child: Row(
                                            children: [
                                              Icon(Icons.block, color: Colors.orange),
                                              SizedBox(width: 8),
                                              Text('Desactivar', style: TextStyle(color: Colors.orange)),
                                            ],
                                          ),
                                        )
                                      else
                                        const PopupMenuItem(
                                          value: 'activate',
                                          child: Row(
                                            children: [
                                              Icon(Icons.check_circle, color: Colors.green),
                                              SizedBox(width: 8),
                                              Text('Activar', style: TextStyle(color: Colors.green)),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }

  void _showCustomerDetails(Map<String, dynamic> customer) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${customer['first_name'] ?? ''} ${customer['last_name'] ?? ''}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Email: ${customer['email'] ?? 'N/A'}'),
              Text('Rol: ${_getRoleText(customer['role'] ?? '')}'),
              Text('Estado: ${(customer['is_active'] == true) ? 'Activo' : 'Inactivo'}'),
              if (customer['phone'] != null) Text('Teléfono: ${customer['phone']}'),
              if (customer['created_at'] != null)
                Text('Registrado: ${DateTime.parse(customer['created_at']).toString()}'),
              if (customer['updated_at'] != null)
                Text('Actualizado: ${DateTime.parse(customer['updated_at']).toString()}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _showEditCustomerDialog(Map<String, dynamic> customer) {
    // TODO: Implementar edición de cliente
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Editar cliente - En desarrollo'),
      ),
    );
  }

  void _showDeactivateConfirmation(Map<String, dynamic> customer) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar desactivación'),
        content: Text(
          '¿Estás seguro de que quieres desactivar a ${customer['first_name'] ?? customer['email']}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Implementar desactivación
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Desactivar cliente - En desarrollo'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Desactivar'),
          ),
        ],
      ),
    );
  }

  void _showActivateConfirmation(Map<String, dynamic> customer) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar activación'),
        content: Text(
          '¿Estás seguro de que quieres activar a ${customer['first_name'] ?? customer['email']}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Implementar activación
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Activar cliente - En desarrollo'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Activar'),
          ),
        ],
      ),
    );
  }
} 