import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iotechadm/models/data_produto_provider.dart';
import 'package:iotechadm/models/total.dart';
import 'package:iotechadm/telas/list_produc.dart';
import 'package:iotechadm/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main() {
  late FakeFirebaseFirestore db;
  late DataProdutoProvider itens;
  late TotalPrice total;

  Future<void> abrir(WidgetTester tester, {required bool paraVenda}) async {
    tester.view.physicalSize = const Size(375, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    db = FakeFirebaseFirestore();
    itens = DataProdutoProvider();
    total = TotalPrice();
    final produtos = db.collection('Products');
    for (final (id, nome, estoque) in [
      ('a', 'Caixa', '5'),
      ('b', 'Receiver', '3'),
      ('c', 'Tela', '0'),
    ]) {
      await produtos.doc(id).set({
        'nameProduct': nome,
        'marca': 'Denon',
        'description': '$nome para home theater',
        'barCode': id,
        // Uma foto que não carrega não pode atrapalhar o cartão.
        'mainUrl': id == 'a' ? '' : 'https://exemplo.com/$id.jpg',
        'price': '1.231,40',
        'stock': estoque,
      });
    }
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: itens),
          ChangeNotifierProvider.value(value: total),
        ],
        child: MaterialApp(
          theme: AppTheme.escuro,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ListProduct(paraVenda: paraVenda, db: db),
                ),
              ),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
  }

  testWidgets('escolhe a quantidade na lista, até o estoque, e agrega', (
    tester,
  ) async {
    await abrir(tester, paraVenda: true);
    expect(find.byTooltip('Excluir'), findsNothing);

    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byTooltip('Aumentar').at(1));
      await tester.pump();
    }
    // A busca muda a posição do produto, mas não a quantidade dele.
    await tester.enterText(find.byType(TextField), 'receiver');
    await tester.pumpAndSettle();
    expect(find.text('  3  '), findsOneWidget);

    await tester.tap(find.text('Agregar'));
    await tester.pumpAndSettle();
    expect(find.text('abrir'), findsOneWidget);
    final item = itens.produtosItem.single;
    expect(item.documentId, 'b');
    expect(item.quantidade, 3);
    expect(item.precioDeVendaTotalDeItens, '3.694,20');
    expect(total.total, closeTo(3694.20, 0.001));
  });

  testWidgets('sem estoque anota a falta e não agrega', (tester) async {
    await abrir(tester, paraVenda: true);
    await tester.tap(find.text('Anotar falta'));
    await tester.pumpAndSettle();
    expect(itens.produtosItem, isEmpty);
    final falta = await db.collection('producFaltante').doc('c').get();
    expect(falta.exists, isTrue);
  });

  testWidgets('fora do orçamento, edita e exclui com confirmação', (
    tester,
  ) async {
    await abrir(tester, paraVenda: false);
    expect(find.text('Agregar'), findsNothing);
    await tester.tap(find.byTooltip('Excluir').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    expect((await db.collection('Products').get()).docs, hasLength(2));
  });
}
