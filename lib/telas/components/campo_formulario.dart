import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Espaço entre os campos de todos os formulários.
const double espacoFormulario = 16;

InputDecoration decoracaoCampo(String rotulo, [IconData? icone]) {
  return InputDecoration(
    labelText: rotulo,
    prefixIcon: icone == null ? null : Icon(icone),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
  );
}

/// Formulário com rolagem, centralizado e com espaço igual entre os campos.
class FormularioPagina extends StatelessWidget {
  const FormularioPagina({
    super.key,
    required this.formKey,
    required this.children,
  });

  final GlobalKey<FormState> formKey;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Form(
            key: formKey,
            child: Column(spacing: espacoFormulario, children: children),
          ),
        ),
      ),
    );
  }
}

class CampoFormulario extends StatelessWidget {
  const CampoFormulario({
    super.key,
    required this.controller,
    required this.rotulo,
    this.icone,
    this.teclado,
    this.erro,
    this.formatadores,
    this.obrigatorio = true,
  });

  final TextEditingController controller;
  final String rotulo;
  final IconData? icone;
  final TextInputType? teclado;

  /// Aviso de campo vazio. Sem ele, mostra o rótulo.
  final String? erro;
  final List<TextInputFormatter>? formatadores;
  final bool obrigatorio;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: teclado,
      inputFormatters: formatadores,
      decoration: decoracaoCampo(rotulo, icone),
      validator: (value) {
        if (obrigatorio && (value == null || value.isEmpty)) {
          return erro ?? rotulo;
        }
        return null;
      },
    );
  }
}

/// Dois campos lado a lado, com larguras proporcionais à tela.
class LinhaCampos extends StatelessWidget {
  const LinhaCampos(
    this.esquerda,
    this.direita, {
    super.key,
    this.flexEsquerda = 1,
  });

  final Widget esquerda;
  final Widget direita;
  final int flexEsquerda;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: flexEsquerda, child: esquerda),
        const SizedBox(width: espacoFormulario),
        Expanded(child: direita),
      ],
    );
  }
}

class BotaoFormulario extends StatelessWidget {
  const BotaoFormulario({
    super.key,
    required this.texto,
    required this.onPressed,
  });

  final String texto;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(onPressed: onPressed, child: Text(texto)),
      ),
    );
  }
}
