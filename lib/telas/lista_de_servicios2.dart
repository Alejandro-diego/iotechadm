import 'package:brasil_fields/brasil_fields.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:iotechadm/models/data_servicos.dart';
import 'package:iotechadm/models/data_servicos_provider.dart';
import 'package:iotechadm/models/total.dart';
import 'package:iotechadm/theme.dart';
import 'package:iotechadm/utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ListaDeServicios2 extends StatefulWidget {
  const ListaDeServicios2({super.key, required this.paraVenda});
  final bool paraVenda;

  @override
  State<ListaDeServicios2> createState() => _ListaDeServicios2State();
}

class _ListaDeServicios2State extends State<ListaDeServicios2> {
  // final double _precoUnitario = 1.0;
  final _searchController = TextEditingController();

  final List<int> _cantidades = [];

  final Stream<QuerySnapshot> itemsStream = FirebaseFirestore.instance
      .collection('servicos')
      .snapshots();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          style: AppTheme.estiloBusca,
          cursorColor: AppCores.primaria,
          decoration: AppTheme.decoracaoBusca('Lista de Servicos'),
          onChanged: (value) => setState(() {}),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('servicos')
            .orderBy('key', descending: false)
            .startAt([_searchController.text.toLowerCase()])
            .endAt(['${_searchController.text.toLowerCase()}\uf8ff'])
            
            
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = snapshot.data!.docs;

          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final precoUnitario = Utils.valorReal(
                items[index]['precoDoServico'],
              );
              _cantidades.add(1);
              final documentos = items[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  isThreeLine: false,
                  title: Text('Mao de Obra :${documentos['nomeDoServico']}'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Codigo : ${documentos['codigoDoServico']}'),
                      Text('Descricao : ${documentos['descripcion']}'),
                      Text(
                        'Preco unidade : R\$${documentos['precoDoServico']}',
                      ),
                      widget.paraVenda
                          ? SizedBox(
                              width: 400,
                              child: Row(
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        if (_cantidades[index] > 1) {
                                          _cantidades[index]--;
                                        }
                                      });
                                    },
                                    icon: Icon(Icons.remove, color: AppCores.noCartao),
                                  ),
                                  Text('  ${_cantidades[index]}  '),
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        _cantidades[index]++;
                                      });
                                    },
                                    icon: Icon(Icons.add, color: AppCores.noCartao),
                                  ),
                                  Spacer(),
                                  ElevatedButton(
                                    onPressed: () {
                                      context
                                          .read<DataServicosProvider>()
                                          .addServico(
                                            DataServicos(
                                              nomeDoServico:
                                                  documentos['nomeDoServico'],
                                              precoDoServico:
                                                  UtilBrasilFields.obterReal(
                                                    precoUnitario *
                                                        _cantidades[index],
                                                    moeda: false,
                                                  ),
                                              codigoDoServico:
                                                  documentos['codigoDoServico'],
                                              quantidade: _cantidades[index],
                                            ),
                                          );

                                      context.read<TotalPrice>().addTotal(
                                        precoUnitario * _cantidades[index],
                                      );

                                      Navigator.of(context).pop();
                                    },
                                    child: Text('Agregar'),
                                  ),
                                ],
                              ),
                            )
                          : Container(),
                    ],
                  ),
                  trailing: Column(
                    children: [
                      Text('Total'),
                      Text(
                        UtilBrasilFields.obterReal(
                          precoUnitario * _cantidades[index],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
