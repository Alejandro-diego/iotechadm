


import 'package:brasil_fields/brasil_fields.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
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

  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Produtos"),
      ),
      body: 
         Padding(
          padding:  EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width * 0.15),
        
        
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                    
                    
                    
                  const Spacer(),
                    
                    
                    
                  Row(children: [
                    
                    const Text("Categoria: ", style: TextStyle(fontSize: 18),),
                    dropDowncategory.isNotEmpty
                        ? DropdownButton<String>(
                            value: category,
                            items: dropDowncategory,
                            onChanged: (String? newValue) {
                              setState(() {
                                category = newValue!;
                              });
                            },
                          )
                        : const SizedBox.shrink(),
                  ],),
                  const Spacer(),
                   TextFormField(
                    keyboardType: TextInputType.name,
                    controller: marca,
                    cursorColor: Colors.blue,
                    // style: const TextStyle(fontSize: 20),
                    decoration: const InputDecoration(
                      labelText: 'Marca',
                      labelStyle: TextStyle(color: Colors.white),
                      prefixIcon: Padding(
                        padding: EdgeInsetsDirectional.only(start: 2),
                        child: Icon(
                          Icons.assignment,
                          size: 35,
                          color: Colors.grey,
                        ),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(width: 2, color: Colors.blue),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Marca';
                      }
                      return null;
                    },
                  ),
                  const Spacer(),
                  TextFormField(
                    keyboardType: TextInputType.name,
                    controller: produto,
                    cursorColor: Colors.blue,
                    // style: const TextStyle(fontSize: 20),
                    decoration: const InputDecoration(
                      labelText: 'Produto',
                      labelStyle: TextStyle(color: Colors.white),
                      prefixIcon: Padding(
                        padding: EdgeInsetsDirectional.only(start: 2),
                        child: Icon(
                          Icons.assignment,
                          size: 35,
                          color: Colors.grey,
                        ),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(width: 2, color: Colors.blue),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Produto';
                      }
                      return null;
                    },
                  ),
                  const Spacer(),
                    
                    
                  TextFormField(
                    keyboardType: TextInputType.name,
                    controller: descripcion,
                    cursorColor:  Colors.blue,
                    // style: const TextStyle(fontSize: 20),
                    decoration: const InputDecoration(
                      labelText: 'Descrição',
                      labelStyle: TextStyle(color: Colors.white),
                      prefixIcon: Padding(
                        padding: EdgeInsetsDirectional.only(start: 2),
                        child: Icon(
                          Icons.article_outlined,
                          size: 35,
                          color: Colors.grey,
                        ),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(width: 2, color: Colors.blue),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Descrição';
                      }
                      return null;
                    },
                  ),
                  const Spacer(),
                  
                  TextFormField(
                    keyboardType: TextInputType.number,
                    controller: code,
                    cursorColor: Colors.blue,
                    // style: const TextStyle(fontSize: 20),
                    decoration: const InputDecoration(
                      labelText: 'Code',
                      labelStyle: TextStyle(color: Colors.white),
                      prefixIcon: Padding(
                        padding: EdgeInsetsDirectional.only(start: 2),
                        child: Icon(
                          Icons.edgesensor_high_outlined,
                          size: 35,
                          color: Colors.grey,
                        ),
                      ),
                    
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(width: 2, color: Colors.blue),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Code';
                      }
                      return null;
                    },
                  ),
                  const Spacer(),
                  TextFormField(
                    keyboardType: TextInputType.text,
                    controller: mainUrl,
                    cursorColor: Colors.blue,
                    decoration: const InputDecoration(
                      labelText: 'URL Imagem',
                      labelStyle: TextStyle(color: Colors.white),
                      prefixIcon: Padding(
                        padding: EdgeInsetsDirectional.only(start: 2),
                        child: Icon(
                          Icons.assignment_late_outlined,
                          size: 35,
                          color: Colors.grey,
                        ),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(width: 2, color: Colors.blue),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'URL Imagem';
                      }
                      return null;
                    },
                  ),
                  const Spacer(),
                  TextFormField(
                    keyboardType: TextInputType.number,
                    controller: stock,
                    cursorColor: Colors.blue,
                    // style: const TextStyle(fontSize: 20),
                    decoration: const InputDecoration(
                      labelText: 'Quantidade',
                      labelStyle: TextStyle(color: Colors.white),
                      prefixIcon: Padding(
                        padding: EdgeInsetsDirectional.only(start: 2),
                        child: Icon(
                          Icons.fact_check_outlined,
                          size: 35,
                          color: Colors.grey,
                        ),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(width: 2, color: Colors.blue),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Quantidade';
                      }
                      return null;
                    },
                  ),
                  const Spacer(),
                  TextFormField(
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      CentavosInputFormatter()
                    ],
                    
                    controller: precio,
                    cursorColor: Colors.blue,
                    // style: const TextStyle(fontSize: 20),
                    decoration: const InputDecoration(
                      labelText: 'Preco',
                      labelStyle: TextStyle(color: Colors.white),
                      prefixIcon: Padding(
                        padding: EdgeInsetsDirectional.only(start: 2),
                        child: Icon(
                          Icons.attach_money_outlined,
                          size: 35,
                          color: Colors.grey,
                        ),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(width: 2, color: Colors.blue),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Preco';
                      }
                      return null;
                    },
                  ),
            
            
            
                  //////////////////////////////////////////////////////////////////////////////////////////////
                  const Spacer(),
                  ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          _db.collection('Products').doc().set({
                            'category': category.toLowerCase(),
                            'description': descripcion.text,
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
                      },
                      child: const Text("Add"),
                      ),
                  const Spacer(),
                ],
              ),
            ),
          ),
      
      
    );
  }

  
}
