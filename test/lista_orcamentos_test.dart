import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iotechadm/models/data_produto.dart';
import 'package:iotechadm/models/data_servicos.dart';
import 'package:iotechadm/models/orcamento.dart';
import 'package:iotechadm/models/total.dart';
import 'package:iotechadm/telas/lista_orcamentos.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final dados = dadosDoOrcamento(
    numero: '123',
    cliente: 'Maria',
    atendente: 'Sem Nome',
    servicos: [
      DataServicos(
        nomeDoServico: 'Fita LED',
        precoDoServico: '240,00',
        codigoDoServico: 4,
        quantidade: 1,
      ),
    ],
    produtos: [
      DataProduto(
        description: 'Receiver',
        precoUnitario: '1.231,40',
        stock: 13,
        quantidade: 2,
        codigo: '1',
        precioDeVendaTotalDeItens: '2.462,80',
      ),
    ],
    total: TotalPrice()
      ..addTotal(2462.80)
      ..addTotal(240)
      ..porcentualChangue('10'),
  );

  test('os totais gravados já consideram o desconto', () {
    expect(dados['totalSemDesconto'], 2702.80);
    expect(dados['desconto'], 270.28);
    expect(dados['total'], 2432.52);
  });

  testWidgets('o cartão mostra o resumo e abre os itens', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CartaoOrcamento(
            dados: {
              ...dados,
              'data': Timestamp.fromDate(DateTime(2027, 1, 4, 19, 5)),
            },
          ),
        ),
      ),
    );
    expect(find.text('Maria'), findsOneWidget);
    expect(find.textContaining('04/01/2027 19:05'), findsOneWidget);
    expect(find.textContaining('2.432,52'), findsOneWidget);

    await tester.tap(find.text('Maria'));
    await tester.pumpAndSettle();
    expect(find.text('2 x Receiver'), findsOneWidget);
    expect(find.text('1 x Fita LED'), findsOneWidget);
    expect(find.text('Desconto (10%)'), findsOneWidget);
  });
}
