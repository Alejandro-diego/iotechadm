// ignore: must_be_immutable
import 'package:brasil_fields/brasil_fields.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:iotechadm/models/data_client_provider.dart';
import 'package:iotechadm/models/data_produto_provider.dart';
import 'package:iotechadm/models/data_servicos_provider.dart';
import 'package:iotechadm/models/orcamento.dart';
import 'package:iotechadm/models/total.dart';
import 'package:iotechadm/telas/components/campo_formulario.dart';
import 'package:iotechadm/telas/list_produc.dart';
import 'package:iotechadm/telas/lista_clientes.dart';
import 'package:iotechadm/telas/lista_de_servicios2.dart';
import 'package:iotechadm/utils.dart';
import 'package:iotechadm/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OrdemPage extends StatefulWidget {
  const OrdemPage({super.key, required this.numeroOrdem, this.dataOriginal});

  final String numeroOrdem;

  /// Data de criação, quando a tela edita um orçamento já salvo.
  final Timestamp? dataOriginal;

  @override
  State<OrdemPage> createState() => _OrdemPageState();
}

class _OrdemPageState extends State<OrdemPage> {
  TextEditingController placa = TextEditingController();
  TextEditingController veiculo = TextEditingController();

  late String _name = "";
  bool _salvando = false;
  final _desconto = TextEditingController();
  @override
  void initState() {
    initializeDateFormatting();

    final percentual = context.read<TotalPrice>().percentual;
    if (percentual > 0) _desconto.text = percentualFormatado(percentual);

    _getNome();
    super.initState();
  }

  @override
  void dispose() {
    placa.dispose();
    veiculo.dispose();
    _desconto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orçamento ', style: TextStyle(fontSize: 20)),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Text('  Orçamento N° : ${widget.numeroOrdem}'),
            Text('  ${Utils.toDate(DateTime.now())}'),
            Text('  Hora :${Utils.toTime(DateTime.now())}'),
            Text('  Atendente : $_name'),
            Row(
              children: [
                Container(
                  margin: const EdgeInsets.all(8),
                  height: 50,
                  width: 280,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppCores.borda),
                    color: AppCores.cartao,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Row(
                      children: [
                        const Text(
                          '   Cliente : ',
                          style: TextStyle(color: AppCores.noCartao),
                        ),
                        Expanded(
                          child: Text(
                            context
                                        .watch<DataClienteProvider>()
                                        .dataClientProvider !=
                                    null
                                ? context
                                      .watch<DataClienteProvider>()
                                      .dataClientProvider!
                                      .nomeClient
                                : 'Consumidor Final ',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppCores.noCartao),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const ListClientes(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.person),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(3),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const ListaDeServicios2(paraVenda: true),
                    ),
                  );
                },
                child: const Text(
                  'Lista de Servicos',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.all(8),
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: AppCores.borda),
                color: AppCores.cartao,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: Consumer<DataServicosProvider>(
                builder: (context, data, child) {
                  return data.servicoItem.isNotEmpty
                      ? ListView.builder(
                          itemCount: data.servicoItem.length,
                          itemBuilder: (context, index) {
                            return ListTile(
                              leading: Text(
                                'Codigo : ${data.servicoItem[index].codigoDoServico}',
                              ),
                              title: Text(
                                data.servicoItem[index].nomeDoServico,
                              ),
                              subtitle: Text(
                                'Quantidade : ${data.servicoItem[index].quantidade}',
                              ),
                              trailing: Text(
                                'R\$ ${data.servicoItem[index].precoDoServico}',
                              ),
                              onLongPress: () {
                                final valorServicoDouble = Utils.valorReal(
                                  data.servicoItem[index].precoDoServico,
                                );
                                context.read<TotalPrice>().addTotal(
                                  -valorServicoDouble,
                                );

                                context
                                    .read<DataServicosProvider>()
                                    .removeServico(data.servicoItem[index]);
                              },
                            );
                          },
                        )
                      : Center(
                          child: TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: AppCores.noCartao,
                            ),
                            child: const Text(
                              'add servico',
                            ),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const ListaDeServicios2(paraVenda: true),
                                ),
                              );
                            },
                          ),
                        );
                },
              ),
              ),
            ),

            ////////////////////////////////////////////////////////////////////////////
            Padding(
              padding: const EdgeInsets.all(3),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => ListProduct(paraVenda: true,)),
                  );
                },
                child: const Text(
                  'Lista de Produtos',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.all(8),
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: AppCores.borda),
                color: AppCores.cartao,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: Consumer<DataProdutoProvider>(
                builder: (context, data, child) {
                  return data.produtosItem.isNotEmpty
                      ? ListView.builder(
                          itemCount: data.produtosItem.length,
                          itemBuilder: (context, index) {
                            return ListTile(
                              leading: Text(
                                'Codigo : ${data.produtosItem[index].codigo}',
                              ),
                              title: Text(data.produtosItem[index].description),
                              trailing: Text(
                                'R\$ ${data.produtosItem[index].precioDeVendaTotalDeItens}',
                              ),
                              onLongPress: () {
                                final valorDaPecaDouble = Utils.valorReal(
                                  data
                                      .produtosItem[index]
                                      .precioDeVendaTotalDeItens,
                                );

                                context.read<TotalPrice>().addTotal(
                                  -valorDaPecaDouble,
                                );

                                context.read<DataProdutoProvider>().removeItem(
                                  data.produtosItem[index],
                                );
                              },
                            );
                          },
                        )
                      : Center(
                          child: TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: AppCores.noCartao,
                            ),
                            child: const Text(
                              'add produtos',
                            ),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => ListProduct(paraVenda: true,),
                                ),
                              );
                            },
                          ),
                        );
                },
              ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                '   Total Sem Desconto  : ${UtilBrasilFields.obterReal(context.watch<TotalPrice>().total)}',
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: SizedBox(
                height: 40,
                width: 120,
                child: TextField(
                  controller: _desconto,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    suffixText: '%',
                    prefixText: 'Desconto: ',
                  ),
                  onChanged: (value) =>
                      context.read<TotalPrice>().porcentualChangue(value),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                'Total R\$: ${UtilBrasilFields.obterReal(context.watch<TotalPrice>().total - context.watch<TotalPrice>().desconto, moeda: false)}',
                style: const TextStyle(
                  fontSize: 30.0,
                  color: AppCores.primaria,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
              child: BotaoFormulario(
                texto: _salvando ? 'Salvando...' : 'Salvar orçamento',
                onPressed: _salvando ? null : _salvar,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _salvar() async {
    final servicos = context.read<DataServicosProvider>().servicoItem;
    final produtos = context.read<DataProdutoProvider>().produtosItem;
    final messenger = ScaffoldMessenger.of(context);

    if (servicos.isEmpty && produtos.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Adicione um serviço ou produto.')),
      );
      return;
    }

    final dados = dadosDoOrcamento(
      numero: widget.numeroOrdem,
      cliente:
          context.read<DataClienteProvider>().dataClientProvider?.nomeClient ??
          'Consumidor Final',
      atendente: _name,
      servicos: servicos,
      produtos: produtos,
      total: context.read<TotalPrice>(),
    );

    setState(() => _salvando = true);
    try {
      // O número é o id do documento: salvar de novo atualiza, sem duplicar.
      await FirebaseFirestore.instance
          .collection('orcamentos')
          .doc(widget.numeroOrdem)
          .set({
            ...dados,
            'data': widget.dataOriginal ?? Timestamp.now(),
          }, SetOptions(merge: true));
      messenger.showSnackBar(
        const SnackBar(content: Text('Orçamento salvo.')),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (erro) {
      messenger.showSnackBar(
        SnackBar(content: Text('Erro ao salvar o orçamento: $erro')),
      );
      if (mounted) setState(() => _salvando = false);
    }
  }

  Future<void> _getNome() async {
    SharedPreferences preference = await SharedPreferences.getInstance();
    setState(() {
      _name = preference.getString('nome') ?? 'Sem Nome';
    });
  }
}
