

import 'package:iotechadm/models/data_client.dart';
import 'package:material_ui/material_ui.dart';

class DataClienteProvider with ChangeNotifier {
  DataClient? _dataClient;

  DataClient? get dataClientProvider => _dataClient;

  void addClient(DataClient datosClientes) {
    _dataClient = datosClientes;

    notifyListeners();
  }

  void clear() {
    _dataClient = null;
    notifyListeners();
  }
}
