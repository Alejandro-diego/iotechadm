import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:iotechadm/theme.dart';
import 'package:iotechadm/telas/components/campo_formulario.dart';
import 'package:material_ui/material_ui.dart';

class EditPage extends StatefulWidget {
  const EditPage({
    super.key,
    required this.documentId,
    required this.nameProduct,
    required this.marca,
    required this.price,
    required this.mainUrl,
    required this.code,
    required this.stock,
  });

  final String documentId;
  final String nameProduct;
  final String marca;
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
      marca.text = widget.marca;
      price.text = widget.price;
      mainUrl.text = widget.mainUrl;
      code.text = widget.code;
      stock.text = widget.stock;
    }
    super.initState();
  }

  Future<void> _atualizar() async {
    if (formKey.currentState!.validate()) {
      try {
        await db
            .collection('Products')
            .doc(widget.documentId)
            .update({
              'nameProduct': produto.text,
              'marca': marca.text,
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar Produto')),
      body: FormularioPagina(
        formKey: formKey,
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
          CampoFormulario(
            controller: produto,
            rotulo: 'Nome do Produto',
            icone: Icons.assignment,
            obrigatorio: false,
          ),
          CampoFormulario(
            controller: marca,
            rotulo: 'Marca',
            icone: Icons.sell_outlined,
            obrigatorio: false,
          ),
          CampoFormulario(
            controller: code,
            rotulo: 'Código do Produto',
            icone: Icons.edgesensor_high_outlined,
            obrigatorio: false,
          ),
          CampoFormulario(
            controller: mainUrl,
            rotulo: 'Url da Imagem',
            icone: Icons.assignment_late_outlined,
            obrigatorio: false,
          ),
          LinhaCampos(
            CampoFormulario(
              controller: price,
              rotulo: 'Preco',
              icone: Icons.attach_money_outlined,
              obrigatorio: false,
            ),
            CampoFormulario(
              controller: stock,
              rotulo: 'Estoque',
              icone: Icons.fact_check_outlined,
              obrigatorio: false,
            ),
          ),
          BotaoFormulario(texto: 'Atualizar', onPressed: _atualizar),
        ],
      ),
    );
  }
}
