// lib/pages/banco.dart

import 'package:flutter/material.dart';
import '../models/pago_data.dart'; // Cambiado a 'pago_data.dart' (asumiendo misma carpeta)
import 'validacion.dart'; // Asegúrate de que esta ruta es correcta

// --------------------------------------------------------------------------
// --- 1. MODELO DE DATOS Y ARREGLO DE BANCOS ---
// --------------------------------------------------------------------------

class Banco {
  final String nombre;
  final String logoPath;
  final bool tieneCorriente;
  final bool tieneAhorro;
  final bool tieneMonedero;

  Banco({
    required this.nombre,
    required this.logoPath,
    this.tieneCorriente = true,
    this.tieneAhorro = true,
    this.tieneMonedero = false,
  });
}

final List<Banco> listaBancos = [
  Banco(
    nombre: 'Banco de Venezuela',
    logoPath: 'assets/BDV.png',
    tieneMonedero: false,
  ),
  Banco(
    nombre: 'Plataforma Patria',
    logoPath: 'assets/patria.png',
    tieneCorriente: false,
    tieneAhorro: false,
    tieneMonedero: true,
  ),
  Banco(nombre: 'Banesco', logoPath: 'assets/BANESCO.png'),
  Banco(nombre: 'Banco Provincial', logoPath: 'assets/provincial.png'),
  Banco(nombre: 'Mercantil', logoPath: 'assets/mercantil.png'),
  Banco(nombre: 'BNC', logoPath: 'assets/bnc.png'),
  Banco(nombre: 'BDT', logoPath: 'assets/bdt.png'),
  Banco(nombre: 'Bancamiga', logoPath: 'assets/bancamiga.png'),
  Banco(nombre: 'Banco del Tesoro', logoPath: 'assets/tesoro.png'),
  Banco(nombre: 'BANFANB', logoPath: 'assets/banfanb.png'),
  Banco(nombre: 'Banplus', logoPath: 'assets/banplus.png'),
  Banco(nombre: 'Bancaribe', logoPath: 'assets/bancaribe.png'),
  Banco(nombre: 'Banco Exterior', logoPath: 'assets/exterior.jpg'),
  Banco(nombre: 'Banco Caroní', logoPath: 'assets/caroni.png'),
  Banco(nombre: 'Banco Fondo Común', logoPath: 'assets/bfc.png'),
  Banco(nombre: 'Venezolano de Crédito', logoPath: 'assets/vdc.png'),
  Banco(nombre: 'Banco Activo', logoPath: 'assets/activo.png'),
  Banco(nombre: 'Banco Plaza', logoPath: 'assets/plaza.png'),
  Banco(nombre: '100% Banco', logoPath: 'assets/100banco.png'),
  Banco(nombre: 'Bancrecer', logoPath: 'assets/bancrecer.png'),
  Banco(nombre: 'Del Sur', logoPath: 'assets/delsur.png'),
  Banco(nombre: 'R4', logoPath: 'assets/r4.png'),
];

// --------------------------------------------------------------------------
// --- 2. WIDGET DE LA PANTALLA (RECIBE CÉDULA Y MONTO) ---
// --------------------------------------------------------------------------

class BancoScreen extends StatefulWidget {
  final String cedula;
  final String monto;

  const BancoScreen({super.key, required this.cedula, required this.monto});

  @override
  State<BancoScreen> createState() => _BancoScreenState();
}

class _BancoScreenState extends State<BancoScreen> {
  static const Color bdvRed = Color(0xFFE4002B);
  static const Color bdvDarkGray = Color.fromARGB(255, 152, 152, 152);

  // Fondo de la pantalla: Se cambió de Colors.grey[50] a un gris más oscuro
  static const Color backgroundDarkerGray = Color.fromARGB(
    255,
    244,
    241,
    241,
  ); // Ejemplo de un gris más oscuro que 50

  // Variables de Estado para la lógica de selección
  String? _selectedBankName;
  String? _selectedAccountType;

  // Variable de estado para el mensaje de error de selección
  String? _bankErrorText;

  // Variables para la lógica de búsqueda
  final TextEditingController _searchController = TextEditingController();
  List<Banco> _filteredBancos = [];

  // Mapa para rastrear el estado de expansión del BDV
  Map<String, bool> _isExpanded = {};

  @override
  void initState() {
    super.initState();
    _filteredBancos = listaBancos;
    _searchController.addListener(_filterBancos);
    _isExpanded['Banco de Venezuela'] = false;
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterBancos);
    _searchController.dispose();
    super.dispose();
  }

  void _filterBancos() {
    final query = _searchController.text.toLowerCase();

    setState(() {
      // Limpiamos el error al empezar a escribir
      _bankErrorText = null;

      if (query.isEmpty) {
        _filteredBancos = listaBancos;
      } else {
        _filteredBancos = listaBancos.where((bank) {
          return bank.nombre.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  // Lógica de navegación y validación
  void _navigateToValidation() {
    // 1. Limpiamos el error
    setState(() {
      _bankErrorText = null;
    });

    if (_selectedBankName != null && _selectedAccountType != null) {
      // Si la selección es válida, navegamos
      final PagoData dataToSend = PagoData(
        banco: _selectedBankName!,
        instrumento: _selectedAccountType!,
        cedula: widget.cedula,
        monto: widget.monto,
      );

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ValidacionScreen(pagoData: dataToSend),
        ),
      );
    } else {
      // Si la selección es inválida, mostramos el error
      setState(() {
        _bankErrorText = 'Debe seleccionar un banco y un tipo de cuenta';
      });
    }
  }

  // Widget auxiliar para los botones de cuenta (Corriente/Ahorro/Monedero)
  Widget _buildAccountButton(String type, String bankName) {
    final bool isSelected =
        _selectedBankName == bankName && _selectedAccountType == type;

    const Color selectedColor = bdvDarkGray;

    Color buttonColor = isSelected ? selectedColor : Colors.grey[300]!;

    Color textColor = isSelected ? Colors.white : Colors.black87;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedBankName = bankName;
          _selectedAccountType = type;
          // Limpiamos el error al seleccionar un banco
          _bankErrorText = null;
          // Si seleccionamos una cuenta regular, aseguramos que la expansión se cierre
          if (_isExpanded.containsKey(bankName)) {
            _isExpanded[bankName] = false;
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: buttonColor,
          borderRadius: BorderRadius.circular(5.0),
        ),
        child: Text(
          type,
          style: TextStyle(
            color: textColor,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // Widget auxiliar para cada fila de banco
  Widget _buildBankRow(Banco bank) {
    final bool expanded = _isExpanded[bank.nombre] ?? false;

    final List<String> bdvExtraOptions = [
      'Crédito Visa',
      'Crédito Mastercard',
      'Mastercard Digital',
      'Tarjeta clave prepagada',
      'Misiones Socialistas',
      'Valeven',
    ];

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.0),
        // Se usa Colors.white para que no haya borde visible con el fondo blanco del container.
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Column(
        children: [
          // 1. ENCABEZADO PRINCIPAL (Row)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: <Widget>[
                // Logo del Banco
                Image.asset(
                  bank.logoPath,
                  width: 30,
                  height: 30,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(Icons.error_outline, color: bdvRed, size: 30);
                  },
                ),
                const SizedBox(width: 10),

                // Nombre del Banco
                Expanded(
                  child: Text(
                    bank.nombre,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[700],
                    ),
                  ),
                ),

                // Botones de Cuenta Corriente/Ahorro/Monedero
                if (bank.tieneCorriente)
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: _buildAccountButton('Corriente', bank.nombre),
                  ),

                if (bank.tieneAhorro)
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: _buildAccountButton('Ahorro', bank.nombre),
                  ),

                if (bank.tieneMonedero)
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: _buildAccountButton('Monedero', bank.nombre),
                  ),

                // Botón de Expansión/Contracción para Banco de Venezuela
                if (bank.nombre == 'Banco de Venezuela')
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _isExpanded[bank.nombre] = !expanded;

                        // Si se expande, deseleccionar cualquier opción de cuenta principal para evitar ambigüedad
                        // Esto asegura que el usuario elija una de las opciones desplegadas o se quede sin selección
                        if (expanded == false) {
                          _selectedBankName = null;
                          _selectedAccountType = null;
                        }
                      });
                    },
                    child: Icon(
                      expanded
                          ? Icons.keyboard_arrow_up
                          : Icons.add_circle_outline,
                      color: Colors.grey[700],
                      size: 24,
                    ),
                  ),
              ],
            ),
          ),

          // 2. CONTENIDO EXPANDIBLE (Botones adicionales)
          if (bank.nombre == 'Banco de Venezuela' && expanded)
            Padding(
              padding: const EdgeInsets.only(
                left: 12,
                right: 12,
                top: 8,
                bottom: 8,
              ),
              // Usamos Column y Container para que sea un botón por fila (ancho completo)
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: bdvExtraOptions.map((option) {
                  final bool isSelected =
                      _selectedBankName == bank.nombre &&
                      _selectedAccountType == option;

                  return Padding(
                    padding: const EdgeInsets.only(
                      bottom: 8.0,
                    ), // Espacio entre botones
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedBankName = bank.nombre;
                          _selectedAccountType = option;
                          // Limpiamos el error al seleccionar
                          _bankErrorText = null;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical:
                              10, // Aumentado el padding vertical para que parezca un botón de ancho completo
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? bdvDarkGray : Colors.grey[300],
                          borderRadius: BorderRadius.circular(
                            8.0,
                          ), // Borde ligeramente redondeado
                        ),
                        alignment: Alignment
                            .centerLeft, // Alinear el texto a la izquierda
                        child: Text(
                          option,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Se usó el gris más oscuro para el fondo
      backgroundColor: backgroundDarkerGray,
      appBar: AppBar(
        backgroundColor: bdvRed,
        title: const Text(
          'BiopagoBDV',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  // <<< TÍTULO CENTRADO >>>
                  child: Text(
                    'Seleccione el medio de pago',
                    style: const TextStyle(
                      color: bdvRed,
                      fontSize: 22,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 15),

                // Campo de Búsqueda
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Ingrese el código o nombre del banco',
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    // CAMBIO REALIZADO: Fondo blanco para el buscador
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 15,
                    ),
                    isDense: true,
                  ),
                ),

                // <<< MENSAJE DE ERROR MANUAL (Debajo del buscador) >>>
                if (_bankErrorText != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10.0),
                    child: Text(
                      _bankErrorText!,
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                const SizedBox(height: 20),

                // Lista de Bancos
                ..._filteredBancos.map((bank) => _buildBankRow(bank)).toList(),

                // Mostrar mensaje si no hay resultados
                if (_filteredBancos.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40.0),
                    child: Center(
                      child: Text(
                        'No se encontraron bancos con ese nombre.',
                        style: TextStyle(color: Colors.grey[600], fontSize: 16),
                      ),
                    ),
                  ),

                const SizedBox(
                  height: 80,
                ), // Espacio extra para que el botón fijo no cubra el contenido
              ],
            ),
          ),

          // Botón de Continuar Fijo en la parte inferior
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.only(
                left: 20,
                right: 20,
                top: 10,
                bottom: 10,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed:
                      _navigateToValidation, // <<< Llamamos a la función de validación
                  style: ElevatedButton.styleFrom(
                    backgroundColor: bdvRed,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: const Text(
                    'CONTINUAR',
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
