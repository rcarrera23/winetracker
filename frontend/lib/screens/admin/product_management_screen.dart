import 'package:flutter/material.dart';
import '../../services/product_management_service.dart';
import '../../services/import_export_service.dart';

class ProductManagementScreen extends StatefulWidget {
  const ProductManagementScreen({Key? key}) : super(key: key);

  @override
  State<ProductManagementScreen> createState() => _ProductManagementScreenState();
}

class _ProductManagementScreenState extends State<ProductManagementScreen> {
  List<Map<String, dynamic>> _products = [];
  List<String> _categories = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  
  // Paginación
  int _currentPage = 1;
  int _totalProducts = 0;
  int _productsPerPage = 20;
  bool _hasMoreProducts = true;

  @override
  void initState() {
    super.initState();
    print('🏭 ProductManagementScreen.initState - Iniciando');
    _loadData();
  }

  Future<void> _loadData({bool resetPage = true}) async {
    print('🏭 ProductManagementScreen._loadData - Cargando datos');
    
    if (resetPage) {
      _currentPage = 1;
      _hasMoreProducts = true;
    }
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Cargar categorías
      print('🏭 ProductManagementScreen._loadData - Cargando categorías');
      final categories = await ProductManagementService.getCategories();
      print('🏭 ProductManagementScreen._loadData - Categorías cargadas: ${categories.length}');

      // Cargar productos con paginación
      print('🏭 ProductManagementScreen._loadData - Cargando productos página $_currentPage');
      final productsResult = await ProductManagementService.getProducts(
        page: _currentPage,
        limit: _productsPerPage,
      );
      print('🏭 ProductManagementScreen._loadData - Productos cargados: ${productsResult['wines']?.length ?? 0}');

      setState(() {
        _categories = categories;
        if (resetPage) {
          _products = List<Map<String, dynamic>>.from(productsResult['wines'] ?? []);
        } else {
          _products.addAll(List<Map<String, dynamic>>.from(productsResult['wines'] ?? []));
        }
        _totalProducts = productsResult['total'] ?? 0;
        _hasMoreProducts = _products.length < _totalProducts;
        _isLoading = false;
      });

      print('🏭 ProductManagementScreen._loadData - Datos cargados exitosamente. Total: $_totalProducts, Mostrados: ${_products.length}');
    } catch (e) {
      print('🏭 ProductManagementScreen._loadData - Error: $e');
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error cargando datos: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    print('🏭 ProductManagementScreen.build - Construyendo UI');
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Productos'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _buildErrorWidget()
              : _buildContent(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Implementar creación de producto
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Función de crear producto próximamente')),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            _errorMessage!,
            style: const TextStyle(fontSize: 16, color: Colors.red),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadData,
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      children: [
        // Header con estadísticas y botones de import/export
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.grey[100],
          child: Column(
            children: [
              // Estadísticas
                                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildStatCard('Total Productos', _totalProducts.toString(), Icons.inventory),
                              _buildStatCard('Mostrados', _products.length.toString(), Icons.visibility),
                              _buildStatCard('Categorías', _categories.length.toString(), Icons.category),
                            ],
                          ),
              const SizedBox(height: 16),
              // Botones de import/export
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: _importProducts,
                    icon: const Icon(Icons.file_upload, color: Colors.white),
                    label: const Text('Importar', style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _exportProducts,
                    icon: const Icon(Icons.file_download, color: Colors.white),
                    label: const Text('Exportar', style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        
                            // Lista de productos
                    Expanded(
                      child: _products.isEmpty
                          ? _buildEmptyState()
                          : Column(
                              children: [
                                // Lista de productos
                                Expanded(
                                  child: ListView.builder(
                                    itemCount: _products.length,
                                    itemBuilder: (context, index) {
                                      final product = _products[index];
                                      return _buildProductCard(product);
                                    },
                                  ),
                                ),
                                
                                // Información de paginación y botón "Cargar más"
                                if (_hasMoreProducts || _products.isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.grey[50],
                                      border: Border(
                                        top: BorderSide(color: Colors.grey[300]!),
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        // Información de paginación
                                        Text(
                                          'Mostrando ${_products.length} de $_totalProducts productos',
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        
                                        // Botón "Cargar más"
                                        if (_hasMoreProducts)
                                          ElevatedButton.icon(
                                            onPressed: _isLoadingMore ? null : _loadMoreProducts,
                                            icon: _isLoadingMore
                                                ? const SizedBox(
                                                    width: 16,
                                                    height: 16,
                                                    child: CircularProgressIndicator(strokeWidth: 2),
                                                  )
                                                : const Icon(Icons.expand_more),
                                            label: Text(_isLoadingMore ? 'Cargando...' : 'Cargar más productos'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.blue,
                                              foregroundColor: Colors.white,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                    ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: Colors.red),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(title, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No hay productos disponibles',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Haz clic en el botón + para agregar el primer producto',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.red[100],
          child: Text(
            (product['name'] as String?)?.substring(0, 1).toUpperCase() ?? '?',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          product['name'] ?? 'Sin nombre',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(product['description'] ?? 'Sin descripción'),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.attach_money, size: 16, color: Colors.green),
                Text('${product['price'] ?? 0}'),
                const SizedBox(width: 16),
                Icon(Icons.inventory, size: 16, color: Colors.orange),
                Text('Stock: ${product['stock_quantity'] ?? 0}'),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'edit':
                // TODO: Implementar edición
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Función de editar próximamente')),
                );
                break;
              case 'delete':
                // TODO: Implementar eliminación
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Función de eliminar próximamente')),
                );
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit),
                  SizedBox(width: 8),
                  Text('Editar'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Eliminar', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Importar productos desde archivo
  Future<void> _importProducts() async {
    try {
      print('🏭 ProductManagementScreen._importProducts - Iniciando importación');
      
      // Mostrar diálogo de selección de tipo
      final importType = await ImportExportService.showImportTypeDialog(context);
      if (importType == null) return;

      // Mostrar indicador de carga
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      // Importar según el tipo seleccionado
      Map<String, dynamic> result;
      if (importType == 'csv') {
        result = await ImportExportService.importFromCSV();
      } else {
        result = await ImportExportService.importFromJSON();
      }

      // Cerrar indicador de carga
      Navigator.of(context).pop();

      if (result['success'] == true) {
        final data = result['data'] as Map<String, dynamic>;
        final totalProducts = data['total'] ?? 0;
        final successfulProducts = data['successful'] ?? 0;
        final errorCount = data['errors'] ?? 0;
        
        // Mostrar diálogo de confirmación
        final shouldRefresh = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Importación completada'),
            content: Text('Se procesaron $totalProducts productos:\n'
                '✅ $successfulProducts exitosos\n'
                '❌ $errorCount con errores\n\n'
                '¿Quieres refrescar la lista de productos?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('No'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Sí'),
              ),
            ],
          ),
        );

        if (shouldRefresh == true) {
          // Recargar datos desde el backend
          await _loadData(resetPage: true);
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lista de productos actualizada'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Importación completada: $successfulProducts exitosos, $errorCount errores'),
              backgroundColor: Colors.blue,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Error en la importación'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('🏭 ProductManagementScreen._importProducts - Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error en importación: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// Cargar más productos (paginación)
  Future<void> _loadMoreProducts() async {
    if (_isLoadingMore || !_hasMoreProducts) return;
    
    print('🏭 ProductManagementScreen._loadMoreProducts - Cargando página ${_currentPage + 1}');
    
    setState(() {
      _isLoadingMore = true;
    });
    
    try {
      _currentPage++;
      await _loadData(resetPage: false);
    } catch (e) {
      print('🏭 ProductManagementScreen._loadMoreProducts - Error: $e');
      _currentPage--; // Revertir en caso de error
    } finally {
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  /// Exportar productos a archivo
  Future<void> _exportProducts() async {
    try {
      print('🏭 ProductManagementScreen._exportProducts - Iniciando exportación');
      
      if (_products.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No hay productos para exportar'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      // Mostrar diálogo de selección de formato
      final exportType = await ImportExportService.showExportTypeDialog(context);
      if (exportType == null) return;

      // Mostrar indicador de carga
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      // Exportar según el formato seleccionado
      bool success;
      if (exportType == 'csv') {
        success = await ImportExportService.exportToCSV(_products);
      } else {
        success = await ImportExportService.exportToJSON(_products);
      }

      // Cerrar indicador de carga
      Navigator.of(context).pop();

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Se exportaron ${_products.length} productos exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al exportar los productos'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('🏭 ProductManagementScreen._exportProducts - Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error en exportación: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
} 