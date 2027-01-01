
import 'package:iotechadm/models/data_produto.dart';
import 'package:material_ui/material_ui.dart';

class DataProdutoProvider with ChangeNotifier {
  final List<DataProduto> _listprodutos = [];


  List<DataProduto> get produtosItem {
    return _listprodutos;
  }

  void addItem(DataProduto itemData) {
    _listprodutos.add(itemData);
    notifyListeners();
  }

  void removeItem(DataProduto itemData) {
    _listprodutos.remove(itemData);
    notifyListeners();
  }

  void clear() {
    _listprodutos.clear();
    notifyListeners();
  }

}