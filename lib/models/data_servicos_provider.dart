
import 'package:material_ui/material_ui.dart';

import 'data_servicos.dart';

class DataServicosProvider with ChangeNotifier {
  final List<DataServicos> _listServicos = [];

  List<DataServicos> get servicoItem {
    return _listServicos;
  }

  void addServico(DataServicos datosServicos) {
    _listServicos.add(datosServicos);
    notifyListeners();
  }
void removeServico(DataServicos datosServicos) {
    _listServicos.remove(datosServicos);
    notifyListeners();
  }

  void clear() {
    _listServicos.clear();
    notifyListeners();
  }


}
