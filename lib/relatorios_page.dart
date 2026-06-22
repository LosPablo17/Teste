import 'package:flutter/material.dart';
import 'main.dart';
import 'grafico_semanal.dart';
import 'grafico_mensal.dart';
import 'impressora_service.dart';
import 'audio_service.dart';
import 'package:shared_preferences/shared_preferences.dart';  // 🔥 ADICIONA ESTE
class RelatoriosPage extends StatefulWidget {
  final List<VendaFinalizada> historicoVendas;
  final List<Produto> produtos;
  final bool isDark;

  const RelatoriosPage({
    super.key,
    required this.historicoVendas,
    required this.produtos,
    required this.isDark,
  });

  @override
  State<RelatoriosPage> createState() => _RelatoriosPageState();
}

class _RelatoriosPageState extends State<RelatoriosPage> {
  String _periodoSelecionado = "Hoje";
  final Color azulApp = const Color(0xFF00C3FF);
  bool _processandoImpressao = false;

  String formatarKz(double valor) {
    String valorString = valor.toStringAsFixed(0);
    RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return valorString.replaceAllMapped(reg, (Match m) => '${m[1]}.');
  }

  List<VendaFinalizada> get vendasFiltradas {
    final agora = DateTime.now();
    return widget.historicoVendas.where((venda) {
      final dataVenda = venda.data;
      if (_periodoSelecionado == "Hoje") {
        return dataVenda.day == agora.day &&
            dataVenda.month == agora.month &&
            dataVenda.year == agora.year;
      } else if (_periodoSelecionado == "Semana") {
        final inicio = DateTime(agora.year, agora.month, agora.day).subtract(const Duration(days: 6));
        final fim = DateTime(agora.year, agora.month, agora.day, 23, 59, 59);
        return dataVenda.isAfter(inicio.subtract(const Duration(seconds: 1))) &&
               dataVenda.isBefore(fim.add(const Duration(seconds: 1)));
      } else if (_periodoSelecionado == "Mês") {
        return dataVenda.month == agora.month && dataVenda.year == agora.year;
      }
      return true;
    }).toList();
  }

  double get receitaTotal => vendasFiltradas.fold(0.0, (soma, v) => soma + v.total);
  int get totalVendas => vendasFiltradas.length;
  double get ticketMedio => totalVendas > 0 ? receitaTotal / totalVendas : 0.0;

  Color corPagamento(String metodo) {
    final m = metodo.trim().toLowerCase();
    if (m.contains("dinheiro")) return Colors.green;
    if (m.contains("multicaixa")) return Colors.blue;
    if (m.contains("express")) return Colors.orange;
    return Colors.grey;
  }

  IconData iconePagamento(String metodo) {
    final m = metodo.toLowerCase();
    if (m.contains("dinheiro")) return Icons.attach_money;
    if (m.contains("multicaixa")) return Icons.credit_card;
    if (m.contains("express")) return Icons.phone_iphone;
    return Icons.payments;
  }

  List<MapEntry<String, int>> get rankingProdutos {
    Map<String, int> contagem = {};
    for (var venda in vendasFiltradas) {
      for (var item in venda.itens) {
        String nomeParaAgrupar = item.produto.nome;
        try {
          var produtoAtual = widget.produtos.firstWhere((p) => p.id == item.produto.id);
          nomeParaAgrupar = produtoAtual.nome;
        } catch (_) {}
        contagem[nomeParaAgrupar] = (contagem[nomeParaAgrupar] ?? 0) + item.quantidade;
      }
    }
    var lista = contagem.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return lista;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmall = size.width < 600;
    final isMedium = size.width >= 600 && size.width < 900;
    
    final bool isDark = widget.isDark;
    Color bg = isDark ? const Color(0xFF0F1115) : const Color(0xFFF5F7FA);
    Color card = isDark ? const Color(0xFF1A1D23) : Colors.transparent;
    Color borderColor = isDark ? Colors.white.withOpacity(0.06) : Colors.grey.withOpacity(0.25);
    Color text = isDark ? Colors.white : Colors.black87;
    
    return Scaffold(
      backgroundColor: bg,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isSmall ? 12 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(isDark, isSmall),
            SizedBox(height: isSmall ? 12 : 20),
            _filtros(isDark, isSmall),
            SizedBox(height: isSmall ? 12 : 20),
            _resumo(card, borderColor, text, isSmall),

            if (_periodoSelecionado == "Semana" || _periodoSelecionado == "Mês") ...[
              SizedBox(height: isSmall ? 16 : 25),
              _cardBase(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.bar_chart_rounded, color: azulApp, size: isSmall ? 18 : 22),
                        SizedBox(width: isSmall ? 6 : 10),
                        Text(
                          _periodoSelecionado == "Semana" ? "Receita por Dia" : "Receita (Últimos 30 dias)", 
                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: isSmall ? 16 : 18, color: text)),
                      ],
                    ),
                    SizedBox(height: isSmall ? 16 : 25),
                    _periodoSelecionado == "Semana"
                        ? GraficoReceitaSemanal(vendas: vendasFiltradas, isDark: isDark)
                        : GraficoReceitaMensal(vendas: widget.historicoVendas, isDark: isDark),
                  ],
                ),
                card,
                borderColor,
                isSmall,
              ),
            ],

            SizedBox(height: isSmall ? 16 : 25),
            _produtos(card, borderColor, text, isSmall, isMedium),
            SizedBox(height: isSmall ? 16 : 25),
            _pagamento(card, borderColor, text, isSmall),
            SizedBox(height: isSmall ? 16 : 25),
            _ultimas(card, borderColor, text, isSmall),
          ],
        ),
      ),
    );
  }

  Widget _header(bool isDark, bool isSmall) {
    return isSmall
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bar_chart_rounded, color: azulApp, size: 20),
                SizedBox(width: 8),
                Text(
                  "Relatório",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black),
                ),
                const Spacer(),
                // 🔥 BOTÃO CALCULADORA COM onPressed CORRETO
                GestureDetector(
                  onTap: () => _abrirCalculadora(context), // 🔥 AQUI ESTAVA FALTANDO
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF9500).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFFF9500), width: 1),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.calculate, color: const Color(0xFFFF9500), size: 18),
                          const SizedBox(width: 4),
                          Text(
                            "Calculadora",
                            style: TextStyle(color: const Color(0xFFFF9500), fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            Text(_periodoSelecionado, style: TextStyle(color: Colors.grey, fontSize: 11)),
          ],
        )
      : Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.bar_chart_rounded, color: azulApp, size: 24),
                    SizedBox(width: 12),
                    Text(
                      "Relatório",
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black),
                    )
                  ],
                ),
                SizedBox(height: 4),
                Text(_periodoSelecionado, style: TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ),
            const Spacer(),
            // 🔥 BOTÃO CALCULADORA PARA TABLET/DESKTOP
            GestureDetector(
              onTap: () => _abrirCalculadora(context),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFFF9500).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFF9500), width: 1),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.calculate, color: const Color(0xFFFF9500), size: 22),
                      const SizedBox(width: 8),
                      Text(
                        "Calculadora",
                        style: TextStyle(color: const Color(0xFFFF9500), fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
  }

  void _abrirCalculadora(BuildContext context) {
    String expressao = "0";

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          void pressionarBotao(String valor) {
            AudioService.playClickSound();  // 🔥 SOM DE CLICK (sempre que pressiona qualquer botão)
            setModalState(() {
              if (valor == "AC") {
                expressao = "0";
              } else if (valor == "⌫") {  // 🔥 BOTÃO APAGAR
                if (expressao.length > 1) {
                  expressao = expressao.substring(0, expressao.length - 1);
                } else {
                  expressao = "0";
                }
              } else if (valor == "=") {
                try {
                  String finalExp = expressao.replaceAll('×', '*').replaceAll('÷', '/');
                  expressao = _resolverExpressao(finalExp);
                } catch (e) {
                  expressao = "Erro";
                }
              } else {
                if (expressao == "0" || expressao == "Erro") {
                  expressao = valor;
                } else {
                  expressao += valor;
                }
              }
            });
          }

          const Color bgIphone = Color(0xFF000000);
          const Color cinzaEscuroIphone = Color(0xFF333333);
          const Color cinzaClaroIphone = Color(0xFFA5A5A5);
          const Color laranjaIphone = Color(0xFFFF9F0A);

          return DraggableScrollableSheet(
            initialChildSize: 0.85,
            minChildSize: 0.6,
            maxChildSize: 0.95,
            expand: false,
            builder: (_, controller) => Container(
              decoration: const BoxDecoration(
                color: bgIphone,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              padding: const EdgeInsets.only(bottom: 10, right: 10),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  Flexible(
                    flex: 2,
                    child: Container(
                      alignment: Alignment.bottomRight,
                      padding: const EdgeInsets.only(right: 10, bottom: 20),
                      child: SingleChildScrollView(
                        controller: controller,
                        scrollDirection: Axis.horizontal,
                        reverse: true,
                        child: Text(
                          expressao,
                          style: const TextStyle(
                            fontSize: 70,
                            fontWeight: FontWeight.w300,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 8,
                    child: GridView.count(
                      controller: controller,
                      crossAxisCount: 4,
                      mainAxisSpacing: 15,
                      crossAxisSpacing: 15,
                      children: [
                        "AC", "⌫", "%", "÷",  // 🔥 MUDOU: "+/-" foi removido, "⌫" adicionado
                        "7", "8", "9", "×",
                        "4", "5", "6", "-",
                        "1", "2", "3", "+",
                        "0", ",", "", "="
                      ].map((t) {
                        if (t == "") return const SizedBox();
                        Color btnBg;
                        Color textCol = Colors.white;
                        if (["AC", "⌫", "%"].contains(t)) {  // 🔥 ADICIONOU "⌫"
                          btnBg = cinzaClaroIphone;
                          textCol = Colors.black;
                        } else if (["÷", "×", "-", "+", "="].contains(t)) {
                          btnBg = laranjaIphone;
                        } else {
                          btnBg = cinzaEscuroIphone;
                        }
                        return ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: btnBg,
                            foregroundColor: textCol,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(100),
                            ),
                            padding: const EdgeInsets.all(0),
                            elevation: 0,
                          ),
                          onPressed: () => pressionarBotao(t == "," ? "." : t),
                          child: Text(
                            t,
                            style: TextStyle(
                              fontSize: t.length > 2 ? 16 : 24,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _resolverExpressao(String exp) {
    try {
      exp = exp.replaceAll('×', '*').replaceAll('÷', '/');
      List<String> tokens = [];
      String buffer = "";
      for (int i = 0; i < exp.length; i++) {
        String c = exp[i];
        if ("+-*/".contains(c)) {
          tokens.add(buffer);
          tokens.add(c);
          buffer = "";
        } else {
          buffer += c;
        }
      }
      tokens.add(buffer);
      List<String> temp = [];
      double current = double.parse(tokens[0]);
      for (int i = 1; i < tokens.length; i += 2) {
        String op = tokens[i];
        double next = double.parse(tokens[i + 1]);
        if (op == "*") {
          current *= next;
        } else if (op == "/") {
          current = next != 0 ? current / next : 0;
        } else {
          temp.add(current.toString());
          temp.add(op);
          current = next;
        }
      }
      temp.add(current.toString());
      double result = double.parse(temp[0]);
      for (int i = 1; i < temp.length; i += 2) {
        String op = temp[i];
        double next = double.parse(temp[i + 1]);
        if (op == "+") {
          result += next;
        } else if (op == "-") {
          result -= next;
        }
      }
      return result % 1 == 0 ? result.toInt().toString() : result.toStringAsFixed(2);
    } catch (e) {
      debugPrint("Erro no cálculo: $e");
      return "Erro";
    }
  }

  Future<void> _executarImpressao() async {
    if (vendasFiltradas.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Nenhuma venda encontrada neste período para imprimir!"),
          backgroundColor: Colors.redAccent,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }
    setState(() => _processandoImpressao = true);
    
    // 🔥 CARREGAR NOME DA LOJA (SEM ENDEREÇO)
    final prefs = await SharedPreferences.getInstance();
    final nomeLoja = prefs.getString('nome_loja') ?? "SmartStock";
    
    try {
      await ImpressoraService.imprimirRelatorio(
        periodo: _periodoSelecionado,
        vendas: vendasFiltradas,
        totalGeral: receitaTotal,
        nomeLoja: nomeLoja,  // 🔥 SÓ O NOME DA LOJA
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Relatório $_periodoSelecionado impresso com sucesso!"),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      debugPrint("Erro ao imprimir: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erro na impressora: $e"), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _processandoImpressao = false);
    }
  }

  Widget _filtros(bool isDark, bool isSmall) {
  return isSmall
      ? Row(
          children: [
            // FILTROS À ESQUERDA (com scroll se necessário)
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[300],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: ["Hoje", "Semana", "Mês", "Tudo"].map((e) {
                      bool ativo = _periodoSelecionado == e;
                      return GestureDetector(
                        onTap: () => setState(() => _periodoSelecionado = e),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: ativo ? (isDark ? Colors.white.withOpacity(0.1) : Colors.white) : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            e,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              color: ativo ? (isDark ? Colors.white : Colors.black) : Colors.grey,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
            SizedBox(width: 8),
            // BOTÃO IMPRIMIR (MAIOR E NA DIREITA)
            GestureDetector(
              onTap: _processandoImpressao ? null : _executarImpressao,
              child: Container(
                decoration: BoxDecoration(
                  color: azulApp.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: azulApp, width: 1.5),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: _processandoImpressao
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: azulApp),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.print_rounded, color: azulApp, size: 18),
                            const SizedBox(width: 6),
                            Text(
                              "Imprimir",
                              style: TextStyle(color: azulApp, fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
        )
      : Row(  // Tablet/Desktop
          children: [
            // FILTROS À ESQUERDA
            Container(
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: ["Hoje", "Semana", "Mês", "Tudo"].map((e) {
                  bool ativo = _periodoSelecionado == e;
                  return GestureDetector(
                    onTap: () => setState(() => _periodoSelecionado = e),
                    child: Container(
                      margin: EdgeInsets.symmetric(horizontal: 4),
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: ativo ? (isDark ? Colors.white.withOpacity(0.1) : Colors.white) : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        e,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: ativo ? (isDark ? Colors.white : Colors.black) : Colors.grey,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const Spacer(), // EMPURRA O BOTÃO PARA A DIREITA
            // BOTÃO IMPRIMIR (MAIOR)
            GestureDetector(
              onTap: _processandoImpressao ? null : _executarImpressao,
              child: Container(
                decoration: BoxDecoration(
                  color: azulApp.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: azulApp, width: 1.5),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: _processandoImpressao
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2, color: azulApp),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.print_rounded, color: azulApp, size: 22),
                            const SizedBox(width: 8),
                            Text(
                              "Imprimir",
                              style: TextStyle(color: azulApp, fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
        );
}

Widget _resumo(Color card, Color border, Color text, bool isSmall) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,  // 🔥 ALINHA NO TOPO
    children: [
      _card("RECEITA", "${formatarKz(receitaTotal)} Kz", Colors.green, card, border, isSmall),
      _card("VENDAS", "$totalVendas", text, card, border, isSmall),
      _card("TICKET MÉDIO", "${formatarKz(ticketMedio)} Kz", text, card, border, isSmall),
    ],
  );
}

Widget _card(String titulo, String valor, Color corValor, Color card, Color border, bool isSmall) {
  // 🔥 FUNÇÃO PARA QUEBRAR O TEXTO EM MÚLTIPLAS LINHAS
  List<String> quebrarValor(String texto, int maxPorLinha) {
    List<String> resultado = [];
    String resto = texto;
    
    while (resto.length > maxPorLinha) {
      // Procura um espaço para quebrar
      int quebra = resto.lastIndexOf(' ', maxPorLinha);
      if (quebra == -1) quebra = maxPorLinha;
      
      resultado.add(resto.substring(0, quebra));
      resto = resto.substring(quebra).trim();
    }
    if (resto.isNotEmpty) {
      resultado.add(resto);
    }
    return resultado;
  }
  
  // No mobile, quebra o valor em até 2 linhas
  List<String> linhasValor = [];
  if (isSmall && valor.length > 12) {
    linhasValor = quebrarValor(valor, 10);
  } else {
    linhasValor = [valor];
  }
  
  return Expanded(
    child: Container(
      margin: EdgeInsets.symmetric(horizontal: isSmall ? 2 : 5),
      padding: EdgeInsets.all(isSmall ? 8 : 14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(isSmall ? 10 : 14),
        border: Border.all(color: Colors.grey, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo, 
            style: TextStyle(
              fontSize: isSmall ? 9 : 11, 
              color: Colors.grey, 
              fontWeight: FontWeight.w900
            ),
          ),
          SizedBox(height: isSmall ? 4 : 6),
          // 🔥 MOSTRA O VALOR EM MÚLTIPLAS LINHAS SE NECESSÁRIO
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: linhasValor.map((linha) => Padding(
              padding: EdgeInsets.only(bottom: isSmall ? 2 : 0),
              child: Text(
                linha,
                style: TextStyle(
                  fontSize: isSmall ? (linhasValor.length > 1 ? 14 : 18) : 20,
                  fontWeight: FontWeight.w900, 
                  color: corValor
                ),
                maxLines: 1,
              ),
            )).toList(),
          ),
        ],
      ),
    ),
  );
}

  Widget _cardBase(Widget child, Color card, Color border, bool isSmall) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isSmall ? 12 : 18),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(isSmall ? 10 : 14),
        border: Border.all(color: Colors.grey, width: 1),
      ),
      child: child,
    );
  }

  Widget _produtos(Color card, Color border, Color text, bool isSmall, bool isMedium) {
    final lista = rankingProdutos;
    final bool isDark = widget.isDark;

    return _cardBase(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.inventory_2_outlined, color: const Color(0xFF00C3FF), size: isSmall ? 18 : 22),
              SizedBox(width: isSmall ? 6 : 10),
              Text("Produtos Mais Vendidos", style: TextStyle(fontWeight: FontWeight.w900, fontSize: isSmall ? 14 : 18, color: text)),
            ],
          ),
          SizedBox(height: isSmall ? 16 : 25),
          if (lista.isEmpty)
            const Center(child: Padding(padding: EdgeInsets.all(20), child: Text("Nenhuma venda registrada")))
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: lista.length > (isSmall ? 5 : 10) ? (isSmall ? 5 : 10) : lista.length,
              separatorBuilder: (context, index) => Divider(
                color: isDark ? Colors.white : const Color.fromARGB(255, 165, 165, 165),
                thickness: 1,
                height: isSmall ? 20 : 30,
              ),
              itemBuilder: (context, i) {
                final itemRanking = lista[i];
                final String nomeNoRanking = itemRanking.key.trim().toLowerCase();
                String categoriaExibir = "Geral";
                double totalDinheiro = 0;

                try {
                  var pOficial = widget.produtos.firstWhere((p) => p.nome.trim().toLowerCase() == nomeNoRanking);
                  categoriaExibir = pOficial.categoria;
                } catch (_) {}

                for (var venda in vendasFiltradas) {
                  for (var it in venda.itens) {
                    if (it.produto.nome.trim().toLowerCase() == nomeNoRanking) {
                      totalDinheiro += it.subtotal;
                    }
                  }
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: isSmall ? 10 : 12,
                      backgroundColor: azulApp.withOpacity(0.1),
                      child: Text("${i + 1}", style: TextStyle(fontSize: isSmall ? 9 : 11, color: azulApp, fontWeight: FontWeight.w900)),
                    ),
                    SizedBox(width: isSmall ? 8 : 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(itemRanking.key, style: TextStyle(color: text, fontWeight: FontWeight.w800, fontSize: isSmall ? 12 : 15), maxLines: 1, overflow: TextOverflow.ellipsis),
                          SizedBox(height: isSmall ? 1 : 2),
                          Text(categoriaExibir, style: TextStyle(color: azulApp, fontWeight: FontWeight.w900, fontSize: isSmall ? 9 : 12)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text("${formatarKz(totalDinheiro)} Kz", style: TextStyle(color: Colors.green, fontWeight: FontWeight.w900, fontSize: isSmall ? 12 : 15)),
                        SizedBox(height: isSmall ? 2 : 5),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: isSmall ? 4 : 8, vertical: isSmall ? 1 : 2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(isSmall ? 10 : 15),
                            border: Border.all(color: isDark ? Colors.white24 : Colors.grey[400]!, width: 1),
                          ),
                          child: Text("${itemRanking.value} un.", style: TextStyle(color: isDark ? Colors.white70 : Colors.grey[700], fontWeight: FontWeight.w900, fontSize: isSmall ? 9 : 11)),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
        ],
      ),
      card,
      border,
      isSmall,
    );
  }

  Widget _pagamento(Color card, Color border, Color text, bool isSmall) {
  // 🔥 Conta quantidade de vendas por método
    Map<String, int> quantidadePorMetodo = {};
    // 🔥 Soma valor por método
    Map<String, double> valorPorMetodo = {};
    
    for (var v in vendasFiltradas) {
      quantidadePorMetodo[v.metodoPagamento] = (quantidadePorMetodo[v.metodoPagamento] ?? 0) + 1;
      valorPorMetodo[v.metodoPagamento] = (valorPorMetodo[v.metodoPagamento] ?? 0) + v.total;
    }
    
    int totalVendasPeriodo = vendasFiltradas.length;

    return _cardBase(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.payments_outlined, color: azulApp, size: isSmall ? 18 : 22),
              SizedBox(width: isSmall ? 6 : 10),
              Text("Por Forma de Pagamento", style: TextStyle(fontWeight: FontWeight.w900, fontSize: isSmall ? 14 : 18, color: text)),
            ],
          ),
          SizedBox(height: isSmall ? 12 : 20),
          if (quantidadePorMetodo.isEmpty)
            const Center(child: Text("Nenhuma venda no período"))
          else
            ...quantidadePorMetodo.entries.map((e) {
              // 🔥 Percentagem baseada na QUANTIDADE de vendas
              double percent = totalVendasPeriodo > 0 ? e.value / totalVendasPeriodo : 0;
              int percentInt = (percent * 100).round();

              Color corMetodo;
              String metodoLower = e.key.toLowerCase();
              if (metodoLower.contains("dinheiro")) {
                corMetodo = Colors.green;
              } else if (metodoLower.contains("tpa") || metodoLower.contains("cartão") || metodoLower.contains("multicaixa")) {
                corMetodo = const Color(0xFF00C3FF);
              } else if (metodoLower.contains("express")) {
                corMetodo = Colors.orange;
              } else {
                corMetodo = Colors.grey;
              }

              return Padding(
                padding: EdgeInsets.only(bottom: isSmall ? 10 : 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(e.key, style: TextStyle(color: corMetodo, fontWeight: FontWeight.w600, fontSize: isSmall ? 12 : 14)),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text("$percentInt%", style: TextStyle(color: const Color(0xFF00C3FF), fontWeight: FontWeight.w900, fontSize: isSmall ? 14 : 18)),
                            Text("${formatarKz(valorPorMetodo[e.key]!)} Kz", style: TextStyle(color: text, fontWeight: FontWeight.w600, fontSize: isSmall ? 11 : 14)),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: isSmall ? 4 : 6),
                    Stack(
                      children: [
                        Container(
                          height: isSmall ? 8 : 15,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(isSmall ? 6 : 10),
                          ),
                        ),
                        FractionallySizedBox(
                          widthFactor: percent,
                          child: Container(
                            height: isSmall ? 8 : 15,
                            decoration: BoxDecoration(
                              color: corMetodo,
                              borderRadius: BorderRadius.circular(isSmall ? 6 : 10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }).toList()
        ],
      ),
      card,
      border,
      isSmall,
    );
  }

  Widget _ultimas(Color card, Color border, Color text, bool isSmall) {
  final bool isDark = widget.isDark;
  Color textPrimary = isDark ? Colors.white : Colors.black;
  Color textSecondary = isDark ? Colors.white.withOpacity(0.9) : Colors.black87;

  int limiteVendas;
  switch (_periodoSelecionado) {
    case "Hoje": limiteVendas = isSmall ? 50 : 30; break;
    case "Semana": limiteVendas = isSmall ? 100 : 200; break;
    case "Mês": limiteVendas = isSmall ? 300 : 600; break;
    default: limiteVendas = isSmall ? 500 : 1000;
  }

  return _cardBase(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.history_rounded, color: azulApp, size: isSmall ? 16 : 20),
                SizedBox(width: isSmall ? 4 : 8),
                Text("Últimas Vendas", style: TextStyle(fontWeight: FontWeight.w900, fontSize: isSmall ? 14 : 18, color: textPrimary)),
              ],
            ),
            Text("Top $limiteVendas", style: TextStyle(color: azulApp.withOpacity(0.5), fontSize: isSmall ? 9 : 12, fontWeight: FontWeight.bold)),
          ],
        ),
        SizedBox(height: isSmall ? 12 : 20),
        if (vendasFiltradas.isEmpty)
          const Center(child: Padding(padding: EdgeInsets.all(20.0), child: Text("Nenhuma venda no período")))
        else
          ...vendasFiltradas.take(limiteVendas).map((v) {
            String data = "${v.data.day.toString().padLeft(2, '0')}/${v.data.month.toString().padLeft(2, '0')} ${v.data.hour.toString().padLeft(2, '0')}:${v.data.minute.toString().padLeft(2, '0')}";
            int totalItens = v.itens.fold(0, (soma, item) => soma + item.quantidade);

            return Container(
              margin: EdgeInsets.only(bottom: isSmall ? 8 : 12),
              padding: EdgeInsets.all(isSmall ? 10 : 14),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(isSmall ? 8 : 12),
                border: Border.all(color: border, width: 1.2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // 🔥 ÍCONE CORRIGIDO - SEM DISTORÇÃO
                      Container(
                        width: isSmall ? 32 : 40,
                        height: isSmall ? 32 : 40,
                        margin: EdgeInsets.only(right: isSmall ? 8 : 12),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: corPagamento(v.metodoPagamento), width: 1.5),
                        ),
                        child: Center(
                          child: Icon(
                            iconePagamento(v.metodoPagamento), 
                            size: isSmall ? 16 : 20, 
                            color: corPagamento(v.metodoPagamento),
                          ),
                        ),
                      ),
                      
                      // Informações (itens + data)
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("$totalItens itens", style: TextStyle(color: textPrimary, fontWeight: FontWeight.w900, fontSize: isSmall ? 12 : 14)),
                            SizedBox(height: isSmall ? 2 : 4),
                            Text(data, style: TextStyle(color: textSecondary, fontSize: isSmall ? 10 : 12, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                      
                      // PRODUTOS VENDIDOS
                      Expanded(
                        flex: 3,
                        child: isSmall
                            ? Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 4,
                                runSpacing: 2,
                                children: v.itens.map((item) => Container(
                                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.withOpacity(0.2), 
                                    borderRadius: BorderRadius.circular(4)
                                  ),
                                  child: Text(
                                    "${item.produto.nome} x${item.quantidade}", 
                                    style: TextStyle(fontSize: 9, color: textSecondary),
                                  ),
                                )).toList(),
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: v.itens.map((item) => Text(
                                  "${item.produto.nome} x${item.quantidade}",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
                                )).toList(),
                              ),
                      ),
                      
                      // Valor e Pagamento
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text("${formatarKz(v.total)} Kz", style: TextStyle(color: Colors.green, fontWeight: FontWeight.w900, fontSize: isSmall ? 13 : 15)),
                          SizedBox(height: isSmall ? 3 : 5),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: isSmall ? 6 : 10, vertical: isSmall ? 2 : 4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(isSmall ? 12 : 20),
                              color: corPagamento(v.metodoPagamento).withOpacity(0.1),
                              border: Border.all(color: corPagamento(v.metodoPagamento), width: 1),
                            ),
                            child: Text(
                              v.metodoPagamento, 
                              style: TextStyle(
                                color: corPagamento(v.metodoPagamento), 
                                fontSize: isSmall ? 7 : 9, 
                                fontWeight: FontWeight.w900
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),
      ],
    ),
    card,
    border,
    isSmall,
  );
}
}