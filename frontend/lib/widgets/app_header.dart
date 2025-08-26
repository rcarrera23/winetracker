import 'package:flutter/material.dart';

class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? additionalActions;
  final bool showCart;
  final bool showNavigationIcons;

  const AppHeader({
    super.key,
    required this.title,
    this.additionalActions,
    this.showCart = true,
    this.showNavigationIcons = true,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      backgroundColor: const Color(0xFF8B0000),
      foregroundColor: Colors.white,
      elevation: 0,
      actions: [
        // Carrito
        if (showCart)
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () => Navigator.of(context).pushNamed('/cart'),
            tooltip: 'Ver Carrito',
          ),
        
        // Iconos de navegación
        if (showNavigationIcons) ...[
          // Catálogo
          IconButton(
            icon: const Icon(Icons.wine_bar),
            onPressed: () => Navigator.of(context).pushNamed('/wines'),
            tooltip: 'Explorar Catálogo',
          ),
          
          // Dashboard
          IconButton(
            icon: const Icon(Icons.dashboard),
            onPressed: () => Navigator.of(context).pushNamed('/dashboard'),
            tooltip: 'Dashboard',
          ),
          
          // Mis Pedidos
          IconButton(
            icon: const Icon(Icons.shopping_bag),
            onPressed: () => Navigator.of(context).pushNamed('/orders'),
            tooltip: 'Mis Pedidos',
          ),
          
          // Chat
          IconButton(
            icon: const Icon(Icons.chat),
            onPressed: () => Navigator.of(context).pushNamed('/chat'),
            tooltip: 'Chat',
          ),
          
          // Perfil
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.of(context).pushNamed('/profile'),
            tooltip: 'Perfil',
          ),
        ],
        
        // Acciones adicionales
        ...?additionalActions,
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
} 