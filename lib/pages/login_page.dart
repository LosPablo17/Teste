// lib/pages/login_page.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import '../audio_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _telefoneController = TextEditingController();
  final _senhaController = TextEditingController();
  final _authService = AuthService();
  
  // 🔥 DECLARAR OS FOCUS NODES AQUI
  final FocusNode _telefoneFocusNode = FocusNode();
  final FocusNode _senhaFocusNode = FocusNode();
  
  bool _isLoading = false;
  bool _obscureSenha = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    
    // 🔥 LISTENERS PARA SOM AO GANHAR FOCO
    _telefoneFocusNode.addListener(() {
      if (_telefoneFocusNode.hasFocus) {
        AudioService.playClickSound();
      }
    });
    
    _senhaFocusNode.addListener(() {
      if (_senhaFocusNode.hasFocus) {
        AudioService.playClickSound();
      }
    });
  }

  @override
  void dispose() {
    // 🔥 DESCARTAR TUDO
    _telefoneFocusNode.dispose();
    _senhaFocusNode.dispose();
    _telefoneController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> _fazerLogin() async {
    setState(() {
      _erro = null;
    });
    
    final telefone = _telefoneController.text.trim();
    final senha = _senhaController.text;

    if (telefone.isEmpty) {
      setState(() {
        _erro = 'Digite seu telefone';
      });
      return;
    }

    if (senha.isEmpty) {
      setState(() {
        _erro = 'Digite sua senha';
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final success = await _authService.login(telefone, senha);
      
      setState(() {
        _isLoading = false;
      });

      if (success) {
        if (mounted) {
          final usuario = await _authService.getUsuarioAtual();
          if (usuario != null) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('nome_loja', usuario.nomeLoja);
          }
          Navigator.pushReplacementNamed(context, '/home');
        }
      } else {
        setState(() {
          _erro = 'Telefone ou senha incorretos';
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _erro = 'Erro ao fazer login. Tente novamente.';
      });
      print("Erro no login: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmall = size.width < 600;
    final isTablet = size.width >= 600 && size.width < 1200;
    
    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF0F1115),
              const Color(0xFF1A1D23),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isSmall ? 24 : (isTablet ? 40 : 60),
                vertical: 20,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo animado
                  TweenAnimationBuilder(
                    duration: const Duration(milliseconds: 600),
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
                    "Faça login para continuar",
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: isSmall ? 14 : 16,
                    ),
                  ),
                  const SizedBox(height: 48),
                  
                  // Card do formulário
                  Container(
                    padding: EdgeInsets.all(isSmall ? 20 : 24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1D23),
                      borderRadius: BorderRadius.circular(isSmall ? 20 : 24),
                      border: Border.all(
                        color: const Color(0xFF00C3FF).withOpacity(0.15),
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
                        // Ícone decorativo
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: const Color(0xFF00C3FF).withOpacity(0.1),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF00C3FF).withOpacity(0.3),
                            ),
                          ),
                          child: const Icon(
                            Icons.lock_outline_rounded,
                            color: Color(0xFF00C3FF),
                            size: 30,
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        // Campo Telefone
                        TextFormField(
                          controller: _telefoneController,
                          focusNode: _telefoneFocusNode,
                          onChanged: (value) {
                            AudioService.playClickSound();
                          },
                          style: const TextStyle(color: Colors.white, fontSize: 16),
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            hintText: "Telefone",
                            hintStyle: TextStyle(color: Colors.grey[600], fontSize: 14),
                            prefixIcon: const Icon(Icons.phone_outlined, color: Color(0xFF00C3FF), size: 22),
                            filled: true,
                            fillColor: const Color(0xFF0F1115),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(isSmall ? 12 : 14),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(isSmall ? 12 : 14),
                              borderSide: BorderSide(
                                color: const Color(0xFF00C3FF).withOpacity(0.2),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(isSmall ? 12 : 14),
                              borderSide: const BorderSide(color: Color(0xFF00C3FF), width: 2),
                            ),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: isSmall ? 16 : 20,
                              vertical: isSmall ? 14 : 16,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Campo Senha
                        TextFormField(
                          controller: _senhaController,
                          focusNode: _senhaFocusNode,
                          onChanged: (value) {
                            AudioService.playClickSound();
                          },
                          obscureText: _obscureSenha,
                          style: const TextStyle(color: Colors.white, fontSize: 16),
                          decoration: InputDecoration(
                            hintText: "Senha",
                            hintStyle: TextStyle(color: Colors.grey[600], fontSize: 14),
                            prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF00C3FF), size: 22),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureSenha ? Icons.visibility_off : Icons.visibility,
                                color: Colors.grey[500],
                                size: 20,
                              ),
                              onPressed: () {
                                AudioService.playClickSound();
                                setState(() {
                                  _obscureSenha = !_obscureSenha;
                                });
                              },
                            ),
                            filled: true,
                            fillColor: const Color(0xFF0F1115),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(isSmall ? 12 : 14),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(isSmall ? 12 : 14),
                              borderSide: BorderSide(
                                color: const Color(0xFF00C3FF).withOpacity(0.2),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(isSmall ? 12 : 14),
                              borderSide: const BorderSide(color: Color(0xFF00C3FF), width: 2),
                            ),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: isSmall ? 16 : 20,
                              vertical: isSmall ? 14 : 16,
                            ),
                          ),
                        ),
                        
                        // Mensagem de erro
                        if (_erro != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.red.withOpacity(0.3)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline, color: Colors.red, size: 18),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _erro!,
                                    style: const TextStyle(color: Colors.red, fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        
                        const SizedBox(height: 24),
                        
                        // Botão Entrar
                        SizedBox(
                          width: double.infinity,
                          height: isSmall ? 55 : 60,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _fazerLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF00C3FF),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(isSmall ? 12 : 14),
                              ),
                            ),
                            child: _isLoading
                                ? SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    "ENTRAR",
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}