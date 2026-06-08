import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../viewmodels/gym_viewmodel.dart';

class UserPagosView extends StatefulWidget {
  final int userId;
  final bool isDarkMode;
  
  const UserPagosView({
    Key? key, 
    required this.userId,
    this.isDarkMode = false,
  }) : super(key: key);

  @override
  State<UserPagosView> createState() => _UserPagosViewState();
}

class _UserPagosViewState extends State<UserPagosView> {
  bool _isLoading = false;
  String _selectedMetodo = 'Tarjeta';

  // Colores principales
  final Color _primaryRed = const Color(0xFFBE123C);
  final Color _secondaryRed = const Color(0xFF9F1239);
  final Color _darkRed = const Color(0xFF881337);
  final Color _softRed = const Color(0xFFFFE4E6);
  
  // Colores modo oscuro específicos
  final Color _darkBackground = const Color(0xFF0A0A0A);
  final Color _darkCardColor = const Color(0xFF1C1C1E);
  final Color _darkSurfaceColor = const Color(0xFF2C2C2E);
  final Color _darkRedGradientStart = const Color(0xFF4A0B2E);
  final Color _darkRedGradientEnd = const Color(0xFF2D0620);
  final Color _successGreen = const Color(0xFF10B981);
  
  Color _getTextPrimaryColor() => widget.isDarkMode ? const Color(0xFFFFFFFF) : const Color(0xFF111827);
  Color _getTextSecondaryColor() => widget.isDarkMode ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
  Color _getCardColor() => widget.isDarkMode ? _darkCardColor : Colors.white;
  Color _getBackgroundColor() => widget.isDarkMode ? _darkBackground : const Color(0xFFF8F9FA);
  
  // Gradientes modo oscuro
  Gradient _getCardHeaderGradient() {
    if (widget.isDarkMode) {
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          _darkRed,
          _primaryRed,
          _secondaryRed,
        ],
      );
    }
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [_primaryRed, _secondaryRed],
    );
  }
  
  Gradient _getMontoContainerGradient() {
    if (widget.isDarkMode) {
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          _darkRed.withOpacity(0.3),
          _primaryRed.withOpacity(0.15),
        ],
      );
    }
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [_softRed, _softRed.withOpacity(0.5)],
    );
  }

  @override
  Widget build(BuildContext context) {
    final gymVM = context.watch<GymViewModel>();
    
    return Scaffold(
      backgroundColor: _getBackgroundColor(),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildPagoCard(gymVM),
              const SizedBox(height: 24),
              _buildHistorialPagos(gymVM),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPagoCard(GymViewModel gymVM) {
    return Container(
      decoration: BoxDecoration(
        color: _getCardColor(),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: widget.isDarkMode 
                ? Colors.black.withOpacity(0.5)
                : Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
        border: widget.isDarkMode
            ? Border.all(color: _primaryRed.withOpacity(0.2), width: 1)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header de la tarjeta con gradiente mejorado
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: _getCardHeaderGradient(),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: const Icon(
                    Icons.payment_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PAGAR MENSUALIDAD',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white70,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Diciembre 2024',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Contenido
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Monto con gradiente
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: _getMontoContainerGradient(),
                    borderRadius: BorderRadius.circular(18),
                    border: widget.isDarkMode
                        ? Border.all(color: _primaryRed.withOpacity(0.3), width: 1)
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Monto a pagar',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: widget.isDarkMode ? Colors.grey[300] : _getTextSecondaryColor(),
                        ),
                      ),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '\$1,500 ',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: widget.isDarkMode ? Colors.white : _primaryRed,
                              ),
                            ),
                            TextSpan(
                              text: 'MXN',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: widget.isDarkMode ? Colors.grey[400] : _getTextSecondaryColor(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Método de pago
                Text(
                  'MÉTODO DE PAGO',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _getTextSecondaryColor(),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 12),
                
                Row(
                  children: [
                    _buildMetodoPago('Tarjeta', Icons.credit_card_rounded),
                    const SizedBox(width: 12),
                    _buildMetodoPago('Efectivo', Icons.money_rounded),
                  ],
                ),
                
                const SizedBox(height: 28),
                
                // Botón pagar
                SizedBox(
                  width: double.infinity,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: _getCardHeaderGradient(),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: _primaryRed.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : () async {
                        setState(() => _isLoading = true);
                        final success = await gymVM.realizarPago(widget.userId, 1500, _selectedMetodo);
                        setState(() => _isLoading = false);
                        
                        if (success && mounted) {
                          _showSuccessMessage();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: _isLoading
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.lock_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'PAGAR AHORA',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetodoPago(String metodo, IconData icon) {
    final isSelected = _selectedMetodo == metodo;
    
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedMetodo = metodo;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: isSelected && widget.isDarkMode
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      _darkRed.withOpacity(0.3),
                      _primaryRed.withOpacity(0.15),
                    ],
                  )
                : null,
            color: isSelected && !widget.isDarkMode
                ? _softRed
                : widget.isDarkMode && isSelected
                    ? null
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected 
                  ? _primaryRed 
                  : widget.isDarkMode 
                      ? Colors.grey[800]! 
                      : Colors.grey.withOpacity(0.3),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: isSelected 
                    ? (widget.isDarkMode ? _primaryRed : _primaryRed)
                    : _getTextSecondaryColor(),
                size: 24,
              ),
              const SizedBox(height: 6),
              Text(
                metodo,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected 
                      ? (widget.isDarkMode ? _primaryRed : _primaryRed)
                      : _getTextSecondaryColor(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistorialPagos(GymViewModel gymVM) {
    return FutureBuilder(
      future: gymVM.getPagosUsuario(widget.userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: _getCardColor(),
              borderRadius: BorderRadius.circular(24),
              border: widget.isDarkMode
                  ? Border.all(color: _primaryRed.withOpacity(0.2), width: 1)
                  : null,
            ),
            child: const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFBE123C)),
              ),
            ),
          );
        }
        
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: _getCardColor(),
              borderRadius: BorderRadius.circular(24),
              border: widget.isDarkMode
                  ? Border.all(color: _primaryRed.withOpacity(0.2), width: 1)
                  : null,
            ),
            child: Column(
              children: [
                Icon(
                  Icons.history_rounded,
                  size: 50,
                  color: _getTextSecondaryColor().withOpacity(0.5),
                ),
                const SizedBox(height: 12),
                Text(
                  'No hay pagos registrados',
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
        
        final pagos = snapshot.data!;
        return Container(
          decoration: BoxDecoration(
            color: _getCardColor(),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: widget.isDarkMode 
                    ? Colors.black.withOpacity(0.5)
                    : Colors.black.withOpacity(0.05),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
            border: widget.isDarkMode
                ? Border.all(color: _primaryRed.withOpacity(0.2), width: 1)
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: widget.isDarkMode
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            _darkRed.withOpacity(0.3),
                            _primaryRed.withOpacity(0.15),
                          ],
                        )
                      : null,
                  color: widget.isDarkMode ? null : _primaryRed.withOpacity(0.05),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.history_rounded, color: _primaryRed, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'HISTORIAL DE PAGOS',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _primaryRed,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _primaryRed.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${pagos.length} pagos',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _primaryRed,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Lista
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: pagos.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final pago = pagos[index];
                  return _buildPagoItem(pago);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPagoItem(Map<String, dynamic> pago) {
    final isCompleted = pago['estado'] == 'Completado';
    
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: widget.isDarkMode
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _darkSurfaceColor,
                  _darkSurfaceColor.withOpacity(0.8),
                ],
              )
            : null,
        color: widget.isDarkMode ? null : _softRed.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: widget.isDarkMode
            ? Border.all(color: _primaryRed.withOpacity(0.15), width: 1)
            : null,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (isCompleted ? _successGreen : Colors.orange).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isCompleted ? Icons.check_circle_rounded : Icons.pending_rounded,
              color: isCompleted ? _successGreen : Colors.orange,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '\$${pago['monto']} MXN',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _getTextPrimaryColor(),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${pago['metodo']} • ${pago['fecha'].toString().split(' ')[0]}',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: _getTextSecondaryColor(),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: (isCompleted ? _successGreen : Colors.orange).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: (isCompleted ? _successGreen : Colors.orange).withOpacity(0.3),
                width: 0.5,
              ),
            ),
            child: Text(
              pago['estado'],
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isCompleted ? _successGreen : Colors.orange,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSuccessMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Pago realizado exitosamente',
                style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: _successGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}