// lib/pages/exit.dart

import 'package:flutter/material.dart';
import '../models/pago_data.dart';

class ExitScreen extends StatelessWidget {
  static const Color bdvRed = Color(0xFFE4002B);
  static const Color bdvDarkGray = Color(0xFF616161);
  static const Color bdvGreen = Color(0xFF00B000);

  // Constantes de diseño
  static const double iconSize = 28.0;
  static const double iconMargin = 10.0;
  static const double detailsHorizontalPadding = iconSize + iconMargin;
  final PagoData pagoData;
  final String codigoAutorizacion;

  const ExitScreen({
    super.key,
    required this.pagoData,
    this.codigoAutorizacion = '263282', // Dato simulado
  });

  // Widget auxiliar para las tarjetas de Información (Cliente / Pago)
  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required List<MapEntry<String, String>> details,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: bdvDarkGray, size: iconSize),
              const SizedBox(width: iconMargin),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: bdvDarkGray,
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.only(left: detailsHorizontalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                ...details.map(
                  (detail) => Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      '${detail.key}: ${detail.value}',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey[600],
                        height: 1.4,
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

  // Widget para el indicador de Compra Aceptada
  Widget _buildSuccessIndicator() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 6, 92, 6),
        borderRadius: BorderRadius.circular(5.0),
      ),
      child: const Row(
        children: [
          Icon(Icons.check_circle, color: Colors.white, size: 28),
          SizedBox(width: 10),
          Text(
            'Compra aceptada',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Widget para mostrar el Monto
  Widget _buildAmountCard() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: Text(
          pagoData.monto,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.normal,
            color: Color.fromARGB(255, 51, 60, 185),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color bottomContainerColor = Colors.grey[50]!;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: bdvRed,
        leading: const Icon(Icons.menu, color: Colors.white),
        title: const Text(
          'BiopagoBDV',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Stack(
        children: [
          // 1. Contenido desplazable (ScrollView)
          SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // 1. Indicador de Compra Aceptada
                _buildSuccessIndicator(),

                // 2. Monto total
                _buildAmountCard(),
                const SizedBox(height: 2),

                // 3. Información del Cliente
                _buildInfoCard(
                  icon: Icons.person_outline,
                  title: 'Información del cliente',
                  details: [
                    const MapEntry('Tipo', 'Persona Natural'),
                    MapEntry('Cédula', pagoData.cedula),
                  ],
                ),
                const SizedBox(height: 2),

                // 4. Información del Pago (con Código de autorización)
                _buildInfoCard(
                  icon: Icons.credit_card, // Icono de tarjeta/pago
                  title: 'Información del pago',
                  details: [
                    MapEntry('Medio de pago', pagoData.banco),
                    MapEntry('Instrumento', pagoData.instrumento),
                    MapEntry('Monto', pagoData.monto),
                    MapEntry(
                      'Código de autorización',
                      codigoAutorizacion,
                    ), // Dato simulado
                  ],
                ),
                const SizedBox(height: 200),
              ],
            ),
          ),

          // 2. Botón fijo en la parte inferior (Volver o Menú Principal)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              // Fondo gris claro
              color: bottomContainerColor,

              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 10,
                bottom: 10 + MediaQuery.of(context).padding.bottom, // CLAVE
              ),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: bdvRed,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: const Text(
                    'MENÚ PRINCIPAL',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
