import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:iotechadm/theme.dart';
import 'package:material_ui/material_ui.dart';

class EditPage extends StatefulWidget {
  const EditPage({
    super.key,
    required this.documentId,
    required this.nameProduct,
    required this.price,
    required this.mainUrl,
    required this.code,
    required this.stock,
  });

  final String documentId;
  final String nameProduct;
  final String price;
  final String mainUrl;
  final String code;
  final String stock;
  @override
  State<EditPage> createState() => _EditPageState();
}

class _EditPageState extends State<EditPage> {
  TextEditingController marca = TextEditingController();

  TextEditingController produto = TextEditingController();
  TextEditingController stock = TextEditingController();
  TextEditingController price = TextEditingController();

  TextEditingController descripcion = TextEditingController();
  TextEditingController mainUrl = TextEditingController();
  TextEditingController code = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final FirebaseFirestore db = FirebaseFirestore.instance;

  @override
  void dispose() {
    marca.dispose();
    produto.dispose();
    stock.dispose();
    price.dispose();
    descripcion.dispose();
    mainUrl.dispose();
    code.dispose();
    super.dispose();
  }

  @override
  void initState() {
    if (widget.documentId.isNotEmpty) {
      produto.text = widget.nameProduct;
      price.text = widget.price;
      mainUrl.text = widget.mainUrl;
      code.text = widget.code;
      stock.text = widget.stock;
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar Produto')),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8.0),
                    height: 300.0,
                    width: 300,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppCores.borda),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Image.network(
                      widget.mainUrl,
                      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                      headers: null,
          
                      fit: BoxFit.contain,
                    ),
                  ),
                 
                Container(
                  padding: const EdgeInsets.all(8.0),
                  width: 500,
                  child: Column(
                    
                    children:
                    [
                       TextFormField(
                    controller: produto,
                    decoration: const InputDecoration(labelText: 'Nome do Produto'),
                  ),
                 
                  TextFormField(
                    controller: code,
                    decoration: const InputDecoration(
                      labelText: 'Código do Produto',
                    ),
                  ),
                
                  TextFormField(
                    controller: mainUrl,
                    decoration: const InputDecoration(labelText: 'Url da Imagem'),
                  ),
                 
                    TextFormField(
                    controller: price,
                    decoration: const InputDecoration(labelText: 'Preco'),
                  ),
                  
                  TextFormField(
                    controller: stock,
                    decoration: const InputDecoration(labelText: 'Estoque'),
                  ),
                 
          
          
                    ]
          
                  ),
                  
          
          
                ),
          
                  ElevatedButton(
                    onPressed: () async {
                      if (formKey.currentState!.validate()) {
                        try {
                          await db
                              .collection('Products')
                              .doc(widget.documentId)
                              .update({
                                'nameProduct': produto.text,
                                'price': price.text,
                                'mainUrl': mainUrl.text,
                                'barCode': code.text,
                                'stock': stock.text,
                              });
                          if (kDebugMode) {
                            print('Documento atualizado com sucesso!');
                          }
                        } catch (e) {
                          if (kDebugMode) {
                            print('Erro ao atualizar o documento: $e');
                          }
                        }
                        // ignore: use_build_context_synchronously
                        Navigator.of(context).pop();
                      }
                    },
                    child: const Text('Atualizar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ), // Exemplo de uso do ID do documento
    );
  }
}
