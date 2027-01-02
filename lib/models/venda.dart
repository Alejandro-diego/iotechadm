import 'package:cloud_firestore/cloud_firestore.dart';

/// Registra a venda de um orçamento e baixa o estoque, tudo ou nada.
///
/// Devolve `null` se deu certo ou a mensagem do motivo de não vender.
Future<String?> venderOrcamento(FirebaseFirestore db, String numero) async {
  final orcamentoRef = db.collection('orcamentos').doc(numero);
  final vendaRef = db.collection('vendas').doc(numero);

  final orcamento = (await orcamentoRef.get()).data();
  if (orcamento == null) return 'Orçamento não encontrado.';

  // Soma as quantidades por produto, pois ele pode estar em mais de uma linha.
  final quantidades = <String, int>{};
  final nomes = <String, String>{};
  for (final item in orcamento['produtos'] as List? ?? []) {
    final nome = '${item['descricao']}';
    var id = '${item['documentId'] ?? ''}';
    if (id.isEmpty) {
      // Orçamentos antigos guardavam só o código do produto.
      final achados = await db
          .collection('Products')
          .where('barCode', isEqualTo: item['codigo'])
          .limit(2)
          .get();
      if (achados.docs.isEmpty) return 'Produto não encontrado: $nome';
      if (achados.docs.length > 1) {
        return 'Há mais de um produto com o código ${item['codigo']}.';
      }
      id = achados.docs.first.id;
    }
    quantidades[id] = (quantidades[id] ?? 0) + (item['quantidade'] as int);
    nomes[id] = nome;
  }

  return db.runTransaction<String?>((transacao) async {
    final atual = (await transacao.get(orcamentoRef)).data();
    final venda = await transacao.get(vendaRef);
    if (atual == null) return 'Orçamento não encontrado.';
    if (atual['vendidoEm'] != null || venda.exists) {
      return 'Este orçamento já foi vendido.';
    }

    final novoEstoque = <DocumentReference, Object>{};
    for (final MapEntry(key: id, value: quantidade) in quantidades.entries) {
      final ref = db.collection('Products').doc(id);
      final produto = (await transacao.get(ref)).data();
      if (produto == null) return 'Produto não encontrado: ${nomes[id]}';

      final estoque = int.tryParse('${produto['stock'] ?? ''}') ?? 0;
      if (estoque < quantidade) {
        return 'Estoque insuficiente de ${nomes[id]}: '
            'tem $estoque, precisa de $quantidade.';
      }
      final resto = estoque - quantidade;
      // O cadastro grava o estoque como texto; mantém o tipo que já existe.
      novoEstoque[ref] = produto['stock'] is int ? resto : '$resto';
    }

    final agora = Timestamp.now();
    transacao.set(vendaRef, {
      ...orcamento,
      'dataOrcamento': orcamento['data'],
      'data': agora,
    });
    transacao.update(orcamentoRef, {'vendidoEm': agora});
    novoEstoque.forEach((ref, stock) {
      transacao.update(ref, {'stock': stock});
    });
    return null;
  });
}

/// Apaga um orçamento que ainda não foi vendido.
///
/// Devolve `null` se deu certo ou a mensagem do motivo de não apagar.
Future<String?> apagarOrcamento(FirebaseFirestore db, String numero) {
  final ref = db.collection('orcamentos').doc(numero);
  return db.runTransaction<String?>((transacao) async {
    final atual = (await transacao.get(ref)).data();
    if (atual == null) return 'Orçamento não encontrado.';
    // Pode ter sido vendido em outro aparelho enquanto a lista estava aberta.
    if (atual['vendidoEm'] != null) {
      return 'Este orçamento já foi vendido e não pode ser apagado.';
    }
    transacao.delete(ref);
    return null;
  });
}
