import 'package:flutter/material.dart';

class ModalPagamento extends StatefulWidget {
  final double total;
  final List<dynamic> itensCarrinho;
  final Function(String metodo, double valorFinal) onConfirmar;

  const ModalPagamento({
    super.key,
    required this.total,
    required this.itensCarrinho,
    required this.onConfirmar,
  });

  @override
  State<ModalPagamento> createState() => _ModalPagamentoState();
}

class _ModalPagamentoState extends State<ModalPagamento> {
  String _metodoSelecionado = "Dinheiro";

  final Color azulApp = const Color(0xFF00C3FF);

  String formatarKz(double valor) {
    String res = valor.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]}.');
    return "$res Kz";
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmall = size.width < 600;
    
    // Largura mais fina para mobile
    final double modalWidth = isSmall ? size.width * 0.85 : 450;
    
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textoCor = isDark ? Colors.white : Colors.black87;

    return Dialog(
      backgroundColor: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(isSmall ? 20 : 25)),
      child: Container(
        width: modalWidth,
        padding: EdgeInsets.all(isSmall ? 16 : 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// TÍTULO
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.point_of_sale, color: azulApp, size: isSmall ? 22 : 26),
                SizedBox(width: isSmall ? 6 : 8),
                Flexible(
                  child: Text(
                    isSmall ? "Finalizar" : "Finalizar Pagamento",
                    style: TextStyle(
                      fontSize: isSmall ? 18 : 22,
                      fontWeight: FontWeight.bold,
                      color: textoCor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),

            SizedBox(height: isSmall ? 16 : 25),

            /// TOTAL
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: isSmall ? 12 : 20),
              decoration: BoxDecoration(
                color: azulApp.withOpacity(isDark ? 0.15 : 0.08),
                borderRadius: BorderRadius.circular(isSmall ? 12 : 15),
                border: Border.all(color: azulApp.withOpacity(0.25)),
              ),
              child: Column(
                children: [
                  Text(
                    isSmall ? "TOTAL" : "TOTAL A RECEBER",
                    style: TextStyle(
                      color: isDark ? Colors.white70 : Colors.grey[600],
                      letterSpacing: 1.2,
                      fontSize: isSmall ? 10 : 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: isSmall ? 3 : 5),
                  Text(
                    formatarKz(widget.total),
                    style: TextStyle(
                      fontSize: isSmall ? 22 : 34,
                      fontWeight: FontWeight.bold,
                      color: azulApp,
                    ),
                    softWrap: true,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            SizedBox(height: isSmall ? 16 : 25),

            /// TÍTULO MÉTODO
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                isSmall ? "Método:" : "Escolha o método:",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: isSmall ? 12 : 14,
                  color: isDark ? Colors.white70 : Colors.grey[700],
                ),
              ),
            ),

            SizedBox(height: isSmall ? 8 : 12),

            /// MÉTODO DINHEIRO
            _itemMetodo(
              nome: "Dinheiro",
              icone: Icons.payments,
              cor: Colors.green,
              isDark: isDark,
              isSmall: isSmall,
            ),

            SizedBox(height: isSmall ? 6 : 8),

            /// MÉTODO MULTICAIXA
            _itemMetodo(
              nome: "Multicaixa",
              icone: Icons.credit_card,
              cor: Colors.blue,
              isDark: isDark,
              isSmall: isSmall,
            ),

            SizedBox(height: isSmall ? 6 : 8),

            /// MÉTODO EXPRESS
            _itemMetodo(
              nome: "Express",
              icone: Icons.phone_iphone,
              cor: Colors.orange,
              isDark: isDark,
              isSmall: isSmall,
            ),

            SizedBox(height: isSmall ? 20 : 30),

            /// BOTÃO CONFIRMAR COM ÍCONE
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => widget.onConfirmar(_metodoSelecionado, widget.total),
                style: ElevatedButton.styleFrom(
                  backgroundColor: azulApp,
                  padding: EdgeInsets.symmetric(vertical: isSmall ? 10 : 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(isSmall ? 10 : 15),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle, color: Colors.white, size: isSmall ? 18 : 20),
                    SizedBox(width: 8),
                    Text(
                      isSmall ? "CONFIRMAR" : "CONFIRMAR VENDA",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: isSmall ? 13 : 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: isSmall ? 8 : 10),

            /// BOTÃO CANCELAR COM ÍCONE
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: isSmall ? 10 : 16),
                  side: BorderSide(
                    color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                  ),
                  foregroundColor: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                  backgroundColor: isDark ? Colors.grey.shade900 : Colors.grey.shade100,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(isSmall ? 10 : 15),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.close, size: isSmall ? 18 : 20),
                    SizedBox(width: 8),
                    Text(
                      "CANCELAR",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: isSmall ? 13 : 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ITEM MÉTODO DE PAGAMENTO
  Widget _itemMetodo({
    required String nome,
    required IconData icone,
    required Color cor,
    required bool isDark,
    required bool isSmall,
  }) {
    bool selecionado = _metodoSelecionado == nome;

    return InkWell(
      onTap: () => setState(() => _metodoSelecionado = nome),
      borderRadius: BorderRadius.circular(isSmall ? 10 : 14),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: isSmall ? 10 : 14, vertical: isSmall ? 8 : 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(isSmall ? 10 : 14),
          color: selecionado
              ? cor.withOpacity(0.12)
              : (isDark ? Colors.grey[900] : Colors.white),
          border: Border.all(
            color: selecionado
                ? cor
                : (isDark ? Colors.grey[800]! : Colors.grey.shade300),
            width: selecionado ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(isSmall ? 6 : 10),
              decoration: BoxDecoration(
                color: cor.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icone,
                color: cor,
                size: isSmall ? 18 : 24,
              ),
            ),
            SizedBox(width: isSmall ? 10 : 15),
            Expanded(
              child: Text(
                nome,
                style: TextStyle(
                  fontSize: isSmall ? 13 : 16,
                  fontWeight: selecionado ? FontWeight.bold : FontWeight.w500,
                  color: selecionado
                      ? cor
                      : (isDark ? Colors.white : Colors.black87),
                ),
              ),
            ),
            Icon(
              selecionado ? Icons.check_circle : Icons.radio_button_off,
              size: isSmall ? 18 : 24,
              color: selecionado
                  ? cor
                  : (isDark ? Colors.grey[700] : Colors.grey.shade400),
            ),
          ],
        ),
      ),
    );
  }
}