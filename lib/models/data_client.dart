class DataClient {
  DataClient({
    required this.nomeClient,
    this.cpfCnpj = '',
    this.endereco = '',
  });

  /// A partir de um documento da coleção `clientes`.
  factory DataClient.doCadastro(Map<String, dynamic> dados) {
    String campo(String nome) => '${dados[nome] ?? ''}'.trim();
    String juntar(List<String> partes, String separador) =>
        partes.where((parte) => parte.isNotEmpty).join(separador);

    final cep = campo('cep');
    return DataClient(
      nomeClient: campo('nomeCliente'),
      cpfCnpj: campo('cpfCnpj'),
      endereco: juntar([
        juntar([campo('enderco'), campo('numeroRua')], ', '),
        campo('bairro'),
        juntar([campo('cidade'), campo('estado')], '/'),
        if (cep.isNotEmpty) 'CEP $cep',
      ], ' - '),
    );
  }

  final String nomeClient;
  final String cpfCnpj;

  /// Em uma linha só, como sai no PDF.
  final String endereco;
}
