import 'package:intl/intl.dart';
import 'package:iotechadm/models/data_client.dart';
import 'package:iotechadm/models/data_client_provider.dart';
import 'package:iotechadm/models/data_produto.dart';
import 'package:iotechadm/models/data_produto_provider.dart';
import 'package:iotechadm/models/data_servicos.dart';
import 'package:iotechadm/models/data_servicos_provider.dart';
import 'package:iotechadm/models/total.dart';
import 'package:iotechadm/utils.dart';

/// Monta os dados gravados na coleção `orcamentos`.
///
/// Os totais vão como número; os preços dos itens, como texto ("1.231,40").
Map<String, dynamic> dadosDoOrcamento({
  required String numero,
  required DataClient? cliente,
  required String atendente,
  required List<DataServicos> servicos,
  required List<DataProduto> produtos,
  required TotalPrice total,
}) {
  return {
    'numero': numero,
    'cliente': cliente?.nomeClient ?? 'Consumidor Final',
    // Sempre gravados: trocar o cliente apaga os dados do anterior.
    'clienteCpfCnpj': cliente?.cpfCnpj ?? '',
    'clienteEndereco': cliente?.endereco ?? '',
    'atendente': atendente,
    'servicos': [
      for (final s in servicos)
        {
          'codigo': s.codigoDoServico.toString(),
          'descricao': s.nomeDoServico,
          'quantidade': s.quantidade,
          'total': s.precoDoServico,
        },
    ],
    'produtos': [
      for (final p in produtos)
        {
          'documentId': p.documentId,
          'codigo': p.codigo,
          'descricao': p.description,
          'quantidade': p.quantidade,
          'precoUnitario': p.precoUnitario,
          'total': p.precioDeVendaTotalDeItens,
        },
    ],
    'totalSemDesconto': total.total,
    'percentualDesconto': total.percentual,
    'desconto': total.desconto,
    'total': ((total.total - total.desconto) * 100).round() / 100,
  };
}

String percentualFormatado(Object? valor) =>
    NumberFormat('0.##', 'pt_BR').format(valor as num? ?? 0);

/// Coloca um orçamento salvo na tela, no lugar do que estava aberto.
void carregarOrcamento(
  Map<String, dynamic> dados, {
  required DataClienteProvider cliente,
  required DataServicosProvider servicos,
  required DataProdutoProvider produtos,
  required TotalPrice total,
}) {
  cliente.addClient(
    DataClient(
      nomeClient: dados['cliente'] ?? '',
      cpfCnpj: dados['clienteCpfCnpj'] ?? '',
      endereco: dados['clienteEndereco'] ?? '',
    ),
  );
  servicos.clear();
  produtos.clear();
  total.clearValores();

  for (final s in dados['servicos'] as List? ?? []) {
    servicos.addServico(
      DataServicos(
        nomeDoServico: s['descricao'],
        precoDoServico: s['total'],
        codigoDoServico: int.tryParse('${s['codigo']}') ?? 0,
        quantidade: s['quantidade'],
      ),
    );
    total.addTotal(Utils.valorReal(s['total']));
  }
  for (final p in dados['produtos'] as List? ?? []) {
    produtos.addItem(
      DataProduto(
        documentId: p['documentId'] ?? '',
        codigo: p['codigo'],
        description: p['descricao'],
        quantidade: p['quantidade'],
        precoUnitario: p['precoUnitario'],
        precioDeVendaTotalDeItens: p['total'],
        stock: 0,
      ),
    );
    total.addTotal(Utils.valorReal(p['total']));
  }
  total.porcentualChangue('${dados['percentualDesconto'] ?? 0}');
}
