import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:iotechadm/theme.dart';
import 'package:material_ui/material_ui.dart';

import 'package:provider/provider.dart';

import '../models/data_servicos.dart';
import '../models/data_servicos_provider.dart';
import '../models/total.dart';

class ListaServicos extends StatefulWidget {
  const ListaServicos({super.key});

  @override
  State<ListaServicos> createState() => _ListaServicosState();
}

class _ListaServicosState extends State<ListaServicos> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _quantidadeController = TextEditingController();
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
            //.where('stock' ,isEqualTo : null)
            .orderBy('nomeDoServico', descending: false)
            .startAt([_searchController.text.toUpperCase()]).endAt(
                ['${_searchController.text.toUpperCase()}\uf8ff']).snapshots(),
        builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.hasError) {
            return const Text('Something went wrong');
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Text("Carregando");
          }

          return ListView(
            children: snapshot.data!.docs.map((DocumentSnapshot document) {
              Map<String, dynamic> data =
                  document.data()! as Map<String, dynamic>;
              

              return Card(
                child: ListTile(
                  isThreeLine: false,
                  title: Text('Mao de Obra :${data['nomeDoServico']}'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Codigo : ${data['codigoDoServico']}'),
                      SizedBox(
                        width: 100,
                        child: TextField(
                          controller: _quantidadeController,
                          decoration: const InputDecoration(
                            hintText: 'Quantidade',
                          ),
                        ),
                      ),
                    
                    ],
                  ),
                  trailing: Text('R\$${data['precoDoServico']}'),
                  onTap: () async {
                    debugPrint(data['nomeDoServico']);

                    context.read<DataServicosProvider>().addServico(
                          DataServicos(
                            nomeDoServico: data['nomeDoServico'],
                            precoDoServico: data['precoDoServico'],
                            codigoDoServico: data['codigoDoServico'],
                            quantidade: 12
                          ),
                        );

                    context.read<TotalPrice>().addTotal(
                          double.parse(
                            data["precoDoServico"]
                                .toString()
                                .replaceAll(',', '.'),
                          ),
                        );

                    Navigator.of(context).pop();
                  },

                  /*
                  onLongPress: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => DetailClientePage(
                          nomeDeCliente: data['nomeCliente'],
                        ),
                      ),
                    );
                  },
                  onTap: () {
                    context.read<DataClienteProvider>().addClient(
                          DataClient(nomeClient: data['nomeCliente']),
                        );
                    Navigator.of(context).pop();
                  },*/
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
