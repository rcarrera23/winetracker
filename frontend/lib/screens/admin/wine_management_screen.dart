import 'package:flutter/material.dart';
import '../../models/wine.dart';
import '../../services/wine_service.dart';
import '../../widgets/app_header.dart';
import 'dart:async'; // Importar para Timer

class WineManagementScreen extends StatefulWidget {
  const WineManagementScreen({super.key});

  @override
  State<WineManagementScreen> createState() => _WineManagementScreenState();
}

class _WineManagementScreenState extends State<WineManagementScreen> {
  List<Wine> _wines = [];
  List<Map<String, dynamic>> _categories = [];
  bool _isLoading = true;
  String? _errorMessage;
  String? _selectedCategory;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  
  // Variables de paginación
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalWines = 0;
  int _winesPerPage = 20;
  bool _hasMorePages = true;
  
  // Variables de búsqueda
  bool _isSearching = false;
  List<Wine> _searchResults = [];
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    print('🍷 WineManagementScreen.initState - Iniciando pantalla de gestión de vinos');
    _loadData();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData({bool refresh = false}) async {
    print('🍷 WineManagementScreen._loadData - Iniciando carga de datos');
    
    if (refresh) {
      _currentPage = 1;
      _searchResults.clear();
      _isSearching = false;
    }
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      print('🍷 WineManagementScreen._loadData - Llamando a WineService.getWines');
      final winesResult = await WineService.getWines(
        page: _currentPage,
        limit: _winesPerPage,
      );
      
      print('🍷 WineManagementScreen._loadData - Resultado obtenido: ${winesResult != null}');
      print('🍷 WineManagementScreen._loadData - Tipo de resultado: ${winesResult.runtimeType}');
      print('🍷 WineManagementScreen._loadData - Claves disponibles: ${winesResult?.keys.toList() ?? 'null'}');
      print('🍷 WineManagementScreen._loadData - Wines: ${winesResult?['wines']?.runtimeType ?? 'null'}');
      print('🍷 WineManagementScreen._loadData - Total: ${winesResult?['total']}');
      
      print('🍷 WineManagementScreen._loadData - Obteniendo categorías...');
      final categories = await WineService.getCategories();
      print('🍷 WineManagementScreen._loadData - Categorías obtenidas: ${categories?.length ?? 0}');

      if (mounted) {
        setState(() {
          _isLoading = false;
          if (winesResult != null && winesResult['wines'] != null) {
            print('🍷 WineManagementScreen._loadData - Procesando vinos...');
            print('🍷 WineManagementScreen._loadData - Tipo de wines: ${winesResult['wines'].runtimeType}');
            print('🍷 WineManagementScreen._loadData - Cantidad de vinos: ${winesResult['wines'].length}');
            
            final wines = winesResult['wines'] as List<Wine>;
            print('🍷 WineManagementScreen._loadData - Cast exitoso a List<Wine>');
            
            final total = winesResult['total'] as int? ?? 0;
            final currentPage = winesResult['page'] as int? ?? 1;
            final limit = winesResult['limit'] as int? ?? 20;
            
            // Actualizar la lista de vinos
            _wines = wines;
            print('🍷 WineManagementScreen._loadData - Vinos asignados: ${_wines.length}');
            
            // Actualizar información de paginación con datos reales del backend
            _totalWines = total;
            _totalPages = (total / limit).ceil();
            _hasMorePages = currentPage < _totalPages;
            _currentPage = currentPage;
            
            print('🍷 WineManagementScreen._loadData - Paginación: Total=$total, Páginas=$_totalPages, Actual=$_currentPage, Más páginas=$_hasMorePages');
          } else {
            _wines = [];
            _hasMorePages = false;
            _totalWines = 0;
            _totalPages = 1;
            print('🍷 WineManagementScreen._loadData - Lista de vinos vacía');
          }
          if (categories != null) {
            _categories = categories;
            print('🍷 WineManagementScreen._loadData - Categorías asignadas: ${_categories.length}');
          } else {
            _categories = [];
            print('🍷 WineManagementScreen._loadData - Lista de categorías vacía');
          }
        });
        print('🍷 WineManagementScreen._loadData - Estado actualizado');
      }
    } catch (e) {
      print('🍷 WineManagementScreen._loadData - Error: $e');
      print('🍷 WineManagementScreen._loadData - Stack trace: ${StackTrace.current}');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Error al cargar los datos: $e';
        });
      }
    }
  }



  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    
    // Cancelar búsqueda anterior
    _searchDebounce?.cancel();
    
    if (query.isEmpty) {
      setState(() {
        _isSearching = false;
        _searchResults.clear();
      });
      _loadData(refresh: true);
      return;
    }
    
    // Debounce para evitar demasiadas búsquedas
    _searchDebounce = Timer(const Duration(milliseconds: 500), () async {
      await _performSearch(query);
    });
  }

  Future<void> _performSearch(String query) async {
    setState(() {
      _isSearching = true;
    });
    
    try {
      print('🔍 Realizando búsqueda de: "$query"');
      final searchResult = await WineService.getWines(
        searchQuery: query,
        page: 1,
        limit: 100, // Buscar en más resultados
      );
      
      if (mounted) {
        setState(() {
          if (searchResult != null && searchResult['wines'] != null) {
            final wines = searchResult['wines'] as List<Wine>;
            _searchResults = wines;
            print('🔍 Resultados de búsqueda: ${_searchResults.length}');
          } else {
            _searchResults = [];
            print('🔍 No se encontraron resultados');
          }
          _isSearching = false;
        });
        print('🔍 Estado actualizado - _isSearching: $_isSearching, resultados: ${_searchResults.length}');
      }
    } catch (e) {
      print('🔍 Error en búsqueda: $e');
      print('🔍 Stack trace: ${StackTrace.current}');
      if (mounted) {
        setState(() {
          _isSearching = false;
          _errorMessage = 'Error en la búsqueda: $e';
        });
      }
    }
  }

  Future<void> _createWine() async {
    final result = await _showWineForm();
    if (result == true) {
      _loadData();
    }
  }

  Future<void> _editWine(Wine wine) async {
    final result = await _showWineForm(wine: wine);
    if (result == true) {
      _loadData();
    }
  }

  Future<void> _deleteWine(String wineId) async {
    try {
      final result = await WineService.deleteWine(wineId);
      if (result != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Vino eliminado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        _loadData();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al eliminar el vino'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<bool?> _showWineForm({Wine? wine}) async {
    final isEditing = wine != null;
    final nameController = TextEditingController(text: wine?.name ?? '');
    final descriptionController = TextEditingController(text: wine?.description ?? '');
    final priceController = TextEditingController(text: wine?.price?.toString() ?? '');
    final stockController = TextEditingController(text: wine?.stockQuantity?.toString() ?? '');
    final vintageController = TextEditingController(text: wine?.year?.toString() ?? '');
    final countryController = TextEditingController(text: wine?.country ?? '');
    final regionController = TextEditingController(text: wine?.region ?? '');
    final wineryController = TextEditingController(text: wine?.winery ?? '');
    final grapeVarietyController = TextEditingController(text: wine?.variety ?? '');
    final alcoholContentController = TextEditingController(text: wine?.alcoholContent?.toString() ?? '');
    
    // Cargar categorías si no están cargadas
    if (_categories.isEmpty) {
      final categories = await WineService.getCategories();
      if (categories != null) {
        setState(() {
          _categories = categories;
        });
      }
    }

    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'Editar Vino' : 'Crear Nuevo Vino'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre *',
                  hintText: 'Nombre del vino',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  hintText: 'Descripción del vino',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(
                  labelText: 'Precio *',
                  hintText: '0.00',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: stockController,
                decoration: const InputDecoration(
                  labelText: 'Stock *',
                  hintText: '0',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: vintageController,
                decoration: const InputDecoration(
                  labelText: 'Añada',
                  hintText: '2020',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: countryController,
                decoration: const InputDecoration(
                  labelText: 'País',
                  hintText: 'Argentina',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: regionController,
                decoration: const InputDecoration(
                  labelText: 'Región',
                  hintText: 'Mendoza',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: wineryController,
                decoration: const InputDecoration(
                  labelText: 'Bodega',
                  hintText: 'Bodega Catena',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: grapeVarietyController,
                decoration: const InputDecoration(
                  labelText: 'Variedad de Uva',
                  hintText: 'Cabernet Sauvignon',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: alcoholContentController,
                decoration: const InputDecoration(
                  labelText: 'Contenido de Alcohol (%)',
                  hintText: '13.5',
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              // Validar campos requeridos
              if (nameController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('El nombre es obligatorio'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              if (priceController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('El precio es obligatorio'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              try {
                final wineData = {
                  'name': nameController.text.trim(),
                  'description': descriptionController.text.trim().isEmpty ? null : descriptionController.text.trim(),
                  'price': double.tryParse(priceController.text) ?? 0.0,
                  'stock_quantity': stockController.text.trim().isEmpty ? 0 : int.tryParse(stockController.text) ?? 0,
                  'vintage': vintageController.text.trim().isEmpty ? null : int.tryParse(vintageController.text),
                  'country': countryController.text.trim().isEmpty ? null : countryController.text.trim(),
                  'region': regionController.text.trim().isEmpty ? null : regionController.text.trim(),
                  'winery': wineryController.text.trim().isEmpty ? null : wineryController.text.trim(),
                  'grape_variety': grapeVarietyController.text.trim().isEmpty ? null : grapeVarietyController.text.trim(),
                  'alcohol_content': alcoholContentController.text.trim().isEmpty ? null : double.tryParse(alcoholContentController.text),
                  // Por ahora, usar una categoría por defecto si no hay categorías disponibles
                  'category_id': _categories.isNotEmpty ? _categories.first['id'] : null,
                };

                // Remover campos null
                wineData.removeWhere((key, value) => value == null);

                print('🍷 WineManagementScreen - Datos del vino: $wineData');

                Map<String, dynamic>? result;
                if (isEditing) {
                  result = await WineService.updateWine(wine!.id, wineData);
                } else {
                  result = await WineService.createWine(wineData);
                }

                if (result != null) {
                  Navigator.of(context).pop(true);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isEditing ? 'Vino actualizado exitosamente' : 'Vino creado exitosamente'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isEditing ? 'Error al actualizar el vino' : 'Error al crear el vino'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              } catch (e) {
                print('🍷 WineManagementScreen - Error: $e');
                print('🍷 WineManagementScreen - Stack trace: ${StackTrace.current}');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: Text(isEditing ? 'Actualizar' : 'Crear'),
          ),
        ],
      ),
    );
  }

  List<Wine> get _filteredWines {
    List<Wine> filtered = _wines;

    // Aplicar filtro de categoría
    if (_selectedCategory != null) {
      filtered = filtered.where((wine) => wine.category == _selectedCategory).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppHeader(
        title: 'Gestión de Vinos',
        showCart: false,
        showNavigationIcons: false,
      ),
      body: Column(
        children: [
          _buildFilters(),
          Expanded(
            child: _buildWinesList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createWine,
        backgroundColor: Colors.red,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              labelText: 'Buscar vinos',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _isSearching 
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: Padding(
                      padding: EdgeInsets.all(8.0),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                          _isSearching = false;
                          _searchResults.clear();
                        });
                        _loadData(refresh: true);
                      },
                    )
                  : null,
              border: const OutlineInputBorder(),
            ),
            onChanged: (value) {
              _onSearchChanged(value);
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Filtrar por categoría',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem<String>(
                      value: null,
                      child: Text('Todas las categorías'),
                    ),
                    ..._categories.map((category) => DropdownMenuItem<String>(
                      value: category['name'],
                      child: Text(category['name']),
                    )),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedCategory = value;
                    });
                  },
                ),
              ),
              const SizedBox(width: 16),
              IconButton(
                onPressed: _loadData,
                icon: const Icon(Icons.refresh),
                tooltip: 'Actualizar',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWinesList() {
    if (_isLoading && _currentPage == 1) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _loadData(refresh: true),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    // Determinar qué lista mostrar
    final winesToShow = _searchQuery.isNotEmpty ? _searchResults : _filteredWines;
    final isEmpty = winesToShow.isEmpty;
    
    print('🔍 _buildWinesList - _searchQuery: "$_searchQuery", _isSearching: $_isSearching');
    print('🔍 _buildWinesList - _searchResults: ${_searchResults.length}, _filteredWines: ${_filteredWines.length}');
    print('🔍 _buildWinesList - winesToShow: ${winesToShow.length}');

    if (isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isSearching ? Icons.search_off : Icons.wine_bar_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isNotEmpty 
                ? 'No se encontraron vinos que coincidan con "$_searchQuery"'
                : 'No se encontraron vinos',
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            if (_searchQuery.isNotEmpty) ...[
              const SizedBox(height: 16),
                             ElevatedButton(
                 onPressed: () {
                   _searchController.clear();
                   setState(() {
                     _isSearching = false;
                     _searchResults.clear();
                     _searchQuery = '';
                   });
                   _loadData(refresh: true);
                 },
                 child: const Text('Limpiar búsqueda'),
               ),
            ],
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: winesToShow.length,
            itemBuilder: (context, index) {
              final wine = winesToShow[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: ListTile(
                  title: Text(
                    wine.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(wine.description ?? 'Sin descripción'),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text('Precio: \$${wine.price.toStringAsFixed(2)}'),
                          const SizedBox(width: 16),
                          Text('Stock: ${wine.stockQuantity}'),
                        ],
                      ),
                      Text('Categoría: ${wine.category ?? 'Sin categoría'}'),
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'edit':
                          _editWine(wine);
                          break;
                        case 'delete':
                          _deleteWine(wine.id);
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
            },
          ),
        ),
        
        // Controles de paginación (solo mostrar si no está buscando y hay múltiples páginas)
        if (_searchQuery.isEmpty && !_isLoading && _totalPages > 1) ...[
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 80, 16), // Añadir padding derecho para evitar el FAB
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(top: BorderSide(color: Colors.grey[300]!)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Mostrando ${_wines.length} de $_totalWines vinos',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.red.shade100,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Página $_currentPage de $_totalPages',
                        style: TextStyle(
                          color: Colors.red.shade800,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _currentPage > 1 
                        ? () {
                          setState(() {
                            _currentPage--;
                          });
                          _loadData();
                        }
                        : null,
                      icon: const Icon(Icons.chevron_left, size: 16),
                      label: const Text('Anterior', style: TextStyle(fontSize: 12)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[300],
                        foregroundColor: Colors.black87,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        minimumSize: const Size(100, 32),
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed: _hasMorePages 
                        ? () {
                          setState(() {
                            _currentPage++;
                          });
                          _loadData();
                        }
                        : null,
                      icon: const Icon(Icons.chevron_right, size: 16),
                      label: const Text('Siguiente', style: TextStyle(fontSize: 12)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        minimumSize: const Size(100, 32),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        
        // Indicador de carga para paginación
        if (_isLoading && _currentPage > 1)
          Container(
            padding: const EdgeInsets.all(16),
            child: const Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 16),
                  Text('Cargando más vinos...'),
                ],
              ),
            ),
          ),
      ],
    );
  }
} 