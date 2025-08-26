import 'api_service.dart';

class CartService {
  Future<Map<String, dynamic>?> getCart() async {
    try {
      final response = await ApiService.get('/orders/cart');
      return response;
    } catch (e) {
      return null;
    }
  }

  Future<bool> addToCart({
    required String wineId,
    required int quantity,
  }) async {
    try {
      print('🛒 CartService.addToCart - Agregando vino $wineId, cantidad: $quantity');
      
      final response = await ApiService.post('/orders/cart/add', body: {
        'wine_id': wineId,
        'quantity': quantity,
      });
      
      print('🛒 CartService.addToCart - Respuesta: $response');
      
      if (response != null && response is Map<String, dynamic>) {
        // Verificar si la respuesta indica éxito
        if (response['success'] == true || response['id'] != null || response['message']?.toString().contains('agregado') == true) {
          print('🛒 CartService.addToCart - ✅ Producto agregado exitosamente');
          return true;
        } else {
          print('🛒 CartService.addToCart - ❌ Error en respuesta: ${response['message'] ?? 'Error desconocido'}');
          return false;
        }
      }
      
      print('🛒 CartService.addToCart - ❌ Respuesta inválida');
      return false;
    } catch (e) {
      print('🛒 CartService.addToCart - ❌ Excepción: $e');
      return false;
    }
  }

  Future<bool> updateCartItem({
    required String itemId,
    required int quantity,
  }) async {
    try {
      final response = await ApiService.put('/orders/cart/$itemId', body: {
        'quantity': quantity,
      });
      return response != null;
    } catch (e) {
      return false;
    }
  }

  Future<bool> removeFromCart(String itemId) async {
    try {
      final response = await ApiService.delete('/orders/cart/$itemId');
      return response != null;
    } catch (e) {
      return false;
    }
  }

  Future<bool> clearCart() async {
    try {
      final response = await ApiService.delete('/orders/cart');
      return response != null;
    } catch (e) {
      return false;
    }
  }
} 