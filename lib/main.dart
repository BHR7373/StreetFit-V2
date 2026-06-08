// main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/gym_viewmodel.dart';
import 'views/login_view.dart';
import 'views/dashboard_view.dart';

void main() async {
  // ✅ Necesario para usar async en main
  WidgetsFlutterBinding.ensureInitialized();
  
  // ✅ Crear instancia de AuthViewModel
  final authViewModel = AuthViewModel();
  
  // ✅ Cargar usuario desde storage al iniciar la app
  await authViewModel.cargarUsuarioDesdeStorage();
  
  // ✅ Ejecutar la app
  runApp(MyApp(authViewModel: authViewModel));
}

class MyApp extends StatelessWidget {
  final AuthViewModel authViewModel;
  
  const MyApp({Key? key, required this.authViewModel}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // ✅ Usar la instancia ya cargada
        ChangeNotifierProvider.value(value: authViewModel),
        ChangeNotifierProvider(create: (_) => GymViewModel()),
      ],
      child: MaterialApp(
        title: 'Street Fit Management',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.red,
          fontFamily: 'Inter',
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        initialRoute: '/login',
        routes: {
          '/login': (context) => const LoginView(),
          '/dashboard': (context) => const DashboardView(),
        },
      ),
    );
  }
}