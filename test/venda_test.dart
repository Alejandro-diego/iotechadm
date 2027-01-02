import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iotechadm/models/data_client_provider.dart';
import 'package:iotechadm/models/data_produto_provider.dart';
import 'package:iotechadm/models/data_servicos_provider.dart';
import 'package:iotechadm/models/orcamento.dart';
import 'package:iotechadm/models/total.dart';
import 'package:iotechadm/models/venda.dart';

Map<String, dynamic> item(String id, String codigo, int quantidade) => {
  'documentId': id,
  'codigo': codigo,
  'descricao': 'Receiver',
  'quantidade': quantidade,
  'precoUnitario': '1.231,40',
  'total': '2.462,80',
};

void main() {
  late FakeFirebaseFirestore db;

  Future<void> orcamento(List<Map<String, dynamic>> produtos) =>
      db.collection('orcamentos').doc('1').set({
        'numero': '1',
        'cliente': 'Maria',
        'clienteCpfCnpj': '12.345.678/0001-95',
        'clienteEndereco': 'Rua A, 10 - Centro',
        'produtos': produtos,
        'servicos': [
          {
            'codigo': '4',
            'descricao': 'Fita LED',
            'quantidade': 1,
            'total': '240,00',
          },
        ],
        'totalSemDesconto': 2702.80,
        'percentualDesconto': 10.5,
        'desconto': 283.79,
        'total': 2419.01,
        'data': Timestamp.now(),
      });

  Future<Object?> estoque(String id) async =>
      (await db.collection('Products').doc(id).get()).data()?['stock'];

  setUp(() async {
    db = FakeFirebaseFirestore();
    await db.collection('Products').doc('a').set({
      'barCode': '11',
      'stock': '5',
    });
  });

  test('vender registra a venda, baixa o estoque e marca o orçamento', () async {
    await orcamento([item('a', '11', 2), item('a', '11', 1)]);
    expect(await venderOrcamento(db, '1'), isNull);
    expect(await estoque('a'), '2');
    expect((await db.collection('vendas').doc('1').get()).exists, isTrue);
    final salvo = await db.collection('orcamentos').doc('1').get();
    expect(salvo.data()!['vendidoEm'], isNotNull);
  });

  test('não vende o mesmo orçamento duas vezes', () async {
    await orcamento([item('a', '11', 2)]);
    await venderOrcamento(db, '1');
    expect(await venderOrcamento(db, '1'), contains('já foi vendido'));
    expect(await estoque('a'), '3');
  });

  test('apaga o orçamento, mas não depois de vendido', () async {
    await orcamento([item('a', '11', 2)]);
    expect(await apagarOrcamento(db, '1'), isNull);
    expect((await db.collection('orcamentos').get()).docs, isEmpty);
    expect(await estoque('a'), '5');

    await orcamento([item('a', '11', 2)]);
    await venderOrcamento(db, '1');
    expect(await apagarOrcamento(db, '1'), contains('já foi vendido'));
    expect((await db.collection('orcamentos').get()).docs, hasLength(1));
  });

  test('sem estoque suficiente, nada é gravado', () async {
    await db.collection('Products').doc('b').set({'barCode': '22', 'stock': 1});
    await orcamento([item('a', '11', 2), item('b', '22', 2)]);
    expect(await venderOrcamento(db, '1'), contains('Estoque insuficiente'));
    expect(await estoque('a'), '5');
    expect(await estoque('b'), 1);
    expect((await db.collection('vendas').get()).docs, isEmpty);
  });

  test('orçamento antigo encontra o produto pelo código', () async {
    await orcamento([item('', '11', 2)]);
    expect(await venderOrcamento(db, '1'), isNull);
    expect(await estoque('a'), '3');

    await orcamento([item('', '99', 1)]);
    expect(await venderOrcamento(db, '1'), contains('não encontrado'));
  });

  test('editar recupera os itens, o cliente e o desconto', () async {
    await orcamento([item('a', '11', 2)]);
    final dados = (await db.collection('orcamentos').doc('1').get()).data()!;
    final cliente = DataClienteProvider();
    final servicos = DataServicosProvider();
    final produtos = DataProdutoProvider();
    final total = TotalPrice()..addTotal(999);
    carregarOrcamento(
      dados,
      cliente: cliente,
      servicos: servicos,
      produtos: produtos,
      total: total,
    );

    final denovo = dadosDoOrcamento(
      numero: '1',
      cliente: cliente.dataClientProvider,
      atendente: '',
      servicos: servicos.servicoItem,
      produtos: produtos.produtosItem,
      total: total,
    );
    for (final campo in [
      'cliente',
      'clienteCpfCnpj',
      'clienteEndereco',
      'servicos',
      'produtos',
      'totalSemDesconto',
      'percentualDesconto',
      'desconto',
      'total',
    ]) {
      expect(denovo[campo], dados[campo], reason: campo);
    }
  });
}
