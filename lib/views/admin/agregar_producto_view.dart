// lib/views/admin/agregar_producto_view.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../../viewmodels/gym_viewmodel.dart';

class AgregarProductoView extends StatefulWidget {
  final Map<String, dynamic>? productoParaEditar;
  
  const AgregarProductoView({
    Key? key, 
    this.productoParaEditar,
  }) : super(key: key);

  @override
  State<AgregarProductoView> createState() => _AgregarProductoViewState();
}

class _AgregarProductoViewState extends State<AgregarProductoView> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _precioController = TextEditingController();
  final _stockController = TextEditingController();
  final _categoriaController = TextEditingController();
  final _imagenUrlController = TextEditingController();
  final _descripcionController = TextEditingController();
  
  File? _selectedImage;
  bool _isLoading = false;
  bool _isEditing = false;
  String? _selectedCategoria;
  bool _isDarkMode = false;
  String? _imagenGuardadaPath; // Para guardar la ruta permanente
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final Color _primaryRed = const Color(0xFFBE123C);
  final Color _secondaryRed = const Color(0xFF9F1239);
  final Color _darkRed = const Color(0xFF881337);
  final Color _softRed = const Color(0xFFFFE4E6);
  final Color _darkBackground = const Color(0xFF0A0A0A);
  final Color _darkCardColor = const Color(0xFF1C1C1E);
  final Color _darkSurfaceColor = const Color(0xFF2C2C2E);

  final List<String> _categorias = [
    'Suplementos',
    'Accesorios',
    'Ropa',
    'Bebidas',
    'Equipamiento',
    'Otros'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.productoParaEditar != null) {
      _isEditing = true;
      _cargarDatosParaEditar();
    }
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _nombreController.dispose();
    _precioController.dispose();
    _stockController.dispose();
    _categoriaController.dispose();
    _imagenUrlController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  void _cargarDatosParaEditar() {
    final producto = widget.productoParaEditar!;
    _nombreController.text = producto['nombre']?.toString() ?? '';
    _precioController.text = producto['precio']?.toString() ?? '';
    _stockController.text = producto['stock']?.toString() ?? '';
    _categoriaController.text = producto['categoria']?.toString() ?? '';
    _selectedCategoria = producto['categoria']?.toString();
    _imagenUrlController.text = producto['imagenUrl']?.toString() ?? '';
    _descripcionController.text = producto['descripcion']?.toString() ?? '';
    _imagenGuardadaPath = producto['imagenUrl']?.toString();
    
    // Si es una ruta local y el archivo existe, cargarlo
    if (_imagenGuardadaPath != null && _imagenGuardadaPath!.isNotEmpty) {
      final tempFile = File(_imagenGuardadaPath!);
      if (tempFile.existsSync()) {
        _selectedImage = tempFile;
      }
    }
  }

  // Función para guardar la imagen permanentemente
  Future<String?> _guardarImagenPermanentemente(File imagenTemp) async {
    try {
      // Obtener el directorio de documentos de la app
      final directory = await getApplicationDocumentsDirectory();
      final imagesDir = Directory('${directory.path}/productos');
      
      // Crear el directorio si no existe
      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }
      
      // Generar nombre único para la imagen
      final extension = path.extension(imagenTemp.path);
      final fileName = '${DateTime.now().millisecondsSinceEpoch}$extension';
      final newPath = '${imagesDir.path}/$fileName';
      
      // Copiar la imagen al directorio permanente
      final newFile = await imagenTemp.copy(newPath);
      
      return newFile.path;
    } catch (e) {
      debugPrint('Error guardando imagen: $e');
      return null;
    }
  }

  Future<void> _seleccionarImagen() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
        _imagenUrlController.clear();
        _imagenGuardadaPath = null;
      });
    }
  }

  Future<void> _tomarFoto() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
        _imagenUrlController.clear();
        _imagenGuardadaPath = null;
      });
    }
  }

  Color _getTextPrimaryColor() => _isDarkMode ? const Color(0xFFFFFFFF) : const Color(0xFF111827);
  Color _getTextSecondaryColor() => _isDarkMode ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
  Color _getCardColor() => _isDarkMode ? _darkCardColor : Colors.white;
  Color _getBackgroundColor() => _isDarkMode ? _darkBackground : const Color(0xFFF8F9FA);
  Color _getSurfaceColor() => _isDarkMode ? _darkSurfaceColor : Colors.grey[50]!;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _getBackgroundColor(),
      appBar: _buildAppBar(),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeaderIcon(),
                const SizedBox(height: 24),
                _buildNombreField(),
                const SizedBox(height: 16),
                _buildCategoriaField(),
                const SizedBox(height: 16),
                _buildDescripcionField(),
                const SizedBox(height: 16),
                _buildPrecioField(),
                const SizedBox(height: 16),
                _buildStockField(),
                const SizedBox(height: 16),
                _buildSeccionImagen(),
                const SizedBox(height: 24),
                _buildPreviewImagen(),
                const SizedBox(height: 24),
                _buildBotones(),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        _isEditing ? 'Editar Producto' : 'Agregar Producto',
        style: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w800,
          fontSize: 18,
          letterSpacing: -0.5,
        ),
      ),
      backgroundColor: _primaryRed,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 16),
          child: IconButton(
            icon: Icon(
              _isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() {
                _isDarkMode = !_isDarkMode;
              });
            },
          ),
        ),
      ],
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_primaryRed, _secondaryRed, _darkRed],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderIcon() {
    return Center(
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_softRed, _softRed.withOpacity(0.7)],
          ),
          shape: BoxShape.circle,
          border: Border.all(color: _primaryRed.withOpacity(0.3), width: 1),
        ),
        child: Icon(
          _isEditing ? Icons.edit_rounded : Icons.add_shopping_cart_rounded,
          size: 40,
          color: _primaryRed,
        ),
      ),
    );
  }

  Widget _buildNombreField() {
    return Container(
      decoration: BoxDecoration(
        color: _getCardColor(),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_isDarkMode ? 0.2 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: _isDarkMode
            ? Border.all(color: _primaryRed.withOpacity(0.2), width: 1)
            : null,
      ),
      child: TextFormField(
        controller: _nombreController,
        style: GoogleFonts.inter(color: _getTextPrimaryColor()),
        decoration: InputDecoration(
          labelText: 'Nombre del producto',
          labelStyle: GoogleFonts.inter(color: _getTextSecondaryColor()),
          hintText: 'Ej: Proteína Whey',
          hintStyle: GoogleFonts.inter(color: _getTextSecondaryColor().withOpacity(0.5)),
          prefixIcon: Icon(Icons.shopping_bag_rounded, color: _primaryRed),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: _getCardColor(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Ingresa el nombre del producto';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildCategoriaField() {
    return Container(
      decoration: BoxDecoration(
        color: _getCardColor(),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_isDarkMode ? 0.2 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: _isDarkMode
            ? Border.all(color: _primaryRed.withOpacity(0.2), width: 1)
            : null,
      ),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: 'Categoría',
          labelStyle: GoogleFonts.inter(color: _getTextSecondaryColor()),
          prefixIcon: Icon(Icons.category_rounded, color: _primaryRed),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: _getCardColor(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        value: _selectedCategoria,
        dropdownColor: _getCardColor(),
        style: GoogleFonts.inter(color: _getTextPrimaryColor()),
        items: _categorias.map((categoria) {
          return DropdownMenuItem(
            value: categoria,
            child: Text(categoria, style: GoogleFonts.inter()),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            _selectedCategoria = value;
            _categoriaController.text = value ?? '';
          });
        },
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Selecciona una categoría';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDescripcionField() {
    return Container(
      decoration: BoxDecoration(
        color: _getCardColor(),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_isDarkMode ? 0.2 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: _isDarkMode
            ? Border.all(color: _primaryRed.withOpacity(0.2), width: 1)
            : null,
      ),
      child: TextFormField(
        controller: _descripcionController,
        maxLines: 3,
        style: GoogleFonts.inter(color: _getTextPrimaryColor()),
        decoration: InputDecoration(
          labelText: 'Descripción',
          labelStyle: GoogleFonts.inter(color: _getTextSecondaryColor()),
          hintText: 'Describe el producto...',
          hintStyle: GoogleFonts.inter(color: _getTextSecondaryColor().withOpacity(0.5)),
          prefixIcon: Icon(Icons.description_rounded, color: _primaryRed),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: _getCardColor(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildPrecioField() {
    return Container(
      decoration: BoxDecoration(
        color: _getCardColor(),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_isDarkMode ? 0.2 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: _isDarkMode
            ? Border.all(color: _primaryRed.withOpacity(0.2), width: 1)
            : null,
      ),
      child: TextFormField(
        controller: _precioController,
        keyboardType: TextInputType.numberWithOptions(decimal: true),
        style: GoogleFonts.inter(color: _getTextPrimaryColor()),
        decoration: InputDecoration(
          labelText: 'Precio (MXN)',
          labelStyle: GoogleFonts.inter(color: _getTextSecondaryColor()),
          hintText: 'Ej: 899.99',
          hintStyle: GoogleFonts.inter(color: _getTextSecondaryColor().withOpacity(0.5)),
          prefixIcon: Icon(Icons.attach_money_rounded, color: _primaryRed),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: _getCardColor(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Ingresa el precio';
          }
          if (double.tryParse(value) == null) {
            return 'Ingresa un número válido';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildStockField() {
    return Container(
      decoration: BoxDecoration(
        color: _getCardColor(),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_isDarkMode ? 0.2 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: _isDarkMode
            ? Border.all(color: _primaryRed.withOpacity(0.2), width: 1)
            : null,
      ),
      child: TextFormField(
        controller: _stockController,
        keyboardType: TextInputType.number,
        style: GoogleFonts.inter(color: _getTextPrimaryColor()),
        decoration: InputDecoration(
          labelText: 'Stock disponible',
          labelStyle: GoogleFonts.inter(color: _getTextSecondaryColor()),
          hintText: 'Ej: 50',
          hintStyle: GoogleFonts.inter(color: _getTextSecondaryColor().withOpacity(0.5)),
          prefixIcon: Icon(Icons.inventory_rounded, color: _primaryRed),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: _getCardColor(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Ingresa el stock';
          }
          if (int.tryParse(value) == null) {
            return 'Ingresa un número entero';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildSeccionImagen() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 20,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_primaryRed, _secondaryRed],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'IMAGEN DEL PRODUCTO',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _getTextPrimaryColor(),
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: _getCardColor(),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: _primaryRed.withOpacity(_isDarkMode ? 0.1 : 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
            border: _isDarkMode
                ? Border.all(color: _primaryRed.withOpacity(0.2), width: 1)
                : null,
          ),
          child: Column(
            children: [
              TextFormField(
                controller: _imagenUrlController,
                style: GoogleFonts.inter(color: _getTextPrimaryColor()),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'URL de la imagen (opcional)',
                  labelStyle: GoogleFonts.inter(color: _getTextSecondaryColor()),
                  hintText: 'https://ejemplo.com/imagen.jpg',
                  hintStyle: GoogleFonts.inter(color: _getTextSecondaryColor().withOpacity(0.5)),
                  prefixIcon: Icon(Icons.link_rounded, color: _primaryRed),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: _getCardColor(),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 1,
                        color: _getTextSecondaryColor().withOpacity(0.2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'O',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: _getTextSecondaryColor(),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 1,
                        color: _getTextSecondaryColor().withOpacity(0.2),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildBotonImagen(
                        icon: Icons.photo_library_rounded,
                        label: 'Galería',
                        onTap: _seleccionarImagen,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildBotonImagen(
                        icon: Icons.camera_alt_rounded,
                        label: 'Cámara',
                        onTap: _tomarFoto,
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

  Widget _buildBotonImagen({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_softRed, _softRed.withOpacity(0.7)],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _primaryRed.withOpacity(0.2), width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: _primaryRed),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _primaryRed,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewImagen() {
    Widget imagenWidget;
    
    if (_selectedImage != null) {
      imagenWidget = Image.file(
        _selectedImage!,
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
      );
    } else if (_imagenUrlController.text.isNotEmpty) {
      imagenWidget = Image.network(
        _imagenUrlController.text,
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            height: 180,
            color: _softRed,
            child: const Center(child: CircularProgressIndicator()),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: 180,
            decoration: BoxDecoration(
              color: _softRed,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.broken_image_rounded, size: 48, color: _primaryRed),
                const SizedBox(height: 8),
                Text(
                  'Error al cargar la imagen',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: _getTextSecondaryColor(),
                  ),
                ),
              ],
            ),
          );
        },
      );
    } else {
      imagenWidget = Container(
        height: 180,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_softRed, _softRed.withOpacity(0.5)],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _primaryRed.withOpacity(0.2), width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_rounded, size: 48, color: _primaryRed.withOpacity(0.5)),
            const SizedBox(height: 8),
            Text(
              'Vista previa de la imagen',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: _getTextSecondaryColor(),
              ),
            ),
          ],
        ),
      );
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 20,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_primaryRed, _secondaryRed],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'VISTA PREVIA',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _getTextPrimaryColor(),
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              imagenWidget,
              if (_selectedImage != null || _imagenUrlController.text.isNotEmpty)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: Icon(Icons.close_rounded, color: Colors.white, size: 18),
                      onPressed: () {
                        setState(() {
                          _selectedImage = null;
                          _imagenUrlController.clear();
                          _imagenGuardadaPath = null;
                        });
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBotones() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 54,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [_primaryRed, _secondaryRed, _darkRed],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: _primaryRed.withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: _isLoading ? null : _guardarProducto,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: _isLoading
                ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _isEditing ? Icons.save_rounded : Icons.add_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _isEditing ? 'ACTUALIZAR PRODUCTO' : 'AGREGAR PRODUCTO',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        if (_isEditing) ...[
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancelar',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: _getTextSecondaryColor(),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _guardarProducto() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      final gymVM = context.read<GymViewModel>();
      String? imagenFinal;
      
      // Si hay una imagen seleccionada, guardarla permanentemente
      if (_selectedImage != null) {
        final rutaPermanente = await _guardarImagenPermanentemente(_selectedImage!);
        if (rutaPermanente != null) {
          imagenFinal = rutaPermanente;
        } else {
          imagenFinal = _selectedImage!.path; // Fallback
        }
      } else if (_imagenUrlController.text.isNotEmpty) {
        imagenFinal = _imagenUrlController.text;
      }
      
      final productoData = {
        'nombre': _nombreController.text,
        'precio': double.parse(_precioController.text),
        'stock': int.parse(_stockController.text),
        'categoria': _categoriaController.text,
        'descripcion': _descripcionController.text,
        'imagenUrl': imagenFinal,
      };
      
      bool success;
      if (_isEditing) {
        productoData['id'] = widget.productoParaEditar!['id'];
        success = await gymVM.actualizarProducto(productoData);
      } else {
        success = await gymVM.agregarProducto(productoData);
      }
      
      setState(() => _isLoading = false);
      
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing 
                  ? '✅ Producto actualizado correctamente' 
                  : '✅ Producto agregado correctamente',
              style: GoogleFonts.inter(),
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            duration: const Duration(seconds: 2),
          ),
        );
        Navigator.pop(context, true);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '❌ Error al guardar el producto',
              style: GoogleFonts.inter(),
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }
}