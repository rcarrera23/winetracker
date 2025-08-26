import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/user.dart';
import 'api_service.dart';
import 'auth_service.dart';

class UserService {
  static const String _baseUrl = '/users';
  static String get baseUrl => '${ApiConfig.baseUrl}/users';

  // ============================================================================
  // 👤 PERFIL DE USUARIO ACTUAL
  // ============================================================================

  /// Obtener perfil del usuario actual
  static Future<User?> getCurrentUserProfile() async {
    try {
      print('👤 UserService.getCurrentUserProfile - Obteniendo perfil del usuario actual');
      
      final response = await ApiService.get('$_baseUrl/me');
      
      if (response != null) {
        final user = User.fromJson(response);
        print('👤 UserService.getCurrentUserProfile - Perfil obtenido: ${user.email}');
        return user;
      }
      
      return null;
    } catch (e) {
      print('👤 UserService.getCurrentUserProfile - Error: $e');
      return null;
    }
  }

  /// Actualizar perfil del usuario actual
  static Future<bool> updateCurrentUserProfile({
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    Map<String, dynamic>? preferences,
    String? address,
    String? city,
    String? country,
    String? zipCode,
  }) async {
    try {
      print('👤 UserService.updateCurrentUserProfile - Actualizando perfil');
      
      final updateData = <String, dynamic>{};
      
      if (firstName != null) updateData['first_name'] = firstName;
      if (lastName != null) updateData['last_name'] = lastName;
      if (email != null) updateData['email'] = email;
      if (phone != null) updateData['phone'] = phone;
      if (preferences != null) updateData['preferences'] = preferences;
      if (address != null) updateData['address'] = address;
      if (city != null) updateData['city'] = city;
      if (country != null) updateData['country'] = country;
      if (zipCode != null) updateData['zip_code'] = zipCode;
      
      final response = await ApiService.put('$_baseUrl/me', body: updateData);
      
      if (response != null) {
        print('👤 UserService.updateCurrentUserProfile - Perfil actualizado exitosamente');
        return true;
      }
      
      return false;
    } catch (e) {
      print('👤 UserService.updateCurrentUserProfile - Error: $e');
      return false;
    }
  }

  /// Cambiar contraseña del usuario actual
  static Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      print('👤 UserService.changePassword - Cambiando contraseña');
      
      // Validar contraseñas
      final validation = validatePasswordChange(
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
      
      if (!validation['isValid']) {
        return validation;
      }
      
      final response = await ApiService.post('$_baseUrl/me/change-password', body: {
        'current_password': currentPassword,
        'new_password': newPassword,
        'confirm_password': confirmPassword,
      });
      
      if (response != null) {
        print('👤 UserService.changePassword - Contraseña cambiada exitosamente');
        return {
          'success': true,
          'message': 'Contraseña cambiada exitosamente',
        };
      }
      
      return {
        'success': false,
        'message': 'Error al cambiar la contraseña',
      };
    } catch (e) {
      print('👤 UserService.changePassword - Error: $e');
      return {
        'success': false,
        'message': 'Error al cambiar la contraseña: $e',
      };
    }
  }

  // ============================================================================
  // 👥 GESTIÓN DE USUARIOS (ADMIN)
  // ============================================================================

  /// Obtener lista de usuarios con filtros (solo admin)
  static Future<Map<String, dynamic>?> getUsers({
    String? search,
    String? role,
    bool? isActive,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('👥 UserService.getUsers - Obteniendo lista de usuarios');
      
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };
      
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      
      if (role != null && role.isNotEmpty) {
        queryParams['role'] = role;
      }
      
      if (isActive != null) {
        queryParams['is_active'] = isActive.toString();
      }
      
      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');
      
      final response = await http.get(
        Uri.parse('$baseUrl/?$queryString'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        final users = (data['users'] as List<dynamic>?)
            ?.map((userJson) => User.fromJson(userJson))
            .toList() ?? [];
        
        print('👥 UserService.getUsers - Usuarios encontrados: ${users.length}');
        
        return {
          'users': users,
          'total': data['total'] ?? 0,
          'page': data['page'] ?? page,
          'limit': data['limit'] ?? limit,
        };
      } else {
        print('👥 UserService.getUsers - Error ${response.statusCode}: ${response.body}');
        return null;
      }
    } catch (e) {
      print('👥 UserService.getUsers - Error: $e');
      return null;
    }
  }

  /// Obtener usuario por ID (solo admin)
  static Future<User?> getUserById(String userId) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('👥 UserService.getUserById - Obteniendo usuario: $userId');
      
      final response = await http.get(
        Uri.parse('$baseUrl/$userId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final user = User.fromJson(data);
        print('👥 UserService.getUserById - Usuario encontrado: ${user.email}');
        return user;
      } else {
        print('👥 UserService.getUserById - Error ${response.statusCode}: ${response.body}');
        return null;
      }
    } catch (e) {
      print('👥 UserService.getUserById - Error: $e');
      return null;
    }
  }

  /// Actualizar usuario por ID (solo admin)
  static Future<bool> updateUser(
    String userId, {
    String? firstName,
    String? lastName,
    String? email,
    String? role,
    bool? isActive,
    String? phone,
    Map<String, dynamic>? preferences,
    String? address,
    String? city,
    String? country,
    String? zipCode,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('👥 UserService.updateUser - Actualizando usuario: $userId');
      
      final updateData = <String, dynamic>{};
      
      if (firstName != null) updateData['first_name'] = firstName;
      if (lastName != null) updateData['last_name'] = lastName;
      if (email != null) updateData['email'] = email;
      if (role != null) updateData['role'] = role;
      if (isActive != null) updateData['is_active'] = isActive;
      if (phone != null) updateData['phone'] = phone;
      if (preferences != null) updateData['preferences'] = preferences;
      if (address != null) updateData['address'] = address;
      if (city != null) updateData['city'] = city;
      if (country != null) updateData['country'] = country;
      if (zipCode != null) updateData['zip_code'] = zipCode;
      
      final response = await http.put(
        Uri.parse('$baseUrl/$userId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(updateData),
      );

      if (response.statusCode == 200) {
        print('👥 UserService.updateUser - Usuario actualizado exitosamente');
        return true;
      } else {
        print('👥 UserService.updateUser - Error ${response.statusCode}: ${response.body}');
        return false;
      }
    } catch (e) {
      print('👥 UserService.updateUser - Error: $e');
      return false;
    }
  }

  /// Desactivar usuario (solo admin)
  static Future<bool> deactivateUser(String userId) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('👥 UserService.deactivateUser - Desactivando usuario: $userId');
      
      final response = await http.delete(
        Uri.parse('$baseUrl/$userId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        print('👥 UserService.deactivateUser - Usuario desactivado exitosamente');
        return true;
      } else {
        print('👥 UserService.deactivateUser - Error ${response.statusCode}: ${response.body}');
        return false;
      }
    } catch (e) {
      print('👥 UserService.deactivateUser - Error: $e');
      return false;
    }
  }

  /// Reactivar usuario (admin)
  static Future<bool> reactivateUser(String userId) async {
    try {
      return await updateUser(userId, isActive: true);
    } catch (e) {
      print('👥 UserService.reactivateUser - Error: $e');
      return false;
    }
  }

  // ============================================================================
  // 📊 ESTADÍSTICAS Y ANÁLISIS
  // ============================================================================

  /// Obtener estadísticas de usuarios (admin)
  static Future<Map<String, dynamic>?> getUserStats() async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('📊 UserService.getUserStats - Obteniendo estadísticas de usuarios');
      
      final response = await http.get(
        Uri.parse('$baseUrl/stats'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('📊 UserService.getUserStats - Estadísticas obtenidas');
        return data;
      } else {
        print('📊 UserService.getUserStats - Error ${response.statusCode}: ${response.body}');
        return null;
      }
    } catch (e) {
      print('📊 UserService.getUserStats - Error: $e');
      return null;
    }
  }

  /// Obtener actividad reciente de usuarios (admin)
  static Future<List<Map<String, dynamic>>?> getRecentUserActivity({
    int limit = 50,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('📊 UserService.getRecentUserActivity - Obteniendo actividad reciente');
      
      final response = await http.get(
        Uri.parse('$baseUrl/activity?limit=$limit'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('📊 UserService.getRecentUserActivity - Actividad obtenida');
        return List<Map<String, dynamic>>.from(data['activities'] ?? []);
      } else {
        print('📊 UserService.getRecentUserActivity - Error ${response.statusCode}: ${response.body}');
        return [];
      }
    } catch (e) {
      print('📊 UserService.getRecentUserActivity - Error: $e');
      return [];
    }
  }

  // ============================================================================
  // 🔧 FUNCIONES DE UTILIDAD Y VALIDACIÓN
  // ============================================================================

  /// Validar datos de cambio de contraseña
  static Map<String, dynamic> validatePasswordChange({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) {
    final errors = <String>[];

    // Validar contraseña actual
    if (currentPassword.trim().isEmpty) {
      errors.add('La contraseña actual es requerida');
    }

    // Validar nueva contraseña
    if (newPassword.trim().isEmpty) {
      errors.add('La nueva contraseña es requerida');
    } else if (newPassword.length < 8) {
      errors.add('La nueva contraseña debe tener al menos 8 caracteres');
    } else if (!RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)').hasMatch(newPassword)) {
      errors.add('La nueva contraseña debe contener al menos una letra minúscula, una mayúscula y un número');
    }

    // Validar confirmación
    if (confirmPassword.trim().isEmpty) {
      errors.add('La confirmación de contraseña es requerida');
    } else if (newPassword != confirmPassword) {
      errors.add('Las contraseñas no coinciden');
    }

    // Validar que no sea igual a la actual
    if (currentPassword == newPassword) {
      errors.add('La nueva contraseña debe ser diferente a la actual');
    }

    return {
      'isValid': errors.isEmpty,
      'errors': errors,
    };
  }

  /// Validar datos de usuario
  static Map<String, dynamic> validateUserData({
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
  }) {
    final errors = <String>[];

    // Validar nombre
    if (firstName != null && firstName.trim().isNotEmpty) {
      if (firstName.trim().length < 2) {
        errors.add('El nombre debe tener al menos 2 caracteres');
      } else if (firstName.trim().length > 50) {
        errors.add('El nombre no puede exceder 50 caracteres');
      }
    }

    // Validar apellido
    if (lastName != null && lastName.trim().isNotEmpty) {
      if (lastName.trim().length < 2) {
        errors.add('El apellido debe tener al menos 2 caracteres');
      } else if (lastName.trim().length > 50) {
        errors.add('El apellido no puede exceder 50 caracteres');
      }
    }

    // Validar email
    if (email != null && email.trim().isNotEmpty) {
      final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
      if (!emailRegex.hasMatch(email.trim())) {
        errors.add('El email no tiene un formato válido');
      }
    }

    // Validar teléfono
    if (phone != null && phone.trim().isNotEmpty) {
      final phoneRegex = RegExp(r'^\+?[\d\s\-\(\)]{10,15}$');
      if (!phoneRegex.hasMatch(phone.trim())) {
        errors.add('El teléfono no tiene un formato válido');
      }
    }

    return {
      'isValid': errors.isEmpty,
      'errors': errors,
    };
  }

  /// Obtener roles disponibles
  static List<Map<String, String>> getAvailableRoles() {
    return [
      {'value': 'customer', 'label': 'Cliente'},
      {'value': 'admin', 'label': 'Administrador'},
      {'value': 'agent', 'label': 'Agente'},
    ];
  }

  /// Obtener estados de usuario disponibles
  static List<Map<String, dynamic>> getUserStatuses() {
    return [
      {'value': true, 'label': 'Activo', 'color': '#4CAF50'},
      {'value': false, 'label': 'Inactivo', 'color': '#F44336'},
    ];
  }

  /// Formatear nombre completo
  static String formatFullName(String? firstName, String? lastName) {
    final parts = <String>[];
    if (firstName != null && firstName.trim().isNotEmpty) {
      parts.add(firstName.trim());
    }
    if (lastName != null && lastName.trim().isNotEmpty) {
      parts.add(lastName.trim());
    }
    return parts.join(' ');
  }

  /// Generar iniciales del usuario
  static String generateInitials(String? firstName, String? lastName) {
    final parts = <String>[];
    if (firstName != null && firstName.trim().isNotEmpty) {
      parts.add(firstName.trim()[0].toUpperCase());
    }
    if (lastName != null && lastName.trim().isNotEmpty) {
      parts.add(lastName.trim()[0].toUpperCase());
    }
    return parts.join('');
  }

  /// Formatear fecha de último acceso
  static String formatLastLogin(DateTime? lastLogin) {
    if (lastLogin == null) return 'Nunca';
    
    final now = DateTime.now();
    final difference = now.difference(lastLogin);

    if (difference.inMinutes < 1) {
      return 'Hace unos segundos';
    } else if (difference.inHours < 1) {
      return 'Hace ${difference.inMinutes} minutos';
    } else if (difference.inDays < 1) {
      return 'Hace ${difference.inHours} horas';
    } else if (difference.inDays < 7) {
      return 'Hace ${difference.inDays} días';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return weeks == 1 ? 'Hace 1 semana' : 'Hace $weeks semanas';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return months == 1 ? 'Hace 1 mes' : 'Hace $months meses';
    } else {
      final years = (difference.inDays / 365).floor();
      return years == 1 ? 'Hace 1 año' : 'Hace $years años';
    }
  }

  /// Verificar si el usuario actual puede modificar a otro usuario
  static bool canCurrentUserModify(User targetUser, User currentUser) {
    // Admin puede modificar a todos excepto a otros admins
    if (currentUser.role == UserRole.admin) {
      return targetUser.role != UserRole.admin || targetUser.id == currentUser.id;
    }
    
    // Agent puede modificar solo a customers
    if (currentUser.role == UserRole.agent) {
      return targetUser.role == UserRole.customer;
    }
    
    // Customer solo puede modificarse a sí mismo
    return targetUser.id == currentUser.id;
  }

  /// Obtener color del rol para UI
  static String getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return '#F44336'; // Rojo
      case UserRole.agent:
        return '#FF9800'; // Naranja
      case UserRole.customer:
        return '#4CAF50'; // Verde
      default:
        return '#9E9E9E'; // Gris
    }
  }

  /// Generar resumen de usuario para listas
  static Map<String, dynamic> generateUserSummary(User user) {
    return {
      'id': user.id,
      'full_name': formatFullName(user.firstName, user.lastName),
      'initials': generateInitials(user.firstName, user.lastName),
      'email': user.email,
      'role': user.role,
      'role_color': getRoleColor(user.role),
      'is_active': user.isActive,
      'last_login_formatted': formatLastLogin(user.lastLoginAt),
      'created_formatted': formatLastLogin(user.createdAt),
    };
  }
}