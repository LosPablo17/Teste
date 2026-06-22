import 'package:flutter/material.dart';
import 'main.dart';
import 'audio_service.dart';
class GraficoReceitaSemanal extends StatefulWidget {
  final List<VendaFinalizada> vendas;
  final bool isDark;

  const GraficoReceitaSemanal({
    super.key,
    required this.vendas,
    required this.isDark,
  });

  @override
  State<GraficoReceitaSemanal> createState() => _GraficoReceitaSemanalState();
}

class _GraficoReceitaSemanalState extends State<GraficoReceitaSemanal> {
  int? indexHover;
  int? indexSelecionado;  // 🔥 ADICIONADO PARA O CLIQUE

  final Color azulApp = const Color(0xFF0EA5E9);
  final Color azulForte = const Color.fromARGB(255, 0, 119, 255);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmall = size.width < 600;
    
    final agora = DateTime.now();
    Map<DateTime, double> diasSoma = {};

    // Inicializa os últimos 7 dias
    for (int i = 6; i >= 0; i--) {
      final data = DateTime(agora.year, agora.month, agora.day).subtract(Duration(days: i));
      diasSoma[data] = 0.0;
    }

    // Soma as vendas por dia
    for (var v in widget.vendas) {
      final dataVenda = DateTime(v.data.year, v.data.month, v.data.day);
      if (diasSoma.containsKey(dataVenda)) {
        diasSoma[dataVenda] = diasSoma[dataVenda]! + v.total;
      }
    }

    var listaDados = diasSoma.entries.toList()..sort((a, b) => a.key.compareTo(b.key));

    double maiorValor = listaDados.map((e) => e.value).fold(0.0, (prev, e) => e > prev ? e : prev);
    double escalaGrafico = maiorValor == 0 ? 1.0 : maiorValor;

    final Color corGrade = widget.isDark ? Colors.white.withOpacity(0.05) : Colors.grey.withOpacity(0.1);

    return Container(
      padding: EdgeInsets.all(isSmall ? 12 : 20),
      decoration: BoxDecoration(
        color: widget.isDark ? const Color(0xFF15171C) : Colors.white,
        borderRadius: BorderRadius.circular(isSmall ? 16 : 24),
        border: Border.all(
          color: widget.isDark ? Colors.white.withOpacity(0.05) : Colors.grey.withOpacity(0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(listaDados, maiorValor),
          const SizedBox(height: 25),

          SizedBox(
            height: isSmall ? 180 : 200,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // 🏁 GRADE HORIZONTAL
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(10, (index) => Container(
                    height: index == 0 ? 2 : 1,
                    color: index == 0 ? azulApp.withOpacity(0.4) : corGrade,
                  )),
                ),

                // 🏁 GRADE VERTICAL
                Row(
                  children: List.generate(7, (index) => Expanded(
                    child: Container(
                      alignment: Alignment.center,
                      child: Container(width: 1, color: corGrade),
                    ),
                  )),
                ),

                // 🔹 BARRAS
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(listaDados.length, (index) {
                    final item = listaDados[index];
                    double percent = item.value / escalaGrafico;
                    bool isHover = indexHover == index;
                    bool isSelecionado = indexSelecionado == index;
                    bool isHoje = index == 6;
                    bool eMelhorDia = item.value == maiorValor && maiorValor > 0;
                    
                    // 🔥 ESTADO ATIVO (hover OU selecionado)
                    bool isAtivo = isHover || isSelecionado;

                    return Expanded(
                      child: GestureDetector(
                        // 🔥 CLIQUE: seleciona ou desmarca
                        onTap: () {
                          // 🔥 VERIFICA SE É O MELHOR DIA
                          bool eMelhorDia = item.value == maiorValor && maiorValor > 0;
                          
                          if (eMelhorDia) {
                            AudioService.playCelebrationSound();  // 🎉 Melhor dia
                          } else if (item.value > 0) {
                            AudioService.playNormalSound();  // 🔔 Dias normais com venda
                          }
                          
                          setState(() {
                            if (indexSelecionado == index) {
                              indexSelecionado = null;
                            } else {
                              indexSelecionado = index;
                            }
                          });
                        },
                        child: MouseRegion(
                          onEnter: (_) => setState(() => indexHover = index),
                          onExit: (_) => setState(() => indexHover = null),
                          child: Container(
                            color: Colors.transparent,
                            child: Stack(
                              alignment: Alignment.bottomCenter,
                              clipBehavior: Clip.none,
                              children: [
                                if (eMelhorDia && isAtivo)
                                  Positioned(
                                    top: -22,
                                    child: Icon(Icons.star_rounded, size: isSmall ? 14 : 18, color: Colors.amber),
                                  ),
                                
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: isSmall ? 4 : 6),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeOutCubic,
                                    height: item.value == 0 ? 4 : (isSmall ? 180 * percent : 200 * percent),
                                    decoration: BoxDecoration(
                                      color: eMelhorDia 
                                          ? (isAtivo ? Colors.amber : Colors.amber.withOpacity(0.8))
                                          : (isAtivo || isHoje ? azulApp : azulForte.withOpacity(0.7)),
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                                      boxShadow: (isAtivo || eMelhorDia) 
                                          ? [BoxShadow(color: (eMelhorDia ? Colors.amber : azulApp).withOpacity(0.3), blurRadius: 10)] 
                                          : [],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          // 📅 DATAS
          Row(
            children: List.generate(listaDados.length, (idx) {
              final d = listaDados[idx].key;
              bool isHover = indexHover == idx;
              bool isSelecionado = indexSelecionado == idx;
              bool isAtivo = isHover || isSelecionado;
              bool eMelhor = listaDados[idx].value == maiorValor && maiorValor > 0;
              
              return Expanded(
                child: Text(
                  idx == 6 ? "Hoje" : "${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: isSmall ? 10 : 12,
                    fontWeight: FontWeight.w900,
                    color: isAtivo 
                        ? (eMelhor ? Colors.amber : azulApp) 
                        : (widget.isDark ? Colors.white : Colors.black),
                  //  fontWeight: isAtivo || eMelhor ? FontWeight.bold : FontWeight.w900,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(List<MapEntry<DateTime, double>> dados, double maior) {
    final ativo = indexHover != null || indexSelecionado != null;
    int indexAtual = indexSelecionado ?? indexHover ?? -1;
    
    bool eRecorde = false;
    double valorExibir = 0;
    String dataExibir = "";
    
    if (indexAtual >= 0 && indexAtual < dados.length) {
      valorExibir = dados[indexAtual].value;
      eRecorde = valorExibir == maior && maior > 0;
      dataExibir = "${dados[indexAtual].key.day.toString().padLeft(2, '0')}/${dados[indexAtual].key.month.toString().padLeft(2, '0')}";
    }

    final isSmall = MediaQuery.of(context).size.width < 600;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ativo 
                  ? (eRecorde ? "⭐ Melhor dia da semana!" : "Dia: $dataExibir") 
                  : "Relatório Semanal",
              style: TextStyle(
                color: eRecorde ? Colors.amber : Colors.grey, 
                fontSize: isSmall ? 12 : 14, 
                fontWeight: FontWeight.bold
              ),
            ),
            Text(
              ativo ? "${formatarKz(valorExibir)} Kz" : "Últimos 7 dias",
              style: TextStyle(
                color: eRecorde ? Colors.amber : (ativo ? azulApp : (widget.isDark ? Colors.white : Colors.black)),
                fontSize: isSmall ? 18 : 22,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        Container(
          padding: EdgeInsets.all(isSmall ? 8 : 14),
          decoration: BoxDecoration(
            color: (eRecorde ? Colors.amber : azulApp).withOpacity(0.1), 
            shape: BoxShape.circle
          ),
          child: Icon(
            eRecorde ? Icons.workspace_premium_rounded : Icons.bar_chart_rounded, 
            color: eRecorde ? Colors.amber : azulApp,
            size: isSmall ? 18 : 24,
          ),
        ),
      ],
    );
  }
}