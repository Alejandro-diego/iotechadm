import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:iotechadm/models/data_client.dart';
import 'package:iotechadm/models/data_client_provider.dart';
import 'package:iotechadm/theme.dart';
import 'package:iotechadm/utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';



class ListClientes extends StatefulWidget {
  const ListClientes({
    super.key,
  });

  @override
  State<ListClientes> createState() => _ListClientesState();
}

class _ListClientesState extends State<ListClientes> {
  late bool find = false;
  final _searchController = TextEditingController();

  late final _clientes = FirebaseFirestore.instance
      .collection('clientes')
      .orderBy('nomeCliente', descending: find)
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
          decoration: AppTheme.decoracaoBusca('Lista de Clientes'),
          onChanged: (value) => setState(() {}),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _clientes,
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
              data['nomeCliente'],
              data['cpfCnpj'],
              data['telefone'],
            ]);
          });
          if (encontrados.isEmpty) {
            return const Center(child: Text('Nenhum cliente encontrado.'));
          }

          return ListView(
            children: encontrados.map((DocumentSnapshot document) {
              Map<String, dynamic> data =
                  document.data()! as Map<String, dynamic>;

              return Padding(
                padding:  EdgeInsets.symmetric(horizontal: 40.0, vertical: 8.0),
                child: Card(
                  child: ListTile(
                    isThreeLine: true,
                    title: Text('Razao social :${data['nomeCliente']}'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('CPF/CNPJ  :${data['cpfCnpj']}'),
                        Text('Enderco: ${data['enderco']} ,N° ${data['numeroRua']}, Bairro: ${data['bairro']}, Cidade: ${data['cidade']}'),
                        Text('Telefone: ${data['telefone']}, Email: ${data['email']}'),
                      ],
                    ),
                    onLongPress: () {
                      /*
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => DetailClientePage(
                            nomeDeCliente: data['nomeCliente'],
                          ),
                        ),
                      );
                   */ },
                    onTap: () {
                      
                      context.read<DataClienteProvider>().addClient(
                            DataClient(nomeClient: data['nomeCliente']),
                          );
                      Navigator.of(context).pop();
                   },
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
