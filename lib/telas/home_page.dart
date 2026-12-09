

import 'package:firebase_auth/firebase_auth.dart';
import 'package:iotechadm/telas/caragar_produto.dart';
import 'package:iotechadm/telas/list_produc.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
 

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
                /*  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const VentasPage(),
                    ),
                  );*/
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
                      builder: (context) => const ListProduct(),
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
