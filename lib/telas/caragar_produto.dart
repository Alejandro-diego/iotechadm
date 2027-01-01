


import 'package:brasil_fields/brasil_fields.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:iotechadm/telas/components/campo_formulario.dart';
import 'package:material_ui/material_ui.dart';

class CargarProduto extends StatefulWidget {
  const CargarProduto(
      {super.key,
     });

 
  @override
  State<CargarProduto> createState() => _CargarProdutoState();
}

class _CargarProdutoState extends State<CargarProduto> {

  String category = 'Modulos';

  static const menucategory = <String>['Modulos', 'Hi-Fi Son',"Network" ,'Keypads', 'Assessorios', 'Cabos', 'Outros'];
  final List<DropdownMenuItem<String>> dropDowncategory = menucategory
      .map((String value) => DropdownMenuItem<String>(
            value: value,
            child: Text(value),
          ))
      .toList();





  TextEditingController marca = TextEditingController();
  TextEditingController produto = TextEditingController();
  TextEditingController stock = TextEditingController();
  TextEditingController precio = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  TextEditingController descripcion = TextEditingController();
  TextEditingController mainUrl = TextEditingController();
  TextEditingController code = TextEditingController();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  @override
  void dispose() {
    marca.dispose();  
    produto.dispose();
    stock.dispose();
    precio.dispose();
    descripcion.dispose();
    mainUrl.dispose();
    code.dispose();

    super.dispose();
  }

  void _salvar() {
    if (_formKey.currentState!.validate()) {
      _db.collection('Products').doc().set({
        'category': category.toLowerCase(),
        'description': descripcion.text,
        'marca': marca.text,
        'nameProduct': produto.text,
        'barCode': code.text,
        'mainUrl': mainUrl.text,
        'stock': stock.text,
        'price': precio.text,
      });
      Navigator.of(context).pop();
    }
    if (int.parse(stock.text) >= 1) {
      _db
          .collection('producFaltante')
          .doc(code.text)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Produtos"),
      ),
      body: FormularioPagina(
        formKey: _formKey,
        children: [
          DropdownButtonFormField<String>(
            initialValue: category,
            isExpanded: true,
            decoration: decoracaoCampo('Categoria', Icons.category_outlined),
            items: dropDowncategory,
            onChanged: (v) => setState(() => category = v!),
          ),
          CampoFormulario(
            controller: marca,
            rotulo: 'Marca',
            icone: Icons.sell_outlined,
            teclado: TextInputType.name,
          ),
          CampoFormulario(
            controller: produto,
            rotulo: 'Produto',
            icone: Icons.assignment,
            teclado: TextInputType.name,
          ),
          CampoFormulario(
            controller: descripcion,
            rotulo: 'Descrição',
            icone: Icons.article_outlined,
            teclado: TextInputType.name,
          ),
          CampoFormulario(
            controller: code,
            rotulo: 'Code',
            icone: Icons.edgesensor_high_outlined,
            teclado: TextInputType.number,
          ),
          CampoFormulario(
            controller: mainUrl,
            rotulo: 'URL Imagem',
            icone: Icons.assignment_late_outlined,
            teclado: TextInputType.text,
          ),
          LinhaCampos(
            CampoFormulario(
              controller: stock,
              rotulo: 'Quantidade',
              icone: Icons.fact_check_outlined,
              teclado: TextInputType.number,
            ),
            CampoFormulario(
              controller: precio,
              rotulo: 'Preco',
              icone: Icons.attach_money_outlined,
              teclado: TextInputType.number,
              formatadores: [
                FilteringTextInputFormatter.digitsOnly,
                CentavosInputFormatter(),
              ],
            ),
          ),
          BotaoFormulario(texto: "Add", onPressed: _salvar),
        ],
      ),
    );
  }
}
