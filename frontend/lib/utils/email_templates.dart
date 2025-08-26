class EmailTemplates {
  // ============================================================================
  // 📧 PLANTILLAS DE EMAIL HTML PROFESIONALES
  // ============================================================================

  /// Generar plantilla HTML para confirmación de pedido
  static String generateOrderConfirmationTemplate({
    required String customerName,
    required String orderNumber,
    required String orderId,
    required double totalAmount,
    required List<Map<String, dynamic>> orderItems,
    required Map<String, dynamic> shippingAddress,
    required Map<String, dynamic> paymentInfo,
    required String shippingMethod,
    required String orderDate,
    required String estimatedDelivery,
    String? couponCode,
    double? discountAmount,
  }) {
    final itemsHtml = orderItems.map((item) => '''
      <tr>
        <td style="padding: 12px; border-bottom: 1px solid #eee;">
          <div style="font-weight: 600; color: #333;">${item['wine_name'] ?? 'Vino'}</div>
          <div style="color: #666; font-size: 14px;">Cantidad: ${item['quantity'] ?? 0}</div>
        </td>
        <td style="padding: 12px; border-bottom: 1px solid #eee; text-align: right; color: #333;">
          \$${(item['total_price'] ?? 0.0).toStringAsFixed(2)}
        </td>
      </tr>
    ''').join('');

    final subtotal = orderItems.fold(0.0, (sum, item) => sum + ((item['total_price'] ?? 0.0).toDouble()));
    final shippingCost = _getShippingCost(shippingMethod);
    final taxes = (subtotal - (discountAmount ?? 0.0)) * 0.21;

    return '''
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Confirmación de Pedido - WineTracker</title>
    <style>
        body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; margin: 0; padding: 0; }
        .container { max-width: 600px; margin: 0 auto; background: #fff; }
        .header { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 30px; text-align: center; }
        .header h1 { margin: 0; font-size: 28px; }
        .header p { margin: 10px 0 0 0; opacity: 0.9; }
        .content { padding: 30px; }
        .order-info { background: #f8f9fa; padding: 20px; border-radius: 8px; margin-bottom: 30px; }
        .order-info h2 { margin: 0 0 15px 0; color: #333; font-size: 20px; }
        .info-row { display: flex; justify-content: space-between; margin-bottom: 8px; }
        .info-label { font-weight: 600; color: #666; }
        .info-value { color: #333; }
        .items-table { width: 100%; border-collapse: collapse; margin: 20px 0; }
        .items-table th { background: #f8f9fa; padding: 12px; text-align: left; font-weight: 600; color: #333; }
        .summary { background: #e8f5e8; padding: 20px; border-radius: 8px; margin: 20px 0; }
        .summary h3 { margin: 0 0 15px 0; color: #2d5a2d; }
        .summary-row { display: flex; justify-content: space-between; margin-bottom: 8px; }
        .total-row { border-top: 2px solid #2d5a2d; padding-top: 15px; margin-top: 15px; font-weight: 600; font-size: 18px; }
        .shipping-info { background: #fff3cd; padding: 20px; border-radius: 8px; margin: 20px 0; }
        .shipping-info h3 { margin: 0 0 15px 0; color: #856404; }
        .footer { background: #f8f9fa; padding: 20px; text-align: center; color: #666; font-size: 14px; }
        .btn { display: inline-block; padding: 12px 24px; background: #667eea; color: white; text-decoration: none; border-radius: 6px; margin: 10px 5px; }
        .btn:hover { background: #5a6fd8; }
        .highlight { color: #667eea; font-weight: 600; }
        .success { color: #28a745; font-weight: 600; }
        .warning { color: #ffc107; font-weight: 600; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>🎉 ¡Pedido Confirmado!</h1>
            <p>Tu pedido ha sido procesado exitosamente</p>
        </div>
        
        <div class="content">
            <div class="order-info">
                <h2>📋 Información del Pedido</h2>
                <div class="info-row">
                    <span class="info-label">Número de Pedido:</span>
                    <span class="info-value highlight">#${orderNumber}</span>
                </div>
                <div class="info-row">
                    <span class="info-label">Fecha del Pedido:</span>
                    <span class="info-value">${orderDate}</span>
                </div>
                <div class="info-row">
                    <span class="info-label">Estado:</span>
                    <span class="info-value success">Confirmado</span>
                </div>
            </div>

            <h2>🛒 Productos del Pedido</h2>
            <table class="items-table">
                <thead>
                    <tr>
                        <th>Producto</th>
                        <th style="text-align: right;">Total</th>
                    </tr>
                </thead>
                <tbody>
                    ${itemsHtml}
                </tbody>
            </table>

            <div class="summary">
                <h3>💰 Resumen de Costos</h3>
                <div class="summary-row">
                    <span>Subtotal:</span>
                    <span>\$${subtotal.toStringAsFixed(2)}</span>
                </div>
                ${discountAmount != null && discountAmount > 0 ? '''
                <div class="summary-row">
                    <span>Descuento (${couponCode ?? 'Cupón'}):</span>
                    <span class="success">-\$${discountAmount.toStringAsFixed(2)}</span>
                </div>
                ''' : ''}
                <div class="summary-row">
                    <span>Envío (${_getShippingMethodName(shippingMethod)}):</span>
                    <span>\$${shippingCost.toStringAsFixed(2)}</span>
                </div>
                <div class="summary-row">
                    <span>Impuestos (21%):</span>
                    <span>\$${taxes.toStringAsFixed(2)}</span>
                </div>
                <div class="summary-row total-row">
                    <span>Total:</span>
                    <span class="highlight">\$${totalAmount.toStringAsFixed(2)}</span>
                </div>
            </div>

            <div class="shipping-info">
                <h3>🚚 Información de Envío</h3>
                <div class="info-row">
                    <span class="info-label">Método:</span>
                    <span class="info-value">${_getShippingMethodName(shippingMethod)}</span>
                </div>
                <div class="info-row">
                    <span class="info-label">Entrega Estimada:</span>
                    <span class="info-value warning">${estimatedDelivery}</span>
                </div>
                <div class="info-row">
                    <span class="info-label">Dirección:</span>
                    <span class="info-value">${_formatAddress(shippingAddress)}</span>
                </div>
            </div>

            <div style="text-align: center; margin: 30px 0;">
                <a href="#" class="btn">Ver Mis Pedidos</a>
                <a href="#" class="btn">Seguir Comprando</a>
            </div>

            <div style="background: #f8f9fa; padding: 20px; border-radius: 8px; margin: 20px 0;">
                <h3 style="margin: 0 0 15px 0; color: #333;">📞 ¿Necesitas Ayuda?</h3>
                <p style="margin: 0; color: #666;">
                    Si tienes alguna pregunta sobre tu pedido, no dudes en contactarnos:<br>
                    <strong>Email:</strong> soporte@winetracker.com<br>
                    <strong>Teléfono:</strong> +34 900 123 456
                </p>
            </div>
        </div>
        
        <div class="footer">
            <p>© 2024 WineTracker. Todos los derechos reservados.</p>
            <p>Este email fue enviado automáticamente. No respondas a este mensaje.</p>
        </div>
    </div>
</body>
</html>
    ''';
  }

  /// Generar plantilla HTML para actualización de envío
  static String generateShippingUpdateTemplate({
    required String customerName,
    required String orderNumber,
    required String orderId,
    required String shippingStatus,
    String? trackingNumber,
    String? estimatedDelivery,
    String? currentLocation,
    String? notes,
    required String updateDate,
  }) {
    final statusInfo = _getShippingStatusInfo(shippingStatus);
    
    return '''
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Actualización de Envío - WineTracker</title>
    <style>
        body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; margin: 0; padding: 0; }
        .container { max-width: 600px; margin: 0 auto; background: #fff; }
        .header { background: linear-gradient(135deg, #ff9a56 0%, #ff6b6b 100%); color: white; padding: 30px; text-align: center; }
        .header h1 { margin: 0; font-size: 28px; }
        .header p { margin: 10px 0 0 0; opacity: 0.9; }
        .content { padding: 30px; }
        .status-card { background: ${statusInfo['color']}; padding: 20px; border-radius: 8px; margin-bottom: 30px; }
        .status-card h2 { margin: 0 0 15px 0; color: white; font-size: 20px; }
        .info-row { display: flex; justify-content: space-between; margin-bottom: 8px; }
        .info-label { font-weight: 600; color: rgba(255,255,255,0.9); }
        .info-value { color: white; }
        .order-info { background: #f8f9fa; padding: 20px; border-radius: 8px; margin-bottom: 30px; }
        .order-info h3 { margin: 0 0 15px 0; color: #333; }
        .tracking-info { background: #e3f2fd; padding: 20px; border-radius: 8px; margin: 20px 0; }
        .tracking-info h3 { margin: 0 0 15px 0; color: #1976d2; }
        .footer { background: #f8f9fa; padding: 20px; text-align: center; color: #666; font-size: 14px; }
        .btn { display: inline-block; padding: 12px 24px; background: #ff9a56; color: white; text-decoration: none; border-radius: 6px; margin: 10px 5px; }
        .btn:hover { background: #ff8a46; }
        .highlight { color: #ff9a56; font-weight: 600; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>${statusInfo['icon']} ${statusInfo['title']}</h1>
            <p>Tu pedido #${orderNumber} ha sido actualizado</p>
        </div>
        
        <div class="content">
            <div class="status-card">
                <h2>Estado del Envío</h2>
                <div class="info-row">
                    <span class="info-label">Estado Actual:</span>
                    <span class="info-value">${statusInfo['status']}</span>
                </div>
                <div class="info-row">
                    <span class="info-label">Fecha de Actualización:</span>
                    <span class="info-value">${updateDate}</span>
                </div>
            </div>

            <div class="order-info">
                <h3>📋 Información del Pedido</h3>
                <div class="info-row">
                    <span class="info-label">Número de Pedido:</span>
                    <span class="info-value highlight">#${orderNumber}</span>
                </div>
                <div class="info-row">
                    <span class="info-label">ID del Pedido:</span>
                    <span class="info-value">${orderId}</span>
                </div>
            </div>

            ${trackingNumber != null ? '''
            <div class="tracking-info">
                <h3>📦 Información de Seguimiento</h3>
                <div class="info-row">
                    <span class="info-label">Número de Tracking:</span>
                    <span class="info-value highlight">${trackingNumber}</span>
                </div>
                ${currentLocation != null ? '''
                <div class="info-row">
                    <span class="info-label">Ubicación Actual:</span>
                    <span class="info-value">${currentLocation}</span>
                </div>
                ''' : ''}
                ${estimatedDelivery != null ? '''
                <div class="info-row">
                    <span class="info-label">Entrega Estimada:</span>
                    <span class="info-value">${estimatedDelivery}</span>
                </div>
                ''' : ''}
            </div>
            ''' : ''}

            ${notes != null ? '''
            <div style="background: #fff3cd; padding: 20px; border-radius: 8px; margin: 20px 0;">
                <h3 style="margin: 0 0 15px 0; color: #856404;">📝 Notas Adicionales</h3>
                <p style="margin: 0; color: #856404;">${notes}</p>
            </div>
            ''' : ''}

            <div style="text-align: center; margin: 30px 0;">
                <a href="#" class="btn">Ver Detalles del Pedido</a>
                <a href="#" class="btn">Seguimiento en Tiempo Real</a>
            </div>
        </div>
        
        <div class="footer">
            <p>© 2024 WineTracker. Todos los derechos reservados.</p>
            <p>Este email fue enviado automáticamente. No respondas a este mensaje.</p>
        </div>
    </div>
</body>
</html>
    ''';
  }

  /// Generar plantilla HTML para recordatorio de review
  static String generateReviewReminderTemplate({
    required String customerName,
    required String orderNumber,
    required String orderId,
    required List<Map<String, dynamic>> orderItems,
    required DateTime orderDate,
    String? reviewUrl,
  }) {
    final itemsHtml = orderItems.map((item) => '''
      <tr>
        <td style="padding: 12px; border-bottom: 1px solid #eee;">
          <div style="font-weight: 600; color: #333;">${item['wine_name'] ?? 'Vino'}</div>
          <div style="color: #666; font-size: 14px;">Cantidad: ${item['quantity'] ?? 0}</div>
        </td>
        <td style="padding: 12px; border-bottom: 1px solid #eee; text-align: right; color: #333;">
          \$${(item['total_price'] ?? 0.0).toStringAsFixed(2)}
        </td>
      </tr>
    ''').join('');

    return '''
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Recordatorio de Review - WineTracker</title>
    <style>
        body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; margin: 0; padding: 0; }
        .container { max-width: 600px; margin: 0 auto; background: #fff; }
        .header { background: linear-gradient(135deg, #ffd54f 0%, #ffb300 100%); color: white; padding: 30px; text-align: center; }
        .header h1 { margin: 0; font-size: 28px; }
        .header p { margin: 10px 0 0 0; opacity: 0.9; }
        .content { padding: 30px; }
        .reminder-card { background: #fff3cd; padding: 20px; border-radius: 8px; margin-bottom: 30px; }
        .reminder-card h2 { margin: 0 0 15px 0; color: #856404; font-size: 20px; }
        .items-table { width: 100%; border-collapse: collapse; margin: 20px 0; }
        .items-table th { background: #f8f9fa; padding: 12px; text-align: left; font-weight: 600; color: #333; }
        .cta-section { text-align: center; margin: 30px 0; }
        .btn-primary { display: inline-block; padding: 15px 30px; background: #ffb300; color: white; text-decoration: none; border-radius: 8px; font-size: 18px; font-weight: 600; }
        .btn-primary:hover { background: #ffa000; }
        .btn-secondary { display: inline-block; padding: 12px 24px; background: #6c757d; color: white; text-decoration: none; border-radius: 6px; margin: 10px 5px; }
        .btn-secondary:hover { background: #5a6268; }
        .footer { background: #f8f9fa; padding: 20px; text-align: center; color: #666; font-size: 14px; }
        .highlight { color: #ffb300; font-weight: 600; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>⭐ ¿Cómo fue tu experiencia?</h1>
            <p>Ayúdanos a mejorar compartiendo tu opinión</p>
        </div>
        
        <div class="content">
            <div class="reminder-card">
                <h2>📝 Tu opinión es importante</h2>
                <p style="margin: 0; color: #856404;">
                    Hola <strong>${customerName}</strong>, esperamos que hayas disfrutado de tu pedido #${orderNumber}. 
                    Tu feedback nos ayuda a mejorar y a otros clientes a tomar mejores decisiones.
                </p>
            </div>

            <h2>🛒 Productos de tu Pedido</h2>
            <table class="items-table">
                <thead>
                    <tr>
                        <th>Producto</th>
                        <th style="text-align: right;">Total</th>
                    </tr>
                </thead>
                <tbody>
                    ${itemsHtml}
                </tbody>
            </table>

            <div class="cta-section">
                <a href="${reviewUrl ?? '#'}" class="btn-primary">⭐ Dejar Review</a>
                <br><br>
                <a href="#" class="btn-secondary">Ver Mis Pedidos</a>
                <a href="#" class="btn-secondary">Seguir Comprando</a>
            </div>

            <div style="background: #f8f9fa; padding: 20px; border-radius: 8px; margin: 20px 0;">
                <h3 style="margin: 0 0 15px 0; color: #333;">💡 ¿Por qué dejar una review?</h3>
                <ul style="margin: 0; color: #666; padding-left: 20px;">
                    <li>Ayudas a otros clientes a elegir los mejores vinos</li>
                    <li>Nos permites mejorar nuestros productos y servicios</li>
                    <li>Construyes la comunidad de WineTracker</li>
                    <li>Recibes puntos de fidelidad por tu participación</li>
                </ul>
            </div>
        </div>
        
        <div class="footer">
            <p>© 2024 WineTracker. Todos los derechos reservados.</p>
            <p>Este email fue enviado automáticamente. No respondas a este mensaje.</p>
        </div>
    </div>
</body>
</html>
    ''';
  }

  // ============================================================================
  // 🔧 MÉTODOS AUXILIARES
  // ============================================================================

  /// Obtener información del estado de envío
  static Map<String, String> _getShippingStatusInfo(String status) {
    switch (status.toLowerCase()) {
      case 'shipped':
        return {
          'icon': '📦',
          'title': '¡Pedido Enviado!',
          'status': 'Enviado',
          'color': '#28a745',
        };
      case 'delivered':
        return {
          'icon': '✅',
          'title': '¡Pedido Entregado!',
          'status': 'Entregado',
          'color': '#007bff',
        };
      case 'delayed':
        return {
          'icon': '⏰',
          'title': 'Retraso en Envío',
          'status': 'Retrasado',
          'color': '#ffc107',
        };
      case 'in_transit':
        return {
          'icon': '🚚',
          'title': 'Pedido en Camino',
          'status': 'En Tránsito',
          'color': '#17a2b8',
        };
      default:
        return {
          'icon': '📋',
          'title': 'Actualización de Pedido',
          'status': status,
          'color': '#6c757d',
        };
    }
  }

  /// Obtener nombre del método de envío
  static String _getShippingMethodName(String method) {
    switch (method.toLowerCase()) {
      case 'standard':
        return 'Envío Estándar';
      case 'express':
        return 'Envío Express';
      case 'premium':
        return 'Envío Premium';
      default:
        return method;
    }
  }

  /// Obtener costo de envío
  static double _getShippingCost(String method) {
    switch (method.toLowerCase()) {
      case 'standard':
        return 5.99;
      case 'express':
        return 12.99;
      case 'premium':
        return 19.99;
      default:
        return 5.99;
    }
  }

  /// Formatear dirección de envío
  static String _formatAddress(Map<String, dynamic> address) {
    final parts = <String>[];
    
    if (address['address'] != null) parts.add(address['address']);
    if (address['city'] != null) parts.add(address['city']);
    if (address['state'] != null) parts.add(address['state']);
    if (address['postal_code'] != null) parts.add(address['postal_code']);
    if (address['country'] != null) parts.add(address['country']);
    
    return parts.join(', ');
  }
} 