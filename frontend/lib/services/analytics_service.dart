import 'package:wine_tracker_flutter/services/api_service.dart';
import 'package:intl/intl.dart';

class AnalyticsService {
  static const String _baseUrl = '/analytics';

  // Obtener datos completos del dashboard
  static Future<Map<String, dynamic>?> getDashboardData({
    String? startDate,
    String? endDate,
  }) async {
    try {
      print('📊 AnalyticsService.getDashboardData - Obteniendo datos del dashboard');
      
      final Map<String, String> queryParams = {};
      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;

      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');
      final endpoint = '$_baseUrl/dashboard${queryString.isNotEmpty ? '?$queryString' : ''}';

      final response = await ApiService.get(endpoint);
      
      if (response != null) {
        print('📊 AnalyticsService.getDashboardData - Datos obtenidos exitosamente');
        return response;
      }
      
      print('📊 AnalyticsService.getDashboardData - No se obtuvieron datos');
      return null;
    } catch (e) {
      print('📊 AnalyticsService.getDashboardData - Error: $e');
      return null;
    }
  }

  // Obtener estadísticas de ventas
  static Future<Map<String, dynamic>?> getSalesStats({
    String? startDate,
    String? endDate,
  }) async {
    try {
      print('📊 AnalyticsService.getSalesStats - Obteniendo estadísticas de ventas');
      
      final Map<String, String> queryParams = {};
      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;

      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');
      final endpoint = '$_baseUrl/sales${queryString.isNotEmpty ? '?$queryString' : ''}';

      final response = await ApiService.get(endpoint);
      
      if (response != null) {
        print('📊 AnalyticsService.getSalesStats - Estadísticas de ventas obtenidas');
        return response;
      }
      
      return null;
    } catch (e) {
      print('📊 AnalyticsService.getSalesStats - Error: $e');
      return null;
    }
  }

  // Obtener estadísticas de ingresos
  static Future<Map<String, dynamic>?> getRevenueStats({
    String? startDate,
    String? endDate,
  }) async {
    try {
      print('📊 AnalyticsService.getRevenueStats - Obteniendo estadísticas de ingresos');
      
      final Map<String, String> queryParams = {};
      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;

      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');
      final endpoint = '$_baseUrl/revenue${queryString.isNotEmpty ? '?$queryString' : ''}';

      final response = await ApiService.get(endpoint);
      
      if (response != null) {
        print('📊 AnalyticsService.getRevenueStats - Estadísticas de ingresos obtenidas');
        return response;
      }
      
      return null;
    } catch (e) {
      print('📊 AnalyticsService.getRevenueStats - Error: $e');
      return null;
    }
  }

  // Obtener estadísticas de productos
  static Future<Map<String, dynamic>?> getProductStats() async {
    try {
      print('📊 AnalyticsService.getProductStats - Obteniendo estadísticas de productos');
      
      final response = await ApiService.get('$_baseUrl/products');
      
      if (response != null) {
        print('📊 AnalyticsService.getProductStats - Estadísticas de productos obtenidas');
        return response;
      }
      
      return null;
    } catch (e) {
      print('📊 AnalyticsService.getProductStats - Error: $e');
      return null;
    }
  }

  // Obtener estadísticas de clientes
  static Future<Map<String, dynamic>?> getCustomerStats() async {
    try {
      print('📊 AnalyticsService.getCustomerStats - Obteniendo estadísticas de clientes');
      
      final response = await ApiService.get('$_baseUrl/customers');
      
      if (response != null) {
        print('📊 AnalyticsService.getCustomerStats - Estadísticas de clientes obtenidas');
        return response;
      }
      
      return null;
    } catch (e) {
      print('📊 AnalyticsService.getCustomerStats - Error: $e');
      return null;
    }
  }

  // Obtener estadísticas de pedidos
  static Future<Map<String, dynamic>?> getOrderStats() async {
    try {
      print('📊 AnalyticsService.getOrderStats - Obteniendo estadísticas de pedidos');
      
      final response = await ApiService.get('$_baseUrl/orders');
      
      if (response != null) {
        print('📊 AnalyticsService.getOrderStats - Estadísticas de pedidos obtenidas');
        return response;
      }
      
      return null;
    } catch (e) {
      print('📊 AnalyticsService.getOrderStats - Error: $e');
      return null;
    }
  }

  // Obtener datos para gráfico de ingresos
  static Future<List<dynamic>?> getRevenueChart({
    DateTime? startDate,
    DateTime? endDate,
    int days = 30,
  }) async {
    try {
      print('📊 AnalyticsService.getRevenueChart - Obteniendo datos para gráfico');
      
      final Map<String, String> queryParams = {};
      
      if (startDate != null && endDate != null) {
        queryParams['start_date'] = DateFormat('yyyy-MM-dd').format(startDate);
        queryParams['end_date'] = DateFormat('yyyy-MM-dd').format(endDate);
        print('📊 AnalyticsService.getRevenueChart - Rango: ${queryParams['start_date']} a ${queryParams['end_date']}');
      } else {
        queryParams['days'] = days.toString();
        print('📊 AnalyticsService.getRevenueChart - Últimos $days días');
      }
      
      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');
      final endpoint = '$_baseUrl/revenue-chart?$queryString';
      
      final response = await ApiService.get(endpoint);
      
      if (response != null) {
        // Generar datos completos para el rango solicitado
        return _generateCompleteChartData(response, startDate, endDate, days);
      }
      
      return null;
    } catch (e) {
      print('📊 AnalyticsService.getRevenueChart - Error: $e');
      return null;
    }
  }

  // Generar datos completos del gráfico (incluyendo días sin ventas)
  static List<dynamic> _generateCompleteChartData(
    dynamic response, 
    DateTime? startDate, 
    DateTime? endDate, 
    int days
  ) {
    try {
      final backendData = response['data'] as List? ?? [];
      final Map<String, double> salesByDate = {};
      
      // Mapear datos del backend
      for (final item in backendData) {
        final date = item['date'] as String? ?? '';
        final value = (item['value'] as num?)?.toDouble() ?? 0.0;
        salesByDate[date] = value;
      }
      
      // Determinar rango de fechas
      final DateTime start = startDate ?? DateTime.now().subtract(Duration(days: days - 1));
      final DateTime end = endDate ?? DateTime.now();
      
      // Generar lista completa de días
      final List<dynamic> completeData = [];
      DateTime currentDate = start;
      
      while (currentDate.isBefore(end.add(const Duration(days: 1)))) {
        final dateStr = DateFormat('yyyy-MM-dd').format(currentDate);
        final value = salesByDate[dateStr] ?? 0.0;
        
        completeData.add({
          'date': dateStr,
          'value': value,
          'label': dateStr,
        });
        
        currentDate = currentDate.add(const Duration(days: 1));
      }
      
      print('📊 AnalyticsService._generateCompleteChartData - Generados ${completeData.length} días de datos');
      return completeData;
    } catch (e) {
      print('📊 AnalyticsService._generateCompleteChartData - Error: $e');
      return [];
    }
  }

  // Obtener productos más vendidos
  static Future<Map<String, dynamic>?> getTopProducts() async {
    try {
      print('📊 AnalyticsService.getTopProducts - Obteniendo productos más vendidos');
      
      final response = await ApiService.get('$_baseUrl/top-products');
      
      if (response != null) {
        print('📊 AnalyticsService.getTopProducts - Productos más vendidos obtenidos');
        return response;
      }
      
      return null;
    } catch (e) {
      print('📊 AnalyticsService.getTopProducts - Error: $e');
      return null;
    }
  }

  // Obtener clientes principales
  static Future<Map<String, dynamic>?> getTopCustomers() async {
    try {
      print('📊 AnalyticsService.getTopCustomers - Obteniendo clientes principales');
      
      final response = await ApiService.get('$_baseUrl/top-customers');
      
      if (response != null) {
        print('📊 AnalyticsService.getTopCustomers - Clientes principales obtenidos');
        return response;
      }
      
      return null;
    } catch (e) {
      print('📊 AnalyticsService.getTopCustomers - Error: $e');
      return null;
    }
  }

  // Obtener pedidos recientes
  static Future<Map<String, dynamic>?> getRecentOrders() async {
    try {
      print('📊 AnalyticsService.getRecentOrders - Obteniendo pedidos recientes');
      
      final response = await ApiService.get('$_baseUrl/recent-orders');
      
      if (response != null) {
        print('📊 AnalyticsService.getRecentOrders - Pedidos recientes obtenidos');
        return response;
      }
      
      return null;
    } catch (e) {
      print('📊 AnalyticsService.getRecentOrders - Error: $e');
      return null;
    }
  }

  // Obtener resumen rápido de analytics
  static Future<Map<String, dynamic>?> getAnalyticsSummary() async {
    try {
      print('📊 AnalyticsService.getAnalyticsSummary - Obteniendo resumen de analytics');
      
      final response = await ApiService.get('$_baseUrl/summary');
      
      if (response != null) {
        print('📊 AnalyticsService.getAnalyticsSummary - Resumen obtenido');
        return response;
      }
      
      return null;
    } catch (e) {
      print('📊 AnalyticsService.getAnalyticsSummary - Error: $e');
      return null;
    }
  }

  // Exportar datos de analytics
  static Future<Map<String, dynamic>?> exportAnalytics({
    required String reportType,
    required String format,
    Map<String, dynamic>? filters,
  }) async {
    try {
      print('📊 AnalyticsService.exportAnalytics - Exportando reporte: $reportType ($format)');
      
      final body = {
        'report_type': reportType,
        'format': format,
        'filters': filters ?? {},
      };
      
      final response = await ApiService.post('$_baseUrl/export', body: body);
      
      if (response != null) {
        print('📊 AnalyticsService.exportAnalytics - Reporte exportado exitosamente');
        return response;
      }
      
      return null;
    } catch (e) {
      print('📊 AnalyticsService.exportAnalytics - Error: $e');
      return null;
    }
  }
}