import 'package:flutter_test/flutter_test.dart';
import 'package:iotechadm/models/data_client.dart';

void main() {
  test('monta o endereço em uma linha', () {
    final cliente = DataClient.doCadastro({
      'nomeCliente': 'Maria',
      'cpfCnpj': '12.345.678/0001-95',
      'enderco': 'Rua A',
      'numeroRua': '10',
      'bairro': 'Centro',
      'cidade': 'Porto Belo',
      'estado': 'SC',
      'cep': '88.210-000',
    });
    expect(cliente.cpfCnpj, '12.345.678/0001-95');
    expect(
      cliente.endereco,
      'Rua A, 10 - Centro - Porto Belo/SC - CEP 88.210-000',
    );
  });

  test('pula os campos que faltam no cadastro', () {
    final cliente = DataClient.doCadastro({
      'nomeCliente': 'Maria',
      'enderco': 'Rua A',
      'bairro': '',
      'cidade': 'Porto Belo',
    });
    expect(cliente.endereco, 'Rua A - Porto Belo');
    expect(cliente.cpfCnpj, '');
    expect(DataClient.doCadastro({'nomeCliente': 'Maria'}).endereco, '');
  });
}
