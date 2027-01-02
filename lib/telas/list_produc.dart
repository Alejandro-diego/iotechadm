import 'package:brasil_fields/brasil_fields.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:iotechadm/models/data_produto.dart';
import 'package:iotechadm/models/data_produto_provider.dart';
import 'package:iotechadm/models/total.dart';
import 'package:iotechadm/telas/components/edit_product.dart';
import 'package:iotechadm/theme.dart';
import 'package:iotechadm/utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Com [paraVenda], escolhe a quantidade e agrega ao orçamento; sem ele,
/// edita e exclui os produtos.
class ListProduct extends StatefulWidget {
  const ListProduct({super.key, required this.paraVenda, this.db});

  final bool paraVenda;

  /// Só para os testes; no app é o Firestore.
  final FirebaseFirestore? db;

  @override
  State<ListProduct> createState() => _ListProductState();
}

class _ListProductState extends State<ListProduct> {
  late final _db = widget.db ?? FirebaseFirestore.instance;
  final _searchController = TextEditingController();

  /// Pelo id do produto, para a busca não trocar as quantidades de lugar.
  final _quantidades = <String, int>{};

  late final _produtos = _db
      .collection('Products')
      .orderBy('nameProduct')
      .snapshots();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _avisar(String texto) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(texto)));

  void _agregar(String id, Map<String, dynamic> data, int quantidade) {
    final precoUnitario = Utils.valorReal(data['price']);
    if (precoUnitario <= 0) {
      _avisar('Produto sem preço de venda.');
      return;
    }
    final totalDoItem = precoUnitario * quantidade;

    context.read<TotalPrice>().addTotal(totalDoItem);
    context.read<DataProdutoProvider>().addItem(
      DataProduto(
        codigo: data['barCode']?.toString() ?? 's/c',
        documentId: id,
        quantidade: quantidade,
        stock: _estoque(data),
        precioDeVendaTotalDeItens: UtilBrasilFields.obterReal(
          totalDoItem,
          moeda: false,
        ),
        description: (data['description'] ?? data['nameProduct'] ?? '')
            .toString(),
        precoUnitario: UtilBrasilFields.obterReal(precoUnitario, moeda: false),
      ),
    );
    Navigator.of(context).pop();
  }

  Future<void> _anotarFalta(String id, Map<String, dynamic> data) async {
    try {
      await _db.collection('producFaltante').doc(id).set({
        'description': data['description'],
        'stock': data['stock'],
      });
      if (mounted) _avisar('Sem estoque. Anotado como produto em falta.');
    } catch (erro) {
      if (mounted) _avisar('Erro ao anotar a falta: $erro');
    }
  }

  void _editar(String id, Map<String, dynamic> data) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EditPage(
          documentId: id,
          nameProduct: data['nameProduct'],
          marca: data['marca'] ?? '',
          price: data['price'],
          mainUrl: data['mainUrl'],
          code: data['barCode'] ?? 's/c',
          stock: data['stock'].toString(),
        ),
      ),
    );
  }

  Future<void> _excluir(String id) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Exclusão'),
        content: const Text('Tem certeza de que deseja excluir este produto?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmou != true) return;

    try {
      await _db.collection('Products').doc(id).delete();
      if (mounted) _avisar('Produto excluído com sucesso.');
    } catch (erro) {
      if (mounted) _avisar('Erro ao excluir produto: $erro');
    }
  }

  static int _estoque(Map<String, dynamic> data) =>
      int.tryParse('${data['stock'] ?? ''}') ?? 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          style: AppTheme.estiloBusca,
          cursorColor: AppCores.primaria,
          decoration: AppTheme.decoracaoBusca('Lista de Produto'),
          onChanged: (value) => setState(() {}),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _produtos,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Erro ao carregar: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          // O Firestore diferencia maiúsculas, então o filtro é feito aqui.
          final encontrados = snapshot.data!.docs.where((document) {
            final data = document.data();
            return Utils.combinaBusca(_searchController.text, [
              data['nameProduct'],
              data['marca'],
              data['barCode'],
            ]);
          }).toList();
          if (encontrados.isEmpty) {
            return const Center(child: Text('Nenhum produto encontrado.'));
          }

          return ListView.builder(
            itemCount: encontrados.length,
            itemBuilder: (context, index) =>
                _cartao(encontrados[index].id, encontrados[index].data()),
          );
        },
      ),
    );
  }

  Widget _cartao(String id, Map<String, dynamic> data) {
    final estoque = _estoque(data);
    final quantidade = _quantidades[id] ?? 1;
    final descricao = '${data['description'] ?? ''}';
    final foto = '${data['mainUrl'] ?? ''}'.trim();

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          if (foto.isNotEmpty) Positioned.fill(child: _FotoDeFundo(url: foto)),
          Column(
            children: [
              ListTile(
                title: Text('${data['nameProduct']}'),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if ((data['marca'] ?? '') != '')
                      Text('Marca: ${data['marca']}'),
                    Text('Código: ${data['barCode']}'),
                    if (descricao.isNotEmpty) Text('Descrição: $descricao'),
                    if (widget.paraVenda)
                      Text('Preço unidade: R\$ ${data['price']}'),
                    estoque > 0
                        ? Text('Estoque: $estoque')
                        : const Text(
                            'Sem estoque',
                            style: TextStyle(color: AppCores.perigoNoCartao),
                          ),
                  ],
                ),
                trailing: Column(
                  children: [
                    Text(widget.paraVenda ? 'Total' : 'Preço'),
                    Text(
                      widget.paraVenda
                          ? UtilBrasilFields.obterReal(
                              Utils.valorReal(data['price']) * quantidade,
                            )
                          : 'R\$ ${data['price']}',
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 16, 8),
                child: Row(
                  children: widget.paraVenda
                      ? _acoesDeVenda(id, data, quantidade, estoque)
                      : [
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.edit),
                            tooltip: 'Editar',
                            onPressed: () => _editar(id, data),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            color: AppCores.perigoNoCartao,
                            tooltip: 'Excluir',
                            onPressed: () => _excluir(id),
                          ),
                        ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _acoesDeVenda(
    String id,
    Map<String, dynamic> data,
    int quantidade,
    int estoque,
  ) {
    if (estoque <= 0) {
      return [
        const Spacer(),
        ElevatedButton(
          onPressed: () => _anotarFalta(id, data),
          child: const Text('Anotar falta'),
        ),
      ];
    }
    return [
      IconButton(
        icon: const Icon(Icons.remove),
        tooltip: 'Diminuir',
        onPressed: quantidade > 1
            ? () => setState(() => _quantidades[id] = quantidade - 1)
            : null,
      ),
      Text('  $quantidade  '),
      IconButton(
        icon: const Icon(Icons.add),
        tooltip: 'Aumentar',
        onPressed: quantidade < estoque
            ? () => setState(() => _quantidades[id] = quantidade + 1)
            : null,
      ),
      const Spacer(),
      ElevatedButton(
        onPressed: () => _agregar(id, data, quantidade),
        child: const Text('Agregar'),
      ),
    ];
  }
}

/// Foto do produto, transparente, no lado direito do cartão.
class _FotoDeFundo extends StatelessWidget {
  const _FotoDeFundo({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Align(
        alignment: Alignment.centerRight,
        child: FractionallySizedBox(
          widthFactor: 0.5,
          heightFactor: 1,
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              Opacity(
                opacity: 0.25,
                child: Image.network(
                  url,
                  // Os sites das fotos não deixam ler o arquivo, só exibi-lo.
                  webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
              // Some em direção ao texto; passa 1 px da borda da foto para não
              // deixar uma linha.
              Positioned.fill(
                left: -1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppCores.cartao,
                        AppCores.cartao.withValues(alpha: 0),
                      ],
                      stops: const [0.03, 0.6],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
