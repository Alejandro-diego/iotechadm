import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:iotechadm/models/data_client.dart';
import 'package:iotechadm/models/data_client_provider.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            hintText: 'Lista de Clientes',
            suffixIcon: Icon(Icons.search),
          ),
          onChanged: (value) => setState(() {}),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('clientes')
            //.where('stock' ,isEqualTo : null)
            .orderBy('nomeCliente', descending: find)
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

              return Padding(
                padding:  EdgeInsets.symmetric(horizontal: 40.0, vertical: 8.0),
                child: Card(
                  color: const Color.fromARGB(255, 35, 64, 107),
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
