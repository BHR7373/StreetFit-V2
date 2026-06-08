// lib/views/user/user_tienda_view.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../viewmodels/gym_viewmodel.dart';
import '../../models/product_model.dart';

class UserTiendaView extends StatefulWidget {
  final int userId;
  final bool isDarkMode;
  
  const UserTiendaView({
    Key? key, 
    required this.userId,
    this.isDarkMode = false,
  }) : super(key: key);

  @override
  State<UserTiendaView> createState() => _UserTiendaViewState();
}

class _UserTiendaViewState extends State<UserTiendaView> {
  final Map<int, int> _carrito = {};
  String _searchTerm = '';
  String _categoriaFiltro = 'Todas';
  
  final Color _primaryRed = const Color(0xFFBE123C);
  final Color _secondaryRed = const Color(0xFF9F1239);
  final Color _darkRed = const Color(0xFF881337);
  final Color _softRed = const Color(0xFFFFE4E6);
  
  final List<String> _categorias = ['Todas', 'Suplementos', 'Accesorios', 'Ropa', 'Bebidas', 'Equipamiento', 'Otros'];
  
  Color _getTextPrimaryColor() => widget.isDarkMode ? const Color(0xFFFFFFFF) : const Color(0xFF111827);
  Color _getTextSecondaryColor() => widget.isDarkMode ? const Color(0xFFB0B0B0) : const Color(0xFF6B7280);
  Color _getCardColor() => widget.isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
  Color _getBackgroundColor() => widget.isDarkMode ? const Color(0xFF121212) : const Color(0xFFF8F9FA);

  @override
  Widget build(BuildContext context) {
    final gymVM = context.watch<GymViewModel>();
    
    List<ProductModel> productosMostrar = gymVM.productos;
    
    if (_searchTerm.isNotEmpty) {
      productosMostrar = productosMostrar.where((p) => 
        p.nombre.toLowerCase().contains(_searchTerm.toLowerCase())
      ).toList();
    }
    
    if (_categoriaFiltro != 'Todas') {
      productosMostrar = productosMostrar.where((p) => 
        p.categoria == _categoriaFiltro
      ).toList();
    }
    
    return Scaffold(
      backgroundColor: _getBackgroundColor(),
      body: Column(
        children: [
          const SizedBox(height: 12),
          _buildSearchAndFilters(),
          Expanded(
            child: gymVM.isLoading
                ? const Center(child: CircularProgressIndicator())
                : productosMostrar.isEmpty
                    ? _buildEmptyState()
                    : GridView.builder(
                        padding: const EdgeInsets.all(8),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          mainAxisExtent: 230,
                        ),
                        itemCount: productosMostrar.length,
                        itemBuilder: (context, index) => _buildProductCard(productosMostrar[index]),
                      ),
          ),
        ],
      ),
      floatingActionButton: _carrito.isNotEmpty
          ? FloatingActionButton(
              onPressed: () => _mostrarCarrito(context, gymVM),
              backgroundColor: _primaryRed,
              elevation: 0,
              mini: true,
              child: Stack(
                children: [
                  const Icon(Icons.shopping_cart_rounded, color: Colors.white, size: 20),
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        _carrito.values.reduce((a, b) => a + b).toString(),
                        style: const TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFBE123C),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )
          : null,
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: _getCardColor(),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(widget.isDarkMode ? 0.2 : 0.03),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: TextField(
              style: GoogleFonts.inter(fontSize: 13, color: _getTextPrimaryColor()),
              decoration: InputDecoration(
                hintText: 'Buscar...',
                hintStyle: GoogleFonts.inter(fontSize: 13, color: _getTextSecondaryColor()),
                prefixIcon: Icon(Icons.search_rounded, color: _primaryRed, size: 18),
                suffixIcon: _searchTerm.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.close_rounded, color: _getTextSecondaryColor(), size: 16),
                        onPressed: () => setState(() => _searchTerm = ''),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.transparent,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              onChanged: (value) => setState(() => _searchTerm = value),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categorias.map((categoria) {
                final isSelected = _categoriaFiltro == categoria;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(categoria),
                    selected: isSelected,
                    onSelected: (selected) => setState(() => _categoriaFiltro = selected ? categoria : 'Todas'),
                    backgroundColor: widget.isDarkMode ? const Color(0xFF2C2C2C) : Colors.white,
                    selectedColor: _primaryRed,
                    labelStyle: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? Colors.white : _getTextSecondaryColor(),
                    ),
                    side: BorderSide(
                      color: isSelected 
                          ? Colors.transparent 
                          : (widget.isDarkMode ? const Color(0xFF3C3C3C) : Colors.grey[300]!),
                      width: 1,
                    ),
                    shape: const StadiumBorder(),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.store_outlined, size: 50, color: _getTextSecondaryColor().withOpacity(0.5)),
          const SizedBox(height: 12),
          Text(
            'No hay productos',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: _getTextSecondaryColor(),
            ),
          ),
        ],
      ),
    );
  }

  // 🔧 MÉTODO MEJORADO PARA MANEJAR IMÁGENES LOCALES Y DE RED
  Widget _buildProductImage(ProductModel producto) {
    if (producto.imagenUrl != null && producto.imagenUrl!.isNotEmpty) {
      // Verificar si es una ruta local (archivo del dispositivo)
      if (producto.imagenUrl!.startsWith('/') || 
          producto.imagenUrl!.contains('storage/emulated') ||
          producto.imagenUrl!.contains('file://')) {
        return Image.file(
          File(producto.imagenUrl!),
          width: double.infinity,
          height: 100,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildImagePlaceholder(),
        );
      } else {
        // Es una URL de internet
        return Image.network(
          producto.imagenUrl!,
          width: double.infinity,
          height: 100,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                    : null,
                strokeWidth: 2,
              ),
            );
          },
          errorBuilder: (_, __, ___) => _buildImagePlaceholder(),
        );
      }
    }
    return _buildImagePlaceholder();
  }

  Widget _buildImagePlaceholder() {
    return Container(
      width: double.infinity,
      height: 100,
      color: _softRed,
      child: Center(
        child: Icon(Icons.image_outlined, size: 28, color: _primaryRed.withOpacity(0.4)),
      ),
    );
  }

  Widget _buildProductCard(ProductModel producto) {
    final cantidad = _carrito[producto.id] ?? 0;
    final bool bajoStock = producto.stock < 10;
    
    return Container(
      height: 230,
      decoration: BoxDecoration(
        gradient: widget.isDarkMode
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [const Color(0xFF1E1E1E), _primaryRed.withOpacity(0.12), const Color(0xFF1E1E1E)],
              )
            : null,
        color: widget.isDarkMode ? null : _getCardColor(),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: _primaryRed.withOpacity(widget.isDarkMode ? 0.12 : 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: widget.isDarkMode ? _primaryRed.withOpacity(0.15) : Colors.grey[100]!,
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Imagen con soporte mejorado
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(14),
              topRight: Radius.circular(14),
            ),
            child: Stack(
              children: [
                _buildProductImage(producto),
                if (bajoStock)
                  Positioned(
                    top: 4,
                    left: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.orange,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Últimos',
                        style: GoogleFonts.inter(
                          fontSize: 7,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Información compacta
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        producto.nombre,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _getTextPrimaryColor(),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: _softRed,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              producto.categoria,
                              style: GoogleFonts.inter(
                                fontSize: 7,
                                fontWeight: FontWeight.w600,
                                color: _primaryRed,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${producto.stock}',
                            style: GoogleFonts.inter(
                              fontSize: 8,
                              color: bajoStock ? Colors.orange : Colors.green,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '\$${producto.precio.toStringAsFixed(2)}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: _primaryRed,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Botón de cantidad
                  if (cantidad > 0)
                    Container(
                      height: 26,
                      decoration: BoxDecoration(
                        border: Border.all(color: _primaryRed, width: 1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => setState(() {
                                if (cantidad > 1) {
                                  _carrito[producto.id!] = cantidad - 1;
                                } else {
                                  _carrito.remove(producto.id);
                                }
                              }),
                              borderRadius: const BorderRadius.horizontal(left: Radius.circular(7)),
                              child: const Icon(Icons.remove_rounded, size: 12, color: Color(0xFFBE123C)),
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 14,
                            color: _primaryRed.withOpacity(0.3),
                          ),
                          Expanded(
                            child: Text(
                              '$cantidad',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: _primaryRed,
                              ),
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 14,
                            color: _primaryRed.withOpacity(0.3),
                          ),
                          Expanded(
                            child: InkWell(
                              onTap: () => setState(() {
                                if (cantidad < producto.stock) {
                                  _carrito[producto.id!] = cantidad + 1;
                                }
                              }),
                              borderRadius: const BorderRadius.horizontal(right: Radius.circular(7)),
                              child: const Icon(Icons.add_rounded, size: 12, color: Color(0xFFBE123C)),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      height: 26,
                      child: ElevatedButton(
                        onPressed: producto.stock > 0
                            ? () => setState(() => _carrito[producto.id!] = 1)
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryRed,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                          padding: EdgeInsets.zero,
                        ),
                        child: Text(
                          'Agregar',
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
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

  void _mostrarCarrito(BuildContext context, GymViewModel gymVM) {
    final total = _carrito.entries.fold<double>(0, (sum, entry) {
      final producto = gymVM.productos.firstWhere((p) => p.id == entry.key);
      return sum + (producto.precio * entry.value);
    });
    
    showModalBottomSheet(
      context: context,
      backgroundColor: widget.isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setStateModal) {
          return Container(
            padding: const EdgeInsets.all(16),
            height: MediaQuery.of(context).size.height * 0.55,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Mi Carrito',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: _primaryRed,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: _getTextSecondaryColor(), size: 20),
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ),
                const Divider(),
                const SizedBox(height: 8),
                Expanded(
                  child: _carrito.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.shopping_cart_outlined, size: 45, color: Colors.grey[400]),
                              const SizedBox(height: 10),
                              Text(
                                'Carrito vacío',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: _getTextSecondaryColor(),
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _carrito.length,
                          itemBuilder: (context, index) {
                            final entry = _carrito.entries.elementAt(index);
                            final producto = gymVM.productos.firstWhere((p) => p.id == entry.key);
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: widget.isDarkMode ? const Color(0xFF2C2C2C) : _softRed,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 35,
                                    height: 35,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Center(
                                      child: Icon(Icons.shopping_bag_rounded, color: _primaryRed, size: 18),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          producto.nombre,
                                          style: GoogleFonts.inter(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: _getTextPrimaryColor(),
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          '\$${producto.precio} x ${entry.value}',
                                          style: GoogleFonts.inter(
                                            fontSize: 9,
                                            color: _getTextSecondaryColor(),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '\$${(producto.precio * entry.value).toStringAsFixed(2)}',
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: _primaryRed,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  IconButton(
                                    icon: Icon(Icons.delete_outline_rounded, color: Colors.red, size: 16),
                                    onPressed: () {
                                      setState(() => _carrito.remove(entry.key));
                                      setStateModal(() {});
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
                const Divider(),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total:',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: _getTextPrimaryColor(),
                      ),
                    ),
                    Text(
                      '\$${total.toStringAsFixed(2)}',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: _primaryRed,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 40,
                  child: ElevatedButton(
                    onPressed: _carrito.isEmpty ? null : () async {
                      for (var entry in _carrito.entries) {
                        final success = await gymVM.comprarProducto(entry.key, entry.value, widget.userId);
                        if (!success && mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Error'), backgroundColor: Colors.red),
                          );
                          return;
                        }
                      }
                      setState(() => _carrito.clear());
                      Navigator.pop(context);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('¡Compra exitosa!')),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryRed,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: Text(
                      'COMPRAR',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}