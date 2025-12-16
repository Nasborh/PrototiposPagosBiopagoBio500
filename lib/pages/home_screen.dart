// lib/pages/home_screen.dart

import 'package:flutter/material.dart';

// --- Widget Principal de la Pantalla ---
class BiopagoHomeScreen extends StatelessWidget {
  const BiopagoHomeScreen({super.key});

  // Color principal de BDV
  static const Color bdvRed = Color(0xFFE4002B);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: bdvRed,
        title: const Text(
          'Banco de Venezuela',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
        ),
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () {},
        ),
      ),
      body: Stack(
        children: [
          // 1. Imagen de Fondo
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/fondo.png'),
                fit: BoxFit.cover,
                alignment: Alignment.bottomCenter,
              ),
            ),
          ),

          // 2. Contenido principal
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SizedBox(height: 30),
                const SizedBox(
                  width: double.infinity,
                  child: Text(
                    'BiopagoBDV',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 55,
                      fontWeight: FontWeight.w400,
                      color: bdvRed,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Opciones del Menú
                _MenuOption(
                  icon: Icons.credit_card_outlined,
                  text: 'Nuevo pago',
                  onTap: () {
                    // Navegación al '/nuevo_pago'
                    Navigator.pushNamed(context, '/nuevo_pago');
                  },
                ),
                const SizedBox(height: 15),
                _MenuOption(
                  icon: Icons.refresh,
                  text: 'Anulación',
                  onTap: () {},
                ),
                const SizedBox(height: 15),
                _MenuOption(
                  icon: Icons.store_mall_directory_outlined,
                  text: 'Agencia virtual',
                  onTap: () {},
                ),
                const SizedBox(height: 15),
                _MenuOption(
                  icon: Icons.description_outlined,
                  text: 'Total diario',
                  onTap: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Componente Reutilizable: Opciones del Menú ---

// Widget para las opciones del menú con el estilo exacto del prototipo
class _MenuOption extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;

  const _MenuOption({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  // Color principal de BDV
  static const Color bdvRed = Color(0xFFE4002B);

  @override
  Widget build(BuildContext context) {
    return Container(
      // Contenedor principal con borde y sombra sutil
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5.0),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 1)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(5.0),
          child: Row(
            children: <Widget>[
              Container(
                width: 70,
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                decoration: const BoxDecoration(
                  color: bdvRed,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(5.0),
                    bottomLeft: Radius.circular(5.0),
                  ),
                ),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(5.0),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: bdvRed, size: 30),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 20.0),
                  child: Text(
                    text,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                      color: Color.fromARGB(221, 38, 38, 38),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
