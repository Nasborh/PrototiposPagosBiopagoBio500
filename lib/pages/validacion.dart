// lib/pages/validacion.dart

import 'dart:async';
import 'package:flutter/material.dart';
// Asegúrate de que PagoData exista en tu carpeta models/
import '../models/pago_data.dart';
// Asegúrate de tener este archivo 'exit.dart' creado
import 'exit.dart';

class ValidacionScreen extends StatefulWidget {
  static const Color bdvRed = Color(0xFFE4002B);
  static const Color bdvDarkGray = Color(0xFF616161);
  static final Color biometricsBackgroundColor = Colors.grey[200]!;

  // Constantes para la alineación
  static const double iconSize = 28.0;
  static const double iconMargin = 10.0;
  static const double detailsHorizontalPadding = iconSize + iconMargin;

  final PagoData pagoData;

  const ValidacionScreen({super.key, required this.pagoData});

  @override
  State<ValidacionScreen> createState() => _ValidacionScreenState();
}

class _ValidacionScreenState extends State<ValidacionScreen> {
  bool _isProcessing = false;
  Timer? _processingTimer;
  Timer? _redirectionTimer;

  // TIEMPOS AJUSTADOS
  static const int processingDelaySeconds = 4;
  static const int redirectionDelaySeconds = 4;

  @override
  void initState() {
    super.initState();
    _startValidationTimers();
  }

  @override
  void dispose() {
    _processingTimer?.cancel();
    _redirectionTimer?.cancel();
    super.dispose();
  }

  void _startValidationTimers() {
    _processingTimer = Timer(
      const Duration(seconds: processingDelaySeconds),
      () {
        if (mounted) {
          setState(() {
            _isProcessing = true; // El overlay aparece
          });

          _redirectionTimer = Timer(
            const Duration(seconds: redirectionDelaySeconds),
            () {
              if (mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => ExitScreen(pagoData: widget.pagoData),
                  ),
                );
              }
            },
          );
        }
      },
    );
  }

  void _cancelProcess() {
    _processingTimer?.cancel();
    _redirectionTimer?.cancel();
    Navigator.pop(context); // Vuelve a la pantalla anterior
  }

  // Widget auxiliar para cada sección de información (Cliente / Pago)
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
              Icon(
                icon,
                color: ValidacionScreen.bdvDarkGray,
                size: ValidacionScreen.iconSize,
              ),
              const SizedBox(width: ValidacionScreen.iconMargin),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: ValidacionScreen.bdvDarkGray,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(
              left: ValidacionScreen.detailsHorizontalPadding,
            ),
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

  // Widget para la sección de Captura de Huella
  Widget _buildBiometricsCard() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: ValidacionScreen.biometricsBackgroundColor,
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            'assets/huella_capturando.png',
            width: 70,
            height: 70,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: 70,
                height: 70,
                color: Colors.grey[300],
                child: Center(
                  child: Text(
                    'Huella',
                    style: TextStyle(
                      color: ValidacionScreen.bdvRed,
                      fontSize: 10,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 15),
          const Expanded(
            child: Text(
              'Verifique la información y coloque el pulgar o índice en el Captahuellas',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: ValidacionScreen.bdvDarkGray,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget Overlay "Procesando"
  Widget _buildProcessingOverlay() {
    if (!_isProcessing) return const SizedBox.shrink();

    return Positioned.fill(
      // Se utiliza Colors.transparent para que el fondo sea invisible
      child: Container(
        color: Colors.transparent, // Fondo completamente transparente
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.black87, // Color de la caja de diálogo
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    ValidacionScreen.bdvRed,
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  'Procesando',
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],

      // *** AJUSTE CLAVE 1: Permite que el body se extienda detrás del AppBar ***
      extendBodyBehindAppBar: true,

      // *** AJUSTE CLAVE 2: Permite que el body se extienda detrás del bottomNavigationBar ***
      extendBody: true,

      appBar: AppBar(
        // Opacidad completa, el Overlay lo cubrirá
        backgroundColor: ValidacionScreen.bdvRed,
        title: const Text(
          'BiopagoBDV',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: Stack(
        children: [
          // 1. Contenido principal (Scrollable)
          SingleChildScrollView(
            // *** AJUSTE CLAVE 3: Padding superior para mover el contenido debajo del AppBar ***
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + kToolbarHeight + 20.0,
              left: 20.0,
              right: 20.0,
              bottom: 20.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _buildBiometricsCard(),
                const SizedBox(height: 10),
                _buildInfoCard(
                  icon: Icons.person_outline,
                  title: 'Información del cliente',
                  details: [
                    const MapEntry('Tipo', 'Persona Natural'),
                    MapEntry('Cédula', widget.pagoData.cedula),
                  ],
                ),
                const SizedBox(height: 10),
                _buildInfoCard(
                  icon: Icons.payment,
                  title: 'Información del pago',
                  details: [
                    MapEntry('Medio de pago', widget.pagoData.banco),
                    MapEntry('Instrumento', widget.pagoData.instrumento),
                    MapEntry('Monto', widget.pagoData.monto),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),

          // 2. El Overlay de Procesando, que ahora solo muestra la caja de diálogo
          _buildProcessingOverlay(),
        ],
      ),

      // 3. Botón de CANCELAR Fijo en la parte inferior
      bottomNavigationBar: Container(
        color: Colors.white,
        padding: EdgeInsets.only(
          left: 20.0,
          right: 20.0,
          top: 10.0,
          bottom: MediaQuery.of(context).padding.bottom + 10.0,
        ),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            // Se deshabilita si está procesando
            onPressed: _isProcessing ? null : _cancelProcess,
            style: ElevatedButton.styleFrom(
              backgroundColor: ValidacionScreen.bdvRed,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5.0),
              ),
              padding: const EdgeInsets.symmetric(vertical: 15),
              disabledBackgroundColor: ValidacionScreen.bdvRed.withOpacity(0.5),
            ),
            child: const Text(
              'CANCELAR',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
