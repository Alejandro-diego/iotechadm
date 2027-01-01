

import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:iotechadm/models/data_client_provider.dart';
import 'package:iotechadm/models/data_produto_provider.dart';
import 'package:iotechadm/models/data_servicos_provider.dart';
import 'package:iotechadm/models/total.dart';
import 'package:iotechadm/telas/caragar_cliente.dart';
import 'package:iotechadm/telas/caragar_produto.dart';
import 'package:iotechadm/telas/carregar_servico.dart';
import 'package:iotechadm/telas/list_produc.dart';
import 'package:iotechadm/telas/lista_clientes.dart';
import 'package:iotechadm/telas/lista_de_servicios2.dart';
//import 'package:iotechadm/telas/lista_de_servicos.dart';
import 'package:iotechadm/telas/lista_orcamentos.dart';
import 'package:iotechadm/telas/ordem_page.dart';
import 'package:iotechadm/telas/vendas_page.dart';
import 'package:iotechadm/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  final Random random = Random();

  void _abrir(Widget tela) {
    Navigator.of(context).push(MaterialPageRoute(builder: (context) => tela));
  }

  void _novoOrcamento() {
    // Cada orçamento começa vazio, sem os dados do anterior.
    context.read<DataClienteProvider>().clear();
    context.read<DataServicosProvider>().clear();
    context.read<DataProdutoProvider>().clear();
    context.read<TotalPrice>().clearValores();

    String generatedNumber = '';
    for (int i = 0; i < 9; i++) {
      generatedNumber += (random.nextInt(9) + 1).toString();
    }
    _abrir(OrdemPage(numeroOrdem: generatedNumber));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('IotechADM'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sair',
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: GridView.extent(
            shrinkWrap: true,
            maxCrossAxisExtent: 220,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            padding: const EdgeInsets.all(24),
            children: [
              _BotaoGrade(
                icone: Icons.request_quote,
                texto: 'Orcamentos',
                onPressed: _novoOrcamento,
              ),
              _BotaoGrade(
                icone: Icons.point_of_sale,
                texto: 'Vendas',
                onPressed: () => _abrir(const VendasPage()),
              ),
              _BotaoGrade(
                icone: Icons.person_add,
                texto: 'Carregar Cliente',
                onPressed: () => _abrir(const CargarCliente()),
              ),
              _BotaoGrade(
                icone: Icons.add_box,
                texto: 'Carregar Produto',
                onPressed: () => _abrir(const CargarProduto()),
              ),
              _BotaoGrade(
                icone: Icons.home_repair_service,
                texto: 'Carregar Serviços',
                onPressed: () => _abrir(const CarregarServico()),
              ),
              _BotaoGrade(
                icone: Icons.inventory_2,
                texto: 'Lista de Produtos',
                onPressed: () => _abrir(const ListProduct(paraVenda: false)),
              ),
              _BotaoGrade(
                icone: Icons.build,
                texto: 'Lista de Serviços',
                onPressed: () =>
                    _abrir(const ListaDeServicios2(paraVenda: false)),
              ),
              _BotaoGrade(
                icone: Icons.people,
                texto: 'Lista de Clientes',
                onPressed: () => _abrir(const ListClientes()),
              ),
              _BotaoGrade(
                icone: Icons.receipt_long,
                texto: 'Lista de Orçamentos',
                onPressed: () => _abrir(const ListaOrcamentos()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Botão quadrado com cantos arredondados usado na grade da tela inicial.
class _BotaoGrade extends StatelessWidget {
  const _BotaoGrade({
    required this.icone,
    required this.texto,
    required this.onPressed,
  });

  final IconData icone;
  final String texto;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppCores.cartao,
        foregroundColor: AppCores.noCartao,
        padding: const EdgeInsets.all(12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      onPressed: onPressed,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icone, size: 52, color: AppCores.icone),
          const SizedBox(height: 12),
          Text(
            texto,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }
}
