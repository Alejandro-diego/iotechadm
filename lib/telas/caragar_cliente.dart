import 'package:brasil_fields/brasil_fields.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';


class CargarCliente extends StatefulWidget {
  const CargarCliente({
    super.key,
  });

  @override
  State<CargarCliente> createState() => _CargarClienteState();
}

class _CargarClienteState extends State<CargarCliente> {
  String iten1 = 'SC';

  static const menuItems = <String>['RS', 'SC', 'PR', 'SP', 'RJ', 'AC'];
  final List<DropdownMenuItem<String>> _dropDownMenuItens = menuItems
      .map((String value) => DropdownMenuItem<String>(
            value: value,
            child: Text(value),
          ))
      .toList();
  TextEditingController apellido = TextEditingController();

  TextEditingController nomeCliente = TextEditingController();
  TextEditingController bairro = TextEditingController();
  TextEditingController numeroRua = TextEditingController();
  TextEditingController cpfCnpj = TextEditingController();
  TextEditingController enderco = TextEditingController();
  TextEditingController cidade = TextEditingController();
  TextEditingController cep = TextEditingController();
  TextEditingController telefone = TextEditingController();
  TextEditingController email = TextEditingController();
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    email.dispose();
    nomeCliente.dispose();
    cpfCnpj.dispose();
    enderco.dispose();
    cidade.dispose();
    cep.dispose();
    telefone.dispose();
    numeroRua.dispose();
    bairro.dispose();
    apellido.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Cadastrar Cliente"),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40,vertical: 8),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  keyboardType: TextInputType.name,
                  controller: nomeCliente,
                  cursorColor: Colors.red,
                  // style: const TextStyle(fontSize: 20),
                  decoration: const InputDecoration(
                    labelText: 'Nome De Cliente',
                    labelStyle: TextStyle(color: Colors.white),
                    prefixIcon: Padding(
                      padding: EdgeInsetsDirectional.only(start: 2),
                      child: Icon(
                        Icons.person,
                        size: 35,
                        color: Colors.grey,
                      ),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(width: 2, color: Colors.red),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Nome De Cliente';
                    }
                    return null;
                  },
                ),
                 
                TextFormField(
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    CpfOuCnpjFormatter(),
                  ],

                  keyboardType: TextInputType.number,
                  controller: cpfCnpj,
                  cursorColor: Colors.red,
                  // style: const TextStyle(fontSize: 20),
                  decoration: const InputDecoration(
                    labelText: 'CPF/CNPJ',
                    labelStyle: TextStyle(color: Colors.white),
                    prefixIcon: Padding(
                      padding: EdgeInsetsDirectional.only(start: 2),
                      child: Icon(
                        Icons.credit_card,
                        size: 35,
                        color: Colors.grey,
                      ),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(width: 2, color: Colors.red),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'CPF';
                    }
                    return null;
                  },
                ),
                Row(
                  children: [
                    SizedBox(
                      width: 400,
                      child: TextFormField(
                        keyboardType: TextInputType.name,
                        controller: enderco,
                        cursorColor: Colors.red,
                        // style: const TextStyle(fontSize: 20),
                        decoration: const InputDecoration(
                          labelText: 'Enderco',
                          labelStyle: TextStyle(color: Colors.white),
                          prefixIcon: Padding(
                            padding: EdgeInsetsDirectional.only(start: 2),
                            child: Icon(
                              Icons.location_on,
                              size: 35,
                              color: Colors.grey,
                            ),
                          ),
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(width: 2, color: Colors.red),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Enderco';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    SizedBox(
                      width: 60,
                      child: TextFormField(
                        keyboardType: TextInputType.number,
                        controller: numeroRua,
                        cursorColor: Colors.red,
                        // style: const TextStyle(fontSize: 20),
                        decoration: const InputDecoration(
                          labelText: 'Numero',
                          labelStyle: TextStyle(color: Colors.white),
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(width: 2, color: Colors.red),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Numero';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    SizedBox(
                      width: 180,
                      child: TextFormField(
                        keyboardType: TextInputType.text,
                        controller: bairro,
                        cursorColor: Colors.red,
                        decoration: const InputDecoration(
                          labelText: 'Bairro',
                          labelStyle: TextStyle(color: Colors.white),
                          prefixIcon: Padding(
                            padding: EdgeInsetsDirectional.only(start: 2),
                            child: Icon(
                              Icons.location_city,
                              size: 35,
                              color: Colors.grey,
                            ),
                          ),
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(width: 2, color: Colors.red),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Bairro';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    SizedBox(
                      width: 180,
                      child: TextFormField(
                        keyboardType: TextInputType.text,
                        controller: cidade,
                        cursorColor: Colors.red,
                        decoration: const InputDecoration(
                          labelText: 'Cidade',
                          labelStyle: TextStyle(color: Colors.white),
                          prefixIcon: Padding(
                            padding: EdgeInsetsDirectional.only(start: 2),
                          ),
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(width: 2, color: Colors.red),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Cidade';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    SizedBox(
                      width: 300,
                      child: TextFormField(
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          CepInputFormatter(),
                        ],

                        keyboardType: TextInputType.number,
                        controller: cep,
                        cursorColor: Colors.red,
                        // style: const TextStyle(fontSize: 20),
                        decoration: const InputDecoration(
                          labelText: 'CEP',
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
                            borderSide: BorderSide(width: 2, color: Colors.red),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'CEP';
                          }
                          return null;
                        },
                      ),
                    ),
                    const Text('UF :'),
                    DropdownButton<String>(
                      value: iten1,
                      onChanged: ((v) {
                        setState(() {
                          debugPrint(v);
                          iten1 = v!;
                        });
                      }),
                      items: _dropDownMenuItens,
                    ),
                  ],
                ),
                TextFormField(
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    TelefoneInputFormatter()
                  ],

                  controller: telefone,
                  cursorColor: Colors.red,
                  // style: const TextStyle(fontSize: 20),
                  decoration: const InputDecoration(
                    labelText: 'Telefone',
                    labelStyle: TextStyle(color: Colors.white),
                    prefixIcon: Padding(
                      padding: EdgeInsetsDirectional.only(start: 2),
                      child: Icon(
                        Icons.phone,
                        size: 35,
                        color: Colors.grey,
                      ),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(width: 2, color: Colors.red),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Telefone';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  keyboardType: TextInputType.emailAddress,

                  controller: email,
                  cursorColor: Colors.red,
                  // style: const TextStyle(fontSize: 20),
                  decoration: const InputDecoration(
                    labelText: 'E-mail',
                    labelStyle: TextStyle(color: Colors.white),
                    prefixIcon: Padding(
                      padding: EdgeInsetsDirectional.only(start: 2),
                      child: Icon(
                        Icons.mail,
                        size: 35,
                        color: Colors.grey,
                      ),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(width: 2, color: Colors.red),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'E-mail';
                    }
                    return null;
                  },
                ),
                const SizedBox(
                  height: 20,
                ),
                ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        _db.collection('clientes').add({
                          'cidade': cidade.text,
                          'nomeCliente': nomeCliente.text,
                          'enderco': enderco.text,
                          'cep': cep.text,
                          'cpfCnpj': cpfCnpj.text,
                          'telefone': telefone.text,
                          'estado': iten1,
                          'email': email.text,
                          'numeroRua': numeroRua.text,
                          'bairro': bairro.text,
                          
                        });
                        Navigator.of(context).pop();
                      }
                    },
                    child: const Text("Add")),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
