// lib/main.dart (VERSIÓN FINAL CON FLUJO DINÁMICO)

import 'package:flutter/material.dart';
import 'pages/home_screen.dart';
import 'pages/nuevopago.dart'; // Importación de la página de pago
// No necesitamos importar 'banco.dart' o 'validacion.dart' si solo se acceden
// mediante navegación directa (MaterialPageRoute) desde otras páginas.
// Dejamos la importación si BiopagoHomeScreen o alguna otra ruta la necesita.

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

        // <<< RUTA ELIMINADA: '/seleccionar_banco' >>>
        // NOTA: 'BancoScreen' ahora recibe argumentos (cedula, monto)
        // y se llama usando 'MaterialPageRoute' desde 'NuevoPagoScreen'.
      },
    );
  }
}
