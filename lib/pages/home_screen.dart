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
      // Usamos un color ligeramente diferente si la imagen de fondo no cubre por completo
      backgroundColor: Colors.grey[50],
      // 1. App Bar Roja (Mantenida por contexto del banco)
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
          // 3. Fondo con la imagen 'assets/fondo.png'
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/fondo.png'), // Ruta de la imagen
                fit: BoxFit.cover, // Ajuste para cubrir toda el área
                // Alineación para priorizar la parte inferior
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
                // Título "BiopagoBDV"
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

                // Opciones del Menú (Ajustadas para la nueva apariencia)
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
        color: Colors.transparent, // Permite que el InkWell sea transparente
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(5.0),
          child: Row(
            children: <Widget>[
              // Columna de Icono (Lateral Rojo)
              Container(
                width: 70, // Ancho de la sección del icono
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                decoration: const BoxDecoration(
                  color: bdvRed,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(5.0),
                    bottomLeft: Radius.circular(5.0),
                  ),
                ),
                child: Center(
                  // Contenedor circular blanco
                  child: Container(
                    padding: const EdgeInsets.all(5.0), // Espaciado del círculo
                    decoration: const BoxDecoration(
                      color: Colors.white, // Color del círculo
                      shape: BoxShape.circle, // Forma circular
                    ),
                    child: Icon(
                      icon,
                      color: bdvRed, // Color del icono: Rojo BDV
                      size: 30, // Tamaño del icono ajustado al círculo
                    ),
                  ),
                ),
              ),
              // Texto de la opción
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
