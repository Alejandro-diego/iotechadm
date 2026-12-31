import 'package:brasil_fields/brasil_fields.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:flutter/services.dart';
import 'package:iotechadm/telas/components/campo_formulario.dart';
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

  void _salvar() {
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Cadastrar Cliente"),
      ),
      body: FormularioPagina(
        formKey: _formKey,
        children: [
          CampoFormulario(
            controller: nomeCliente,
            rotulo: 'Nome De Cliente',
            icone: Icons.person,
            teclado: TextInputType.name,
          ),
          CampoFormulario(
            controller: cpfCnpj,
            rotulo: 'CPF/CNPJ',
            erro: 'CPF',
            icone: Icons.credit_card,
            teclado: TextInputType.number,
            formatadores: [
              FilteringTextInputFormatter.digitsOnly,
              CpfOuCnpjFormatter(),
            ],
          ),
          LinhaCampos(
            flexEsquerda: 2,
            CampoFormulario(
              controller: enderco,
              rotulo: 'Enderco',
              icone: Icons.location_on,
              teclado: TextInputType.name,
            ),
            CampoFormulario(
              controller: numeroRua,
              rotulo: 'Numero',
              teclado: TextInputType.number,
            ),
          ),
          LinhaCampos(
            CampoFormulario(
              controller: bairro,
              rotulo: 'Bairro',
              icone: Icons.location_city,
              teclado: TextInputType.text,
            ),
            CampoFormulario(
              controller: cidade,
              rotulo: 'Cidade',
              teclado: TextInputType.text,
            ),
          ),
          LinhaCampos(
            flexEsquerda: 2,
            CampoFormulario(
              controller: cep,
              rotulo: 'CEP',
              icone: Icons.fact_check_outlined,
              teclado: TextInputType.number,
              formatadores: [
                FilteringTextInputFormatter.digitsOnly,
                CepInputFormatter(),
              ],
            ),
            DropdownButtonFormField<String>(
              initialValue: iten1,
              decoration: decoracaoCampo('UF'),
              items: _dropDownMenuItens,
              onChanged: (v) => setState(() => iten1 = v!),
            ),
          ),
          CampoFormulario(
            controller: telefone,
            rotulo: 'Telefone',
            icone: Icons.phone,
            teclado: TextInputType.number,
            formatadores: [
              FilteringTextInputFormatter.digitsOnly,
              TelefoneInputFormatter(),
            ],
          ),
          CampoFormulario(
            controller: email,
            rotulo: 'E-mail',
            icone: Icons.mail,
            teclado: TextInputType.emailAddress,
          ),
          BotaoFormulario(texto: "Add", onPressed: _salvar),
        ],
      ),
    );
  }
}
