import 'package:intl/intl.dart';

class Utils {
  /// Converte um preço em número: "1.231,40", "255,00", "255.0" ou 255.
  /// Valores vazios ou inválidos viram 0.
  static double valorReal(Object? valor) {
    var texto = (valor ?? '').toString().trim();
    if (texto.contains(',')) {
      texto = texto.replaceAll('.', '').replaceAll(',', '.');
    }
    final numero = double.tryParse(texto) ?? 0.0;
    return numero.isFinite ? numero : 0.0;
  }

  static String toDateTime(DateTime dateTime) {
    final time = DateFormat.Hm('pt').format(dateTime);

    return time;
  }

  static String toDate(DateTime dateTime) {
    final date = DateFormat.yMMMMEEEEd('pt').format(dateTime);
    return date;
  }

  static String toTime(DateTime dateTime) {
    final time = DateFormat.Hm('pt').format(dateTime);
    return time;
  }

  static String toDateWhitBar(DateTime dateTime) {
    final date = DateFormat('dd/MM/yyyy').format(dateTime);
    return date;
  }
}
