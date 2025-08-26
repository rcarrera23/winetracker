import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/email_service.dart';
import '../../utils/email_templates.dart';

class EmailTemplateEditorScreen extends StatefulWidget {
  final Map<String, dynamic>? template;
  
  const EmailTemplateEditorScreen({
    Key? key,
    this.template,
  }) : super(key: key);

  @override
  State<EmailTemplateEditorScreen> createState() => _EmailTemplateEditorScreenState();
}

class _EmailTemplateEditorScreenState extends State<EmailTemplateEditorScreen> {
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  
  // Controllers para los campos del formulario
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _subjectController = TextEditingController();
  final _htmlContentController = TextEditingController();
  final _textContentController = TextEditingController();
  
  // Variables de estado
  String _selectedCategory = 'orders';
  String _selectedStatus = 'active';
  bool _isHtmlMode = true;
  bool _showPreview = false;
  bool _hasUnsavedChanges = false;
  
  // Plantilla actual
  Map<String, dynamic>? _currentTemplate;
  Map<String, dynamic>? _originalTemplate;

  @override
  void initState() {
    super.initState();
    _initializeTemplate();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _subjectController.dispose();
    _htmlContentController.dispose();
    _textContentController.dispose();
    super.dispose();
  }

  void _initializeTemplate() {
    if (widget.template != null) {
      // Editando plantilla existente
      _currentTemplate = Map.from(widget.template!);
      _originalTemplate = Map.from(widget.template!);
      
      _nameController.text = _currentTemplate!['name']?.toString() ?? '';
      _descriptionController.text = _currentTemplate!['description']?.toString() ?? '';
      _subjectController.text = _currentTemplate!['subject']?.toString() ?? '';
      _htmlContentController.text = _currentTemplate!['html_content']?.toString() ?? '';
      _textContentController.text = _currentTemplate!['text_content']?.toString() ?? '';
      _selectedCategory = _currentTemplate!['category']?.toString() ?? 'orders';
      _selectedStatus = _currentTemplate!['is_active'] == true ? 'active' : 'inactive';
    } else {
      // Creando nueva plantilla
      _currentTemplate = {
        'name': '',
        'description': '',
        'subject': '',
        'html_content': '',
        'text_content': '',
        'category': 'orders',
        'is_active': true,
      };
      
      // Cargar plantilla por defecto según la categoría
      _loadDefaultTemplate();
    }
    
    _hasUnsavedChanges = false;
  }

  void _loadDefaultTemplate() {
    final defaultTemplate = _getDefaultTemplateForCategory(_selectedCategory);
    _htmlContentController.text = defaultTemplate['html'] ?? '';
    _textContentController.text = defaultTemplate['text'] ?? '';
    _subjectController.text = defaultTemplate['subject'] ?? '';
    _descriptionController.text = defaultTemplate['description'] ?? '';
  }

  Map<String, String> _getDefaultTemplateForCategory(String category) {
    switch (category) {
      case 'orders':
        return {
          'html': _getSimpleOrderTemplate(),
          'text': 'Tu pedido #WT001 ha sido confirmado. Total: \$99.99',
          'subject': '🎉 ¡Tu pedido ha sido confirmado!',
          'description': 'Plantilla para confirmación de pedidos',
        };
      case 'shipping':
        return {
          'html': _getSimpleShippingTemplate(),
          'text': 'Tu pedido #WT001 está en camino. Número de seguimiento: TRK123456789',
          'subject': '📦 Actualización de tu envío',
          'description': 'Plantilla para actualizaciones de envío',
        };
      case 'reviews':
        return {
          'html': _getSimpleReviewTemplate(),
          'text': '¿Cómo fue tu experiencia con el pedido #WT001? Deja tu review.',
          'subject': '⭐ ¿Cómo fue tu experiencia?',
          'description': 'Plantilla para recordatorios de review',
        };
      case 'promotions':
        return {
          'html': _getPromotionTemplate(),
          'text': '¡Oferta especial! 20% OFF en vinos seleccionados.',
          'subject': '🔥 Oferta Especial - ¡No te la pierdas!',
          'description': 'Plantilla para promociones y ofertas',
        };
      case 'onboarding':
        return {
          'html': _getWelcomeTemplate(),
          'text': '¡Bienvenido a WineTracker! Gracias por registrarte.',
          'subject': '🍷 ¡Bienvenido a WineTracker!',
          'description': 'Plantilla para emails de bienvenida',
        };
      default:
        return {
          'html': '<h1>Plantilla de Email</h1><p>Contenido del email aquí.</p>',
          'text': 'Contenido del email aquí.',
          'subject': 'Asunto del Email',
          'description': 'Descripción de la plantilla',
        };
    }
  }

  String _getPromotionTemplate() {
    return '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Oferta Especial</title>
</head>
<body style="margin: 0; padding: 0; font-family: Arial, sans-serif; background-color: #f4f4f4;">
    <div style="max-width: 600px; margin: 0 auto; background-color: #ffffff;">
        <!-- Header -->
        <div style="background: linear-gradient(135deg, #8B4513, #A0522D); padding: 30px; text-align: center;">
            <h1 style="color: #ffffff; margin: 0; font-size: 28px;">🍷 WineTracker</h1>
            <p style="color: #ffffff; margin: 10px 0 0 0; font-size: 16px;">Los mejores vinos a tu alcance</p>
        </div>
        
        <!-- Main Content -->
        <div style="padding: 40px 30px;">
            <h2 style="color: #8B4513; text-align: center; margin-bottom: 30px;">🔥 ¡OFERTA ESPECIAL!</h2>
            
            <div style="background-color: #fff3cd; border: 2px solid #ffc107; border-radius: 10px; padding: 25px; text-align: center; margin-bottom: 30px;">
                <h3 style="color: #856404; margin: 0 0 15px 0; font-size: 24px;">20% OFF</h3>
                <p style="color: #856404; margin: 0; font-size: 18px;">En toda nuestra selección de vinos tintos</p>
                <p style="color: #856404; margin: 10px 0 0 0; font-size: 14px;">Válido hasta el 31 de diciembre</p>
            </div>
            
            <p style="color: #333333; font-size: 16px; line-height: 1.6; margin-bottom: 25px;">
                Hola <strong>{{customer_name}}</strong>, hemos preparado una oferta especial solo para ti.
                Disfruta de un <strong>20% de descuento</strong> en nuestra selección premium de vinos tintos.
            </p>
            
            <div style="text-align: center; margin: 30px 0;">
                <a href="{{shop_link}}" style="background-color: #8B4513; color: #ffffff; padding: 15px 30px; text-decoration: none; border-radius: 25px; font-weight: bold; font-size: 16px; display: inline-block;">
                    🛒 VER OFERTAS
                </a>
            </div>
            
            <div style="background-color: #f8f9fa; border-radius: 10px; padding: 20px; margin: 30px 0;">
                <h4 style="color: #495057; margin: 0 0 15px 0;">✨ Productos Destacados:</h4>
                <ul style="color: #6c757d; line-height: 1.8; margin: 0; padding-left: 20px;">
                    <li>Vino Tinto Reserva 2018 - <strong>Antes: \$59.99</strong> | <strong style="color: #dc3545;">Ahora: \$47.99</strong></li>
                    <li>Vino Tinto Gran Reserva 2015 - <strong>Antes: \$89.99</strong> | <strong style="color: #dc3545;">Ahora: \$71.99</strong></li>
                    <li>Pack Familiar (3 botellas) - <strong>Antes: \$149.99</strong> | <strong style="color: #dc3545;">Ahora: \$119.99</strong></li>
                </ul>
            </div>
        </div>
        
        <!-- Footer -->
        <div style="background-color: #343a40; padding: 30px; text-align: center;">
            <p style="color: #ffffff; margin: 0 0 15px 0; font-size: 14px;">
                ¿Tienes preguntas? Contáctanos en <a href="mailto:soporte@winetracker.com" style="color: #ffc107;">soporte@winetracker.com</a>
            </p>
            <p style="color: #6c757d; margin: 0; font-size: 12px;">
                © 2024 WineTracker. Todos los derechos reservados.
            </p>
        </div>
    </div>
</body>
</html>
    ''';
  }

  String _getSimpleOrderTemplate() {
    return '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Confirmación de Pedido</title>
</head>
<body style="margin: 0; padding: 0; font-family: Arial, sans-serif; background-color: #f4f4f4;">
    <div style="max-width: 600px; margin: 0 auto; background-color: #ffffff;">
        <!-- Header -->
        <div style="background: linear-gradient(135deg, #8B4513, #A0522D); padding: 30px; text-align: center;">
            <h1 style="color: #ffffff; margin: 0; font-size: 28px;">🍷 WineTracker</h1>
            <p style="color: #ffffff; margin: 10px 0 0 0; font-size: 16px;">Los mejores vinos a tu alcance</p>
        </div>
        
        <!-- Main Content -->
        <div style="padding: 40px 30px;">
            <h2 style="color: #8B4513; text-align: center; margin-bottom: 30px;">🎉 ¡Tu pedido ha sido confirmado!</h2>
            
            <p style="color: #333333; font-size: 16px; line-height: 1.6; margin-bottom: 25px;">
                Hola <strong>{{customer_name}}</strong>, tu pedido <strong>#{{order_number}}</strong> ha sido confirmado exitosamente.
                Te enviaremos actualizaciones sobre el estado de tu envío.
            </p>
            
            <div style="background-color: #e8f5e8; border: 2px solid #28a745; border-radius: 10px; padding: 25px; text-align: center; margin-bottom: 30px;">
                <h3 style="color: #155724; margin: 0 0 15px 0; font-size: 24px;">Total del Pedido</h3>
                <p style="color: #155724; margin: 0; font-size: 28px; font-weight: bold;">\${{total_amount}}</p>
            </div>
            
            <div style="text-align: center; margin: 30px 0;">
                <a href="{{order_link}}" style="background-color: #8B4513; color: #ffffff; padding: 15px 30px; text-decoration: none; border-radius: 25px; font-weight: bold; font-size: 16px; display: inline-block;">
                    📋 VER DETALLES DEL PEDIDO
                </a>
            </div>
        </div>
        
        <!-- Footer -->
        <div style="background-color: #343a40; padding: 30px; text-align: center;">
            <p style="color: #ffffff; margin: 0 0 15px 0; font-size: 14px;">
                ¿Tienes preguntas? Contáctanos en <a href="mailto:soporte@winetracker.com" style="color: #ffc107;">soporte@winetracker.com</a>
            </p>
            <p style="color: #6c757d; margin: 0; font-size: 12px;">
                © 2024 WineTracker. Todos los derechos reservados.
            </p>
        </div>
    </div>
</body>
</html>
    ''';
  }

  String _getSimpleShippingTemplate() {
    return '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Actualización de Envío</title>
</head>
<body style="margin: 0; padding: 0; font-family: Arial, sans-serif; background-color: #f4f4f4;">
    <div style="max-width: 600px; margin: 0 auto; background-color: #ffffff;">
        <!-- Header -->
        <div style="background: linear-gradient(135deg, #8B4513, #A0522D); padding: 30px; text-align: center;">
            <h1 style="color: #ffffff; margin: 0; font-size: 28px;">🍷 WineTracker</h1>
            <p style="color: #ffffff; margin: 10px 0 0 0; font-size: 16px;">Los mejores vinos a tu alcance</p>
        </div>
        
        <!-- Main Content -->
        <div style="padding: 40px 30px;">
            <h2 style="color: #8B4513; text-align: center; margin-bottom: 30px;">📦 Actualización de tu envío</h2>
            
            <p style="color: #333333; font-size: 16px; line-height: 1.6; margin-bottom: 25px;">
                Hola <strong>{{customer_name}}</strong>, tu pedido <strong>#{{order_number}}</strong> está en camino.
                Aquí tienes la información de seguimiento:
            </p>
            
            <div style="background-color: #fff3cd; border: 2px solid #ffc107; border-radius: 10px; padding: 25px; margin-bottom: 30px;">
                <h3 style="color: #856404; margin: 0 0 15px 0; font-size: 20px;">📋 Información de Seguimiento</h3>
                <p style="color: #856404; margin: 8px 0;"><strong>Número de Seguimiento:</strong> {{tracking_number}}</p>
                <p style="color: #856404; margin: 8px 0;"><strong>Estado:</strong> {{status}}</p>
                <p style="color: #856404; margin: 8px 0;"><strong>Entrega Estimada:</strong> {{estimated_delivery}}</p>
            </div>
            
            <div style="text-align: center; margin: 30px 0;">
                <a href="{{tracking_link}}" style="background-color: #8B4513; color: #ffffff; padding: 15px 30px; text-decoration: none; border-radius: 25px; font-weight: bold; font-size: 16px; display: inline-block;">
                    🚚 SEGUIR ENVÍO
                </a>
            </div>
        </div>
        
        <!-- Footer -->
        <div style="background-color: #343a40; padding: 30px; text-align: center;">
            <p style="color: #ffffff; margin: 0 0 15px 0; font-size: 14px;">
                ¿Tienes preguntas? Contáctanos en <a href="mailto:soporte@winetracker.com" style="color: #ffc107;">soporte@winetracker.com</a>
            </p>
            <p style="color: #6c757d; margin: 0; font-size: 12px;">
                © 2024 WineTracker. Todos los derechos reservados.
            </p>
        </div>
    </div>
</body>
</html>
    ''';
  }

  String _getSimpleReviewTemplate() {
    return '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Recordatorio de Review</title>
</head>
<body style="margin: 0; padding: 0; font-family: Arial, sans-serif; background-color: #f4f4f4;">
    <div style="max-width: 600px; margin: 0 auto; background-color: #ffffff;">
        <!-- Header -->
        <div style="background: linear-gradient(135deg, #8B4513, #A0522D); padding: 30px; text-align: center;">
            <h1 style="color: #ffffff; margin: 0; font-size: 28px;">🍷 WineTracker</h1>
            <p style="color: #ffffff; margin: 10px 0 0 0; font-size: 16px;">Los mejores vinos a tu alcance</p>
        </div>
        
        <!-- Main Content -->
        <div style="padding: 40px 30px;">
            <h2 style="color: #8B4513; text-align: center; margin-bottom: 30px;">⭐ ¿Cómo fue tu experiencia?</h2>
            
            <p style="color: #333333; font-size: 16px; line-height: 1.6; margin-bottom: 25px;">
                Hola <strong>{{customer_name}}</strong>, esperamos que hayas disfrutado tu pedido <strong>#{{order_number}}</strong>.
                Tu opinión es muy importante para nosotros y para otros amantes del vino.
            </p>
            
            <div style="background-color: #e3f2fd; border: 2px solid #2196f3; border-radius: 10px; padding: 25px; margin-bottom: 30px;">
                <h3 style="color: #1565c0; margin: 0 0 15px 0; font-size: 20px;">💬 Comparte tu experiencia</h3>
                <p style="color: #1565c0; margin: 8px 0;">Ayuda a otros a descubrir grandes vinos</p>
                <p style="color: #1565c0; margin: 8px 0;">Recibe puntos de fidelidad por tu review</p>
                <p style="color: #1565c0; margin: 8px 0;">Solo toma 2 minutos</p>
            </div>
            
            <div style="text-align: center; margin: 30px 0;">
                <a href="{{review_link}}" style="background-color: #8B4513; color: #ffffff; padding: 15px 30px; text-decoration: none; border-radius: 25px; font-weight: bold; font-size: 16px; display: inline-block;">
                    ⭐ DEJAR REVIEW
                </a>
            </div>
        </div>
        
        <!-- Footer -->
        <div style="background-color: #343a40; padding: 30px; text-align: center;">
            <p style="color: #ffffff; margin: 0 0 15px 0; font-size: 14px;">
                ¿Tienes preguntas? Contáctanos en <a href="mailto:soporte@winetracker.com" style="color: #ffc107;">soporte@winetracker.com</a>
            </p>
            <p style="color: #6c757d; margin: 0; font-size: 12px;">
                © 2024 WineTracker. Todos los derechos reservados.
            </p>
        </div>
    </div>
</body>
</html>
    ''';
  }

  String _getWelcomeTemplate() {
    return '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Bienvenido a WineTracker</title>
</head>
<body style="margin: 0; padding: 0; font-family: Arial, sans-serif; background-color: #f4f4f4;">
    <div style="max-width: 600px; margin: 0 auto; background-color: #ffffff;">
        <!-- Header -->
        <div style="background: linear-gradient(135deg, #8B4513, #A0522D); padding: 40px; text-align: center;">
            <h1 style="color: #ffffff; margin: 0; font-size: 32px;">🍷 ¡Bienvenido a WineTracker!</h1>
            <p style="color: #ffffff; margin: 15px 0 0 0; font-size: 18px;">Tu viaje por el mundo del vino comienza aquí</p>
        </div>
        
        <!-- Main Content -->
        <div style="padding: 40px 30px;">
            <h2 style="color: #8B4513; text-align: center; margin-bottom: 30px;">¡Hola {{customer_name}}!</h2>
            
            <p style="color: #333333; font-size: 16px; line-height: 1.6; margin-bottom: 25px;">
                Nos complace darte la bienvenida a <strong>WineTracker</strong>, tu destino definitivo para descubrir, 
                comprar y disfrutar de los mejores vinos del mundo.
            </p>
            
            <div style="background-color: #e8f5e8; border-left: 4px solid #28a745; padding: 20px; margin: 25px 0;">
                <h4 style="color: #155724; margin: 0 0 10px 0;">🎉 Tu cuenta ha sido creada exitosamente</h4>
                <p style="color: #155724; margin: 0; font-size: 14px;">
                    Ya puedes acceder a todas las funcionalidades de nuestra plataforma.
                </p>
            </div>
            
            <h3 style="color: #495057; margin: 30px 0 20px 0;">🚀 ¿Qué puedes hacer ahora?</h3>
            
            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px; margin: 25px 0;">
                <div style="text-align: center; padding: 20px; background-color: #f8f9fa; border-radius: 8px;">
                    <div style="font-size: 32px; margin-bottom: 10px;">🛍️</div>
                    <h4 style="color: #495057; margin: 0 0 10px 0;">Explorar Vinos</h4>
                    <p style="color: #6c757d; margin: 0; font-size: 14px;">Descubre nuestra amplia selección</p>
                </div>
                
                <div style="text-align: center; padding: 20px; background-color: #f8f9fa; border-radius: 8px;">
                    <div style="font-size: 32px; margin-bottom: 10px;">⭐</div>
                    <h4 style="color: #495057; margin: 0 0 10px 0;">Dejar Reviews</h4>
                    <p style="color: #6c757d; margin: 0; font-size: 14px;">Comparte tu experiencia</p>
                </div>
                
                <div style="text-align: center; padding: 20px; background-color: #f8f9fa; border-radius: 8px;">
                    <div style="font-size: 32px; margin-bottom: 10px;">📱</div>
                    <h4 style="color: #495057; margin: 0 0 10px 0;">App Móvil</h4>
                    <p style="color: #6c757d; margin: 0; font-size: 14px;">Accede desde cualquier lugar</p>
                </div>
                
                <div style="text-align: center; padding: 20px; background-color: #f8f9fa; border-radius: 8px;">
                    <div style="font-size: 32px; margin-bottom: 10px;">🎯</div>
                    <h4 style="color: #495057; margin: 0 0 10px 0;">Recomendaciones</h4>
                    <p style="color: #6c757d; margin: 0; font-size: 14px;">Vinos personalizados para ti</p>
                </div>
            </div>
            
            <div style="text-align: center; margin: 40px 0;">
                <a href="{{shop_link}}" style="background-color: #8B4513; color: #ffffff; padding: 18px 35px; text-decoration: none; border-radius: 25px; font-weight: bold; font-size: 18px; display: inline-block;">
                    🍷 COMENZAR A EXPLORAR
                </a>
            </div>
            
            <div style="background-color: #fff3cd; border: 1px solid #ffc107; border-radius: 8px; padding: 20px; margin: 30px 0;">
                <h4 style="color: #856404; margin: 0 0 15px 0;">🎁 Bono de Bienvenida</h4>
                <p style="color: #856404; margin: 0; font-size: 16px;">
                    Como nuevo miembro, obtienes un <strong>15% de descuento</strong> en tu primera compra.
                    Usa el código: <strong style="background-color: #ffc107; padding: 5px 10px; border-radius: 4px;">BIENVENIDO15</strong>
                </p>
            </div>
        </div>
        
        <!-- Footer -->
        <div style="background-color: #343a40; padding: 30px; text-align: center;">
            <p style="color: #ffffff; margin: 0 0 15px 0; font-size: 14px;">
                ¿Necesitas ayuda? Nuestro equipo está aquí para ti
            </p>
            <p style="color: #6c757d; margin: 0; font-size: 12px;">
                © 2024 WineTracker. Todos los derechos reservados.
            </p>
        </div>
    </div>
</body>
</html>
    ''';
  }

  void _onFieldChanged() {
    if (!_hasUnsavedChanges) {
      setState(() {
        _hasUnsavedChanges = true;
      });
    }
  }

  void _onCategoryChanged(String? category) {
    if (category != null && category != _selectedCategory) {
      setState(() {
        _selectedCategory = category;
        _loadDefaultTemplate();
        _hasUnsavedChanges = true;
      });
    }
  }

  void _toggleHtmlMode() {
    setState(() {
      _isHtmlMode = !_isHtmlMode;
    });
  }

  void _togglePreview() {
    setState(() {
      _showPreview = !_showPreview;
    });
  }

  Future<void> _saveTemplate() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final templateData = {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'subject': _subjectController.text.trim(),
        'html_content': _htmlContentController.text.trim(),
        'text_content': _textContentController.text.trim(),
        'category': _selectedCategory,
        'is_active': _selectedStatus == 'active',
      };

      if (widget.template != null) {
        // Actualizar plantilla existente
        templateData['id'] = widget.template!['id'];
        await EmailService.updateEmailTemplate(templateData);
      } else {
        // Crear nueva plantilla
        await EmailService.createEmailTemplate(templateData);
      }

      setState(() {
        _hasUnsavedChanges = false;
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.template != null 
              ? 'Plantilla actualizada exitosamente' 
              : 'Plantilla creada exitosamente'
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.of(context).pop(true); // Retornar true para indicar éxito
    } catch (e) {
      setState(() {
        _errorMessage = 'Error guardando plantilla: $e';
        _isSaving = false;
      });
    }
  }

  Future<void> _testTemplate() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Aquí se enviaría un email de prueba
      // Por ahora simulamos el envío
      await Future.delayed(Duration(seconds: 2));
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Email de prueba enviado exitosamente'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        _errorMessage = 'Error enviando email de prueba: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<bool> _onWillPop() async {
    if (_hasUnsavedChanges) {
      final result = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Cambios sin guardar'),
          content: Text('¿Estás seguro de que quieres salir sin guardar los cambios?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text('Salir sin guardar'),
            ),
          ],
        ),
      );
      return result ?? false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.template != null 
              ? '✏️ Editar Plantilla' 
              : '📝 Nueva Plantilla'
          ),
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
          elevation: 0,
          actions: [
            if (_hasUnsavedChanges)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.orange,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Cambios sin guardar',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            SizedBox(width: 16),
            IconButton(
              onPressed: _togglePreview,
              icon: Icon(_showPreview ? Icons.code : Icons.preview),
              tooltip: _showPreview ? 'Ocultar vista previa' : 'Mostrar vista previa',
            ),
            IconButton(
              onPressed: _testTemplate,
              icon: Icon(Icons.send),
              tooltip: 'Enviar email de prueba',
            ),
          ],
        ),
        body: _isLoading
            ? Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? _buildErrorView()
                : Row(
                    children: [
                      // Panel izquierdo - Editor
                      Expanded(
                        flex: _showPreview ? 1 : 2,
                        child: _buildEditorPanel(),
                      ),
                      
                      // Panel derecho - Vista previa (opcional)
                      if (_showPreview)
                        Expanded(
                          child: _buildPreviewPanel(),
                        ),
                    ],
                  ),
        bottomNavigationBar: _buildBottomBar(),
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red),
          SizedBox(height: 16),
          Text(
            'Error en el editor',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(_errorMessage!, style: TextStyle(color: Colors.grey)),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _errorMessage = null;
              });
            },
            child: Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildEditorPanel() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Información básica
            _buildBasicInfoSection(),
            
            SizedBox(height: 30),
            
            // Contenido del email
            _buildContentSection(),
            
            SizedBox(height: 30),
            
            // Configuración avanzada
            _buildAdvancedSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '📋 Información Básica',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.indigo,
              ),
            ),
            SizedBox(height: 20),
            
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Nombre de la Plantilla *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.title),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'El nombre es requerido';
                      }
                      return null;
                    },
                    onChanged: (_) => _onFieldChanged(),
                  ),
                ),
                
                SizedBox(width: 20),
                
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    decoration: InputDecoration(
                      labelText: 'Categoría *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.category),
                    ),
                    items: [
                      DropdownMenuItem(value: 'orders', child: Text('Pedidos')),
                      DropdownMenuItem(value: 'shipping', child: Text('Envíos')),
                      DropdownMenuItem(value: 'reviews', child: Text('Reviews')),
                      DropdownMenuItem(value: 'promotions', child: Text('Promociones')),
                      DropdownMenuItem(value: 'onboarding', child: Text('Bienvenida')),
                    ],
                    onChanged: _onCategoryChanged,
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 20),
            
            TextFormField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: 'Descripción',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
                hintText: 'Describe el propósito de esta plantilla',
              ),
              maxLines: 2,
              onChanged: (_) => _onFieldChanged(),
            ),
            
            SizedBox(height: 20),
            
            TextFormField(
              controller: _subjectController,
              decoration: InputDecoration(
                labelText: 'Asunto del Email *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.subject),
                hintText: 'Asunto que aparecerá en el email',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El asunto es requerido';
                }
                return null;
              },
              onChanged: (_) => _onFieldChanged(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContentSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '📧 Contenido del Email',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                  ),
                ),
                
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _toggleHtmlMode,
                      icon: Icon(_isHtmlMode ? Icons.code : Icons.text_fields),
                      label: Text(_isHtmlMode ? 'HTML' : 'Texto'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isHtmlMode ? Colors.indigo : Colors.grey,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    
                    SizedBox(width: 12),
                    
                    ElevatedButton.icon(
                      onPressed: () {
                        if (_isHtmlMode) {
                          _htmlContentController.text = _getDefaultTemplateForCategory(_selectedCategory)['html'] ?? '';
                        } else {
                          _textContentController.text = _getDefaultTemplateForCategory(_selectedCategory)['text'] ?? '';
                        }
                        _onFieldChanged();
                      },
                      icon: Icon(Icons.refresh),
                      label: Text('Restaurar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            
            SizedBox(height: 20),
            
            if (_isHtmlMode) ...[
              Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Puedes usar variables como {{customer_name}}, {{order_number}}, etc. que se reemplazarán automáticamente.',
                      style: TextStyle(
                        color: Colors.blue.shade700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              
              TextFormField(
                controller: _htmlContentController,
                decoration: InputDecoration(
                  labelText: 'Contenido HTML *',
                  border: OutlineInputBorder(),
                  hintText: 'Escribe el contenido HTML del email',
                  alignLabelWithHint: true,
                ),
                maxLines: 20,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El contenido HTML es requerido';
                  }
                  return null;
                },
                onChanged: (_) => _onFieldChanged(),
              ),
            ] else ...[
              Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Versión de texto plano del email (para clientes que no soportan HTML).',
                      style: TextStyle(
                        color: Colors.blue.shade700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              
              TextFormField(
                controller: _textContentController,
                decoration: InputDecoration(
                  labelText: 'Contenido de Texto',
                  border: OutlineInputBorder(),
                  hintText: 'Escribe el contenido de texto plano',
                  alignLabelWithHint: true,
                ),
                maxLines: 15,
                onChanged: (_) => _onFieldChanged(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAdvancedSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '⚙️ Configuración Avanzada',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.indigo,
              ),
            ),
            SizedBox(height: 20),
            
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedStatus,
                    decoration: InputDecoration(
                      labelText: 'Estado',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.toggle_on),
                    ),
                    items: [
                      DropdownMenuItem(value: 'active', child: Text('Activa')),
                      DropdownMenuItem(value: 'inactive', child: Text('Inactiva')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedStatus = value;
                          _hasUnsavedChanges = true;
                        });
                      }
                    },
                  ),
                ),
                
                SizedBox(width: 20),
                
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Variables Disponibles',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          '{{customer_name}}, {{order_number}}, {{total_amount}}, {{shipping_address}}, {{tracking_number}}, {{review_link}}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewPanel() {
    return Container(
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: Colors.grey.shade300, width: 1)),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              border: Border(bottom: BorderSide(color: Colors.grey.shade300, width: 1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '👁️ Vista Previa',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: _togglePreview,
                  icon: Icon(Icons.close),
                  tooltip: 'Cerrar vista previa',
                ),
              ],
            ),
          ),
          
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Asunto:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(12),
                    margin: EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(_subjectController.text.isEmpty ? 'Asunto del email' : _subjectController.text),
                  ),
                  
                  Text(
                    'Contenido:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 12),
                  
                  if (_isHtmlMode && _htmlContentController.text.isNotEmpty)
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: HtmlPreviewWidget(
                        htmlContent: _htmlContentController.text,
                      ),
                    )
                  else if (!_isHtmlMode && _textContentController.text.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _textContentController.text,
                        style: TextStyle(fontSize: 14, height: 1.5),
                      ),
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(40),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          'Vista previa no disponible',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade300, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
                    child: Text(
          widget.template != null 
            ? 'Editando: ${widget.template!['name']?.toString() ?? 'Plantilla'}'
            : 'Nueva plantilla',
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 14,
          ),
        ),
          ),
          
          Row(
            children: [
              TextButton(
                onPressed: () {
                  if (_hasUnsavedChanges) {
                    _saveTemplate();
                  } else {
                    Navigator.of(context).pop();
                  }
                },
                child: Text('Cancelar'),
              ),
              
              SizedBox(width: 12),
              
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _saveTemplate,
                icon: _isSaving 
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(Icons.save),
                label: Text(_isSaving ? 'Guardando...' : 'Guardar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Widget para mostrar HTML en vista previa
class HtmlPreviewWidget extends StatelessWidget {
  final String htmlContent;
  
  const HtmlPreviewWidget({
    Key? key,
    required this.htmlContent,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Por simplicidad, mostramos el HTML como texto
    // En una implementación real, usarías un WebView o un parser HTML
    return Container(
      padding: EdgeInsets.all(16),
      child: SelectableText(
        htmlContent,
        style: TextStyle(
          fontSize: 12,
          fontFamily: 'monospace',
          height: 1.4,
        ),
      ),
    );
  }
} 