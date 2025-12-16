import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
// Asegúrate de que este archivo 'banco.dart' exista en lib/pages/
import 'banco.dart';

// --------------------------------------------------------------------------
// --- FORMATTERS PERSONALIZADOS (ID y MONTO TIPO CALCULADORA) ---
// --------------------------------------------------------------------------

class CurrencyInputFormatter extends TextInputFormatter {
  final NumberFormat formatter = NumberFormat.currency(
    locale: 'es_ES',
    symbol: '',
    decimalDigits: 2,
  );

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String digitsOnly = newValue.text.replaceAll(RegExp(r'[^\d]'), '');

    if (newValue.text.length < oldValue.text.length) {
      if (digitsOnly.isNotEmpty) {
        String newDigitsOnly = digitsOnly.substring(0, digitsOnly.length);
        return newValue.copyWith(text: formattedDigits(newDigitsOnly));
      } else {
        return newValue.copyWith(
          text: '0,00',
          selection: const TextSelection.collapsed(offset: 4),
        );
      }
    }

    if (digitsOnly.isEmpty) {
      return newValue.copyWith(text: '0,00');
    }

    if (digitsOnly.length > 10) {
      digitsOnly = digitsOnly.substring(0, 10);
    }

    String formattedText = formattedDigits(digitsOnly);

    return newValue.copyWith(
      text: formattedText,
      selection: TextSelection.collapsed(offset: formattedText.length),
    );
  }

  String formattedDigits(String digits) {
    if (digits.isEmpty) {
      return '0,00';
    }
    double value = int.parse(digits) / 100;
    return formatter.format(value).trim();
  }
}

class IDInputFormatter extends TextInputFormatter {
  final NumberFormat formatter = NumberFormat('#,###', 'es_ES');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }
    String digitsOnly = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.isEmpty ||
        digitsOnly == oldValue.text.replaceAll(RegExp(r'[^\d]'), '')) {
      return newValue;
    }

    // Limitar la longitud de la cédula para evitar overflow
    if (digitsOnly.length > 9) {
      digitsOnly = digitsOnly.substring(0, 9);
    }

    int value = int.tryParse(digitsOnly) ?? 0;
    String formattedText = formatter.format(value);

    return newValue.copyWith(
      text: formattedText,
      selection: TextSelection.collapsed(offset: formattedText.length),
    );
  }
}

// --------------------------------------------------------------------------
// --- WIDGET PRINCIPAL DE LA PANTALLA (MODIFICADO) ---
// --------------------------------------------------------------------------

class NuevoPagoScreen extends StatefulWidget {
  const NuevoPagoScreen({super.key});

  @override
  State<NuevoPagoScreen> createState() => _NuevoPagoScreenState();
}

class _NuevoPagoScreenState extends State<NuevoPagoScreen> {
  static const Color bdvRed = Color(0xFFE4002B);

  // Variables de estado
  String _selectedBuyerType = 'Natural';
  String _selectedIdPrefix = 'V';
  String _selectedCurrency = 'Bs.';

  // Variables de estado para manejar errores manuales
  String? _idErrorText;
  String? _amountErrorText;

  // Controladores
  final TextEditingController _buyerIdController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _amountController.text = '0,00';
  }

  @override
  void dispose() {
    _buyerIdController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  // <<< FUNCIÓN DE ENVÍO Y VALIDACIÓN MANUAL >>>
  void _submitForm() {
    // 1. Limpiamos los errores anteriores y preparamos las variables
    setState(() {
      _idErrorText = null;
      _amountErrorText = null;
    });

    bool isValid = true;
    // Quita los puntos de formato al número de cédula para poder validarlo
    String idNumberClean = _buyerIdController.text.replaceAll('.', '');
    String amountDigits = _amountController.text.replaceAll(
      RegExp(r'[^\d]'),
      '',
    );

    // 2. Validación del ID (Cédula/Rif)
    if (idNumberClean.isEmpty || idNumberClean == '0') {
      setState(() {
        _idErrorText = 'Debe ingresar un número de identificación válido.';
      });
      isValid = false;
    }
    // VALIDACIÓN: Mínimo 5 caracteres
    else if (idNumberClean.length < 5) {
      setState(() {
        _idErrorText =
            'El número de identificación debe tener un mínimo de 5 dígitos.';
      });
      isValid = false;
    }

    // 3. Validación del Monto (Debe ser mayor a 0,00)
    int amountValue = int.tryParse(amountDigits) ?? 0;

    if (amountValue <= 0) {
      setState(() {
        _amountErrorText = 'El monto debe ser mayor a 0,00.';
      });
      isValid = false;
    }

    if (!isValid) {
      return; // Si isValid es false, la función termina aquí.
    }

    // --- CÓDIGO DE NAVEGACIÓN (Solo se ejecuta si es válido) ---

    String idPrefix = _selectedIdPrefix;
    String fullId = '$idPrefix-$idNumberClean';

    String realAmountDisplay;
    try {
      double value = amountValue / 100;
      realAmountDisplay = NumberFormat.currency(
        locale: 'es_ES',
        symbol: '',
        decimalDigits: 2,
      ).format(value).trim();
    } catch (e) {
      realAmountDisplay = '0,00';
    }

    // Navegación a la pantalla BancoScreen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BancoScreen(
          cedula: fullId,
          monto: '$_selectedCurrency $realAmountDisplay',
        ),
      ),
    );
  }
  // <<< FIN DE LA FUNCIÓN DE ENVÍO >>>

  // Widget auxiliar para los botones de prefijo (V, E, J, G, etc.)
  Widget _buildPrefixButton(String text) {
    final bool isSelected = _selectedIdPrefix == text;

    bool isDisabled =
        (_selectedBuyerType == 'Natural' && !['V', 'E'].contains(text)) ||
        (_selectedBuyerType == 'Jurídico' && !['J', 'G'].contains(text));

    return GestureDetector(
      onTap: isDisabled
          ? null
          : () {
              setState(() {
                _selectedIdPrefix = text;
              });
            },
      child: Container(
        width: 40,
        height: 35,
        decoration: BoxDecoration(
          color: isSelected && !isDisabled ? bdvRed : Colors.grey[200],
          borderRadius: BorderRadius.circular(5.0),
          border: Border.all(
            color: isSelected && !isDisabled ? bdvRed : Colors.transparent,
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              color: isSelected && !isDisabled ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w500,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }

  // Widget que maneja la lógica de mostrar V/E o J/G
  Widget _buildIdPrefixButtons() {
    final List<String> prefixes = _selectedBuyerType == 'Natural'
        ? ['V', 'E']
        : ['J', 'G'];

    return Row(
      children: prefixes
          .map(
            (prefix) => Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: _buildPrefixButton(prefix),
            ),
          )
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Obtenemos la altura del teclado
    // final double keyboardHeight = MediaQuery.of(context).viewInsets.bottom; // Ya no es necesaria

    return Scaffold(
      // Permite que el contenido se desplace cuando aparece el teclado
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: bdvRed,
        title: const Text(
          'BiopagoBDV',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      // --- CONTENIDO PRINCIPAL REESTRUCTURADO ---
      body: Column(
        children: <Widget>[
          // 1. Contenido principal (desplazable)
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Center(
                    child: Text(
                      'Datos de compra',
                      style: TextStyle(
                        color: bdvRed,
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Sección del Comprador
                  _TextInputSection(
                    title: 'Comprador',
                    content: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _BuyerTypeSelection(
                          selectedBuyerType: _selectedBuyerType,
                          onTypeSelected: (type) {
                            setState(() {
                              _selectedBuyerType = type;
                              _selectedIdPrefix = type == 'Natural' ? 'V' : 'J';
                              _buyerIdController.clear();
                              _idErrorText = null;
                            });
                          },
                        ),
                        const SizedBox(height: 15),
                        Row(
                          children: [
                            _buildIdPrefixButtons(),
                            const SizedBox(width: 7),

                            // Campo de texto para el número de identificación (ID)
                            Expanded(
                              child: TextField(
                                controller: _buyerIdController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [IDInputFormatter()],
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide.none,
                                  ),
                                  filled: true,
                                  fillColor: Colors.grey[200],
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  isDense: true,
                                ),
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                        ),

                        // <<< ERROR DE ID MANUAL >>>
                        if (_idErrorText != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 5.0, left: 0),
                            child: Text(
                              _idErrorText!,
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Sección del Monto
                  _TextInputSection(
                    title: 'Monto',
                    content: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _CurrencySelection(
                              selectedCurrency: _selectedCurrency,
                              onCurrencySelected: (currency) {
                                setState(() {
                                  _selectedCurrency = currency;
                                });
                              },
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: TextField(
                                controller: _amountController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [CurrencyInputFormatter()],
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide.none,
                                  ),
                                  filled: true,
                                  fillColor: Colors.grey[200],
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  isDense: true,
                                ),
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                        // <<< ERROR DE MONTO MANUAL >>>
                        if (_amountErrorText != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 5.0),
                            child: Text(
                              _amountErrorText!,
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Pequeño espacio para evitar que el último campo de texto quede pegado al botón cuando no hay teclado
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),

          // 2. Botón de Continuar (Fijo y se mueve con el teclado)
          // CORRECCIÓN: Se utiliza un Padding fijo ya que Scaffold maneja el ajuste por la aparición del teclado.
          Padding(
            padding: const EdgeInsets.only(
              left: 20.0,
              right: 20.0,
              top: 10.0,
              bottom: 10.0, // <-- Se usa un padding fijo.
            ),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _submitForm,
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
        ],
      ),
    );
  }
}

// --------------------------------------------------------------------------
// --- COMPONENTES REUTILIZABLES ---
// --------------------------------------------------------------------------

class _BuyerTypeSelection extends StatelessWidget {
  final String selectedBuyerType;
  final ValueChanged<String> onTypeSelected;
  static const Color bdvRed = Color(0xFFE4002B);

  const _BuyerTypeSelection({
    required this.selectedBuyerType,
    required this.onTypeSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildTypeOption(context, 'Natural', Icons.person_outline),
        _buildTypeOption(context, 'Jurídico', Icons.business),
      ],
    );
  }

  Widget _buildTypeOption(BuildContext context, String type, IconData icon) {
    final bool isSelected = selectedBuyerType == type;
    return GestureDetector(
      onTap: () => onTypeSelected(type),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? bdvRed : Colors.grey[400]!,
                width: 1.5,
              ),
            ),
            child: Icon(
              icon,
              color: isSelected ? bdvRed : Colors.grey[600],
              size: 30,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            type,
            style: TextStyle(
              color: isSelected ? bdvRed : Colors.grey[700],
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrencySelection extends StatelessWidget {
  final String selectedCurrency;
  final ValueChanged<String> onCurrencySelected;
  static const Color bdvRed = Color(0xFFE4002B);

  const _CurrencySelection({
    required this.selectedCurrency,
    required this.onCurrencySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildCurrencyButton('Bs.'),
        const SizedBox(width: 8),
        _buildCurrencyButton('\$'),
        const SizedBox(width: 8),
        _buildCurrencyButton('€'),
      ],
    );
  }

  Widget _buildCurrencyButton(String currency) {
    final bool isSelected = selectedCurrency == currency;
    return GestureDetector(
      onTap: () => onCurrencySelected(currency),
      child: Container(
        width: 45,
        height: 35,
        decoration: BoxDecoration(
          color: isSelected ? bdvRed : Colors.grey[200],
          borderRadius: BorderRadius.circular(5.0),
          border: Border.all(
            color: isSelected ? bdvRed : Colors.transparent,
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            currency,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w500,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}

class _TextInputSection extends StatelessWidget {
  final String title;
  final Widget content;
  static const Color bdvRed = Color(0xFFE4002B);

  const _TextInputSection({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.0),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color.fromARGB(221, 59, 59, 59),
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Divider(color: Colors.grey, height: 20),
          content,
        ],
      ),
    );
  }
}
