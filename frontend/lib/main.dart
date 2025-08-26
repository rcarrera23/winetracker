import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'services/auth_service.dart';
import 'services/auth_service_macos.dart';
import 'screens/login_screen.dart';
import 'screens/customer_dashboard_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/test_chat_screen.dart';
import 'screens/admin/product_management_screen.dart';
import 'screens/admin/order_management_screen.dart';
import 'screens/admin/customer_management_screen.dart';
import 'screens/admin/analytics_screen.dart';
import 'screens/admin/wine_management_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/wines_screen.dart';
import 'screens/wine_detail_screen.dart';
import 'screens/my_orders_screen.dart';
import 'screens/register_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/reset_password_screen.dart';
import 'screens/email_verification_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/chat_sessions_screen.dart';
import 'screens/push_notification_test_screen.dart';
import 'screens/profile_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WineTracker',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: const AuthWrapper(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/forgot-password': (context) => const ForgotPasswordScreen(),
        '/reset-password': (context) {
          // Obtener el token de los argumentos o usar un valor por defecto
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          final token = args?['token'] ?? 'default-token';
          return ResetPasswordScreen(token: token);
        },
        '/email-verification': (context) {
          // Obtener el email de los argumentos o usar un valor por defecto
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          final email = args?['email'] ?? 'usuario@example.com';
          return EmailVerificationScreen(email: email);
        },
        '/customer-dashboard': (context) => const CustomerDashboardScreen(),
        '/admin-dashboard': (context) => const AdminDashboardScreen(),
        '/dashboard': (context) {
          final authService = AuthService();
          if (authService.isAdmin) {
            return const AdminDashboardScreen();
          } else {
            return const CustomerDashboardScreen();
          }
        },
        '/orders': (context) => const MyOrdersScreen(),
        '/my-orders': (context) => const MyOrdersScreen(),
        '/chat': (context) {
          // Usar valores por defecto para el chat
          return const ChatScreen(
            sessionId: 'default-session',
            userId: 'default-user',
            token: 'default-token',
          );
        },
        '/chat-sessions': (context) {
          // Usar valores por defecto para chat sessions
          return const ChatSessionsScreen(
            userId: 'default-user',
            token: 'default-token',
          );
        },
        '/profile': (context) => const ProfileScreen(),
        '/test-chat': (context) => const TestChatScreen(
          userId: 'test-user',
          token: 'test-token',
        ),
        '/cart': (context) => const CartScreen(),
        '/checkout': (context) => const CheckoutScreen(),
        '/wines': (context) => const WinesScreen(),
        '/wine-detail': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return WineDetailScreen(
            wineId: args['wineId'],
            wineName: args['wineName'],
          );
        },
        '/admin/orders': (context) => const OrderManagementScreen(),
        '/admin/products': (context) => const ProductManagementScreen(),
        '/admin/wines': (context) => const WineManagementScreen(),
        '/admin/customers': (context) => const CustomerManagementScreen(),
        '/admin/analytics': (context) => const AnalyticsScreen(),
        '/push-notification-test': (context) {
          // Usar valores por defecto para push notification test
          return const PushNotificationTestScreen(
            userId: 'default-user',
            token: 'default-token',
          );
        },
      },
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  late final dynamic _authService;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    // Usar la versión de macOS si estamos en macOS, sino la versión normal
    if (kIsWeb) {
      _authService = AuthService();
    } else {
      _authService = AuthServiceMacOS();
    }
    
    await _authService.initialize();
    
    if (mounted) {
      setState(() {
        _isInitialized = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_authService.isAuthenticated) {
      final user = _authService.currentUser;
      if (user != null) {
        print('🔍 Debug - User role: ${user.role}');
        print('🔍 Debug - AuthService isAdmin: ${_authService.isAdmin}');
        print('🔍 Debug - User isAdmin: ${user.isAdmin}');
        print('🔍 Debug - User email: ${user.email}');
        
        if (_authService.isAdmin) {
          print('✅ Redirecting to Admin Dashboard');
          return const AdminDashboardScreen();
        } else {
          print('✅ Redirecting to Customer Dashboard');
          return const CustomerDashboardScreen();
        }
      }
    }

    return const LoginScreen();
  }
}
