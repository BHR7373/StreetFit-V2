import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'registro_view.dart';
import 'dashboard_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> with TickerProviderStateMixin {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  
  bool _showWelcome = true;
  bool _isPasswordVisible = false;
  
  final Color _primaryRed = const Color(0xFFBE123C);
  final Color _secondaryRed = const Color(0xFF9F1239);
  final Color _darkRed = const Color(0xFF881337);
  final Color _softRed = const Color(0xFFFFE4E6);
  
  late AnimationController _splashController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    
    _splashController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1).animate(
      CurvedAnimation(parent: _splashController, curve: Curves.elasticOut),
    );
    
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _splashController, curve: Curves.easeOut),
    );
    
    _splashController.forward().then((_) {
      if (mounted) {
        setState(() {
          _showWelcome = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _splashController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_showWelcome) {
      return _buildWelcomeScreen();
    }
    return _buildLoginScreen();
  }

  Widget _buildWelcomeScreen() {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 600;
    final logoSize = isSmallScreen ? 80.0 : 100.0;
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFFFFE4E6),
              const Color(0xFFFFCDD2),
              const Color(0xFFF8B4B9),
              Colors.white,
            ],
            stops: const [0.0, 0.3, 0.6, 1.0],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: AnimatedBuilder(
              animation: _splashController,
              builder: (context, child) {
                return Opacity(
                  opacity: _fadeAnimation.value,
                  child: Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: logoSize,
                          height: logoSize,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [_primaryRed, _secondaryRed],
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: _primaryRed.withOpacity(0.3),
                                blurRadius: 30,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.fitness_center_rounded,
                            size: logoSize * 0.5,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          "STREET FIT V",
                          style: GoogleFonts.bebasNeue(
                            fontSize: isSmallScreen ? 36 : 44,
                            color: _primaryRed,
                            letterSpacing: 3,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "Transform Your Body\nElevate Your Spirit",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: isSmallScreen ? 13 : 15,
                            color: _secondaryRed,
                            height: 1.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginScreen() {
    final authVM = context.watch<AuthViewModel>();
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 600;
    final isTablet = size.width >= 600 && size.width < 1200;
    
    final horizontalPadding = isSmallScreen ? 16.0 : (isTablet ? 40.0 : 80.0);
    final logoSize = isSmallScreen ? 50.0 : 65.0;
    final titleSize = isSmallScreen ? 28.0 : 34.0;
    final buttonHeight = 48.0;
    final fieldFontSize = 14.0;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFFFFE4E6),
              const Color(0xFFFFF0F1),
              Colors.white,
              Colors.white,
            ],
            stops: const [0.0, 0.2, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 16,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isSmallScreen ? double.infinity : 480,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),
                    
                    // Logo
                    Container(
                      width: logoSize,
                      height: logoSize,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [_primaryRed, _secondaryRed],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: _primaryRed.withOpacity(0.3),
                            blurRadius: 15,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.fitness_center_rounded,
                        size: logoSize * 0.5,
                        color: Colors.white,
                      ),
                    ),
                    
                    const SizedBox(height: 12),
                    
                    Text(
                      "STREET FIT V",
                      style: GoogleFonts.bebasNeue(
                        fontSize: titleSize,
                        color: _primaryRed,
                        letterSpacing: 2,
                      ),
                    ),
                    
                    const SizedBox(height: 4),
                    
                    Text(
                      "Inicia sesión para continuar",
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: _secondaryRed,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    
                    const SizedBox(height: 28),
                    
                    // Formulario
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: _primaryRed.withOpacity(0.08),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Email field
                          TextField(
                            controller: emailController,
                            style: GoogleFonts.poppins(
                              color: const Color(0xFF4A4A4A),
                              fontSize: fieldFontSize,
                            ),
                            decoration: InputDecoration(
                              labelText: "Correo Electrónico",
                              labelStyle: GoogleFonts.poppins(
                                color: _primaryRed,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              hintText: "tu@email.com",
                              hintStyle: GoogleFonts.poppins(
                                color: const Color(0xFFBDBDBD),
                                fontSize: 13,
                              ),
                              prefixIcon: Icon(Icons.email_outlined, 
                                  color: _primaryRed, size: 20),
                              filled: true,
                              fillColor: const Color(0xFFFAFAFA),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(color: const Color(0xFFFFCDD2), width: 1),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(color: _primaryRed, width: 1.5),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 16),
                          
                          // Password field
                          TextField(
                            controller: passwordController,
                            obscureText: !_isPasswordVisible,
                            style: GoogleFonts.poppins(
                              color: const Color(0xFF4A4A4A),
                              fontSize: fieldFontSize,
                            ),
                            decoration: InputDecoration(
                              labelText: "Contraseña",
                              labelStyle: GoogleFonts.poppins(
                                color: _primaryRed,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              prefixIcon: Icon(Icons.lock_outline, 
                                  color: _primaryRed, size: 20),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                                  color: _primaryRed,
                                  size: 18,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isPasswordVisible = !_isPasswordVisible;
                                  });
                                },
                              ),
                              filled: true,
                              fillColor: const Color(0xFFFAFAFA),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(color: const Color(0xFFFFCDD2), width: 1),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(color: _primaryRed, width: 1.5),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 6),
                          
                          // Forgot password
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () => _showForgotPasswordDialog(context),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                "¿Olvidaste tu contraseña?",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 10,
                                  color: _primaryRed,
                                ),
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 20),
                          
                          // Login button
                          SizedBox(
                            width: double.infinity,
                            height: buttonHeight,
                            child: ElevatedButton(
                              onPressed: authVM.isLoading ? null : () => _handleLogin(context, authVM),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _primaryRed,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: authVM.isLoading
                                  ? SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      "INICIAR SESIÓN",
                                      style: GoogleFonts.bebasNeue(
                                        fontSize: 16,
                                        letterSpacing: 1.5,
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          ),
                          
                          const SizedBox(height: 20),
                          
                          // Divider
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: 0.5,
                                  color: const Color(0xFFFFCDD2),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: Text(
                                  "O",
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    color: Colors.grey[400],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  height: 0.5,
                                  color: const Color(0xFFFFCDD2),
                                ),
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: 16),
                          
                          // Social buttons - solo iconos
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildSocialIcon(Icons.g_mobiledata, Colors.red, "Google"),
                              const SizedBox(width: 16),
                              _buildSocialIcon(Icons.facebook, const Color(0xFF4267B2), "Facebook"),
                              const SizedBox(width: 16),
                              _buildSocialIcon(Icons.apple, Colors.black, "Apple"),
                            ],
                          ),
                          
                          const SizedBox(height: 20),
                          
                          // Register button
                          OutlinedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const RegistroView(),
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _primaryRed,
                              side: BorderSide(color: _primaryRed, width: 1),
                              minimumSize: const Size(double.infinity, 44),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(
                              "Crear Cuenta Nueva",
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 12),
                          
                          // Terms text
                          Text(
                            "Al continuar, aceptas nuestros Términos y Condiciones",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              color: const Color(0xFFBDBDBD),
                            ),
                          ),
                          
                          const SizedBox(height: 8),
                          
                          // Test accounts
                          _buildTestAccounts(),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSocialIcon(IconData icon, Color color, String label) {
    return InkWell(
      onTap: () => _showSnackBar(context, "$label: Próximamente disponible", _primaryRed),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFFAFAFA),
          border: Border.all(color: const Color(0xFFFFCDD2), width: 1),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: _primaryRed.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }

  Widget _buildTestAccounts() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: _softRed,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_outline, color: _primaryRed, size: 10),
          const SizedBox(width: 4),
          Text(
            'PRUEBA:',
            style: GoogleFonts.poppins(
              fontSize: 8,
              fontWeight: FontWeight.bold,
              color: _primaryRed,
            ),
          ),
          const SizedBox(width: 8),
          _buildTestChip('Admin', 'admin@streetfit.com', 'admin123'),
          const SizedBox(width: 6),
          _buildTestChip('User', 'carlos@email.com', 'user123'),
        ],
      ),
    );
  }

  Widget _buildTestChip(String label, String email, String password) {
    return GestureDetector(
      onTap: () {
        setState(() {
          emailController.text = email;
          passwordController.text = password;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _primaryRed.withOpacity(0.3), width: 0.5),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 8,
            fontWeight: FontWeight.w600,
            color: _primaryRed,
          ),
        ),
      ),
    );
  }

  void _handleLogin(BuildContext context, AuthViewModel authVM) async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      _showSnackBar(context, "Ingresa tus credenciales", Colors.red);
      return;
    }

    if (!emailController.text.contains('@')) {
      _showSnackBar(context, "Email inválido", Colors.red);
      return;
    }

    if (passwordController.text.length < 6) {
      _showSnackBar(context, "Mínimo 6 caracteres", Colors.red);
      return;
    }

    bool success = await authVM.login(
      emailController.text.trim(),
      passwordController.text,
    );

    if (success && mounted) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DashboardView()),
        );
      }
      _showSnackBar(context, "¡Bienvenido! 🎉", _primaryRed);
    } else if (mounted) {
      _showSnackBar(context, "Credenciales incorrectas", Colors.red);
    }
  }

  void _showForgotPasswordDialog(BuildContext context) {
    final TextEditingController emailCtrl = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_primaryRed, _secondaryRed],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lock_reset, size: 28, color: Colors.white),
              ),
              const SizedBox(height: 16),
              Text(
                "Recuperar Contraseña",
                style: GoogleFonts.bebasNeue(
                  fontSize: 22,
                  color: _primaryRed,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Ingresa tu correo para recibir instrucciones",
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: const Color(0xFF757575),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              TextField(
                controller: emailCtrl,
                style: GoogleFonts.poppins(fontSize: 13),
                decoration: InputDecoration(
                  hintText: "tu@email.com",
                  hintStyle: GoogleFonts.poppins(color: const Color(0xFFBDBDBD), fontSize: 12),
                  filled: true,
                  fillColor: const Color(0xFFFAFAFA),
                  prefixIcon: Icon(Icons.email_outlined, color: _primaryRed, size: 18),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: _primaryRed, width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: _primaryRed.withOpacity(0.3)),
                        ),
                      ),
                      child: const Text("Cancelar", style: TextStyle(fontSize: 12)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (emailCtrl.text.isNotEmpty) {
                          Navigator.pop(context);
                          _showSnackBar(context, "Instrucciones enviadas", _primaryRed);
                        } else {
                          _showSnackBar(context, "Ingresa un email", Colors.red);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryRed,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text("Enviar", style: TextStyle(fontSize: 12)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(color == Colors.red ? Icons.error_outline : Icons.check_circle_outline, 
                 color: Colors.white, size: 16),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
              ),
            ),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}