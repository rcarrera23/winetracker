import 'package:flutter/material.dart';
import '../models/wine.dart';
import '../models/review.dart';
import '../services/wine_service.dart';
import '../services/cart_service.dart';
import '../services/review_service.dart';
import '../widgets/app_header.dart';

class WineDetailScreen extends StatefulWidget {
  final String wineId;
  final String wineName;

  const WineDetailScreen({
    super.key,
    required this.wineId,
    required this.wineName,
  });

  @override
  State<WineDetailScreen> createState() => _WineDetailScreenState();
}

class _WineDetailScreenState extends State<WineDetailScreen>
    with TickerProviderStateMixin {
  final CartService _cartService = CartService();
  // Ya no necesitamos instancia, ReviewService ahora es estático

  Wine? _wine;
  List<Review> _reviews = [];
  bool _isLoading = true;
  bool _isAddingToCart = false;
  String? _errorMessage;
  late TabController _tabController;
  int _selectedQuantity = 1; // Agregado selector de cantidad

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadWineDetails();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadWineDetails() async {
    try {
      final wine = await WineService.getWineById(widget.wineId);
      final reviewsResult = await ReviewService.getWineReviews(widget.wineId);
      final reviews = reviewsResult?['reviews'] ?? <Review>[];

      if (mounted) {
        setState(() {
          _wine = wine;
          _reviews = reviews;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error al cargar los detalles del vino: $e';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _addToCart() async {
    if (_wine == null) return;

    setState(() {
      _isAddingToCart = true;
    });

    try {
      final success = await _cartService.addToCart(
        wineId: _wine!.id,
        quantity: _selectedQuantity, // Usar la cantidad seleccionada
      );

      if (mounted) {
        setState(() {
          _isAddingToCart = false;
        });

        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${_selectedQuantity} ${_selectedQuantity == 1 ? 'unidad' : 'unidades'} de ${_wine!.name} agregado${_selectedQuantity == 1 ? '' : 's'} al carrito'),
              backgroundColor: Colors.green,
            ),
          );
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
        setState(() {
          _isAddingToCart = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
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
            onPressed: _loadWineDetails,
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildWineDetail() {
    if (_wine == null) return _buildErrorWidget();

    return Column(
      children: [
        // Imagen del vino
        Container(
          height: 300,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.red.shade100,
                Colors.red.shade50,
              ],
            ),
          ),
          child: Center(
            child: Icon(
              Icons.wine_bar,
              size: 120,
              color: Colors.red.shade300,
            ),
          ),
        ),

        // Información del vino
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _wine!.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    '\$${_wine!.price.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_wine!.winery != null) ...[
                Text(
                  _wine!.winery!,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
              ],
              if (_wine!.description != null) ...[
                Text(
                  _wine!.description!,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 16),
              ],
              // Indicador de stock
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _wine!.stockQuantity > 0 
                      ? Colors.green.shade100 
                      : Colors.red.shade100,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  _wine!.stockQuantity > 0 
                      ? '${_wine!.stockQuantity} unidades disponibles'
                      : 'Sin stock',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: _wine!.stockQuantity > 0 
                        ? Colors.green.shade700 
                        : Colors.red.shade700,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Tabs
        Container(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Colors.grey.shade300),
            ),
          ),
          child: TabBar(
            controller: _tabController,
            labelColor: Colors.red,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.red,
            tabs: const [
              Tab(text: 'Detalles'),
              Tab(text: 'Reseñas'),
              Tab(text: 'Información'),
            ],
          ),
        ),

        // Contenido de los tabs
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildDetailsTab(),
              _buildReviewsTab(),
              _buildInfoTab(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailsTab() {
    if (_wine == null) return const SizedBox();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailItem('Precio', '\$${_wine!.price.toStringAsFixed(2)}'),
          _buildDetailItem('Stock', '${_wine!.stockQuantity} unidades'),
          if (_wine!.category != null)
            _buildDetailItem('Categoría', _wine!.category!),
          if (_wine!.variety != null)
            _buildDetailItem('Variedad', _wine!.variety!),
          if (_wine!.region != null)
            _buildDetailItem('Región', _wine!.region!),
          if (_wine!.year != null)
            _buildDetailItem('Año', _wine!.year.toString()),
          if (_wine!.winery != null)
            _buildDetailItem('Bodega', _wine!.winery!),
          if (_wine!.alcoholContent != null)
            _buildDetailItem('Alcohol', '${_wine!.alcoholContent}%'),
          if (_wine!.rating != null)
            _buildDetailItem('Rating', '${_wine!.rating}/5'),
        ],
      ),
    );
  }

  Widget _buildReviewsTab() {
    return _reviews.isEmpty
        ? const Center(
            child: Text(
              'No hay reseñas disponibles',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _reviews.length,
            itemBuilder: (context, index) {
              final review = _reviews[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              review.userName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Row(
                            children: List.generate(5, (index) {
                              return Icon(
                                index < review.rating
                                    ? Icons.star
                                    : Icons.star_border,
                                color: Colors.amber,
                                size: 16,
                              );
                            }),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(review.comment),
                      const SizedBox(height: 8),
                      Text(
                        _formatDate(review.createdAt),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
  }

  Widget _buildInfoTab() {
    if (_wine == null) return const SizedBox();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_wine!.sku != null)
            _buildDetailItem('SKU', _wine!.sku!),
          if (_wine!.barcode != null)
            _buildDetailItem('Código de Barras', _wine!.barcode!),
          _buildDetailItem('ID del Producto', _wine!.id),
          _buildDetailItem('Creado', _formatDate(_wine!.createdAt)),
          _buildDetailItem('Actualizado', _formatDate(_wine!.updatedAt)),
        ],
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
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
                  onPressed: _selectedQuantity > 1
                      ? () => setState(() => _selectedQuantity--)
                      : null,
                  icon: const Icon(Icons.remove),
                  iconSize: 20,
                  padding: const EdgeInsets.all(8),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    '$_selectedQuantity',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _selectedQuantity < (_wine?.stockQuantity ?? 99)
                      ? () => setState(() => _selectedQuantity++)
                      : null,
                  icon: const Icon(Icons.add),
                  iconSize: 20,
                  padding: const EdgeInsets.all(8),
                ),
              ],
            ),
          ),
          
          const SizedBox(width: 16),
          
          // Botón agregar al carrito
          Expanded(
            child: ElevatedButton(
              onPressed: _isAddingToCart ? null : _addToCart,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isAddingToCart
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      'Agregar $_selectedQuantity al Carrito',
                      style: const TextStyle(fontSize: 16),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppHeader(
        title: 'Detalles del Vino',
        showCart: true,
        showNavigationIcons: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _buildErrorWidget()
              : _wine == null
                  ? _buildErrorWidget()
                  : _buildWineDetail(),
      bottomNavigationBar: _wine != null ? _buildBottomBar() : null,
    );
  }
} 