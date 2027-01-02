import 'package:brasil_fields/brasil_fields.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:iotechadm/constants.dart';
import 'package:iotechadm/credenciais.dart';
import 'package:iotechadm/models/orcamento.dart';
import 'package:iotechadm/utils.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

typedef _Recursos = ({Uint8List logo, ByteData normal, ByteData negrito});

Future<_Recursos>? _recursos;

/// Lê o logo e as fontes uma vez só. Chamar antes do toque em compartilhar
/// deixa o PDF pronto a tempo de o celular aceitar o compartilhamento.
Future<void> prepararPdf() => _recursos ??= _carregar();

Future<_Recursos> _carregar() async {
  final logo = await rootBundle.load('assets/logo.png');
  return (
    logo: logo.buffer.asUint8List(logo.offsetInBytes, logo.lengthInBytes),
    normal: await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
    negrito: await rootBundle.load('assets/fonts/Roboto-Bold.ttf'),
  );
}

const _escuro = PdfColor.fromInt(0xFF0B1622);
const _ciano = PdfColor.fromInt(0xFF22C7E0);
const _cinza = PdfColor.fromInt(0xFF5B6B7A);
const _claro = PdfColor.fromInt(0xFFF1F5F8);

/// Gera o PDF de um orçamento salvo, com o logo e a data.
Future<Uint8List> pdfDoOrcamento(Map<String, dynamic> dados) async {
  final recursos = await (_recursos ??= _carregar());
  final logo = pw.MemoryImage(recursos.logo);
  final data = (dados['data'] as Timestamp?)?.toDate();
  final servicos = dados['servicos'] as List? ?? [];
  final produtos = dados['produtos'] as List? ?? [];
  final percentual = dados['percentualDesconto'] as num? ?? 0;
  final cpfCnpj = '${dados['clienteCpfCnpj'] ?? ''}';
  final endereco = '${dados['clienteEndereco'] ?? ''}';
  final atendente = '${dados['atendente'] ?? ''}';

  final pdf = pw.Document(
    title: 'Orçamento ${dados['numero']}',
    author: 'IoTech',
    theme: pw.ThemeData.withFont(
      base: pw.Font.ttf(recursos.normal),
      bold: pw.Font.ttf(recursos.negrito),
    ),
  );

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      footer: (context) => pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          'Página ${context.pageNumber} de ${context.pagesCount}',
          style: const pw.TextStyle(fontSize: 9, color: _cinza),
        ),
      ),
      build: (context) => [
        pw.Container(
          padding: const pw.EdgeInsets.all(18),
          decoration: const pw.BoxDecoration(
            color: _escuro,
            borderRadius: pw.BorderRadius.all(pw.Radius.circular(8)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Image(logo, height: 64),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    'CNPJ: $kCnpjEmpresa',
                    style: const pw.TextStyle(
                      fontSize: 10,
                      color: PdfColors.white,
                    ),
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    'ORÇAMENTO',
                    style: pw.TextStyle(
                      fontSize: 20,
                      color: _ciano,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'N° ${dados['numero']}',
                    style: const pw.TextStyle(color: PdfColors.white),
                  ),
                  if (data != null)
                    pw.Text(
                      'Data: ${Utils.toDateWhitBar(data)}',
                      style: const pw.TextStyle(color: PdfColors.white),
                    ),
                ],
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 20),
        pw.Text('Cliente', style: const pw.TextStyle(color: _cinza)),
        pw.Text(
          '${dados['cliente']}',
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
        ),
        if (cpfCnpj.isNotEmpty)
          pw.Text(
            // Com a pontuação, o CPF tem 14 caracteres e o CNPJ, 18.
            '${cpfCnpj.length > 14 ? 'CNPJ' : 'CPF'}: $cpfCnpj',
            style: const pw.TextStyle(fontSize: 9, color: _cinza),
          ),
        if (endereco.isNotEmpty)
          pw.Text(
            endereco,
            style: const pw.TextStyle(fontSize: 9, color: _cinza),
          ),
        // Orçamentos antigos foram salvos sem o nome.
        if (atendente.isNotEmpty && atendente != kSemAtendente) ...[
          pw.SizedBox(height: 8),
          pw.Text('Atendente', style: const pw.TextStyle(color: _cinza)),
          pw.Text(atendente),
        ],
        if (servicos.isNotEmpty) ..._tabela('Serviços', servicos),
        if (produtos.isNotEmpty) ..._tabela('Produtos', produtos),
        pw.SizedBox(height: 20),
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.SizedBox(
            width: 240,
            child: pw.Column(
              children: [
                if (percentual > 0) ...[
                  _linha('Total sem desconto', _real(dados['totalSemDesconto'])),
                  _linha(
                    'Desconto (${percentualFormatado(percentual)}%)',
                    '- ${_real(dados['desconto'])}',
                  ),
                  pw.Divider(color: _cinza, thickness: 0.5),
                ],
                _linha('Total', _real(dados['total']), destaque: true),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  // Cópia exata: o compartilhamento na web envia o buffer inteiro.
  return Uint8List.fromList(await pdf.save());
}

String _real(Object? valor) =>
    UtilBrasilFields.obterReal((valor as num? ?? 0).toDouble());

List<pw.Widget> _tabela(String titulo, List itens) {
  return [
    pw.SizedBox(height: 20),
    pw.Text(
      titulo,
      style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
    ),
    pw.SizedBox(height: 6),
    pw.TableHelper.fromTextArray(
      headers: ['Qtd.', 'Descrição', 'Valor unitário', 'Total'],
      data: [
        for (final item in itens)
          [
            '${item['quantidade']}',
            '${item['descricao']}',
            _real(Utils.valorReal(item['total']) / (item['quantidade'] as num)),
            _real(Utils.valorReal(item['total'])),
          ],
      ],
      border: null,
      headerStyle: pw.TextStyle(
        fontSize: 10,
        color: PdfColors.white,
        fontWeight: pw.FontWeight.bold,
      ),
      headerDecoration: const pw.BoxDecoration(color: _escuro),
      cellStyle: const pw.TextStyle(fontSize: 10),
      oddRowDecoration: const pw.BoxDecoration(color: _claro),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      columnWidths: const {
        0: pw.FixedColumnWidth(40),
        1: pw.FlexColumnWidth(),
        2: pw.FixedColumnWidth(95),
        3: pw.FixedColumnWidth(95),
      },
      cellAlignments: const {
        0: pw.Alignment.center,
        1: pw.Alignment.centerLeft,
        2: pw.Alignment.centerRight,
        3: pw.Alignment.centerRight,
      },
      headerAlignments: const {
        0: pw.Alignment.center,
        1: pw.Alignment.centerLeft,
        2: pw.Alignment.centerRight,
        3: pw.Alignment.centerRight,
      },
    ),
  ];
}

pw.Widget _linha(String texto, String valor, {bool destaque = false}) {
  final estilo = destaque
      ? pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)
      : const pw.TextStyle(fontSize: 11);
  return pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 3),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(texto, style: estilo),
        pw.Text(valor, style: estilo),
      ],
    ),
  );
}
