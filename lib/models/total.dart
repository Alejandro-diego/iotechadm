import 'package:iotechadm/utils.dart';
import 'package:material_ui/material_ui.dart';

class TotalPrice with ChangeNotifier {
  List<double> valores = [];

  double _percentual = 0.0;

  // Arredonda para centavos, evitando sobras como 0,000001 ao remover itens.
  double get total => _centavos(valores.fold(0.0, (soma, v) => soma + v));
  double get desconto => _centavos(total * _percentual / 100);
  double get percentual => _percentual;

  static double _centavos(double valor) => (valor * 100).round() / 100;

  void clearValores() {
    valores = [];
    _percentual = 0.0;
    notifyListeners();
  }

  /// Campo vazio ou inválido conta como 0%. O limite é 100%.
  void porcentualChangue(String value) {
    _percentual = Utils.valorReal(value).clamp(0.0, 100.0);
    notifyListeners();
  }

  void addTotal(double valor) {
    valores.add(valor);
    notifyListeners();
  }
}
