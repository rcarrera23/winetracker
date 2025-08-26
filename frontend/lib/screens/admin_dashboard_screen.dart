import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../widgets/app_header.dart';
import 'login_screen.dart';
import 'chat_sessions_screen.dart';
import 'test_chat_screen.dart';
import 'admin/product_management_screen.dart';
import 'admin/order_management_screen.dart';
import 'admin/customer_management_screen.dart';
import 'admin/analytics_screen.dart';
import 'admin/wine_management_screen.dart';
import 'admin/coupon_management_screen.dart';
import 'admin/inventory_dashboard_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final AuthService _authService = AuthService();
  User? _currentUser;

  @override
  void initState() {
    super.initState();
    print('🏛️ AdminDashboardScreen.initState - Iniciando');
    _currentUser = _authService.currentUser;
    print('🏛️ AdminDashboardScreen.initState - Usuario actual: ${_currentUser?.email}');
    print('🏛️ AdminDashboardScreen.initState - Rol: ${_currentUser?.role}');
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    print('🏛️ AdminDashboardScreen.build - Construyendo UI');
    return Scaffold(
      appBar: AppHeader(
        title: 'Panel de Administración',
        showCart: false,
        showNavigationIcons: false,
        additionalActions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Cerrar Sesión',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header con información del administrador
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 30,
                      backgroundColor: Color(0xFF8B0000),
                      child: Icon(
                        Icons.admin_panel_settings,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '¡Bienvenido, ${_currentUser?.displayName ?? 'Administrador'}!',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _currentUser?.email ?? '',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'Administrador',
                              style: TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Sección de gestión del e-commerce
            const Text(
              'Gestión del E-commerce',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.0,
              children: [
                _buildFeatureCard(
                  icon: Icons.inventory,
                  title: 'Gestión de Productos',
                  subtitle: 'Vinos y catálogo',
                  color: Colors.blue,
                  onTap: () {
                    print('🏛️ AdminDashboardScreen - Navegando a ProductManagementScreen');
                    try {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const ProductManagementScreen(),
                        ),
                      );
                      print('🏛️ AdminDashboardScreen - Navegación exitosa');
                    } catch (e) {
                      print('🏛️ AdminDashboardScreen - Error en navegación: $e');
                    }
                  },
                ),
                _buildFeatureCard(
                  icon: Icons.wine_bar,
                  title: 'Gestión de Vinos',
                  subtitle: 'Crear y editar vinos',
                  color: Colors.red,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const WineManagementScreen(),
                      ),
                    );
                  },
                ),
                _buildFeatureCard(
                  icon: Icons.shopping_bag,
                  title: 'Pedidos',
                  subtitle: 'Gestionar ventas',
                  color: Colors.green,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const OrderManagementScreen(),
                      ),
                    );
                  },
                ),
                _buildFeatureCard(
                  icon: Icons.people,
                  title: 'Clientes',
                  subtitle: 'Gestión de usuarios',
                  color: Colors.orange,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const CustomerManagementScreen(),
                      ),
                    );
                  },
                ),
                _buildFeatureCard(
                  icon: Icons.analytics,
                  title: 'Analytics',
                  subtitle: 'Reportes y métricas',
                  color: Colors.purple,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const AnalyticsScreen(),
                      ),
                    );
                  },
                ),
                _buildFeatureCard(
                  icon: Icons.inventory_2,
                  title: 'Inventario',
                  subtitle: 'Control de stock',
                  color: Color(0xFF8B0000),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => InventoryDashboardScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Sección de soporte y comunicación
            const Text(
              'Soporte y Comunicación',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.2,
              children: [
                _buildFeatureCard(
                  icon: Icons.support_agent,
                  title: 'Chat de Soporte',
                  subtitle: 'Atención al cliente',
                  color: Colors.teal,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ChatSessionsScreen(
                          userId: _currentUser?.id ?? '',
                          token: _authService.accessToken ?? '',
                        ),
                      ),
                    );
                  },
                ),
                _buildFeatureCard(
                  icon: Icons.notifications,
                  title: 'Notificaciones',
                  subtitle: 'Push y emails',
                  color: Colors.indigo,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Gestión de notificaciones - En desarrollo'),
                      ),
                    );
                  },
                ),
                _buildFeatureCard(
                  icon: Icons.discount,
                  title: 'Gestión de Cupones',
                  subtitle: 'Descuentos y ofertas',
                  color: Colors.pink,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const CouponManagementScreen(),
                      ),
                    );
                  },
                ),
                _buildFeatureCard(
                  icon: Icons.settings,
                  title: 'Configuración',
                  subtitle: 'Ajustes del sistema',
                  color: Colors.grey,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Configuración del sistema - En desarrollo'),
                      ),
                    );
                  },
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Sección de herramientas de desarrollo
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '🛠️ Herramientas de Desarrollo',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => TestChatScreen(
                                userId: 'test-user',
                                token: 'test-token',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.bug_report),
                        label: const Text('Probar Sistema de Chat'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // TODO: Navegar a panel de notificaciones push
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Panel de notificaciones push - En desarrollo'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.notifications_active),
                        label: const Text('Probar Notificaciones Push'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Información del sistema
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '📊 Información del Sistema',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow('Usuario ID', _currentUser?.id ?? 'N/A'),
                    _buildInfoRow('Email', _currentUser?.email ?? 'N/A'),
                    _buildInfoRow('Rol', _currentUser?.role.toString().split('.').last ?? 'N/A'),
                    _buildInfoRow('Estado', _currentUser?.status.toString().split('.').last ?? 'N/A'),
                    _buildInfoRow('Verificado', _currentUser?.isVerified == true ? 'Sí' : 'No'),
                    _buildInfoRow('Último login', _currentUser?.lastLoginAt?.toString() ?? 'N/A'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 40,
                color: color,
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
} 