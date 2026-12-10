class DataProduto {
  String description;
  String codigo;
  String precioDeVendaTotalDeItens;
  int quantidade;
  int stock;
  String precoUnitario;

  DataProduto(
      {required this.description,
      required  this.precoUnitario,
      required this.stock,
      required this.quantidade,
      required this.codigo,
      required this.precioDeVendaTotalDeItens});
}
