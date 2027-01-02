import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iotechadm/models/orcamento_pdf.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Map<String, dynamic> orcamento(int linhas) => {
    'numero': '383428334',
    'cliente': 'Comércio de Equipamentos Eletrônicos São João Ltda',
    'clienteCpfCnpj': '12.345.678/0001-95',
    'clienteEndereco':
        'Rua das Palmeiras, 1200 - Centro - Balneário Camboriú/SC - '
        'CEP 88.330-000',
    'atendente': 'João Conceição',
    'data': Timestamp.fromDate(DateTime(2027, 1, 4)),
    'servicos': [
      {
        'descricao': 'Instalação de caixa de som de teto',
        'quantidade': 1,
        'total': '250,00',
      },
    ],
    'produtos': [
      for (var i = 0; i < linhas; i++)
        {
          'descricao':
              'Receiver AV 7.2 canais – “Dolby Atmos”, 8K, com calibração '
              'automática e controle por aplicativo',
          'quantidade': 2,
          'total': '2.462,80',
        },
    ],
    'totalSemDesconto': 250 + 2462.80 * linhas,
    'percentualDesconto': 10,
    'desconto': 271.28,
    'total': 2441.52,
  };

  test('gera um PDF válido, também com muitas linhas', () async {
    for (final linhas in [1, 60]) {
      final bytes = await pdfDoOrcamento(orcamento(linhas));
      expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
      // Para conferir o resultado: PDF_SAIDA=/pasta flutter test ...
      final saida = Platform.environment['PDF_SAIDA'];
      if (saida != null) File('$saida/orc_$linhas.pdf').writeAsBytesSync(bytes);
    }
  });
}
