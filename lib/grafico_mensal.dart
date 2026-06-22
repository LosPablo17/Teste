import 'package:flutter/material.dart';
import 'main.dart';
import 'audio_service.dart';
class GraficoReceitaMensal extends StatefulWidget {
  final List<VendaFinalizada> vendas;
  final bool isDark;

  const GraficoReceitaMensal({
    super.key,
    required this.vendas,
    required this.isDark,
  });

  @override
  State<GraficoReceitaMensal> createState() => _GraficoReceitaMensalState();
}

class _GraficoReceitaMensalState extends State<GraficoReceitaMensal> {
  int? indexHover;
  int? indexSelecionado;
  final Color azulApp = const Color(0xFF0EA5E9);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmall = size.width < 600;
    final isMedium = size.width >= 600 && size.width < 900;
    
    final agora = DateTime.now();
    final hoje = DateTime(agora.year, agora.month, agora.day);

    Map<DateTime, double> diasSoma = {
      for (int i = 29; i >= 0; i--) hoje.subtract(Duration(days: i)): 0.0
    };

    for (var v in widget.vendas) {
      final d = DateTime(v.data.year, v.data.month, v.data.day);
      if (diasSoma.containsKey(d)) {
        diasSoma[d] = diasSoma[d]! + v.total;
      }
    }

    var listaDados = diasSoma.entries.toList()..sort((a, b) => a.key.compareTo(b.key));

    double max = listaDados.isEmpty
        ? 1
        : listaDados.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    if (max == 0) max = 1;

    final Color corGrade = widget.isDark ? Colors.white.withOpacity(0.05) : Colors.grey.withOpacity(0.1);
    final double alturaGrafico = isSmall ? 180 : (isMedium ? 200 : 220);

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
          _buildTooltip(listaDados, max, isSmall),
          SizedBox(height: isSmall ? 15 : 20),

          SizedBox(
            height: alturaGrafico,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // GRADE HORIZONTAL (10 linhas)
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(10, (index) => Container(
                    height: index == 0 ? 2 : 1,
                    color: index == 0 ? azulApp.withOpacity(0.4) : corGrade,
                  )),
                ),

                // GRADE VERTICAL (10 colunas)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(10, (index) => Container(
                    width: 1,
                    color: corGrade,
                  )),
                ),

                // BARRAS
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(listaDados.length, (index) {
                    final item = listaDados[index];
                    double percent = item.value / max;
                    bool isHover = indexHover == index;
                    bool isSelecionado = indexSelecionado == index;
                    bool isAtivo = isHover || isSelecionado;
                    bool isHoje = index == 29;
                    bool eMelhorDia = item.value == max && max > 0;
                    
                    bool blocoAlternado = (index ~/ 6) % 2 == 0;
                    Color corBase = blocoAlternado 
                        ? azulApp 
                        : const Color.fromARGB(255, 0, 119, 255);

                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          // 🔥 VERIFICA SE É O MELHOR DIA
                          bool eMelhorDia = item.value == max && max > 0;
                          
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
                                    top: -18,
                                    child: Icon(Icons.star_rounded, size: isSmall ? 12 : 14, color: Colors.amber),
                                  ),

                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  margin: EdgeInsets.symmetric(horizontal: isSmall ? 1 : 1.5),
                                  height: item.value == 0 ? 4 : (alturaGrafico * percent),
                                  decoration: BoxDecoration(
                                    color: eMelhorDia 
                                        ? (isAtivo ? Colors.amber : Colors.amber.withOpacity(0.8))
                                        : (isAtivo || isHoje ? azulApp : corBase.withOpacity(0.8)),
                                    borderRadius: BorderRadius.circular(isSmall ? 3 : 4),
                                    boxShadow: (isAtivo || eMelhorDia) 
                                        ? [BoxShadow(color: (eMelhorDia ? Colors.amber : azulApp).withOpacity(0.3), blurRadius: 4)] 
                                        : [],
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

          SizedBox(height: isSmall ? 12 : 15),

          // 📅 DATAS CORRIGIDAS - USANDO Expanded PARA ALINHAR COM AS BARRAS
          // As datas são 6, mas queremos que fiquem alinhadas com os grupos de 5 barras
          // Índices: 2, 7, 12, 17, 22, 27 (meio de cada bloco de 5 dias)
          Row(
            children: [
              // Bloco 1: dias 0-4 (índice central 2)
              Expanded(
                child: Center(
                  child: Text(
                    "${listaDados[2].key.day.toString().padLeft(2, '0')}/${listaDados[2].key.month.toString().padLeft(2, '0')}",
                    style: TextStyle(
                      fontSize: isSmall ? 9 : 11,
                      color: azulApp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              // Bloco 2: dias 5-9 (índice central 7)
              Expanded(
                child: Center(
                  child: Text(
                    "${listaDados[7].key.day.toString().padLeft(2, '0')}/${listaDados[7].key.month.toString().padLeft(2, '0')}",
                    style: TextStyle(
                      fontSize: isSmall ? 9 : 11,
                      color: const Color.fromARGB(255, 0, 119, 255),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              // Bloco 3: dias 10-14 (índice central 12)
              Expanded(
                child: Center(
                  child: Text(
                    "${listaDados[12].key.day.toString().padLeft(2, '0')}/${listaDados[12].key.month.toString().padLeft(2, '0')}",
                    style: TextStyle(
                      fontSize: isSmall ? 9 : 11,
                      color: azulApp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              // Bloco 4: dias 15-19 (índice central 17)
              Expanded(
                child: Center(
                  child: Text(
                    "${listaDados[17].key.day.toString().padLeft(2, '0')}/${listaDados[17].key.month.toString().padLeft(2, '0')}",
                    style: TextStyle(
                      fontSize: isSmall ? 9 : 11,
                      color: const Color.fromARGB(255, 0, 119, 255),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              // Bloco 5: dias 20-24 (índice central 22)
              Expanded(
                child: Center(
                  child: Text(
                    "${listaDados[22].key.day.toString().padLeft(2, '0')}/${listaDados[22].key.month.toString().padLeft(2, '0')}",
                    style: TextStyle(
                      fontSize: isSmall ? 9 : 11,
                      color: azulApp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              // Bloco 6: dias 25-29 (índice central 27)
              Expanded(
                child: Center(
                  child: Column(
                    children: [
                      Text(
                        "${listaDados[27].key.day.toString().padLeft(2, '0')}/${listaDados[27].key.month.toString().padLeft(2, '0')}",
                        style: TextStyle(
                          fontSize: isSmall ? 9 : 11,
                          color: const Color.fromARGB(255, 0, 119, 255),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(
                          color: azulApp,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "Hoje",
                          style: TextStyle(
                            fontSize: isSmall ? 8 : 10,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTooltip(List<MapEntry<DateTime, double>> dados, double maior, bool isSmall) {
    final ativo = indexHover != null || indexSelecionado != null;
    int indexAtual = indexSelecionado ?? indexHover ?? -1;
    
    bool eRecorde = false;
    double valorExibir = 0;
    String dataExibir = "";
    
    if (indexAtual >= 0 && indexAtual < dados.length) {
      valorExibir = dados[indexAtual].value;
      eRecorde = valorExibir == maior && maior > 0;
      dataExibir = "${dados[indexAtual].key.day}/${dados[indexAtual].key.month}";
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ativo 
                ? (eRecorde ? "⭐ Recorde do Mês!" : "Dia: $dataExibir") 
                : "Visão Mensal",
              style: TextStyle(
                color: eRecorde ? Colors.amber : Colors.grey, 
                fontSize: isSmall ? 12 : 12, 
                fontWeight: FontWeight.w600
              ),
            ),
            Text(
              ativo ? "${formatarKz(valorExibir)} Kz" : "Últimos 30 dias",
              style: TextStyle(
                color: eRecorde ? Colors.amber : (ativo ? azulApp : (widget.isDark ? Colors.white : Colors.black)),
                fontSize: isSmall ? 18 : 22,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        Icon(
          eRecorde ? Icons.stars_rounded : Icons.insights_rounded, 
          color: eRecorde ? Colors.amber : azulApp.withOpacity(0.5),
          size: isSmall ? 20 : 24,
        ),
      ],
    );
  }
}