

import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:iotechadm/telas/caragar_cliente.dart';
import 'package:iotechadm/telas/caragar_produto.dart';
import 'package:iotechadm/telas/list_produc.dart';
import 'package:iotechadm/telas/lista_clientes.dart';
import 'package:iotechadm/telas/lista_de_servicios2.dart';
//import 'package:iotechadm/telas/lista_de_servicos.dart';
import 'package:iotechadm/telas/ordem_page.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  late Random random = Random();
 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('IotechADM'),
      ),
      body: Container(
        color: const Color.fromARGB(255, 17, 37, 68),
        child: Center(
          child: Column(
            children: [
              const Spacer(),
              ElevatedButton(
                child: const Text('Orcamentos'),
                onPressed: () {
                String generatedNumber = '';
                        for (int i = 0; i < 9; i++) {
                          generatedNumber +=
                              ((random.nextInt(9) + 1).toString());
                        }

                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => OrdemPage(
                              numeroOrdem: generatedNumber,
                            ),
                          ),
                        );
                },
              ),
               const Spacer(),
              ElevatedButton(
                child: const Text('Carregar Cliente'),
                onPressed: () {
                 Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const CargarCliente(),
                    ),
                  );
                },
              ),
              const Spacer(),
             
              ElevatedButton(
                child: const Text('Carregar Produto'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const CargarProduto(),
                    ),
                  );
                },
              ),
         
             const Spacer(),
              ElevatedButton(
                child: const Text('Lista de Produtos'),
                onPressed: () {
                 Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const ListProduct(paraVenda: false,),
                    ),
                  );
                },
              ),
                  const Spacer(),
              ElevatedButton(
                child: const Text('Lista de Serviços'),
                onPressed: () {
                 Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const ListaDeServicios2(paraVenda: false,),
                    ),
                  );
                },
              ),
                const Spacer(),
              ElevatedButton(
                child: const Text('Lista de Clientes'),
                onPressed: () {
                 Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const ListClientes(),
                    ),
                  );
                },
              ),
              const Spacer(),
              ElevatedButton(
                child: const Text('SingOut'),
                onPressed: () {
                  FirebaseAuth.instance.signOut();
                },
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
