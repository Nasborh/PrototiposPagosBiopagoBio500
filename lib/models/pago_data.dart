// lib/pages/pago_data.dart

class PagoData {
  final String cedula;
  final String monto;
  final String banco;
  final String instrumento;

  // Constructor que recibe todos los campos necesarios
  PagoData({
    required this.cedula,
    required this.monto,
    required this.banco,
    required this.instrumento,
  });

  // Método opcional para imprimir los datos (útil para debugging)
  @override
  String toString() {
    return 'PagoData(Cédula: $cedula, Monto: $monto, Banco: $banco, Instrumento: $instrumento)';
  }
}
