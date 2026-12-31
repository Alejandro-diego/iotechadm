import 'package:brasil_fields/brasil_fields.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:iotechadm/models/data_produto.dart';
import 'package:iotechadm/models/data_produto_provider.dart';
import 'package:iotechadm/models/total.dart';
import 'package:iotechadm/theme.dart';
import 'package:material_ui/material_ui.dart';

import 'package:provider/provider.dart';



class DetailPage extends StatefulWidget {
  const DetailPage({
    super.key,
    required this.documentId,
    required this.isNotShell,
  });


  final String documentId;
  final bool isNotShell;

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  CollectionReference produc = FirebaseFirestore.instance.collection("Products");

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  late int _quantidade = 1;

  late int unit = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalles'),
      ),
      body: FutureBuilder<DocumentSnapshot>(
          future: produc.doc(widget.documentId).get(),
          builder:
              (BuildContext context, AsyncSnapshot<DocumentSnapshot> snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text("Error "));
            }
            if (snapshot.hasData && !snapshot.data!.exists) {
              return const Center(
                child: Text("Produto não encontrado"),
              );
            }
            if (snapshot.connectionState == ConnectionState.done) {
              Map<String, dynamic> data =
                  snapshot.data!.data() as Map<String, dynamic>;

                  int stock = int.parse(data["stock"]?.toString() ?? "0");

              return Center(
                child: Column(
                  children: [
                    const Spacer(),
                    Container(
                      height: MediaQuery.of(context).size.width * 0.4,
                      width:  MediaQuery.of(context).size.width * 0.6,
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: AppCores.borda),
                        color: AppCores.cartao,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            top: 10,
                            left: 10,
                            child: Text(
                              data["nameProduct"],
                              style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: AppCores.noCartao),
                            ),
                          ),
                          Positioned(
                            top: 35,
                            left: 10,
                            child: Text(
                              'Description  :  ${data["description"]}',
                              style: const TextStyle(color: AppCores.noCartaoSuave),
                            ),
                          ),
                          Positioned(
                            top: 60,
                            left: 10,
                            child: stock != 0
                                ? Text(
                                    'Quantidade disponivel :  $stock',
                                    style: const TextStyle(color: AppCores.noCartaoSuave),
                                  )
                                : const Text(
                                    'Quantidade disponivel :  SIN STOCK',
                                    style: TextStyle(color: AppCores.perigoNoCartao),
                                  ),
                          ),
                        
                          widget.isNotShell
                              ? const Text('')
                              : Positioned(
                                  bottom: 10,
                                  right: 10,
                                  child: Row(
                                    children: [
                                      IconButton(
                                        onPressed: _quantidade > 1
                                            ? () {
                                                setState(() {
                                                  _quantidade--;
                                                });
                                              }
                                            : () {},
                                        icon:
                                            const Icon(Icons.remove, fill: 1, color: AppCores.noCartao),
                                      ),
                                      Text(
                                        'Quantidade :   $_quantidade',
                                        style: const TextStyle(fontSize: 18, color: AppCores.noCartao),
                                      ),
                                      IconButton(
                                        onPressed: _quantidade < stock
                                            ? () {
                                                setState(() {
                                                  _quantidade++;
                                                });
                                              }
                                            : () {},
                                        icon: const Icon(Icons.add, fill: 1, color: AppCores.noCartao),
                                      ),
                                    ],
                                  ),
                                ),
                          Positioned(
                            bottom: 60,
                            left: 10,
                            child: data["price"] != '0,0'
                                ? Row(
                                    children: [
                                      Text(
                                        "Precio de venda : ${data["price"]}",
                                        style: const TextStyle(color: AppCores.noCartao),
                                      ),
                                     
                                    ],
                                  )
                                : const Text(
                                    "SEM Preço de venda ",
                                    style: TextStyle(color: AppCores.perigoNoCartao),
                                  ),
                          ),
                        ],
                      ),
                    ),
                      
                    const Spacer(),
                    
                    widget.isNotShell
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                child: const Text("OK"),
                              ),
                              ElevatedButton(
                                  onPressed: () async {
                                    produc.doc(data["produtos"]).delete();
                                    Navigator.of(context).pop();
                                  },
                                  child: const Text("Apagar"))
                            ],
                          )
                        : ElevatedButton(
                          onPressed: stock <= 0   
                              ? () {
                                  _db
                                      .collection("producFaltante")
                                      .doc(widget.documentId)
                                      .set({
                                    'description': data["description"],
                                    'stock': data["stock"],
                                  });
                                }
                              : () async {
                                  context.read<TotalPrice>().addTotal(
                                      double.parse(data["preciodeVenda"]
                                              .toString()
                                              .replaceAll(',', '.')) *
                                          _quantidade);

                                  context
                                      .read<DataProdutoProvider>()
                                      .addItem(
                                        DataProduto(
                                            codigo: data["produto"],
                                            quantidade: _quantidade,
                                            stock: data['stock'],
                                            precioDeVendaTotalDeItens:
                               UtilBrasilFields.obterReal(double.parse(
                                                data["preciodeVenda"]
                                                    .toString()
                                                    .replaceAll(',', '.')) *
                                            _quantidade ,moeda: false),
                                            description:
                                                data["description"],
                                            precoUnitario: ''),
                                      );

                                  Navigator.of(context).pop();
                                   Navigator.of(context).pop();
                                },
                          child: const Text("Agregar Produto"),
                        ),
                        
                    const Spacer(),
                  ],
                ),
              );
            }

            return const Center(child: LinearProgressIndicator());
          }),
    );
  }
}
