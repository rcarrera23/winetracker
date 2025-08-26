import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';
import 'api_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  // ApiService es estático, no necesitamos instancia
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  
  User? _currentUser;
  String? _accessToken;
  String? _refreshToken;
  DateTime? _tokenExpiry;

  // Callbacks
  Function(User)? onUserChanged;
  Function(String)? onError;
  Function()? onLogout;

  /// Obtener usuario actual
  User? get currentUser => _currentUser;
  
  /// Obtener token de acceso
  String? get accessToken => _accessToken;
  
  /// Verificar si está autenticado
  bool get isAuthenticated => _accessToken != null && _currentUser != null;
  
  /// Verificar si el token ha expirado
  bool get isTokenExpired {
    if (_tokenExpiry == null) return true;
    return DateTime.now().isAfter(_tokenExpiry!);
  }

  /// Inicializar el servicio de autenticación
  Future<bool> initialize() async {
    try {
      // Cargar tokens guardados
      _accessToken = await _storage.read(key: 'access_token');
      _refreshToken = await _storage.read(key: 'refresh_token');
      
      if (_accessToken != null) {
        // Verificar si el token sigue siendo válido
        if (!isTokenExpired) {
          // Obtener información del usuario actual
          await _loadCurrentUser();
          return true;
        } else {
          // Intentar renovar el token
          return await _refreshAccessToken();
        }
      }
      
      return false;
    } catch (e) {
      onError?.call('Error inicializando autenticación: $e');
      return false;
    }
  }

  /// Iniciar sesión
  Future<bool> login(String email, String password) async {
    try {
      final response = await ApiService.login(email, password);

      if (response != null) {
        // Guardar tokens
        await _storage.write(key: 'access_token', value: response['access_token']);
        await _storage.write(key: 'refresh_token', value: response['refresh_token']);

        // Actualizar estado
        _accessToken = response['access_token'];
        _refreshToken = response['refresh_token'];
        _tokenExpiry = DateTime.now().add(Duration(seconds: response['expires_in'] ?? 1800));

        // Cargar información del usuario
        await _loadCurrentUser();

        // Notificar cambios
        if (_currentUser != null) {
          onUserChanged?.call(_currentUser!);
        }

        return true;
      }
      return false;
    } catch (e) {
      print('Error en login: $e');
      onError?.call('Error en login: $e');
      return false;
    }
  }

  /// Registrar nuevo usuario
  Future<bool> register(String email, String password, String firstName, String lastName, String role) async {
    try {
      final userData = {
        'email': email,
        'password': password,
        'first_name': firstName,
        'last_name': lastName,
        'role': role,
      };
      
      final response = await ApiService.register(userData);

      if (response != null) {
        print('✅ Usuario registrado exitosamente');
        return true;
      } else {
        print('❌ Error registrando usuario');
        onError?.call('Error registrando usuario');
        return false;
      }
    } catch (e) {
      print('Error en registro: $e');
      onError?.call('Error en registro: ${e.toString()}');
      return false;
    }
  }

  /// Logout
  Future<void> logout() async {
    try {
      // Llamar al endpoint de logout si hay token
      if (_accessToken != null) {
        try {
          await ApiService.post('/auth/logout');
        } catch (e) {
          // Ignorar errores en logout
        }
      }
      
      // Limpiar datos locales
      await _clearTokens();
      _currentUser = null;
      _accessToken = null;
      _refreshToken = null;
      _tokenExpiry = null;
      
      // Notificar logout
      onLogout?.call();
    } catch (e) {
      onError?.call('Error en logout: $e');
    }
  }

  /// Solicitar reset de contraseña
  Future<bool> requestPasswordReset(String email) async {
    try {
      final response = await ApiService.requestPasswordReset(email);
      return response != null;
    } catch (e) {
      onError?.call('Error solicitando reset de contraseña: $e');
      return false;
    }
  }

  /// Confirmar reset de contraseña
  Future<bool> confirmPasswordReset(String token, String newPassword) async {
    try {
      final response = await ApiService.confirmPasswordReset(token, newPassword);
      return response != null;
    } catch (e) {
      onError?.call('Error confirmando reset de contraseña: $e');
      return false;
    }
  }

  /// Actualizar perfil de usuario
  Future<bool> updateProfile(UserUpdate userData) async {
    try {
      final response = await ApiService.put('/auth/profile', body: userData.toJson());

      if (response != null) {
        // Actualizar usuario actual
        _currentUser = User.fromJson(response);
        onUserChanged?.call(_currentUser!);
        return true;
      } else {
        onError?.call('Error actualizando perfil');
        return false;
      }
    } catch (e) {
      onError?.call('Error actualizando perfil: $e');
      return false;
    }
  }

  /// Cambiar contraseña
  Future<bool> changePassword(String currentPassword, String newPassword) async {
    try {
      final response = await ApiService.post('/auth/change-password', body: {
        'current_password': currentPassword,
        'new_password': newPassword,
      });

      return response != null;
    } catch (e) {
      onError?.call('Error cambiando contraseña: $e');
      return false;
    }
  }

  /// Verificar si el usuario tiene un rol específico
  bool hasRole(UserRole role) {
    return _currentUser?.role == role;
  }

  /// Verificar si el usuario es admin
  bool get isAdmin {
    final isAdminUser = hasRole(UserRole.admin);
    print('🔍 AuthService.isAdmin: $isAdminUser (User role: ${_currentUser?.role})');
    return isAdminUser;
  }

  /// Verificar si el usuario es customer
  bool get isCustomer => hasRole(UserRole.customer);

  /// Verificar si el usuario es agent
  bool get isAgent => hasRole(UserRole.agent);

  /// Obtener token válido (renovar si es necesario)
  Future<String?> getValidToken() async {
    if (_accessToken == null) return null;
    
    if (isTokenExpired) {
      final refreshed = await _refreshAccessToken();
      if (!refreshed) return null;
    }
    
    return _accessToken;
  }

  /// Renovar token de acceso
  Future<bool> _refreshAccessToken() async {
    try {
      if (_refreshToken == null) return false;

      final response = await ApiService.post('/auth/refresh', body: {
        'refresh_token': _refreshToken,
      });

      if (response != null) {
        // Guardar nuevos tokens
        await _storage.write(key: 'access_token', value: response['access_token']);
        await _storage.write(key: 'refresh_token', value: response['refresh_token']);
        
        // Actualizar estado
        _accessToken = response['access_token'];
        _refreshToken = response['refresh_token'];
        _tokenExpiry = DateTime.now().add(Duration(seconds: response['expires_in'] ?? 1800));
        
        // Actualizar usuario si es necesario
        if (_currentUser == null) {
          await _loadCurrentUser();
        }
        
        return true;
      } else {
        // Token de refresh expirado, hacer logout
        await logout();
        return false;
      }
    } catch (e) {
      onError?.call('Error renovando token: $e');
      await logout();
      return false;
    }
  }

  /// Cargar información del usuario actual
  Future<void> _loadCurrentUser() async {
    try {
      print('🔄 Cargando usuario actual...');
      final response = await ApiService.getCurrentUser();
      if (response != null) {
        print('📦 Response del backend: $response');
        
        // El backend devuelve {"user": {...}}, necesitamos extraer solo los datos del usuario
        final userData = response['user'];
        if (userData != null) {
          print('📦 User data: $userData');
          _currentUser = User.fromJson(userData);
          print('👤 Usuario cargado: ${_currentUser?.email}');
          print('👤 Rol del usuario: ${_currentUser?.role}');
          print('👤 Is Admin: ${_currentUser?.isAdmin}');
          onUserChanged?.call(_currentUser!);
        } else {
          print('❌ No se encontraron datos de usuario en la respuesta');
        }
      } else {
        print('❌ No se pudo cargar el usuario');
      }
    } catch (e) {
      print('❌ Error cargando usuario actual: $e');
    }
  }

  // /// Guardar tokens en almacenamiento seguro
  // Future<void> _saveTokens(String accessToken, String refreshToken) async {
  //   await _storage.write(key: 'access_token', value: accessToken);
  //   await _storage.write(key: 'refresh_token', value: refreshToken);
  //   _accessToken = accessToken;
  //   _refreshToken = refreshToken;
  // }

  /// Limpiar tokens del almacenamiento
  Future<void> _clearTokens() async {
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
  }

  /// Disposición del servicio
  void dispose() {
    // No es necesario limpiar recursos específicos
  }
} 