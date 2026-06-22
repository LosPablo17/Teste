import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../audio_service.dart';

class AtivacaoPage extends StatefulWidget {
  const AtivacaoPage({super.key});

  @override
  State<AtivacaoPage> createState() => _AtivacaoPageState();
}

class _AtivacaoPageState extends State<AtivacaoPage> {
  final _codigoController = TextEditingController();
  final _authService = AuthService();
  final FocusNode _codigoFocusNode = FocusNode(); // 🔥 FocusNode
  bool _isLoading = false;
  String? _erro;

  @override
  void initState() {
    super.initState();
    // 🔥 LISTENER PARA TOCAR SOM QUANDO GANHA FOCO
    _codigoFocusNode.addListener(() {
      if (_codigoFocusNode.hasFocus) {
        AudioService.playClickSound();
      }
    });
  }

  @override
  void dispose() {
    _codigoFocusNode.dispose();
    _codigoController.dispose();
    super.dispose();
  }

  Future<void> _ativarApp() async {
    final codigo = _codigoController.text.trim();
    
    if (codigo.isEmpty) {
      setState(() {
        _erro = 'Digite o código de ativação';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _erro = null;
    });

    final isCorreto = await _authService.verificarCodigoAtivacao(codigo);
    
    if (isCorreto) {
      await _authService.ativarApp();
      
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/criar_conta');
      }
    } else {
      setState(() {
        _isLoading = false;
        _erro = 'Código inválido!';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmall = size.width < 600;
    final isTablet = size.width >= 600 && size.width < 1200;
    
    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isSmall ? 24 : (isTablet ? 40 : 60),
              vertical: 20,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo com animação
                TweenAnimationBuilder(
                  duration: const Duration(milliseconds: 500),
                  tween: Tween<double>(begin: 0, end: 1),
                  builder: (context, value, child) {
                    return Transform.scale(
                      scale: value,
                      child: Container(
                        width: isSmall ? 100 : 120,
                        height: isSmall ? 100 : 120,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF00C3FF), Color(0xFF0084FF)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(isSmall ? 25 : 30),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00C3FF).withOpacity(0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(isSmall ? 25 : 30),
                          child: Image.asset(
                            'assets/icon/icon.png',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(
                                child: Icon(
                                  Icons.store,
                                  color: Colors.white,
                                  size: 50,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                
                // Título
                Text(
                  "Curve Tec.",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isSmall ? 28 : 34,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                    shadows: [
                      Shadow(
                        color: const Color(0xFF00C3FF).withOpacity(0.5),
                        blurRadius: 15,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                
                // Subtítulo
                Text(
                  "Ativação Necessária",
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: isSmall ? 14 : 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                
                // Descrição
                Text(
                  "Digite o código de ativação fornecido\npara começar a usar o sistema",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: isSmall ? 12 : 14,
                  ),
                ),
                const SizedBox(height: 48),
                
                // Card do código
                Container(
                  padding: EdgeInsets.all(isSmall ? 20 : 24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1D23),
                    borderRadius: BorderRadius.circular(isSmall ? 20 : 24),
                    border: Border.all(
                      color: const Color(0xFF00C3FF).withOpacity(0.2),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Ícone de chave decorativo
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: const Color(0xFF00C3FF).withOpacity(0.1),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF00C3FF).withOpacity(0.3),
                          ),
                        ),
                        child: const Icon(
                          Icons.vpn_key_rounded,
                          color: Color(0xFF00C3FF),
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 20),
                      
                      // 🔥 CAMPO DO CÓDIGO COM SOM
                      TextField(
                        controller: _codigoController,
                        focusNode: _codigoFocusNode,
                        obscureText: true,
                        onChanged: (value) {
                          AudioService.playClickSound();
                        },
                        style: const TextStyle(color: Colors.white, fontSize: 16),
                        textAlign: TextAlign.center,
                        decoration: InputDecoration(
                          hintText: "Digite o código",
                          hintStyle: TextStyle(color: Colors.grey[600], fontSize: 14),
                          filled: true,
                          fillColor: const Color(0xFF0F1115),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: const Color(0xFF00C3FF).withOpacity(0.3),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color(0xFF00C3FF),
                              width: 2,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.red),
                          ),
                          errorText: _erro,
                          errorStyle: const TextStyle(fontSize: 12),
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Botão ativar
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _ativarApp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00C3FF),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  "ATIVAR SISTEMA",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    letterSpacing: 1,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Informação adicional
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.grey[600],
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      "Contacte o administrador para obter o código",
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: isSmall ? 11 : 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}