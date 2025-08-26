import 'package:flutter/material.dart';
import '../models/wine.dart';
import '../services/wine_service.dart';
import '../services/cart_service.dart';
import '../widgets/app_header.dart';

class WinesScreen extends StatefulWidget {
  const WinesScreen({super.key});

  @override
  State<WinesScreen> createState() => _WinesScreenState();
}

class _WinesScreenState extends State<WinesScreen> {
  final WineService _wineService = WineService();
  final CartService _cartService = CartService();
  
  List<Wine> _wines = [];
  bool _isLoading = false;
  String? _errorMessage;
  int _currentPage = 1;
  bool _hasMorePages = true;
  Map<String, int> _quantities = {}; // Cantidades por vino

  @override
  void initState() {
    super.initState();
    _loadWines();
  }

  Future<void> _loadWines() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final winesResult = await WineService.getWines();

      if (mounted) {
        setState(() {
          _isLoading = false;
          if (winesResult != null) {
            final wines = winesResult['wines'] as List<Wine>;
            print('🍷 WinesScreen._loadWines - Vinos obtenidos: ${wines.length}');
            _wines = wines;
            print('🍷 WinesScreen._loadWines - Estado actualizado. Total vinos: ${_wines.length}');
            _hasMorePages = wines.length == 20; // Asumiendo 20 items por página
          } else {
            _wines = [];
            _hasMorePages = false;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error al cargar los vinos: $e';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _addToCart(Wine wine) async {
    final quantity = _quantities[wine.id] ?? 1;
    
    try {
      final success = await _cartService.addToCart(
        wineId: wine.id,
        quantity: quantity,
      );

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$quantity ${quantity == 1 ? 'unidad' : 'unidades'} de ${wine.name} agregado${quantity == 1 ? '' : 's'} al carrito'),
              backgroundColor: Colors.green,
            ),
          );
          // Resetear la cantidad después de agregar
          setState(() {
            _quantities[wine.id] = 1;
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error al agregar al carrito'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _navigateToWineDetail(Wine wine) {
    print('🍷 WinesScreen._navigateToWineDetail - Navegando a PDP');
    print('🍷 WinesScreen._navigateToWineDetail - Wine ID: ${wine.id}');
    print('🍷 WinesScreen._navigateToWineDetail - Wine Name: ${wine.name}');
    
    Navigator.of(context).pushNamed(
      '/wine-detail',
      arguments: {
        'wineId': wine.id,
        'wineName': wine.name,
      },
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red,
          ),
          const SizedBox(height: 16),
          Text(
            _errorMessage ?? 'Error desconocido',
            style: const TextStyle(fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => _loadWines(),
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildWinesList() {
    return RefreshIndicator(
      onRefresh: () => _loadWines(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _wines.length + (_hasMorePages ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _wines.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            );
          }

          final wine = _wines[index];
          return _buildWineCard(wine);
        },
      ),
    );
  }

  Widget _buildWineCard(Wine wine) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: GestureDetector(
        onTap: () {
          print('🍷 WinesScreen._buildWineCard - Tap detectado en vino: ${wine.name}');
          _navigateToWineDetail(wine);
        },
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade200),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Imagen del vino
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.wine_bar,
                    size: 40,
                    color: Colors.red.shade300,
                  ),
                ),
                const SizedBox(width: 16),
                
                // Información del vino
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              wine.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: Colors.grey[400],
                          ),
                        ],
                      ),
                      if (wine.description != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          wine.description!,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            '\$${wine.price.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.red.shade700,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'Stock: ${wine.stockQuantity}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Botón agregar
                const SizedBox(width: 16),
                if (wine.stockQuantity > 0) ...[
                  // Selector de cantidad
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: (_quantities[wine.id] ?? 1) > 1
                              ? () => setState(() => _quantities[wine.id] = (_quantities[wine.id] ?? 1) - 1)
                              : null,
                          icon: const Icon(Icons.remove),
                          iconSize: 16,
                          padding: const EdgeInsets.all(4),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            '${_quantities[wine.id] ?? 1}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: (_quantities[wine.id] ?? 1) < wine.stockQuantity
                              ? () => setState(() => _quantities[wine.id] = (_quantities[wine.id] ?? 1) + 1)
                              : null,
                          icon: const Icon(Icons.add),
                          iconSize: 16,
                          padding: const EdgeInsets.all(4),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () => _addToCart(wine),
                    icon: const Icon(Icons.add_shopping_cart),
                    label: const Text('Agregar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppHeader(
        title: 'Catálogo de Vinos',
        showCart: true,
        showNavigationIcons: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _buildErrorWidget()
              : _buildWinesList(),
    );
  }
} 