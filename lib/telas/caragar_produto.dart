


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
  TextEditingController produto = TextEditingController();
  TextEditingController stock = TextEditingController();
  TextEditingController precio = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  TextEditingController descripcion = TextEditingController();
  TextEditingController mainUrl = TextEditingController();
  TextEditingController barCode = TextEditingController();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  @override
  void dispose() {
    produto.dispose();
    stock.dispose();
    precio.dispose();
    descripcion.dispose();
    mainUrl.dispose();
    barCode.dispose();

    super.dispose();
  }

  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Produto"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const Spacer(),
              TextFormField(
                keyboardType: TextInputType.name,
                controller: descripcion,
                cursorColor:  Colors.blue,
                // style: const TextStyle(fontSize: 20),
                decoration: const InputDecoration(
                  labelText: 'Descrição',
                  labelStyle: TextStyle(color: Colors.black),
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
                keyboardType: TextInputType.name,
                controller: produto,
                cursorColor: Colors.blue,
                // style: const TextStyle(fontSize: 20),
                decoration: const InputDecoration(
                  labelText: 'Produto',
                  labelStyle: TextStyle(color: Colors.black),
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
                keyboardType: TextInputType.number,
                controller: barCode,
                cursorColor: Colors.blue,
                // style: const TextStyle(fontSize: 20),
                decoration: const InputDecoration(
                  labelText: 'BarCode',
                  labelStyle: TextStyle(color: Colors.black),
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
                    return 'BarCode';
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
                  labelText: 'URL Principal',
                  labelStyle: TextStyle(color: Colors.black),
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
                    return 'Referencia';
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
                  labelStyle: TextStyle(color: Colors.black),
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
                  labelStyle: TextStyle(color: Colors.black),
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
              const Spacer(),
              ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _db.collection('Products').doc().set({
                        'description': descripcion.text,
                        'nameProduct': produto.text,
                        'barCode': barCode.text,
                        'mainUrl': mainUrl.text,
                        'stock': int.parse(stock.text),
                        'price': precio.text,
                      });
                      Navigator.of(context).pop();
                    }
                    if (int.parse(stock.text) >= 1) {
                      _db
                          .collection('producFaltante')
                          .doc(barCode.text)
                          .delete();
                    }
                  },
                  child: const Text("Add")),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  
}
