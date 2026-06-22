// lib/pages/criar_conta_page.dart
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../services/auth_service.dart';
import '../models/usuario_model.dart';

class CriarContaPage extends StatefulWidget {
  const CriarContaPage({super.key});

  @override
  State<CriarContaPage> createState() => _CriarContaPageState();
}

class _CriarContaPageState extends State<CriarContaPage> {
  final _formKey = GlobalKey<FormState>();
  final _nomeUtilizadorController = TextEditingController();
  final _nomeLojaController = TextEditingController();
  final _telefoneController = TextEditingController();
  final _enderecoController = TextEditingController();
  final _nifController = TextEditingController();
  final _senhaController = TextEditingController();
  final _confirmarSenhaController = TextEditingController();
  
  final _authService = AuthService();
  final _uuid = const Uuid();
  
  bool _isLoading = false;
  bool _obscureSenha = true;
  bool _obscureConfirmar = true;
  
  final ScrollController _scrollController = ScrollController();

  Future<void> _criarConta() async {
    if (!_formKey.currentState!.validate()) return;

    if (_senhaController.text != _confirmarSenhaController.text) {
      _mostrarSnackBar("As senhas não coincidem!", Colors.red);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final usuario = UsuarioModel(
      id: _uuid.v4(),
      nomeUtilizador: _nomeUtilizadorController.text.trim(),
      nomeLoja: _nomeLojaController.text.trim(),
      telefone: _telefoneController.text.trim(),
      endereco: _enderecoController.text.trim(),
      nif: _nifController.text.trim(),
      senha: _senhaController.text,
      dataCriacao: DateTime.now(),
      dataUltimoLogin: DateTime.now(),
    );

    final success = await _authService.registrarPrimeiroAdmin(usuario);

    setState(() {
      _isLoading = false;
    });

    if (success) {
      if (mounted) {
        _mostrarSnackBar("Conta criada com sucesso!", Colors.green);
        // 🔥 VAI PARA WELCOME PAGE EM VEZ DE LOGIN
        Navigator.pushReplacementNamed(context, '/welcome');
      }
    } else {
      _mostrarSnackBar("Erro ao criar conta. Tente novamente.", Colors.red);
    }
  }
  
  void _mostrarSnackBar(String mensagem, Color cor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: cor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _nomeUtilizadorController.dispose();
    _nomeLojaController.dispose();
    _telefoneController.dispose();
    _enderecoController.dispose();
    _nifController.dispose();
    _senhaController.dispose();
    _confirmarSenhaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmall = size.width < 600;
    final isTablet = size.width >= 600 && size.width < 1200;
    
    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1D23),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            color: Colors.white,
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: const Text(
          "Criar Conta",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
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
        child: Stack(
          children: [
            SingleChildScrollView(
              controller: _scrollController,
              padding: EdgeInsets.symmetric(
                horizontal: isSmall ? 20 : (isTablet ? 40 : 60),
                vertical: 20,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Logo animado
                    Center(
                      child: TweenAnimationBuilder(
                        duration: const Duration(milliseconds: 600),
                        tween: Tween<double>(begin: 0, end: 1),
                        builder: (context, value, child) {
                          return Transform.scale(
                            scale: value,
                            child: Container(
                              width: isSmall ? 80 : 90,
                              height: isSmall ? 80 : 90,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF00C3FF), Color(0xFF0084FF)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(isSmall ? 20 : 22),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF00C3FF).withOpacity(0.3),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(isSmall ? 20 : 22),
                                child: Image.asset(
                                  'assets/icon/icon.png',
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Center(
                                      child: Icon(
                                        Icons.store,
                                        color: Colors.white,
                                        size: 40,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Título
                    Center(
                      child: Column(
                        children: [
                          Text(
                            "Criar Conta",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isSmall ? 28 : 32,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Preencha todos os campos abaixo",
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: isSmall ? 12 : 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Nome do Utilizador
                          _buildCampo(
                            label: "Nome do Utilizador",
                            hint: "Digite seu nome de usuário",
                            icone: Icons.person_outline,
                            controller: _nomeUtilizadorController,
                            isSmall: isSmall,
                          ),
                          const SizedBox(height: 16),
                          
                          // Nome da Loja
                          _buildCampo(
                            label: "Nome da Loja",
                            hint: "Digite o nome da sua loja",
                            icone: Icons.store_outlined,
                            controller: _nomeLojaController,
                            isSmall: isSmall,
                          ),
                          const SizedBox(height: 16),
                          
                          // Telefone
                          _buildCampo(
                            label: "Telefone",
                            hint: "Ex: 923456789",
                            icone: Icons.phone_outlined,
                            controller: _telefoneController,
                            keyboardType: TextInputType.phone,
                            isSmall: isSmall,
                            validator: (value) {
                              if (value == null || value.isEmpty) return "Digite seu telefone";
                              if (value.length < 9) return "Telefone inválido";
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          
                          // Endereço
                          _buildCampo(
                            label: "Endereço",
                            hint: "Ex: Avenida 21 de Janeiro, Luanda",
                            icone: Icons.location_on_outlined,
                            controller: _enderecoController,
                            isSmall: isSmall,
                          ),
                          const SizedBox(height: 16),
                          
                          // NIF (teclado normal, não número)
                          _buildCampo(
                            label: "NIF",
                            hint: "Digite seu NIF",
                            icone: Icons.badge_outlined,
                            controller: _nifController,
                            keyboardType: TextInputType.text, // 🔥 TECLADO NORMAL
                            isSmall: isSmall,
                          ),
                          const SizedBox(height: 16),
                          
                          // Senha
                          _buildCampoSenha(
                            label: "Senha",
                            hint: "Digite sua senha",
                            controller: _senhaController,
                            obscureText: _obscureSenha,
                            onToggle: () => setState(() => _obscureSenha = !_obscureSenha),
                            isSmall: isSmall,
                            validator: (value) {
                              if (value == null || value.isEmpty) return "Digite sua senha";
                              if (value.length < 6) return "Senha deve ter pelo menos 6 caracteres";
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          
                          // Confirmar Senha
                          _buildCampoSenha(
                            label: "Confirmar Senha",
                            hint: "Confirme sua senha",
                            controller: _confirmarSenhaController,
                            obscureText: _obscureConfirmar,
                            onToggle: () => setState(() => _obscureConfirmar = !_obscureConfirmar),
                            isSmall: isSmall,
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Botão Registrar
                    SizedBox(
                      width: double.infinity,
                      height: isSmall ? 55 : 60,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _criarConta,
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
                                "CRIAR CONTA",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  letterSpacing: 1,
                                ),
                              ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Informação extra
                    Center(
                      child: Text(
                        "Esta conta será a conta de administrador",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: isSmall ? 11 : 12,
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            
            // Loading overlay
            if (_isLoading)
              Container(
                color: Colors.black.withOpacity(0.7),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1D23),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF00C3FF).withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(
                          color: Color(0xFF00C3FF),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "Criando conta...",
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildCampo({
    required String label,
    required String hint,
    required IconData icone,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    required bool isSmall,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white70,
            fontSize: isSmall ? 13 : 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          keyboardType: keyboardType,
          validator: validator ?? (value) {
            if (value == null || value.isEmpty) {
              return "Campo obrigatório";
            }
            return null;
          },
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[600]),
            prefixIcon: Icon(icone, color: const Color(0xFF00C3FF), size: 20),
            filled: true,
            fillColor: const Color(0xFF0F1115),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(isSmall ? 10 : 12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(isSmall ? 10 : 12),
              borderSide: BorderSide(
                color: const Color(0xFF00C3FF).withOpacity(0.2),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(isSmall ? 10 : 12),
              borderSide: const BorderSide(color: Color(0xFF00C3FF), width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(isSmall ? 10 : 12),
              borderSide: const BorderSide(color: Colors.red),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(isSmall ? 10 : 12),
              borderSide: const BorderSide(color: Colors.red, width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: isSmall ? 16 : 20,
              vertical: isSmall ? 14 : 16,
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildCampoSenha({
    required String label,
    required String hint,
    required TextEditingController controller,
    required bool obscureText,
    required VoidCallback onToggle,
    required bool isSmall,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white70,
            fontSize: isSmall ? 13 : 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          style: const TextStyle(color: Colors.white),
          validator: validator ?? (value) {
            if (value == null || value.isEmpty) {
              return "Campo obrigatório";
            }
            return null;
          },
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[600]),
            prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF00C3FF), size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                obscureText ? Icons.visibility_off : Icons.visibility,
                color: Colors.grey[500],
                size: 20,
              ),
              onPressed: onToggle,
            ),
            filled: true,
            fillColor: const Color(0xFF0F1115),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(isSmall ? 10 : 12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(isSmall ? 10 : 12),
              borderSide: BorderSide(
                color: const Color(0xFF00C3FF).withOpacity(0.2),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(isSmall ? 10 : 12),
              borderSide: const BorderSide(color: Color(0xFF00C3FF), width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(isSmall ? 10 : 12),
              borderSide: const BorderSide(color: Colors.red),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(isSmall ? 10 : 12),
              borderSide: const BorderSide(color: Colors.red, width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: isSmall ? 16 : 20,
              vertical: isSmall ? 14 : 16,
            ),
          ),
        ),
      ],
    );
  }
}