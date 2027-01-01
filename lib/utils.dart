import 'package:intl/intl.dart';

class Utils {
  static const _comAcento = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
  static const _semAcento = 'aaaaaeeeeiiiiooooouuuucn';

  /// Minúsculas, sem acentos nem pontuação de códigos e documentos.
  static String _normalizar(String texto) {
    final saida = StringBuffer();
    for (final letra in texto.toLowerCase().split('')) {
      final i = _comAcento.indexOf(letra);
      saida.write(i < 0 ? letra : _semAcento[i]);
    }
    return saida.toString().replaceAll(RegExp(r'[.\-/()]'), '');
  }

  /// Diz se todas as palavras da busca aparecem em algum dos campos.
  static bool combinaBusca(String busca, List<Object?> campos) {
    final texto = _normalizar(campos.map((c) => c ?? '').join(' | '));
    // Sem espaços, "47999991234" também encontra "(47) 99999-1234".
    final semEspacos = texto.replaceAll(' ', '');
    return _normalizar(busca)
        .split(RegExp(r'\s+'))
        .every((p) => texto.contains(p) || semEspacos.contains(p));
  }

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
