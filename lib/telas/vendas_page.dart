import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:iotechadm/telas/lista_orcamentos.dart';
import 'package:material_ui/material_ui.dart';

/// Vendas feitas a partir dos orçamentos.
class VendasPage extends StatefulWidget {
  const VendasPage({super.key});

  @override
  State<VendasPage> createState() => _VendasPageState();
}

class _VendasPageState extends State<VendasPage> {
  final _vendas = FirebaseFirestore.instance
      .collection('vendas')
      .orderBy('data', descending: true)
      .snapshots();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vendas')),
      body: ListaDeCartoes(
        stream: _vendas,
        vazio: 'Nenhuma venda feita.',
        cartao: (doc) =>
            CartaoOrcamento(key: ValueKey(doc.id), dados: doc.data()),
      ),
    );
  }
}
