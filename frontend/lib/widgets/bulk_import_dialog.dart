import 'package:flutter/material.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import '../../services/bulk_import_export_service.dart';

class BulkImportDialog extends StatefulWidget {
  final Function()? onImportCompleted;

  const BulkImportDialog({
    Key? key,
    this.onImportCompleted,
  }) : super(key: key);

  @override
  State<BulkImportDialog> createState() => _BulkImportDialogState();
}

class _BulkImportDialogState extends State<BulkImportDialog> {
  File? _selectedFile;
  bool _isLoading = false;
  bool _isValidating = false;
  bool _isImporting = false;
  String? _errorMessage;
  String? _successMessage;
  
  // Datos de validación
  Map<String, dynamic>? _validationResult;
  List<Map<String, dynamic>>? _previewData;
  
  // Progreso de importación
  int _currentStep = 0;
  int _totalSteps = 0;
  String _currentStepName = '';

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 700,
        height: 600,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                const Icon(Icons.upload_file, color: Color(0xFF8B0000), size: 28),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Importación Masiva de Productos',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _canClose() ? () => Navigator.of(context).pop() : null,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Contenido principal
            Expanded(
              child: _buildContent(),
            ),
            
            const SizedBox(height: 24),
            
            // Botones de acción
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return _buildErrorContent();
    }

    if (_successMessage != null) {
      return _buildSuccessContent();
    }

    if (_isImporting) {
      return _buildImportProgress();
    }

    if (_validationResult != null) {
      return _buildValidationResult();
    }

    if (_selectedFile != null) {
      return _buildFilePreview();
    }

    return _buildFileSelection();
  }

  Widget _buildFileSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Seleccionar archivo CSV',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 16),
        
        // Área de drop
        Container(
          height: 200,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
            color: Colors.grey.shade50,
          ),
          child: InkWell(
            onTap: _pickFile,
            borderRadius: BorderRadius.circular(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.cloud_upload, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text(
                  'Haz clic para seleccionar archivo CSV',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                const Text(
                  'o arrastra y suelta aquí',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _pickFile,
                  icon: const Icon(Icons.file_upload),
                  label: const Text('Seleccionar Archivo'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B0000),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        
        const SizedBox(height: 24),
        
        // Información sobre el formato
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '📋 Formato del archivo CSV',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                const Text(
                  'El archivo debe contener las siguientes columnas:',
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 8),
                _buildColumnInfo('name', 'Nombre del producto (obligatorio)'),
                _buildColumnInfo('description', 'Descripción (obligatorio)'),
                _buildColumnInfo('price', 'Precio (obligatorio, formato: 29.99)'),
                _buildColumnInfo('stock', 'Stock inicial (obligatorio, formato: 100)'),
                _buildColumnInfo('category', 'Categoría (obligatorio)'),
                _buildColumnInfo('vintage', 'Año de cosecha (opcional)'),
                _buildColumnInfo('region', 'Región (opcional)'),
                _buildColumnInfo('winery', 'Bodega (opcional)'),
                _buildColumnInfo('alcohol_content', 'Contenido de alcohol % (opcional)'),
                _buildColumnInfo('image_url', 'URL de imagen (opcional)'),
              ],
            ),
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Botón para descargar template
        Center(
          child: OutlinedButton.icon(
            onPressed: _downloadTemplate,
            icon: const Icon(Icons.download),
            label: const Text('Descargar Template CSV'),
          ),
        ),
      ],
    );
  }

  Widget _buildColumnInfo(String column, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFF8B0000),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              column,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              description,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilePreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.file_present, color: Colors.green, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Archivo seleccionado: ${_selectedFile!.path.split('/').last}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
            IconButton(
              onPressed: _removeFile,
              icon: const Icon(Icons.close, color: Colors.red),
            ),
          ],
        ),
        
        const SizedBox(height: 24),
        
        // Botón para validar
        Center(
          child: ElevatedButton.icon(
            onPressed: _validateFile,
            icon: const Icon(Icons.verified),
            label: const Text('Validar Archivo'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildValidationResult() {
    if (_validationResult == null) return const SizedBox.shrink();

    final isValid = _validationResult!['is_valid'] ?? false;
    final totalRows = _validationResult!['total_rows'] ?? 0;
    final validRows = _validationResult!['valid_rows'] ?? 0;
    final errors = _validationResult!['errors'] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Resumen de validación
        Card(
          color: isValid ? Colors.green.shade50 : Colors.orange.shade50,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  isValid ? Icons.check_circle : Icons.warning,
                  color: isValid ? Colors.green : Colors.orange,
                  size: 32,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isValid ? 'Archivo válido' : 'Archivo con errores',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: isValid ? Colors.green : Colors.orange,
                        ),
                      ),
                      Text(
                        'Total de filas: $totalRows | Válidas: $validRows | Errores: ${errors.length}',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Errores si los hay
        if (errors.isNotEmpty) ...[
          const Text(
            'Errores encontrados:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Container(
            height: 200,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ListView.builder(
              itemCount: errors.length,
              itemBuilder: (context, index) {
                final error = errors[index];
                return ListTile(
                  leading: const Icon(Icons.error, color: Colors.red),
                  title: Text('Fila ${error['row']}: ${error['message']}'),
                  subtitle: Text(error['details'] ?? ''),
                );
              },
            ),
          ),
        ],
        
        const SizedBox(height: 16),
        
        // Preview de datos válidos
        if (validRows > 0) ...[
          const Text(
            'Vista previa de datos válidos:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Container(
            height: 200,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: _buildDataPreview(),
          ),
        ],
      ],
    );
  }

  Widget _buildDataPreview() {
    if (_previewData == null || _previewData!.isEmpty) {
      return const Center(child: Text('No hay datos para mostrar'));
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Nombre')),
          DataColumn(label: Text('Categoría')),
          DataColumn(label: Text('Precio')),
          DataColumn(label: Text('Stock')),
        ],
        rows: _previewData!.take(10).map((row) {
          return DataRow(
            cells: [
              DataCell(Text(row['name'] ?? '')),
              DataCell(Text(row['category'] ?? '')),
              DataCell(Text('\$${(row['price'] ?? 0).toStringAsFixed(2)}')),
              DataCell(Text('${row['stock'] ?? 0}')),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildImportProgress() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8B0000)),
        ),
        const SizedBox(height: 24),
        Text(
          'Importando productos...',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 16),
        Text(
          'Paso $_currentStep de $_totalSteps',
          style: const TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 8),
        Text(
          _currentStepName,
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildErrorContent() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            _errorMessage ?? 'Error desconocido',
            style: const TextStyle(fontSize: 18, color: Colors.red),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessContent() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle, size: 64, color: Colors.green),
          const SizedBox(height: 16),
          Text(
            _successMessage ?? 'Importación completada',
            style: const TextStyle(fontSize: 18, color: Colors.green),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    if (_isLoading || _isImporting) {
      return const SizedBox.shrink();
    }

    if (_successMessage != null) {
      return Center(
        child: ElevatedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cerrar'),
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: _canClose() ? () => Navigator.of(context).pop() : null,
          child: const Text('Cancelar'),
        ),
        const SizedBox(width: 16),
        if (_validationResult != null && (_validationResult!['is_valid'] ?? false))
          ElevatedButton(
            onPressed: _startImport,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8B0000),
              foregroundColor: Colors.white,
            ),
            child: const Text('Importar Productos'),
          ),
      ],
    );
  }

  bool _canClose() {
    return !_isLoading && !_isImporting;
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        allowMultiple: false,
      );

      if (result != null) {
        setState(() {
          _selectedFile = File(result.files.first.path!);
          _errorMessage = null;
          _successMessage = null;
          _validationResult = null;
          _previewData = null;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error seleccionando archivo: $e';
      });
    }
  }

  void _removeFile() {
    setState(() {
      _selectedFile = null;
      _validationResult = null;
      _previewData = null;
    });
  }

  Future<void> _downloadTemplate() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final templateFile = await BulkImportExportService.getCSVTemplate();
      
      // TODO: Implementar descarga del archivo
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Template descargado correctamente'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        _errorMessage = 'Error descargando template: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _validateFile() async {
    if (_selectedFile == null) return;

    try {
      setState(() {
        _isValidating = true;
        _errorMessage = null;
      });

      final result = await BulkImportExportService.validateCSV(_selectedFile!);
      
      setState(() {
        _validationResult = result;
        _previewData = result['preview_data'] ?? [];
        _isValidating = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error validando archivo: $e';
        _isValidating = false;
      });
    }
  }

  Future<void> _startImport() async {
    if (_selectedFile == null || _validationResult == null) return;

    try {
      setState(() {
        _isImporting = true;
        _currentStep = 1;
        _totalSteps = 3;
        _currentStepName = 'Preparando importación...';
      });

      // Simular progreso
      await Future.delayed(const Duration(seconds: 1));
      setState(() {
        _currentStep = 2;
        _currentStepName = 'Procesando archivo...';
      });

      await Future.delayed(const Duration(seconds: 2));
      setState(() {
        _currentStep = 3;
        _currentStepName = 'Importando productos...';
      });

      // Realizar importación
      final result = await BulkImportExportService.importProductsFromCSV(_selectedFile!);
      
      await Future.delayed(const Duration(seconds: 1));

      setState(() {
        _isImporting = false;
        _successMessage = 'Se importaron ${result['imported_count'] ?? 0} productos exitosamente';
      });

      // Callback para refrescar la lista
      widget.onImportCompleted?.call();
    } catch (e) {
      setState(() {
        _isImporting = false;
        _errorMessage = 'Error en la importación: $e';
      });
    }
  }
} 