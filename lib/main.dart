// lib/main.dart

import 'package:flutter/material.dart';
import 'pages/home_screen.dart';
import 'pages/nuevopago.dart';

void main() {
  runApp(const BiopagoApp());
}

class BiopagoApp extends StatelessWidget {
  const BiopagoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BiopagoBDV Prototipo',
      theme: ThemeData(
        colorScheme: const ColorScheme.light(
          primary: Color(0xFFE4002B), // Rojo de BDV
          onPrimary: Colors.white,
        ),
        useMaterial3: true,
      ),
      // --- Definición de Rutas ---
      initialRoute: '/',
      routes: {
        // Pantalla Inicial (Home)
        '/': (context) => const BiopagoHomeScreen(),

        // Ruta para la pantalla de ingreso de datos (punto de inicio del proceso de pago)
        '/nuevo_pago': (context) => const NuevoPagoScreen(),
      },
    );
  }
}
