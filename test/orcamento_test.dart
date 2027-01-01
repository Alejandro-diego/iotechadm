import 'package:flutter_test/flutter_test.dart';
import 'package:iotechadm/models/total.dart';
import 'package:iotechadm/utils.dart';

void main() {
  test('valorReal entende os formatos de preço usados no app', () {
    expect(Utils.valorReal('1.231,40'), 1231.40);
    expect(Utils.valorReal('1.000.000,00'), 1000000);
    expect(Utils.valorReal('255,00'), 255);
    expect(Utils.valorReal('255.0'), 255);
    expect(Utils.valorReal(255), 255);
    expect(Utils.valorReal('0,0'), 0);
    expect(Utils.valorReal(''), 0);
    expect(Utils.valorReal(null), 0);
    expect(Utils.valorReal('abc'), 0);
  });

  test('o desconto acompanha a inclusão e a remoção de itens', () {
    final total = TotalPrice()
      ..addTotal(100)
      ..porcentualChangue('10');
    expect(total.desconto, 10);

    total.addTotal(1231.40);
    expect(total.total, 1331.40);
    expect(total.desconto, 133.14);

    total.addTotal(-100);
    expect(total.total, 1231.40);
    expect(total.desconto, 123.14);
  });

  test('apagar o desconto volta a 0 e o limite é 100%', () {
    final total = TotalPrice()
      ..addTotal(200)
      ..porcentualChangue('10,5');
    expect(total.desconto, 21);
    total.porcentualChangue('');
    expect(total.desconto, 0);
    total.porcentualChangue('150');
    expect(total.desconto, 200);
  });

  test('remover todos os itens zera o total, sem sobra de centavos', () {
    final total = TotalPrice()
      ..addTotal(0.1)
      ..addTotal(0.2)
      ..addTotal(-0.1)
      ..addTotal(-0.2);
    expect(total.total, 0);
  });

  test('clearValores limpa itens e desconto', () {
    final total = TotalPrice()
      ..addTotal(100)
      ..porcentualChangue('10')
      ..clearValores()
      ..addTotal(50);
    expect(total.total, 50);
    expect(total.desconto, 0);
  });
}
