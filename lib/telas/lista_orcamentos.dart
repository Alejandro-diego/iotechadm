import 'package:brasil_fields/brasil_fields.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:iotechadm/models/data_client_provider.dart';
import 'package:iotechadm/models/data_produto_provider.dart';
import 'package:iotechadm/models/data_servicos_provider.dart';
import 'package:iotechadm/models/orcamento.dart';
import 'package:iotechadm/models/orcamento_pdf.dart';
import 'package:iotechadm/models/total.dart';
import 'package:iotechadm/models/venda.dart';
import 'package:iotechadm/telas/ordem_page.dart';
import 'package:iotechadm/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class ListaOrcamentos extends StatefulWidget {
  const ListaOrcamentos({super.key, this.db});

  /// Só para os testes; no app é o Firestore.
  final FirebaseFirestore? db;

  @override
  State<ListaOrcamentos> createState() => _ListaOrcamentosState();
}

class _ListaOrcamentosState extends State<ListaOrcamentos> {
  late final _db = widget.db ?? FirebaseFirestore.instance;
  late final _orcamentos = _db
      .collection('orcamentos')
      .orderBy('data', descending: true)
      .snapshots();

  /// Número do orçamento sendo vendido ou apagado, para evitar toque duplo.
  String? _ocupado;

  void _avisar(String texto) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(texto)));

  void _editar(String numero, Map<String, dynamic> dados) {
    carregarOrcamento(
      dados,
      cliente: context.read<DataClienteProvider>(),
      servicos: context.read<DataServicosProvider>(),
      produtos: context.read<DataProdutoProvider>(),
      total: context.read<TotalPrice>(),
    );
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => OrdemPage(
          numeroOrdem: numero,
          dataOriginal: dados['data'] as Timestamp?,
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    prepararPdf().ignore();
  }

  Future<void> _compartilhar(Map<String, dynamic> dados) async {
    try {
      final nome = 'orcamento_${dados['numero']}.pdf';
      final arquivo = XFile.fromData(
        await pdfDoOrcamento(dados),
        name: nome,
        mimeType: 'application/pdf',
      );

      Future<void> enviar({required bool baixar}) => SharePlus.instance.share(
        ShareParams(
          files: [arquivo],
          fileNameOverrides: [nome],
          downloadFallbackEnabled: baixar,
        ),
      );

      try {
        // No celular, abre o menu para escolher o WhatsApp.
        await enviar(baixar: false);
      } catch (_) {
        // O navegador não compartilha arquivos: baixa o PDF.
        await enviar(baixar: true);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 10),
            persist: false,
            content: const Text('PDF baixado. Anexe-o na conversa.'),
            action: SnackBarAction(
              label: 'Abrir WhatsApp',
              onPressed: () => launchUrl(Uri.https('web.whatsapp.com')),
            ),
          ),
        );
      }
    } catch (erro) {
      if (mounted) _avisar('Não foi possível gerar o PDF: $erro');
    }
  }

  Future<void> _vender(String numero, Map<String, dynamic> dados) async {
    final confirmou = await _confirmar(
      titulo: 'Confirmar venda',
      texto:
          'Vender para ${dados['cliente']} por '
          '${CartaoOrcamento.real(dados['total'])}? '
          'Os produtos serão baixados do estoque.',
      acao: 'Vender',
    );
    if (!confirmou || !mounted) return;

    setState(() => _ocupado = numero);
    try {
      final motivo = await venderOrcamento(_db, numero);
      if (mounted) _avisar(motivo ?? 'Venda registrada.');
    } catch (erro) {
      if (mounted) _avisar('Erro ao registrar a venda: $erro');
    } finally {
      if (mounted) setState(() => _ocupado = null);
    }
  }

  Future<void> _apagar(String numero, Map<String, dynamic> dados) async {
    final confirmou = await _confirmar(
      titulo: 'Apagar orçamento',
      texto:
          'Apagar o orçamento N° $numero de ${dados['cliente']}, no valor de '
          '${CartaoOrcamento.real(dados['total'])}? '
          'Não é possível desfazer.',
      acao: 'Apagar',
      perigo: true,
    );
    if (!confirmou || !mounted) return;

    setState(() => _ocupado = numero);
    try {
      final motivo = await apagarOrcamento(_db, numero);
      if (mounted) _avisar(motivo ?? 'Orçamento apagado.');
    } catch (erro) {
      if (mounted) _avisar('Erro ao apagar o orçamento: $erro');
    } finally {
      if (mounted) setState(() => _ocupado = null);
    }
  }

  Future<bool> _confirmar({
    required String titulo,
    required String texto,
    required String acao,
    bool perigo = false,
  }) async {
    final resposta = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titulo),
        content: Text(texto),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: perigo
                ? TextButton.styleFrom(
                    foregroundColor: AppCores.perigoNoCartao,
                  )
                : null,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(acao),
          ),
        ],
      ),
    );
    return resposta ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lista de Orçamentos')),
      body: ListaDeCartoes(
        stream: _orcamentos,
        vazio: 'Nenhum orçamento salvo.',
        cartao: (doc) {
          final dados = doc.data();
          final livre = dados['vendidoEm'] == null && _ocupado == null;
          return CartaoOrcamento(
            key: ValueKey(doc.id),
            dados: dados,
            acoes: [
              IconButton(
                icon: const Icon(Icons.edit),
                tooltip: 'Editar',
                onPressed: livre ? () => _editar(doc.id, dados) : null,
              ),
              IconButton(
                icon: const Icon(Icons.share),
                tooltip: 'Compartilhar',
                onPressed: () => _compartilhar(dados),
              ),
              IconButton(
                icon: const Icon(Icons.point_of_sale),
                tooltip: 'Vender',
                onPressed: livre ? () => _vender(doc.id, dados) : null,
              ),
              IconButton(
                icon: const Icon(Icons.delete),
                color: AppCores.perigoNoCartao,
                tooltip: 'Apagar',
                onPressed: livre ? () => _apagar(doc.id, dados) : null,
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Lista de documentos com os avisos de carregando, erro e vazio.
class ListaDeCartoes extends StatelessWidget {
  const ListaDeCartoes({
    super.key,
    required this.stream,
    required this.vazio,
    required this.cartao,
  });

  final Stream<QuerySnapshot<Map<String, dynamic>>> stream;
  final String vazio;
  final Widget Function(QueryDocumentSnapshot<Map<String, dynamic>>) cartao;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Erro ao carregar: ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) return Center(child: Text(vazio));
        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: docs.length,
          itemBuilder: (context, index) => cartao(docs[index]),
        );
      },
    );
  }
}

/// Resumo de um orçamento. Ao tocar, mostra os itens e o desconto.
class CartaoOrcamento extends StatelessWidget {
  const CartaoOrcamento({
    super.key,
    required this.dados,
    this.acoes = const [],
  });

  final Map<String, dynamic> dados;
  final List<Widget> acoes;

  static String real(Object? valor) =>
      UtilBrasilFields.obterReal((valor as num? ?? 0).toDouble());

  @override
  Widget build(BuildContext context) {
    final data = (dados['data'] as Timestamp?)?.toDate();
    final itens = [
      ...?dados['servicos'] as List?,
      ...?dados['produtos'] as List?,
    ];
    final percentual = (dados['percentualDesconto'] as num? ?? 0).toDouble();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Card(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExpansionTile(
                shape: const Border(),
                title: Text(dados['cliente'] ?? ''),
                subtitle: Text(
                  'N° ${dados['numero']}'
                  '${data == null ? '' : '\n${DateFormat('dd/MM/yyyy HH:mm').format(data)}'}',
                ),
                trailing: Text(
                  real(dados['total']),
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppCores.primaria,
                  ),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  for (final item in itens)
                    _linha(
                      '${item['quantidade']} x ${item['descricao']}',
                      'R\$ ${item['total']}',
                    ),
                  const Divider(),
                  _linha('Total sem desconto', real(dados['totalSemDesconto'])),
                  if (percentual > 0)
                    _linha(
                      'Desconto (${percentualFormatado(percentual)}%)',
                      '- ${real(dados['desconto'])}',
                    ),
                  _linha('Total', real(dados['total'])),
                ],
              ),
              if (acoes.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
                  child: Row(
                    children: [
                      if (dados['vendidoEm'] != null)
                        const Text(
                          'Vendido',
                          style: TextStyle(color: AppCores.primaria),
                        ),
                      const Spacer(),
                      ...acoes,
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _linha(String texto, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(texto)),
          const SizedBox(width: 16),
          Text(valor),
        ],
      ),
    );
  }
}
