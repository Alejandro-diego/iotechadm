import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:iotechadm/telas/components/edit_product.dart';
import 'package:iotechadm/telas/detalles_do_produto.dart';

import 'package:iotechadm/theme.dart';
import 'package:iotechadm/utils.dart';
import 'package:material_ui/material_ui.dart';

class ListProduct extends StatefulWidget {
  const ListProduct({super.key, required this.paraVenda});

  final bool paraVenda;

  @override
  State<ListProduct> createState() => _ListProductState();
}

class _ListProductState extends State<ListProduct> {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  late bool find = false;

  final _searchController = TextEditingController();

  late final _produtos = db
      .collection('Products')
      .orderBy('nameProduct', descending: find)
      .snapshots();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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

      body: StreamBuilder<QuerySnapshot>(
        stream: _produtos,
        builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.hasError) {
            return const Text('Something went wrong');
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Text("Carregando");
          }

          // O Firestore diferencia maiúsculas, então o filtro é feito aqui.
          final encontrados = snapshot.data!.docs.where((document) {
            final data = document.data()! as Map<String, dynamic>;
            return Utils.combinaBusca(_searchController.text, [
              data['nameProduct'],
              data['marca'],
              data['barCode'],
            ]);
          });
          if (encontrados.isEmpty) {
            return const Center(child: Text('Nenhum produto encontrado.'));
          }

          return ListView(
            children: encontrados.map((DocumentSnapshot document) {
              String docId = document.id;
              // Imprime o ID do documento no console
              Map<String, dynamic> data =
                  document.data()! as Map<String, dynamic>;

              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 40.0, vertical: 8.0),
                child: Card(
                  child: ListTile(
                    isThreeLine: true,
                    title: Text(data['nameProduct']),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if ((data['marca'] ?? '') != '')
                          Text('Marca :${data['marca']}'),
                        Text('Code n° :${data['barCode']}'),
                       
                        Row(
                          children: [
                            Text('Estoque    :${data['stock']}'),
                            const Spacer(),

                            IconButton(
                              icon: Icon(Icons.edit, color: AppCores.noCartao),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => EditPage(
                                      documentId: docId,
                                      nameProduct: data['nameProduct'],
                                      marca: data['marca'] ?? '',
                                      price: data['price'],
                                      mainUrl: data['mainUrl'],
                                      code: data['barCode'] ?? 's/c',
                                      stock: data['stock'].toString(),
                                    ),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => DetailPage(
                                      documentId: docId,
                                      isNotShell: !widget.paraVenda,
                                    ),
                                  ),
                                );
                              },
                              icon: Icon(Icons.info, color: AppCores.noCartaoSuave),
                            ),
                            IconButton(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      title: const Text('Confirmar Exclusão'),
                                      content: const Text(
                                        'Tem certeza de que deseja excluir este produto?',
                                      ),
                                      actions: <Widget>[
                                        TextButton(
                                          child: const Text('Cancelar'),
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                          },
                                        ),
                                        TextButton(
                                          child: const Text('Excluir'),
                                          onPressed: () async {
                                            // Excluir o documento do Firestore
                                            await db
                                                .collection('Products')
                                                .doc(docId)
                                                .delete()
                                                .then((_) {
                                                  if (context.mounted) {
                                                    Navigator.of(context).pop();

                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      const SnackBar(
                                                        content: Text(
                                                          'Produto excluído com sucesso.',
                                                        ),
                                                      ),
                                                    );
                                                  }
                                                })
                                                .catchError((error) {
                                                  if (context.mounted) {
                                                    Navigator.of(context).pop();
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          'Erro ao excluir produto: $error',
                                                        ),
                                                      ),
                                                    );
                                                  }
                                                });
                                          },
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                              icon: Icon(Icons.delete, color: AppCores.perigoNoCartao),
                            ),
                          ],
                        ),
                      ],
                    ),
                    trailing: Column(
                      children: [
                        Text('Preco'),
                        Text('R\$: ${data['price']}'),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
