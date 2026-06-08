// views/dashboard_view.dart (Versión resumida con roles)
// Esta es la versión modificada de tu dashboard original
// que ahora usa SQLite y separa vistas por rol

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/gym_viewmodel.dart';
import 'admin/admin_dashboard.dart';
import 'user/user_dashboard.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    
    // Mostrar dashboard según el rol del usuario
    if (authVM.isAdmin) {
      return const AdminDashboard();
    } else {
      return const UserDashboard();
    }
  }
}