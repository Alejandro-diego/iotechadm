import 'package:flutter_test/flutter_test.dart';
import 'package:iotechadm/utils.dart';

void main() {
  const produto = ['Denon AVR-X2900HZzz', null, '21312312312312'];
  const cliente = ['JOÃO Conceição', '123.456.789-09', '(47) 99999-1234'];

  test('ignora maiúsculas e acha qualquer parte do nome', () {
    for (final busca in ['denon', 'DENON', 'x2900', 'AVR-X29', 'zzz denon']) {
      expect(Utils.combinaBusca(busca, produto), isTrue, reason: busca);
    }
    expect(Utils.combinaBusca('polk', produto), isFalse);
    expect(Utils.combinaBusca('denon polk', produto), isFalse);
  });

  test('ignora acentos e a pontuação de documentos e telefones', () {
    for (final busca in ['joao', 'conceicao', 'João', '12345678909', '4799999']) {
      expect(Utils.combinaBusca(busca, cliente), isTrue, reason: busca);
    }
    expect(Utils.combinaBusca('999991234', cliente), isTrue);
    expect(Utils.combinaBusca('123.456', cliente), isTrue);
  });

  test('busca vazia mostra tudo', () {
    expect(Utils.combinaBusca('', produto), isTrue);
    expect(Utils.combinaBusca('  ', produto), isTrue);
  });
}
