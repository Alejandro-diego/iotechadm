import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:iotechadm/models/data_client.dart';
import 'package:iotechadm/models/data_client_provider.dart';
import 'package:iotechadm/models/data_produto.dart';
import 'package:iotechadm/models/data_produto_provider.dart';
import 'package:iotechadm/models/data_servicos.dart';
import 'package:iotechadm/models/data_servicos_provider.dart';
import 'package:iotechadm/models/total.dart';
import 'package:iotechadm/telas/ordem_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('remover itens com toque longo recalcula total e desconto', (
    tester,
  ) async {
    await initializeDateFormatting();
    SharedPreferences.setMockInitialValues({'nome': 'João'});
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final total = TotalPrice()
      ..addTotal(2462.80)
      ..addTotal(240);
    final produtos = DataProdutoProvider()
      ..addItem(
        DataProduto(
          description: 'Receiver',
          precoUnitario: '1.231,40',
          stock: 13,
          quantidade: 2,
          codigo: '1',
          precioDeVendaTotalDeItens: '2.462,80',
        ),
      );
    final servicos = DataServicosProvider()
      ..addServico(
        DataServicos(
          nomeDoServico: 'Fita LED',
          precoDoServico: '240,00',
          codigoDoServico: 4,
          quantidade: 1,
        ),
      );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => DataClienteProvider()
              ..addClient(
                DataClient(
                  nomeClient: 'Comércio de Equipamentos Eletrônicos Ltda',
                ),
              ),
          ),
          ChangeNotifierProvider.value(value: servicos),
          ChangeNotifierProvider.value(value: produtos),
          ChangeNotifierProvider.value(value: total),
        ],
        child: const MaterialApp(home: OrdemPage(numeroOrdem: '1')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('  Atendente : João'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '10');
    await tester.pump();
    expect(find.text('Total R\$: 2.432,52'), findsOneWidget);

    await tester.longPress(find.text('Receiver'));
    await tester.pumpAndSettle();
    expect(find.text('Receiver'), findsNothing);
    expect(find.text('Total R\$: 216,00'), findsOneWidget);

    await tester.longPress(find.text('Fita LED'));
    await tester.pumpAndSettle();
    expect(find.text('Fita LED'), findsNothing);
    expect(find.text('Total R\$: 0,00'), findsOneWidget);
  });
}
