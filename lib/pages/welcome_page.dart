import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../audio_service.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  
  String _nomeUsuario = "";
  int _mensagemIndex = 0;
  bool _audioPlaying = false;
  
  final List<String> _mensagens = [
    "Olá",
    "Estamos a processar os seus dados...",
    "A sincronizar informações...",
    "Preparando o ambiente...",
    "Quase lá...",
    "Bem-vindo ao SmartStock",
  ];

  @override
  void initState() {
    super.initState();
    _carregarNomeUsuario();
    _setupAnimacoes();
    _iniciarSequenciaMensagens();
    _reproduzirAudio();
  }

  Future<void> _carregarNomeUsuario() async {
    final authService = AuthService();
    final usuario = await authService.getUsuarioAtual();
    
    setState(() {
      _nomeUsuario = usuario?.nomeUtilizador ?? "Visitante";
    });
  }

  void _reproduzirAudio() async {
    await Future.delayed(const Duration(seconds: 1));
    AudioService.playWelcomeSound();
    setState(() {
      _audioPlaying = true;
    });
  }

  void _setupAnimacoes() {
    _pulseController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  void _iniciarSequenciaMensagens() {
    // 0-4s: Olá
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) setState(() => _mensagemIndex = 1);
    });
    
    // 4-8s: Processando dados
    Future.delayed(const Duration(seconds: 8), () {
      if (mounted) setState(() => _mensagemIndex = 2);
    });
    
    // 8-12s: Sincronizando
    Future.delayed(const Duration(seconds: 12), () {
      if (mounted) setState(() => _mensagemIndex = 3);
    });
    
    // 12-16s: Preparando ambiente
    Future.delayed(const Duration(seconds: 16), () {
      if (mounted) setState(() => _mensagemIndex = 4);
    });
    
    // 16-20s: Quase lá
    Future.delayed(const Duration(seconds: 20), () {
      if (mounted) setState(() => _mensagemIndex = 5);
    });
    
    // 20-24s: Bem-vindo
    Future.delayed(const Duration(seconds: 24), () {
      if (mounted) setState(() => _mensagemIndex = 6);
    });
    
    // 🔥 Ir para LOGIN após 25 segundos (não para home)
    Future.delayed(const Duration(seconds: 25), () async {
      if (mounted) {
        // Marcar que o welcome já foi visto
        final authService = AuthService();
        await authService.marcarWelcomeComoVisto();
        // Vai para login
        Navigator.pushReplacementNamed(context, '/login');
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.5,
                colors: [
                  const Color(0xFF00C3FF).withOpacity(0.15),
                  const Color(0xFF0F1115),
                  const Color(0xFF0F1115),
                ],
              ),
            ),
          ),
          
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Círculo pulsante
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _pulseAnimation.value,
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              const Color(0xFF00C3FF).withOpacity(0.8),
                              const Color(0xFF00C3FF).withOpacity(0.3),
                              Colors.transparent,
                            ],
                            stops: const [0.3, 0.6, 1.0],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00C3FF).withOpacity(0.5),
                              blurRadius: 50,
                              spreadRadius: 15,
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/icon/icon.png',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: const Color(0xFF00C3FF),
                                child: const Center(
                                  child: Icon(Icons.store, color: Colors.white, size: 70),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
                
                const SizedBox(height: 50),
                
                // Indicador de áudio
                if (_audioPlaying)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00C3FF).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.volume_up, size: 14, color: Color(0xFF00C3FF)),
                        const SizedBox(width: 6),
                        const Text(
                          "Áudio de boas-vindas",
                          style: TextStyle(fontSize: 10, color: Color(0xFF00C3FF)),
                        ),
                      ],
                    ),
                  ),
                
                const SizedBox(height: 30),
                
                // Mensagem animada
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 600),
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: animation,
                        child: child,
                      ),
                    );
                  },
                  child: Column(
                    key: ValueKey(_mensagemIndex),
                    children: [
                      if (_mensagemIndex == 0) ...[
                        const Text(
                          "Olá,",
                          style: TextStyle(fontSize: 22, color: Colors.white70, fontWeight: FontWeight.w300),
                        ),
                        const SizedBox(height: 10),
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [Color(0xFF00C3FF), Color(0xFF0084FF)],
                          ).createShader(bounds),
                          child: Text(
                            _nomeUsuario,
                            style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                      ] else if (_mensagemIndex < _mensagens.length - 1) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                          child: Column(
                            children: [
                              const SizedBox(
                                width: 40,
                                height: 40,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Color(0xFF00C3FF),
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                _mensagens[_mensagemIndex],
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        const Column(
                          children: [
                            Icon(Icons.check_circle_rounded, size: 60, color: Color(0xFF00C3FF)),
                            SizedBox(height: 20),
                            Text(
                              "Bem-vindo ao SmartStock",
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF00C3FF)),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                
                const SizedBox(height: 70),
                
                // Ondas sonoras
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildWaveBar(20),
                    _buildWaveBar(40),
                    _buildWaveBar(60),
                    _buildWaveBar(40),
                    _buildWaveBar(20),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaveBar(double height) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: 5,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF00C3FF).withOpacity(0.8),
            const Color(0xFF00C3FF).withOpacity(0.3),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}