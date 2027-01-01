class DataProduto {
  String description;
  String codigo;
  String precioDeVendaTotalDeItens;
  int quantidade;
  int stock;
  String precoUnitario;

  /// Id do produto no banco, usado para baixar o estoque na venda.
  String documentId;

  DataProduto(
      {required this.description,
      required  this.precoUnitario,
      required this.stock,
      required this.quantidade,
      required this.codigo,
      required this.precioDeVendaTotalDeItens,
      this.documentId = ''});
}
