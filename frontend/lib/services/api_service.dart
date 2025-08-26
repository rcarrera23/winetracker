import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/api_config.dart';

class ApiService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  
  static String get baseUrl => ApiConfig.baseUrl;
  
  static Future<Map<String, String>> get _authHeaders async {
    final token = await _storage.read(key: 'access_token');
    return {
      ...ApiConfig.defaultHeaders,
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  /// Método GET genérico
  static Future<dynamic?> get(
    String endpoint, {
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
  }) async {
    print('🌐 ApiService.get - Iniciando GET request');
    print('🌐 ApiService.get - Endpoint: $endpoint');
    print('🌐 ApiService.get - Query params: $queryParams');
    print('🌐 ApiService.get - Headers: $headers');
    
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint').replace(
        queryParameters: queryParams?.map((key, value) => MapEntry(key, value.toString())),
      );
      
      print('🌐 ApiService.get - URI final: $uri');
      
      final response = await http.get(
        uri,
        headers: {
          ...await _authHeaders,
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          ...?headers,
        },
      );
      
      print('🌐 ApiService.get - Response status: ${response.statusCode}');
      print('🌐 ApiService.get - Response headers: ${response.headers}');
      print('🌐 ApiService.get - Response body: ${response.body}');
      
      if (response.statusCode == 200) {
        print('🌐 ApiService.get - Status 200, parseando JSON');
        try {
          final jsonResponse = jsonDecode(response.body);
          print('🌐 ApiService.get - JSON parseado exitosamente: ${jsonResponse.runtimeType}');
          print('🌐 ApiService.get - Contenido del JSON: $jsonResponse');
          
          // HARDCODEO: Si es una lista vacía (como categories), devolver un Map
          if (jsonResponse is List && jsonResponse.isEmpty) {
            print('🌐 ApiService.get - HARDCODEO: Lista vacía detectada, devolviendo Map vacío');
            return {'data': [], 'count': 0};
          }
          
          return jsonResponse;
        } catch (parseError) {
          print('❌ ApiService.get - Error parseando JSON: $parseError');
          print('❌ ApiService.get - Body problemático: ${response.body}');
          return {'error': 'Error parseando respuesta: $parseError', 'statusCode': response.statusCode};
        }
      } else {
        print('❌ ApiService.get - Error status: ${response.statusCode}');
        print('❌ ApiService.get - Body del error: ${response.body}');
        return {'error': 'Error del servidor: ${response.statusCode}', 'statusCode': response.statusCode};
      }
    } catch (e) {
      print('❌ ApiService.get - Exception: $e');
      print('❌ ApiService.get - Stack trace: ${StackTrace.current}');
      return {'error': 'Error de conexión: $e', 'statusCode': 0};
    }
  }

  /// Método POST genérico
  static Future<Map<String, dynamic>?> post(String endpoint, {Map<String, dynamic>? body}) async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}$endpoint');
      
      print('🌐 POST Request to: $url');
      print('🌐 POST Headers: ${await _authHeaders}');
      if (body != null) {
        print('📦 Body: $body');
        print('📦 Body type: ${body.runtimeType}');
      }

      final response = await http.post(
        url,
        headers: {
          ...await _authHeaders,
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: body != null ? jsonEncode(body) : null,
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Headers: ${response.headers}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decodedResponse = jsonDecode(response.body);
        print('📡 Decoded Response: $decodedResponse');
        return decodedResponse;
      } else {
        print('❌ Error in POST request: ${response.statusCode} - ${response.body}');
        // Intentar parsear el error del backend
        try {
          final errorData = jsonDecode(response.body);
          if (errorData['detail'] != null) {
            throw Exception(errorData['detail']);
          }
        } catch (e) {
          // Si no se puede parsear, usar el mensaje genérico
          throw Exception('Error del servidor: ${response.statusCode}');
        }
        return {'error': 'Error del servidor: ${response.statusCode}', 'statusCode': response.statusCode};
      }
    } catch (e) {
      print('❌ Exception in POST request: $e');
      print('❌ Exception type: ${e.runtimeType}');
      return {'error': 'Error de conexión: $e', 'statusCode': 0};
    }
  }

  /// Método PUT genérico
  static Future<Map<String, dynamic>?> put(String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    try {
      final url = '${ApiConfig.baseUrl}$endpoint';
      print('🌐 PUT Request to: $url');
      print('📦 Body: $body');
      
      final response = await http.put(
        Uri.parse(url),
        headers: {
          ...await _authHeaders,
          ...?headers,
        },
        body: body != null ? jsonEncode(body) : null,
      );
      
      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body);
      } else {
        print('❌ Error: ${response.statusCode} - ${response.body}');
        return {'error': 'Error del servidor: ${response.statusCode}', 'statusCode': response.statusCode};
      }
    } catch (e) {
      print('❌ Exception in PUT request: $e');
      return {'error': 'Error de conexión: $e', 'statusCode': 0};
    }
  }

  /// Método DELETE genérico
  static Future<Map<String, dynamic>?> delete(String endpoint, {
    Map<String, String>? headers,
  }) async {
    try {
      final url = '${ApiConfig.baseUrl}$endpoint';
      print('🌐 DELETE Request to: $url');
      
      final response = await http.delete(
        Uri.parse(url),
        headers: {
          ...await _authHeaders,
          ...?headers,
        },
      );
      
      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body);
      } else {
        print('❌ Error: ${response.statusCode} - ${response.body}');
        return {'error': 'Error del servidor: ${response.statusCode}', 'statusCode': response.statusCode};
      }
    } catch (e) {
      print('❌ Exception in DELETE request: $e');
      return {'error': 'Error de conexión: $e', 'statusCode': 0};
    }
  }

  // Métodos específicos de autenticación
  static Future<Map<String, dynamic>?> login(String email, String password) async {
    return await post('/auth/login', body: {
      'email': email,
      'password': password,
    });
  }

  static Future<Map<String, dynamic>?> register(Map<String, dynamic> userData) async {
    return await post('/auth/register', body: userData);
  }

  static Future<Map<String, dynamic>?> requestPasswordReset(String email) async {
    return await post('/auth/request-password-reset', body: {
      'email': email,
    });
  }

  static Future<Map<String, dynamic>?> confirmPasswordReset(String token, String newPassword) async {
    return await post('/auth/confirm-password-reset', body: {
      'token': token,
      'new_password': newPassword,
    });
  }

  static Future<Map<String, dynamic>?> verifyEmail(String token) async {
    return await post('/auth/verify-email', body: {
      'token': token,
    });
  }

  static Future<Map<String, dynamic>?> resendVerification(String email) async {
    return await post('/auth/resend-verification', body: {
      'email': email,
    });
  }

  static Future<Map<String, dynamic>?> getCurrentUser() async {
    return await get('/auth/me');
  }

  // Métodos específicos de vinos
  static Future<Map<String, dynamic>?> getWines({int? page, int? limit}) async {
    final params = <String, String>{};
    if (page != null) params['page'] = page.toString();
    if (limit != null) params['limit'] = limit.toString();
    
    final queryString = params.isNotEmpty ? '?${Uri(queryParameters: params).query}' : '';
    return await get('/wines$queryString');
  }

  static Future<Map<String, dynamic>?> getWineDetail(String id) async {
    return await get('/wines/$id');
  }

  // Métodos específicos de usuarios
  static Future<Map<String, dynamic>?> getUsers({int? page, int? limit}) async {
    final params = <String, String>{};
    if (page != null) params['page'] = page.toString();
    if (limit != null) params['limit'] = limit.toString();
    
    final queryString = params.isNotEmpty ? '?${Uri(queryParameters: params).query}' : '';
    return await get('/users$queryString');
  }

  static Future<Map<String, dynamic>?> getUserStats() async {
    return await get('/users/stats/overview');
  }
} 