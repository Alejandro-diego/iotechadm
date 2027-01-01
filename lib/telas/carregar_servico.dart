import 'package:brasil_fields/brasil_fields.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:iotechadm/telas/components/campo_formulario.dart';
import 'package:material_ui/material_ui.dart';

class CarregarServico extends StatefulWidget {
  const CarregarServico({super.key});

  @override
  State<CarregarServico> createState() => _CarregarServicoState();
}

class _CarregarServicoState extends State<CarregarServico> {
  final _formKey = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _palavraBusca = TextEditingController();
  final _descricao = TextEditingController();
  final _codigo = TextEditingController();
  final _preco = TextEditingController();

  @override
  void dispose() {
    _nome.dispose();
    _palavraBusca.dispose();
    _descricao.dispose();
    _codigo.dispose();
    _preco.dispose();
    super.dispose();
  }

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    final nome = _nome.text.trim();
    final palavraBusca = _palavraBusca.text.trim();
    FirebaseFirestore.instance
        .collection('servicos')
        .add({
          'nomeDoServico': nome,
          // A lista de serviços ordena e busca pelo início desta palavra.
          'key': (palavraBusca.isEmpty ? nome : palavraBusca).toLowerCase(),
          'descripcion': _descricao.text.trim(),
          'codigoDoServico': int.parse(_codigo.text),
          'precoDoServico': _preco.text,
        })
        .then(
          (_) => messenger.showSnackBar(
            const SnackBar(content: Text('Serviço cadastrado.')),
          ),
          onError: (Object erro) => messenger.showSnackBar(
            SnackBar(content: Text('Erro ao cadastrar o serviço: $erro')),
          ),
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cadastrar Serviço')),
      body: FormularioPagina(
        formKey: _formKey,
        children: [
          CampoFormulario(
            controller: _nome,
            rotulo: 'Nome do Serviço',
            erro: 'Informe o nome do serviço',
            icone: Icons.build,
            teclado: TextInputType.text,
          ),
          CampoFormulario(
            controller: _palavraBusca,
            rotulo: 'Palavra para busca (ex.: led)',
            icone: Icons.search,
            teclado: TextInputType.text,
            obrigatorio: false,
          ),
          CampoFormulario(
            controller: _descricao,
            rotulo: 'Descrição',
            erro: 'Informe a descrição',
            icone: Icons.article_outlined,
            teclado: TextInputType.text,
          ),
          LinhaCampos(
            CampoFormulario(
              controller: _codigo,
              rotulo: 'Código',
              erro: 'Informe o código',
              icone: Icons.tag,
              teclado: TextInputType.number,
              formatadores: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(9),
              ],
            ),
            CampoFormulario(
              controller: _preco,
              rotulo: 'Preço',
              erro: 'Informe o preço',
              icone: Icons.attach_money_outlined,
              teclado: TextInputType.number,
              formatadores: [
                FilteringTextInputFormatter.digitsOnly,
                CentavosInputFormatter(),
              ],
            ),
          ),
          BotaoFormulario(texto: 'Adicionar', onPressed: _salvar),
        ],
      ),
    );
  }
}
