import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'main.dart';

class ImpressoraService {
  // MÉTODO PARA RELATÓRIO
  static Future<void> imprimirRelatorio({
    required String periodo,
    required List<VendaFinalizada> vendas,
    required double totalGeral,
    required String nomeLoja,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80.copyWith(
          marginLeft: 0, marginRight: 0, marginTop: 6, marginBottom: 6,
        ),
        build: (pw.Context context) {
          return pw.Container(
            width: 220,
            padding: const pw.EdgeInsets.symmetric(horizontal: 8),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Center(
                  child: pw.Text(
                    nomeLoja.toUpperCase(),
                    style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                  ),
                ),
                pw.SizedBox(height: 2),
                pw.Center(
                  child: pw.Text(
                    "RELATÓRIO DE VENDAS",
                    style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
                  ),
                ),
                pw.Center(
                  child: pw.Text(
                    "Período: $periodo",
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                ),
                pw.Center(
                  child: pw.Text(
                    "Data: ${_formatData(DateTime.now())}",
                    style: const pw.TextStyle(fontSize: 7),
                  ),
                ),
                pw.SizedBox(height: 6),
                linhaTracejada(),
                if (vendas.isEmpty)
                  pw.Center(
                    child: pw.Text(
                      "Nenhuma venda encontrada neste período",
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                  )
                else
                  ...vendas.map((v) {
                    return pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.SizedBox(height: 6),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                              _formatData(v.data), 
                              style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold)
                            ),
                            pw.Text(
                              v.metodoPagamento, 
                              style: pw.TextStyle(fontSize: 7, decoration: pw.TextDecoration.underline),
                            ),
                          ],
                        ),
                        pw.SizedBox(height: 2),
                        ...v.itens.map((it) => pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Expanded(
                              child: pw.Text(
                                "- ${it.produto.nome} x${it.quantidade}", 
                                style: const pw.TextStyle(fontSize: 7)
                              ),
                            ),
                            pw.Text(
                              formatarKz(it.subtotal), 
                              style: const pw.TextStyle(fontSize: 7)
                            ),
                          ],
                        )),
                        pw.SizedBox(height: 2),
                        // 🔥 EXIBIR SUBTOTAL, IVA E TOTAL NO RELATÓRIO
                        if (v.percentagemIVA > 0) ...[
                          pw.Align(
                            alignment: pw.Alignment.centerRight,
                            child: pw.Text(
                              "Subtotal: ${formatarKz(v.subtotal)}", 
                              style: pw.TextStyle(fontSize: 7)
                            ),
                          ),
                          pw.Align(
                            alignment: pw.Alignment.centerRight,
                            child: pw.Text(
                              "IVA (${v.percentagemIVA.toInt()}%): ${formatarKz(v.valorIVA)}", 
                              style: pw.TextStyle(fontSize: 7)
                            ),
                          ),
                        ],
                        pw.Align(
                          alignment: pw.Alignment.centerRight,
                          child: pw.Text(
                            "Total: ${formatarKz(v.total)}", 
                            style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold)
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        linhaTracejada(),
                      ],
                    );
                  }),
                pw.SizedBox(height: 8),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      "TOTAL VENDIDO", 
                      style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)
                    ),
                    pw.Text(
                      "${formatarKz(totalGeral)}", 
                      style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)
                    ),
                  ],
                ),
                pw.SizedBox(height: 4),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text("Nº DE VENDAS:", style: const pw.TextStyle(fontSize: 9)),
                    pw.Text("${vendas.length}", style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                  ],
                ),
                pw.SizedBox(height: 15),
                linhaTracejada(),
                pw.SizedBox(height: 6),
                pw.Center(
                  child: pw.Text(
                    "Fim do Relatório",
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                ),
                pw.Center(
                  child: pw.Text(
                    "Obrigado pela preferência!",
                    style: pw.TextStyle(fontSize: 7, color: PdfColors.grey),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  // MÉTODO PARA IMPRIMIR TALÃO (RECIBO) COMPLETO COM IVA
  static Future<void> imprimirTalaoCompleto({
    required VendaFinalizada venda,
    required String nomeLoja,
    required String endereco,
    required String nif,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80.copyWith(
          marginLeft: 0,
          marginRight: 0,
          marginTop: 6,
          marginBottom: 6,
        ),
        build: (pw.Context context) {
          return pw.Container(
            width: 220,
            padding: const pw.EdgeInsets.symmetric(horizontal: 8),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // NOME DA LOJA
                pw.Center(
                  child: pw.Text(
                    nomeLoja.toUpperCase(),
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.SizedBox(height: 2),
                pw.Center(
                  child: pw.Text(
                    "Mini Mercado",
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                ),
                pw.SizedBox(height: 4),
                
                // ENDEREÇO DA LOJA
                if (endereco.isNotEmpty && endereco != "Endereço não disponível" && endereco != "Endereço não informado")
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey300, width: 0.5),
                      borderRadius: pw.BorderRadius.circular(4),
                    ),
                    child: pw.Center(
                      child: pw.Text(
                        endereco,
                        style: const pw.TextStyle(fontSize: 7),
                        textAlign: pw.TextAlign.center,
                      ),
                    ),
                  ),
                
                // 🔥 NIF DA LOJA
                if (nif.isNotEmpty && nif != "NIF não informado")
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(top: 2),
                    child: pw.Center(
                      child: pw.Text(
                        "NIF: $nif",
                        style: const pw.TextStyle(fontSize: 7),
                        textAlign: pw.TextAlign.center,
                      ),
                    ),
                  ),
                
                pw.SizedBox(height: 6),
                linhaTracejada(),
                pw.SizedBox(height: 6),

                // INFORMAÇÕES DA VENDA
                _infoLinha("Data", _formatData(venda.data)),
                _infoLinha("Pagamento", venda.metodoPagamento),

                pw.SizedBox(height: 6),
                linhaTracejada(),

                // ITENS
                ...venda.itens.map((item) {
                  final total = item.quantidade * item.produto.precoVenda;
                  return pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.SizedBox(height: 4),
                      pw.Text(
                        item.produto.nome.toUpperCase(),
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                        ),
                        maxLines: 2,
                      ),
                      pw.SizedBox(height: 2),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(
                            "${item.quantidade} x ${formatarKz(item.produto.precoVenda)}",
                            style: const pw.TextStyle(fontSize: 9),
                          ),
                          pw.Text(
                            formatarKz(total),
                            style: pw.TextStyle(
                              fontSize: 10,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      pw.SizedBox(height: 4),
                      linhaTracejada(),
                    ],
                  );
                }),
                
                // 🔥 SUBTOTAL E IVA (SE ATIVO)
                if (venda.percentagemIVA > 0) ...[
                  pw.SizedBox(height: 4),
                  _infoLinha("SUBTOTAL", formatarKz(venda.subtotal), negrito: false),
                  _infoLinha("IVA (${venda.percentagemIVA.toInt()}%)", formatarKz(venda.valorIVA), negrito: false),
                  pw.SizedBox(height: 2),
                  linhaTracejada(),
                ],
                
                // TOTAL
                pw.SizedBox(height: 6),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      "TOTAL",
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      "${formatarKz(venda.total)} (AOA)",
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                pw.SizedBox(height: 10),
                linhaTracejada(),
                pw.SizedBox(height: 8),
                pw.Center(
                  child: pw.Text(
                    "Obrigado pela sua compra!",
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Center(
                  child: pw.Text(
                    "Volte sempre!",
                    style: pw.TextStyle(fontSize: 8, color: PdfColors.grey),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
    
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  static Future<void> imprimirTalao(VendaFinalizada venda) async {
    await imprimirTalaoCompleto(
      venda: venda,
      nomeLoja: "SmartStock",
      endereco: "Endereço não informado",
      nif: "NIF não informado",
    );
  }

  static Future<void> imprimirTalaoComEndereco(VendaFinalizada venda, String endereco) async {
    await imprimirTalaoCompleto(
      venda: venda,
      nomeLoja: "SmartStock",
      endereco: endereco,
      nif: "NIF não informado",
    );
  }

  static pw.Widget _infoLinha(String label, String value, {bool negrito = false, PdfColor? cor}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            "$label:",
            style: pw.TextStyle(fontSize: 9, fontWeight: negrito ? pw.FontWeight.bold : pw.FontWeight.normal),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 9, 
              fontWeight: negrito ? pw.FontWeight.bold : pw.FontWeight.normal,
              color: cor,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget linhaTracejada() {
    return pw.LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints!.constrainWidth();
        const dashWidth = 3.5;
        const dashSpace = 2.5;
        final count = (width / (dashWidth + dashSpace)).floor();
        return pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: List.generate(count, (_) {
            return pw.Container(
              width: dashWidth,
              height: 0.6,
              color: PdfColors.grey500,
            );
          }),
        );
      },
    );
  }

  static String _formatData(DateTime data) {
    return "${data.day.toString().padLeft(2, '0')}/"
        "${data.month.toString().padLeft(2, '0')}/"
        "${data.year} "
        "${data.hour.toString().padLeft(2, '0')}:"
        "${data.minute.toString().padLeft(2, '0')}";
  }
}