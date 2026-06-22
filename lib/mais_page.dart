import 'package:flutter/material.dart';

class MaisPage extends StatelessWidget {
  final bool isDark;

  const MaisPage({
    super.key,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmall = size.width < 600;

    
    return SingleChildScrollView(
      padding: EdgeInsets.all(isSmall ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cabeçalho animado
          TweenAnimationBuilder(
            duration: const Duration(milliseconds: 400),
            tween: Tween<double>(begin: 0, end: 1),
            builder: (context, value, child) {
              return Transform.translate(
                offset: Offset(0, 20 * (1 - value)),
                child: Opacity(
                  opacity: value,
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(isSmall ? 12 : 14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF00C3FF), Color(0xFF0084FF)],
                          ),
                          borderRadius: BorderRadius.circular(isSmall ? 16 : 18),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00C3FF).withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.info_outline_rounded,
                          color: Colors.white,
                          size: isSmall ? 26 : 30,
                        ),
                      ),
                      SizedBox(width: isSmall ? 16 : 20),
                      Text(
                        "Sobre o App",
                        style: TextStyle(
                          fontSize: isSmall ? 24 : 30,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          SizedBox(height: isSmall ? 24 : 32),
          
          // Card Principal com efeito glassmorphism
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(isSmall ? 24 : 28),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [const Color(0xFF1A1D23), const Color(0xFF252A34)]
                    : [Colors.white, const Color(0xFFF8F9FA)],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
              border: Border.all(
                color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05),
              ),
            ),
            child: Column(
              children: [
                // Topo decorativo
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00C3FF), Color(0xFF0084FF)],
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                ),
                
                Padding(
                  padding: EdgeInsets.all(isSmall ? 24 : 32),
                  child: Column(
                    children: [
                      // Logo com animação
                      TweenAnimationBuilder(
                        duration: const Duration(milliseconds: 500),
                        tween: Tween<double>(begin: 0.8, end: 1),
                        builder: (context, scale, child) {
                          return Transform.scale(
                            scale: scale,
                            child: Container(
                              width: isSmall ? 100 : 120,
                              height: isSmall ? 100 : 120,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF00C3FF), Color(0xFF0084FF)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(isSmall ? 24 : 30),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF00C3FF).withOpacity(0.3),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(isSmall ? 24 : 30),
                                child: Image.asset(
                                  'assets/icon/icon.png',
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Center(
                                      child: Icon(Icons.store, color: Colors.white, size: 50),
                                    );
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      SizedBox(height: isSmall ? 20 : 24),
                      
                      // Nome do App
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [Color(0xFF00C3FF), Color(0xFF0084FF)],
                        ).createShader(bounds),
                        child: Text(
                          "SmartStock",
                          style: TextStyle(
                            fontSize: isSmall ? 26 : 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Gestão de Inventário",
                        style: TextStyle(
                          fontSize: isSmall ? 13 : 15,
                          color: isDark ? Colors.grey[400] : Colors.black54,
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(height: isSmall ? 24 : 32),
                      
                      // Informações em grid
                      _buildInfoGrid(isDark, isSmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          SizedBox(height: isSmall ? 20 : 24),
          
          // Card de Funcionalidades
          TweenAnimationBuilder(
            duration: const Duration(milliseconds: 500),
            tween: Tween<double>(begin: 0, end: 1),
            builder: (context, value, child) {
              return Transform.translate(
                offset: Offset(0, 30 * (1 - value)),
                child: Opacity(
                  opacity: value,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(isSmall ? 24 : 28),
                      color: isDark ? const Color(0xFF1A1D23) : Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          height: 4,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFD54F), Color(0xFFFFB300)],
                            ),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(24),
                              topRight: Radius.circular(24),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(isSmall ? 24 : 32),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.star_rounded, color: Colors.amber, size: isSmall ? 26 : 30),
                                  SizedBox(width: isSmall ? 10 : 12),
                                  Text(
                                    "Funcionalidades",
                                    style: TextStyle(
                                      fontSize: isSmall ? 18 : 22,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: isSmall ? 20 : 24),
                              _buildFeatureGrid(isDark, isSmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInfoGrid(bool isDark, bool isSmall) {
    final items = [
      {'icon': Icons.code_rounded, 'label': 'Versão', 'value': '1.0.1'},
      {'icon': Icons.calendar_today_rounded, 'label': 'Lançamento', 'value': '2026'},
      {'icon': Icons.developer_mode_rounded, 'label': 'Desenvolvido por', 'value': 'Curve Tec.'},
      {'icon': Icons.email_rounded, 'label': 'Email', 'value': 'contato@curvetec.com'},
      {'icon': Icons.phone_rounded, 'label': 'Suporte', 'value': '+244 923 456 789'},
      {'icon': Icons.location_on_rounded, 'label': 'Local', 'value': 'Luanda, Angola'},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isSmall ? 2 : 3,
        childAspectRatio: 1.5,
        crossAxisSpacing: isSmall ? 12 : 16,
        mainAxisSpacing: isSmall ? 12 : 16,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Container(
          padding: EdgeInsets.all(isSmall ? 12 : 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [const Color(0xFF252A34), const Color(0xFF1A1D23)]
                  : [const Color(0xFFF8F9FA), Colors.white],
            ),
            borderRadius: BorderRadius.circular(isSmall ? 14 : 16),
            border: Border.all(
              color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(item['icon'] as IconData, 
                  color: const Color(0xFF00C3FF), 
                  size: isSmall ? 22 : 26),
              SizedBox(height: isSmall ? 8 : 10),
              Text(
                item['label'] as String,
                style: TextStyle(
                  fontSize: isSmall ? 10 : 11,
                  color: isDark ? Colors.grey[500] : Colors.black54,
                ),
              ),
              SizedBox(height: isSmall ? 4 : 6),
              Text(
                item['value'] as String,
                style: TextStyle(
                  fontSize: isSmall ? 12 : 13,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFeatureGrid(bool isDark, bool isSmall) {
    final features = [
      {'icon': Icons.shopping_cart_rounded, 'title': 'Frente de Caixa', 'desc': 'Vendas rápidas com scanner', 'color': Colors.green},
      {'icon': Icons.inventory_2_rounded, 'title': 'Gestão de Produtos', 'desc': 'Cadastro, edição e controle', 'color': Colors.blue},
      {'icon': Icons.bar_chart_rounded, 'title': 'Relatórios', 'desc': 'Análise de vendas e lucros', 'color': Colors.purple},
      {'icon': Icons.qr_code_scanner_rounded, 'title': 'Scanner', 'desc': 'Leitura de códigos de barras', 'color': Colors.orange},
      {'icon': Icons.palette_rounded, 'title': 'Personalização', 'desc': 'Tema escuro e cores', 'color': Colors.pink},
      {'icon': Icons.security_rounded, 'title': 'Segurança', 'desc': 'Login a cada 10 dias', 'color': Colors.red},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isSmall ? 1 : 2,
        childAspectRatio: 3.5,
        crossAxisSpacing: isSmall ? 0 : 12,
        mainAxisSpacing: isSmall ? 12 : 12,
      ),
      itemCount: features.length,
      itemBuilder: (context, index) {
        final feature = features[index];
        return Container(
          padding: EdgeInsets.all(isSmall ? 12 : 16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF252A34) : const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(isSmall ? 14 : 16),
            border: Border.all(
              color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(isSmall ? 8 : 10),
                decoration: BoxDecoration(
                  color: (feature['color'] as Color).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(isSmall ? 10 : 12),
                ),
                child: Icon(feature['icon'] as IconData, 
                    color: feature['color'] as Color, 
                    size: isSmall ? 20 : 24),
              ),
              SizedBox(width: isSmall ? 12 : 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      feature['title'] as String,
                      style: TextStyle(
                        fontSize: isSmall ? 14 : 15,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      feature['desc'] as String,
                      style: TextStyle(
                        fontSize: isSmall ? 11 : 12,
                        color: isDark ? Colors.grey[500] : Colors.black54,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}