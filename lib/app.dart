import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/cliente/screens/home_cliente_screen.dart';
import 'features/tecnico/screens/home_tecnico_screen.dart';
import 'features/encargado/screens/home_encargado_screen.dart';
import 'shared/providers/auth_provider.dart';

class VeltraApp extends StatelessWidget {
  const VeltraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Veltra App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          if (auth.isLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (auth.isAuthenticated) {
            final role = auth.userRole?.toLowerCase();
            if (role == 'cliente') {
              return const HomeClienteScreen();
            } else if (role == 'tecnico') {
              return const HomeTecnicoScreen();
            } else if (role == 'staff' || role == 'empresa') {
              return const HomeEncargadoScreen();
            }
            print('APP: Role "$role" not recognized, showing Login');
          }
          return const LoginScreen();
        },
      ),
    );
  }
}
