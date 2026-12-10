import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:iotechadm/telas/components/detail_product.dart';
import 'package:material_ui/material_ui.dart';

class ListProduct extends StatefulWidget {
  const ListProduct({super.key});

  @override
  State<ListProduct> createState() => _ListProductState();
}

class _ListProductState extends State<ListProduct> {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  late bool find = false;

  final _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            hintText: 'Lista de Produto',
            suffixIcon: Icon(Icons.search),
          ),
          onChanged: (value) => setState(() {}),
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('Products')
            // .where('produc' ,arrayContainsAny: ['CERA'])
            .orderBy('nameProduct', descending: find)
            .startAt([_searchController.text.toUpperCase()])
            .endAt(['${_searchController.text.toUpperCase()}\uf8ff'])
            .snapshots(),
        builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.hasError) {
            return const Text('Something went wrong');
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Text("Carregando");
          }

          return ListView(
            children: snapshot.data!.docs.map((DocumentSnapshot document) {
              String docId = document.id;
              // Imprime o ID do documento no console
              Map<String, dynamic> data =
                  document.data()! as Map<String, dynamic>;

              return Padding(
                padding:  EdgeInsets.symmetric(horizontal: 40.0, vertical: 8.0),
                child: Card(
                  color: const Color.fromARGB(255, 35, 64, 107),
                  child: ListTile(
                    isThreeLine: true,
                    title: Text(data['nameProduct']),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Code n° :${data['barCode']}'),
                        Text('Document ID: $docId'),
                        Row(
                          children: [
                            Text('Estoque    :${data['stock']}'),
                            const Spacer(),

                            IconButton(
                              icon: Icon(Icons.edit, color: Colors.blue),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => DetailPage(
                                      documentId: docId,
                                      nameProduct: data['nameProduct'],
                                      price: data['price'],
                                      mainUrl: data['mainUrl'],
                                      code: data['barCode'] ?? 's/c',
                                      stock: data['stock'].toString(),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                    trailing: Text('R\$: ${data['price']}'),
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
