import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:veltra_mob/shared/providers/flujo_cliente_provider.dart';
import 'package:veltra_mob/shared/providers/flujo_tecnico_provider.dart';
import 'package:veltra_mob/shared/providers/flujo_encargado_provider.dart';
import 'app.dart';
import 'shared/providers/auth_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => FlujoClienteProvider()),
        ChangeNotifierProvider(create: (_) => FlujoTecnicoProvider()),
        ChangeNotifierProvider(create: (_) => FlujoEncargadoProvider()),
      ],
      child: const VeltraApp(),
    ),
  );
}
