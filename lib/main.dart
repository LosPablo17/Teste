import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'produtos_page.dart';
import 'vendas_page.dart';
import 'relatorios_page.dart';
import 'scanner_page.dart';
import 'audio_service.dart';
import 'configuracoes_page.dart';
import 'mais_page.dart';
//
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';
import 'admin_service.dart';
import 'dart:io';
import 'dart:convert';  // ← ADICIONE ESTA LINHA
// 🔥 IMPORTS PARA AUTENTICAÇÃO (ADICIONAR NO TOPO)
import 'pages/ativacao_page.dart';
import 'pages/criar_conta_page.dart';
import 'pages/login_page.dart';
import 'services/auth_service.dart';
import 'pages/welcome_page.dart';
import 'pages/choice_page.dart';
//
enum ScannerModo {
  vendas,
  produtos,
}

class ScannerResult {
  final String codigo;
  final Produto? produto;
  final bool existe;

  ScannerResult({
    required this.codigo,
    required this.produto,
    required this.existe,
  });
}
// 1. DEFINIÇÃO ÚNICA DA CLASSE
class VendaFinalizada {
  final String id;
  final List<ItemCarrinho> itens;
  final double total;
  final String metodoPagamento;
  final DateTime data;
  final double subtotal;
  final double valorIVA;
  final double percentagemIVA;

  VendaFinalizada({
    required this.id,
    required this.itens,
    required this.total,
    required this.metodoPagamento,
    required this.data,
    this.subtotal = 0,
    this.valorIVA = 0,
    this.percentagemIVA = 0,
  });
}
// 🔥 TELA DE SPLASH (ADICIONAR ANTES DO class MyLojaApp)
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

  class _SplashScreenState extends State<SplashScreen> {
    final AuthService _authService = AuthService();

    @override
    void initState() {
      super.initState();
      _decidirRota();
    }

    Future<void> _decidirRota() async {
      await Future.delayed(const Duration(seconds: 1));
      
      // 1. Verificar se app foi ativado
      final isAtivado = await _authService.isAppAtivado();
      
      if (!isAtivado) {
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/ativacao');
        }
        return;
      }
      
      // 2. VERIFICAR SE ATIVAÇÃO EXPIROU (31 DIAS)
      final ativacaoExpirada = await _authService.isAtivacaoExpirada();
      
      if (ativacaoExpirada) {
        // Desativar app e pedir novo código
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('app_ativado', false);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Ativação expirou após 31 dias. Digite um novo código."),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 3),
            ),
          );
          await Future.delayed(const Duration(seconds: 3));
          Navigator.pushReplacementNamed(context, '/ativacao');
        }
        return;
      }
      
      // 3. Verificar se tem admin cadastrado
      final hasAdmin = await _authService.hasAdminCadastrado();
      
      if (!hasAdmin) {
        // Vai para tela de escolha (Entrar / Criar Conta)
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/choice');
        }
        return;
      }
      
      // 4. Verificar se está logado
      final isLoggedIn = await _authService.isLoggedIn();
      
      if (!isLoggedIn) {
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/login');
        }
        return;
      }
      
      // 5. Verificar se precisa reautenticar (10 dias)
      final precisaReautenticar = await _authService.precisaReautenticar();
      
      if (precisaReautenticar) {
        await _authService.logout();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Sessão expirada. Faça login novamente."),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 2),
            ),
          );
          await Future.delayed(const Duration(seconds: 2));
          Navigator.pushReplacementNamed(context, '/login');
        }
        return;
      }
      // 6. Tudo ok - vai direto para home
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    }

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        backgroundColor: const Color(0xFF0F1115),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // LOGO COM IMAGEM
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00C3FF), Color(0xFF0084FF)],
                  ),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(25),
                  child: Image.asset(
                    'assets/icon/icon1.png',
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
              const SizedBox(height: 24),
              
              // TEXTO DO NOME DA EMPRESA
              const Text(
                "Curve Tec.",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              
              // LOADING
              const CircularProgressIndicator(
                color: Color(0xFF00C3FF),
              ),
            ],
          ),
        ),
      );
    }
  }
// 2. A LISTA GLOBAL ÚNICA (Sem duplicados)
List<VendaFinalizada> historicoVendasGlobal = [];

void main() {
  runApp(const MyLojaApp());
}

class MyLojaApp extends StatefulWidget {
  const MyLojaApp({super.key});

  @override
  State<MyLojaApp> createState() => _MyLojaAppState();
}

class _MyLojaAppState extends State<MyLojaApp> {
  bool _isDark = false;
  String _corDestaque = "blue";
  //
   // 🔥 CHAVE GLOBAL PARA ACESSAR O ESTADO DA TELA PRINCIPAL
  final GlobalKey<_TelaPrincipalState> _telaPrincipalKey = GlobalKey<_TelaPrincipalState>();
  @override
  void initState() {
    super.initState();
    _carregarConfiguracoes();
  }

  Future<void> _carregarConfiguracoes() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDark = prefs.getBool('modo_escuro') ?? false;
      _corDestaque = prefs.getString('cor_destaque') ?? "blue";
    });
  }
  // 🔥 MÉTODO PARA NAVEGAR PARA A ABA "MAIS"
  void _navegarParaMais() {
    _telaPrincipalKey.currentState?.setAbaAtiva("Mais");
  }

  Color _getCorDestaque() {
    switch (_corDestaque) {
      case "purple": return Colors.purple;
      case "green": return Colors.green;
      case "yellow": return Colors.amber;
      case "red": return Colors.red;
      default: return const Color(0xFF00C3FF);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = _isDark;
    final Color bg = isDark ? const Color(0xFF0F1115) : const Color(0xFFF3F5F7);
    final Color surface = isDark ? const Color(0xFF1A1D23) : Colors.white;
    final Color corPrimaria = _getCorDestaque();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: isDark ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme(
          brightness: isDark ? Brightness.dark : Brightness.light,
          primary: corPrimaria,
          onPrimary: Colors.white,
          secondary: corPrimaria,
          onSecondary: Colors.white,
          error: Colors.red,
          onError: Colors.white,
          background: bg,
          onBackground: isDark ? Colors.white : Colors.black45,
          surface: surface,
          onSurface: isDark ? Colors.white : Colors.black,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/ativacao': (context) => const AtivacaoPage(),
        '/choice': (context) => const ChoicePage(),  // 🔥 ADICIONAR ESTA LINHA
        '/criar_conta': (context) => const CriarContaPage(),
        '/login': (context) => const LoginPage(),
        '/welcome': (context) => const WelcomePage(),
        '/home': (context) => TelaPrincipal(
          key: _telaPrincipalKey,
          isDark: _isDark,
          onThemeChanged: () {
            setState(() {
              _isDark = !_isDark;
            });
          },
          onCorChanged: () {
            setState(() {});
          },
          onNavigateToMais: _navegarParaMais, 
        ),
      },
    );
  }
}

class TelaPrincipal extends StatefulWidget {
  final bool isDark;
  final VoidCallback onThemeChanged;
  final VoidCallback onCorChanged;  // 🔥 ADICIONA
  final VoidCallback? onNavigateToMais;

  const TelaPrincipal({
    super.key,
    required this.isDark,
    required this.onThemeChanged,
    required this.onCorChanged,  // 🔥 ADICIONA
    this.onNavigateToMais,
  });
  
  @override
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  final GlobalKey _bellKey = GlobalKey();
  bool _animarSino = false;
  String _abaAtiva = "Início";
  //
  // Carrinho global para o scanner
  String _nomeUsuario = "Admin Smart";
  String _planoExibicao = "Premium";
  String? _fotoPath;
  String _enderecoLoja = "";
  //
   void setAbaAtiva(String aba) {
      setState(() {
        _abaAtiva = aba;
      });
    }
  @override
  void initState() {
    super.initState();
    _carregarProdutos();  // ← Carrega produtos salvos
    _carregarVendas();    // ← Carrega vendas salvas
    _carregarDadosUtilizador();
    _carregarEnderecoLoja();
  }
  // 🔥 ADICIONAR DENTRO DO _TelaPrincipalState (antes do @override build)
  Future<void> _carregarEnderecoLoja() async {
    final authService = AuthService();
    final usuario = await authService.getUsuarioAtual();
    setState(() {
      _enderecoLoja = usuario?.endereco ?? "Endereço não informado";
    });
  }
  //
  Future<void> _carregarDadosUtilizador() async {
    final prefs = await SharedPreferences.getInstance();
    final authService = AuthService();
    final usuario = await authService.getUsuarioAtual();
    
    setState(() {
      if (usuario != null) {
        _nomeUsuario = usuario.nomeUtilizador;
      } else {
        _nomeUsuario = prefs.getString('nome_usuario') ?? "Admin Smart";
      }
      _fotoPath = prefs.getString('foto_usuario');
    });
    
    final plano = await AdminService.getPlano();
    setState(() {
      _planoExibicao = plano == PlanoTipo.basic ? "Basic" : "Premium";
    });
  }
  // 🔥 PRODUTOS PRÓXIMOS DO VENCIMENTO
  List<Produto> get produtosVencendo {
    final hoje = DateTime.now();
    final limite = hoje.add(const Duration(days: 7)); // Alerta com 7 dias de antecedência
    
    return meusProdutos.where((p) {
      if (p.dataValidade == null) return false;
      // Produtos que vencem nos próximos 7 dias OU já vencidos
      return p.dataValidade!.isBefore(limite);
    }).toList();
  }
  //
  List<ItemCarrinho> _carrinhoScanner = [];

  void _adicionarProdutoAoCarrinhoScanner(Produto produto) {
    setState(() {
      final index = _carrinhoScanner.indexWhere((item) => item.produto.id == produto.id);
      if (index != -1) {
        // Produto já existe no carrinho, aumenta quantidade
        _carrinhoScanner[index].quantidade++;
      } else {
        // Produto novo, adiciona ao carrinho
        _carrinhoScanner.add(ItemCarrinho(produto: produto, quantidade: 1));
      }
    });
    mostrarSnackTop(context, "${produto.nome} adicionado ao carrinho");
  }
  //
  Future<void> _salvarProdutos() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> produtosJson = meusProdutos.map((p) {
      return jsonEncode({
        'id': p.id,
        'nome': p.nome,
        'codigoPrincipal': p.codigoPrincipal,
        'codigos': p.codigos,
        'categoria': p.categoria,
        'precoCusto': p.precoCusto,
        'precoVenda': p.precoVenda,
        'estoqueAtual': p.estoqueAtual,
        'estoqueMinimo': p.estoqueMinimo,
        'dataValidade': p.dataValidade?.toIso8601String(),
      });
    }).toList();
    
    await prefs.setStringList('produtos', produtosJson);
    print("✅ ${meusProdutos.length} produtos salvos");
  }

  Future<void> _carregarProdutos() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? produtosSalvos = prefs.getStringList('produtos');
    
    if (produtosSalvos != null && produtosSalvos.isNotEmpty) {
      setState(() {
        meusProdutos = produtosSalvos.map((json) {
          final Map<String, dynamic> data = jsonDecode(json);
          return Produto(
            id: data['id'],
            nome: data['nome'],
            codigoPrincipal: data['codigoPrincipal'],
            codigos: List<String>.from(data['codigos']),
            categoria: data['categoria'],
            precoCusto: data['precoCusto'].toDouble(),
            precoVenda: data['precoVenda'].toDouble(),
            estoqueAtual: data['estoqueAtual'],
            estoqueMinimo: data['estoqueMinimo'],
            dataValidade: data['dataValidade'] != null ? DateTime.parse(data['dataValidade']) : null,
          );
        }).toList();
      });
      print("✅ ${meusProdutos.length} produtos carregados");
    } else {
      // Dados iniciais (primeira vez)
      setState(() {
        meusProdutos = [
          Produto(
            id: "1", 
            nome: "Leite", 
            codigoPrincipal: "7896036096179",
            codigos: ["7896036096179"],
            precoVenda: 500, 
            precoCusto: 200, 
            estoqueAtual: 15, 
            estoqueMinimo: 5, 
            categoria: "Laticínios"
          ),
          Produto(
            id: "2", 
            nome: "Detergente 500ml", 
            codigoPrincipal: "7896036096178",
            codigos: ["7896036096178"],
            precoVenda: 300, 
            precoCusto: 200, 
            estoqueAtual: 5, 
            estoqueMinimo: 5, 
            categoria: "Limpeza"
          ),
        ];
      });
    }
  }
  //
  Future<void> _salvarVendas() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> vendasJson = historicoVendasGlobal.map((v) {
      return jsonEncode({
        'id': v.id,
        'total': v.total,
        'metodoPagamento': v.metodoPagamento,
        'data': v.data.toIso8601String(),
        'subtotal': v.subtotal,
        'valorIVA': v.valorIVA,
        'percentagemIVA': v.percentagemIVA,
        'itens': v.itens.map((item) => {
          'produtoId': item.produto.id,
          'produtoNome': item.produto.nome,
          'quantidade': item.quantidade,
          'preco': item.produto.precoVenda,
          'subtotal': item.subtotal,
        }).toList(),
      });
    }).toList();
    
    await prefs.setStringList('historico_vendas', vendasJson);
    print("✅ ${historicoVendasGlobal.length} vendas salvas");
  }
  //
  Future<void> _carregarVendas() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? vendasSalvas = prefs.getStringList('historico_vendas');
    
    if (vendasSalvas != null && vendasSalvas.isNotEmpty) {
      historicoVendasGlobal = vendasSalvas.map((json) {
        final Map<String, dynamic> data = jsonDecode(json);
        
        // Recriar os itens
        final itens = (data['itens'] as List).map((itemData) {
          // Criar um produto simplificado para o histórico
          final produto = Produto(
            id: itemData['produtoId'],
            nome: itemData['produtoNome'],
            codigoPrincipal: '',
            codigos: [],
            categoria: '',
            precoCusto: 0,
            precoVenda: itemData['preco'].toDouble(),
            estoqueAtual: 0,
            estoqueMinimo: 0,
          );
          return ItemCarrinho(
            produto: produto,
            quantidade: itemData['quantidade'],
          );
        }).toList();
        
        return VendaFinalizada(
          id: data['id'],
          itens: itens,
          total: data['total'].toDouble(),
          metodoPagamento: data['metodoPagamento'],
          data: DateTime.parse(data['data']),
          subtotal: data['subtotal']?.toDouble() ?? 0,
          valorIVA: data['valorIVA']?.toDouble() ?? 0,
          percentagemIVA: data['percentagemIVA']?.toDouble() ?? 0,
        );
      }).toList();
      
      print("✅ ${historicoVendasGlobal.length} vendas carregadas");
    }
  }
  List<VendaFinalizada> listaHistoricoVendas = []; 
  
  List<Produto> meusProdutos = [
    Produto(
      id: "1", 
      nome: "Leite", 
      codigoPrincipal: "7896036096179",
      codigos: ["7896036096178", "7896036096179"],
      precoVenda: 500, 
      precoCusto: 200, 
      estoqueAtual: 15, 
      estoqueMinimo: 5, 
      categoria: "Laticínios"
    ),
    Produto(
      id: "2", 
      nome: "Detergente 500ml", 
      codigoPrincipal: "7896036096178",
      codigos: ["7896036096178"],
      precoVenda: 300, 
      precoCusto: 200, 
      estoqueAtual: 5, 
      estoqueMinimo: 5, 
      categoria: "Limpeza"
    ),
  ];
  
  double get valorTotalEstoque => meusProdutos.fold(0, (sum, p) => sum + (p.precoVenda * p.estoqueAtual));
  List<Produto> get listaAlertas => meusProdutos.where((p) => p.estoqueAtual <= p.estoqueMinimo).toList();
  int get totalProdutosCadastrados => meusProdutos.length;
  
  double get totalVendasHoje {
    DateTime hoje = DateTime.now();
    return historicoVendasGlobal
        .where((v) => v.data.day == hoje.day && 
                      v.data.month == hoje.month && 
                      v.data.year == hoje.year)
        .fold(0.0, (soma, v) => soma + v.total);
  }
  
  int get qtdVendasHoje {
    DateTime hoje = DateTime.now();
    return historicoVendasGlobal
        .where((v) => v.data.day == hoje.day && 
                      v.data.month == hoje.month && 
                      v.data.year == hoje.year)
        .length;
  }
  
  void adicionarNovoProduto(Produto p) {
    setState(() {
      meusProdutos.add(p);
    });
    _salvarProdutos();  // ← SALVA
  }
  
  void editarProduto(Produto p) {
    setState(() {
      int index = meusProdutos.indexWhere((item) => item.id == p.id);
      if (index == -1) {
        index = meusProdutos.indexWhere((item) => item.codigoPrincipal == p.codigoPrincipal);
      }
      if (index != -1) {
        meusProdutos[index] = p;
      }
    });
    _salvarProdutos();  // ← SALVA
  }
  
  void eliminarProduto(Produto p) {
    setState(() {
      meusProdutos.removeWhere((item) => item.id == p.id);
    });
    _salvarProdutos();  // ← SALVA
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmall = size.width < 600;
    final isMedium = size.width >= 600 && size.width < 900;
    final isLarge = size.width >= 900;
    
    double fs(double big, double small) => isSmall ? small : (isMedium ? big * 0.8 : big);
    double padding(double big, double small) => isSmall ? small : big;
    double margin(double big, double small) => isSmall ? small : big;
    
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: isSmall ? 70 : 90,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        backgroundColor: widget.isDark ? const Color(0xFF1A1D23) : Colors.white,
        elevation: 0,
        centerTitle: false,
        leadingWidth: isSmall ? 60 : 70,
        leading: InkWell(
          onTap: () {
            // 🔥 NAVEGAR PARA A ABA "MAIS"
            if (widget.onNavigateToMais != null) {
              widget.onNavigateToMais!();
            }
          },
          borderRadius: BorderRadius.circular(isSmall ? 10 : 12),
          child: Padding(
            padding: EdgeInsets.only(left: isSmall ? 8 : 0),
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(isSmall ? 8 : 10),
                child: Image.asset(
                  widget.isDark
                      ? 'assets/icon/icon.png'
                      : 'assets/icon/icon1.png',
                  width: isSmall ? 38 : 42,
                  height: isSmall ? 38 : 42,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                // 🔥 BARRA PREMIUM
                Container(
                  width: 4,
                  height: isSmall ? 24 : 28,

                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),

                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFF00E5FF),
                        Color(0xFF0066FF),
                      ],
                    ),

                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00C3FF).withOpacity(0.55),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // 🔥 TEXTO COM GRADIENTE FODA
                ShaderMask(
                  shaderCallback: (bounds) {
                    return LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: widget.isDark
                          ? [
                              const Color(0xFFFFFFFF),
                              const Color(0xFFB8E6FF),
                              const Color(0xFF00C3FF),
                            ]
                          : [
                              const Color(0xFF0066FF),
                              const Color(0xFF00C3FF),
                            ],
                    ).createShader(bounds);
                  },
                  child: Text(
                    'Curve Tec.',
                    style: TextStyle(
                      fontSize: isSmall ? 15 : 25,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.4,
                      height: 1,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: const Color(0xFF00C3FF).withOpacity(
                            widget.isDark ? 0.18 : 0.06,
                          ),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 1),

            Padding(
              padding: const EdgeInsets.only(left: 16),

              child: Text(
                'GESTÃO DE LOJAS',

                style: TextStyle(
                  fontSize: isSmall ? 8 : 10,

                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: widget.isDark
                      ? Colors.white54
                      : Colors.black45,
                ),
              ),
            ),
          ],
        ),
        actions: [
          Stack(
            key: _bellKey,
            children: [
              AnimatedRotation(
                turns: _animarSino ? 0.1 : 0,
                duration: const Duration(milliseconds: 300),
                child: IconButton(
                  icon: Icon(Icons.notifications_none_rounded, size: isSmall ? 26 : 30,),
                  onPressed: () {
                    AudioService.playNotificationSound();
                    setState(() => _animarSino = true);
                    Future.delayed(const Duration(milliseconds: 300), () {
                      setState(() => _animarSino = false);
                    });
                    _mostrarDropdownAlertas(isSmall);
                  },
                ),
              ),
              // No AppBar, dentro do Stack do sino
              if (listaAlertas.isNotEmpty || produtosVencendo.isNotEmpty)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    constraints: BoxConstraints(
                      minWidth: isSmall ? 18 : 20,
                      minHeight: isSmall ? 18 : 20,
                    ),
                    child: Text(
                      '${listaAlertas.length + produtosVencendo.length}',  // 🔥 ATUALIZADO
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isSmall ? 9 : 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            onPressed: widget.onThemeChanged,
            icon: Transform.rotate(
              angle: -math.pi / 4,
              child: Icon(
                widget.isDark ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                color: widget.isDark ? Colors.orangeAccent : Colors.indigo,
                size: isSmall ? 22 : 24,
              ),
            ),
          ),
          Builder(builder: (context) => Padding(
            padding: EdgeInsets.only(right: isSmall ? 6 : 10),
            child: IconButton(
              icon: Container(
                padding: EdgeInsets.all(isSmall ? 4 : 6),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.withOpacity(0.2)),
                  borderRadius: BorderRadius.circular(isSmall ? 8 : 10),
                ),
                child: Icon(Icons.notes_rounded, size: isSmall ? 18 : 22),
              ),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          )),
        ],
      ),
      endDrawer: Drawer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER DO DRAWER
            Container(
              width: double.infinity,

              padding: EdgeInsets.fromLTRB(
                isSmall ? 16 : 20,
                isSmall ? 40 : 70,
                isSmall ? 16 : 20,
                isSmall ? 30 : 50,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF00C3FF),
                    Color(0xFF0050C8),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // FOTO PERFIL
                  GestureDetector(
                    onTap: () {
                      // alterar foto
                    },
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.4),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.18),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: isSmall ? 35 : 40,
                        backgroundColor: Colors.white,
                        backgroundImage:
                            _fotoPath != null &&
                                    _fotoPath!.isNotEmpty
                                ? (kIsWeb
                                    ? NetworkImage(_fotoPath!)
                                    : FileImage(
                                          File(_fotoPath!),
                                        )
                                        as ImageProvider)
                                : null,
                        child:
                            _fotoPath == null ||
                                    _fotoPath!.isEmpty
                                ? Icon(
                                  Icons.person_rounded,
                                  color: const Color(0xFF00C3FF),
                                  size: isSmall ? 35 : 38,
                                )
                                : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // NOME
                  Text(
                    _nomeUsuario,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: isSmall ? 21 : 23,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // BADGE PLANO NOVO
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient:
                          _planoExibicao == "Premium"
                              ? const LinearGradient(
                                colors: [
                                  Color(0xFFFFD54F),
                                  Color(0xFFFFB300),
                                ],
                              )
                              : LinearGradient(
                                colors: [
                                  Colors.green.shade400,
                                  Colors.green.shade600,
                                ],
                              ),
                      boxShadow: [
                        BoxShadow(
                          color:
                              (_planoExibicao == "Premium"
                                      ? Colors.amber
                                      : Colors.green)
                                  .withOpacity(0.35),

                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _planoExibicao == "Premium"
                              ? Icons.workspace_premium_rounded
                              : Icons.verified_rounded,
                          size: 15,
                          color:
                              _planoExibicao == "Premium"
                                  ? Colors.black
                                  : Colors.white,
                        ),
                        const SizedBox(width: 7),

                        Text(
                          _planoExibicao == "Premium"
                              ? "PRIMIUM"
                              : "BASIC",
                          style: TextStyle(
                            color:
                                _planoExibicao == "Premium"
                                    ? Colors.black
                                    : Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // MENU ITENS
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: isSmall ? 8 : 12),
                children: [
                  _buildProMenuItem(Icons.grid_view_rounded, "Início", isSmall),
                  _buildProMenuItem(Icons.inventory_2_rounded, "Produtos", isSmall),
                  _buildProMenuItem(Icons.qr_code_scanner_rounded, "Escanear", isSmall),
                  _buildProMenuItem(Icons.shopping_cart_rounded, "Vendas", isSmall),
                  _buildProMenuItem(Icons.bar_chart_rounded, "Relatórios", isSmall),
                  
                ],
              ),
            ),
            // DIVIDER
            Padding(
              padding: EdgeInsets.symmetric(horizontal: isSmall ? 12 : 16),
              child: Divider(color: Colors.grey.withOpacity(0.3)),
            ),
            // MENU INFERIOR
            Padding(
              padding: EdgeInsets.symmetric(horizontal: isSmall ? 8 : 12),
              child: Column(
                children: [
                  _buildProMenuItem(Icons.settings_rounded, "Configurações", isSmall),
                  _buildProMenuItem(Icons.help_outline_rounded, "Mais", isSmall),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Container(
            key: ValueKey(_abaAtiva),
            child: _abaAtiva == "Início" 
              ? _buildDashboard(isSmall, isMedium, isLarge, fs, padding, margin) 
              : _abaAtiva == "Produtos"
                ? ProdutosPage(
                    produtos: meusProdutos, 
                    isDark: widget.isDark,
                    onNovoProduto: adicionarNovoProduto,
                    onEditarProduto: editarProduto,
                    onEliminarProduto: eliminarProduto,
                    onTrocarAba: (novaAba) => setState(() => _abaAtiva = novaAba),
                  )
                : _abaAtiva == "Vendas"
                  ? VendasPage(
                      produtos: meusProdutos,
                      carrinhoExterno: _carrinhoScanner,
                      enderecoLoja: _enderecoLoja, // 🔥 ADICIONAR ESTA LINHA
                      onVendaConcluida: (novaVenda) {
                        setState(() {
                          historicoVendasGlobal.insert(0, novaVenda);
                          _carrinhoScanner.clear();
                        });               
                        // 🔥 ADICIONE ESTAS DUAS LINHAS
                        _salvarVendas();
                        _salvarProdutos(); 
                        mostrarSnackTop(context, "Venda concluída com sucesso");
                      },
                      onTrocarAba: (novaAba) => setState(() => _abaAtiva = novaAba),
                    )
                  : _abaAtiva == "Relatórios"
                    ? RelatoriosPage(
                        historicoVendas: historicoVendasGlobal,
                        produtos: meusProdutos,
                        isDark: widget.isDark,
                      )
                 // No lugar do ScannerMenuPage, coloque:
                : _abaAtiva == "Escanear"
                  ? ScannerPage(
                      produtos: meusProdutos,
                      onAdicionarAoCarrinho: (produto) {
                        _adicionarProdutoAoCarrinhoScanner(produto);
                      },
                      onEditarProduto: editarProduto,
                      onNovoProduto: (novoProduto) {
                        setState(() {
                          meusProdutos.add(novoProduto);
                        });
                        mostrarSnackTop(context, "${novoProduto.nome} cadastrado");
                      },
                      onTrocarAba: (aba) {
                        setState(() => _abaAtiva = aba);
                      },
                    )
                    : _abaAtiva == "Configurações"
                      ? ConfiguracoesPage(
                          isDark: widget.isDark,
                          onThemeChanged: widget.onThemeChanged,
                          onCorChanged: widget.onCorChanged,  // 🔥 ADICIONA
                          onNavigateToHome: () {
                            setState(() => _abaAtiva = "Início");
                          },
                        )
                      
                  : _abaAtiva == "Mais"
                    ? MaisPage(isDark: widget.isDark)
                    : _buildPaginaGenerica(),                  
                 
          ),
        ),
      ),
    );
  }

  void _mostrarDropdownAlertas(bool isSmall) {
    final overlay = Overlay.of(context);
    final renderBox = _bellKey.currentContext!.findRenderObject() as RenderBox;
    final position = renderBox.localToGlobal(Offset.zero);

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: () => entry.remove(),
              child: Container(color: Colors.transparent),
            ),
          ),
          Positioned(
            top: position.dy + renderBox.size.height + (isSmall ? 2 : 4),
            right: isSmall ? 10 : null,
            left: isSmall ? null : position.dx - 280 + renderBox.size.width,
            child: Material(
              color: Colors.transparent,
              child: TweenAnimationBuilder(
                duration: const Duration(milliseconds: 200),
                tween: Tween<double>(begin: 0.9, end: 1),
                builder: (context, scale, child) {
                  return Transform.scale(
                    scale: scale,
                    child: Container(
                      width: isSmall ? MediaQuery.of(context).size.width - 20 : 340,
                      constraints: BoxConstraints(
                        maxWidth: isSmall ? MediaQuery.of(context).size.width - 20 : 340,
                        maxHeight: 450,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: widget.isDark
                              ? [const Color(0xFF1A1D23), const Color(0xFF111827)]
                              : [Colors.white, const Color(0xFFF9FAFB)],
                        ),
                        borderRadius: BorderRadius.circular(isSmall ? 20 : 24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 25,
                            spreadRadius: 2,
                            offset: const Offset(0, 10),
                          ),
                          BoxShadow(
                            color: const Color(0xFF00C3FF).withOpacity(0.15),
                            blurRadius: 30,
                            spreadRadius: -5,
                            offset: const Offset(0, 0),
                          ),
                        ],
                        border: Border.all(
                          color: widget.isDark
                              ? Colors.white.withOpacity(0.08)
                              : Colors.black.withOpacity(0.05),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // HEADER PREMIUM (ATUALIZADO para incluir validades)
                          Container(
                            padding: EdgeInsets.all(isSmall ? 14 : 16),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFF00C3FF), Color(0xFF0084FF)],
                              ),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(isSmall ? 20 : 24),
                                topRight: Radius.circular(isSmall ? 20 : 24),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.notifications_active_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "Alertas",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      Text(
                                        "Estoque baixo e produtos a vencer",  // 🔥 ATUALIZADO
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.8),
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 5,
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    "${listaAlertas.length + produtosVencendo.length}",  // 🔥 ATUALIZADO
                                    style: const TextStyle(
                                      color: Color(0xFF00C3FF),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          // LISTA DE ALERTAS (ATUALIZADO para incluir validades)
                          Expanded(
                            child: (listaAlertas.isEmpty && produtosVencendo.isEmpty)  // 🔥 ATUALIZADO
                                ? Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.check_circle_outline,
                                          size: 50,
                                          color: Colors.green.withOpacity(0.5),
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          "Tudo tranquilo!",
                                          style: TextStyle(
                                            color: widget.isDark ? Colors.white70 : Colors.black54,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        Text(
                                          "Nenhum produto em alerta",
                                          style: TextStyle(
                                            color: widget.isDark ? Colors.white38 : Colors.black38,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : ListView(
                                    padding: EdgeInsets.all(isSmall ? 10 : 12),
                                    children: [
                                      // 🔥 SEÇÃO: ESTOQUE BAIXO (ORIGINAL)
                                      if (listaAlertas.isNotEmpty) ...[
                                        Padding(
                                          padding: const EdgeInsets.only(bottom: 8),
                                          child: Text(
                                            "📦 ESTOQUE BAIXO",
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.orange,
                                              letterSpacing: 1,
                                            ),
                                          ),
                                        ),
                                        ...listaAlertas.map((p) {
                                          bool sem = p.estoqueAtual == 0;
                                          return AnimatedContainer(
                                            duration: const Duration(milliseconds: 200),
                                            margin: const EdgeInsets.only(bottom: 8),
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                                colors: sem
                                                    ? [Colors.red.withOpacity(0.1), Colors.red.withOpacity(0.05)]
                                                    : [Colors.orange.withOpacity(0.08), Colors.orange.withOpacity(0.03)],
                                              ),
                                              borderRadius: BorderRadius.circular(isSmall ? 12 : 14),
                                              border: Border.all(
                                                color: sem
                                                    ? Colors.red.withOpacity(0.3)
                                                    : Colors.orange.withOpacity(0.2),
                                                width: 1,
                                              ),
                                            ),
                                            child: Padding(
                                              padding: EdgeInsets.all(isSmall ? 10 : 12),
                                              child: Row(
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets.all(8),
                                                    decoration: BoxDecoration(
                                                      color: sem
                                                          ? Colors.red.withOpacity(0.15)
                                                          : Colors.orange.withOpacity(0.15),
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: Icon(
                                                      sem ? Icons.warning_rounded : Icons.info_outline_rounded,
                                                      color: sem ? Colors.red : Colors.orange,
                                                      size: 18,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          p.nome,
                                                          style: TextStyle(
                                                            fontWeight: FontWeight.w700,
                                                            fontSize: isSmall ? 13 : 14,
                                                            color: widget.isDark ? Colors.white : Colors.black87,
                                                          ),
                                                          maxLines: 1,
                                                          overflow: TextOverflow.ellipsis,
                                                        ),
                                                        const SizedBox(height: 4),
                                                        Row(
                                                          children: [
                                                            Container(
                                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                              decoration: BoxDecoration(
                                                                color: const Color(0xFF00C3FF).withOpacity(0.1),
                                                                borderRadius: BorderRadius.circular(4),
                                                              ),
                                                              child: Text(
                                                                p.categoria,
                                                                style: const TextStyle(
                                                                  fontSize: 9,
                                                                  color: Color(0xFF00C3FF),
                                                                  fontWeight: FontWeight.w600,
                                                                ),
                                                              ),
                                                            ),
                                                            const SizedBox(width: 8),
                                                            Icon(
                                                              Icons.inventory_2_outlined,
                                                              size: 10,
                                                              color: widget.isDark ? Colors.white38 : Colors.black38,
                                                            ),
                                                            const SizedBox(width: 2),
                                                            Text(
                                                              "Estoque: ${p.estoqueAtual}",
                                                              style: TextStyle(
                                                                fontSize: 9,
                                                                color: widget.isDark ? Colors.white38 : Colors.black38,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                                    decoration: BoxDecoration(
                                                      gradient: LinearGradient(
                                                        colors: sem
                                                            ? [Colors.red, Colors.red.shade700]
                                                            : [Colors.orange, Colors.orange.shade700],
                                                      ),
                                                      borderRadius: BorderRadius.circular(20),
                                                      boxShadow: [
                                                        BoxShadow(
                                                          color: (sem ? Colors.red : Colors.orange).withOpacity(0.3),
                                                          blurRadius: 8,
                                                        ),
                                                      ],
                                                    ),
                                                    child: Text(
                                                      sem ? "SEM ESTOQUE" : "CRÍTICO",
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 9,
                                                        fontWeight: FontWeight.bold,
                                                        letterSpacing: 0.5,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        }),
                                        const SizedBox(height: 12),
                                      ],
                                      
                                      // 🔥 SEÇÃO: PRODUTOS A VENCER (NOVO)
                                      if (produtosVencendo.isNotEmpty) ...[
                                        Padding(
                                          padding: const EdgeInsets.only(bottom: 8),
                                          child: Text(
                                            "⚠️ VALIDADE",
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.purple,
                                              letterSpacing: 1,
                                            ),
                                          ),
                                        ),
                                        ...produtosVencendo.map((p) {
                                          final diasRestantes = p.dataValidade!.difference(DateTime.now()).inDays;
                                          final bool vencido = diasRestantes < 0;
                                          String dataFormatada = "${p.dataValidade!.day.toString().padLeft(2, '0')}/${p.dataValidade!.month.toString().padLeft(2, '0')}/${p.dataValidade!.year}";
                                          
                                          return AnimatedContainer(
                                            duration: const Duration(milliseconds: 200),
                                            margin: const EdgeInsets.only(bottom: 8),
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                                colors: vencido
                                                    ? [Colors.red.withOpacity(0.1), Colors.red.withOpacity(0.05)]
                                                    : [Colors.purple.withOpacity(0.08), Colors.purple.withOpacity(0.03)],
                                              ),
                                              borderRadius: BorderRadius.circular(isSmall ? 12 : 14),
                                              border: Border.all(
                                                color: vencido ? Colors.red.withOpacity(0.3) : Colors.purple.withOpacity(0.2),
                                                width: 1,
                                              ),
                                            ),
                                            child: Padding(
                                              padding: EdgeInsets.all(isSmall ? 10 : 12),
                                              child: Row(
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets.all(8),
                                                    decoration: BoxDecoration(
                                                      color: vencido ? Colors.red.withOpacity(0.15) : Colors.purple.withOpacity(0.15),
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: Icon(
                                                      vencido ? Icons.warning_rounded : Icons.event_busy,
                                                      color: vencido ? Colors.red : Colors.purple,
                                                      size: 18,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          p.nome,
                                                          style: TextStyle(
                                                            fontWeight: FontWeight.w700,
                                                            fontSize: isSmall ? 13 : 14,
                                                            color: widget.isDark ? Colors.white : Colors.black87,
                                                          ),
                                                          maxLines: 1,
                                                          overflow: TextOverflow.ellipsis,
                                                        ),
                                                        const SizedBox(height: 4),
                                                        Row(
                                                          children: [
                                                            Container(
                                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                              decoration: BoxDecoration(
                                                                color: const Color(0xFF00C3FF).withOpacity(0.1),
                                                                borderRadius: BorderRadius.circular(4),
                                                              ),
                                                              child: Text(
                                                                p.categoria,
                                                                style: const TextStyle(
                                                                  fontSize: 9,
                                                                  color: Color(0xFF00C3FF),
                                                                  fontWeight: FontWeight.w600,
                                                                ),
                                                              ),
                                                            ),
                                                            const SizedBox(width: 8),
                                                            Icon(
                                                              Icons.calendar_today,
                                                              size: 10,
                                                              color: vencido ? Colors.red : Colors.purple,
                                                            ),
                                                            const SizedBox(width: 4),
                                                            Text(
                                                              dataFormatada,
                                                              style: TextStyle(
                                                                fontSize: 9,
                                                                color: vencido ? Colors.red : Colors.purple,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                        Text(
                                                          vencido
                                                              ? "Vencido há ${-diasRestantes} dias"
                                                              : "Vence em $diasRestantes dias",
                                                          style: TextStyle(
                                                            fontSize: 8,
                                                            color: vencido ? Colors.red : Colors.purple,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                                    decoration: BoxDecoration(
                                                      gradient: LinearGradient(
                                                        colors: vencido
                                                            ? [Colors.red, Colors.red.shade700]
                                                            : [Colors.purple, Colors.purple.shade700],
                                                      ),
                                                      borderRadius: BorderRadius.circular(20),
                                                      boxShadow: [
                                                        BoxShadow(
                                                          color: (vencido ? Colors.red : Colors.purple).withOpacity(0.3),
                                                          blurRadius: 8,
                                                        ),
                                                      ],
                                                    ),
                                                    child: Text(
                                                      vencido ? "VENCIDO" : "URGENTE",
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 9,
                                                        fontWeight: FontWeight.bold,
                                                        letterSpacing: 0.5,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        }),
                                      ],
                                    ],
                                  ),
                          ),
                          
                          // FOOTER COM AÇÃO (INALTERADO)
                          Container(
                            padding: EdgeInsets.all(isSmall ? 10 : 12),
                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(
                                  color: widget.isDark
                                      ? Colors.white.withOpacity(0.05)
                                      : Colors.black.withOpacity(0.05),
                                ),
                              ),
                            ),
                            child: GestureDetector(
                              onTap: () {
                                entry.remove();
                                setState(() => _abaAtiva = "Produtos");
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF00C3FF), Color(0xFF0084FF)],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF00C3FF).withOpacity(0.3),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.shopping_bag_outlined,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      "GERENCIAR ESTOQUE",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: isSmall ? 11 : 12,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Icon(
                                      Icons.arrow_forward_rounded,
                                      color: Colors.white,
                                      size: 14,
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
                },
              ),
            ),
          ),
        ],
      ),
    );

    overlay.insert(entry);
  }

  void mostrarSnackTop(BuildContext context, String mensagem) {
    final overlay = Overlay.of(context);
    final isSmall = MediaQuery.of(context).size.width < 600;
    
    final overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: 50,
        left: isSmall ? 16 : 20,
        right: isSmall ? 16 : 20,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF00C853),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    mensagem,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);
    Future.delayed(const Duration(seconds: 2), () {
      overlayEntry.remove();
    });
  }

  Widget _buildProMenuItem(IconData icone, String titulo, bool isSmall) {
    bool selecionado = _abaAtiva == titulo;
    const Color corPrincipal = Color.fromARGB(255, 0, 195, 255);
    Color corIcone = Colors.blue;
    
    return Container(
      margin: EdgeInsets.symmetric(vertical: isSmall ? 10 : 10),
      decoration: BoxDecoration(
        color: selecionado ? const Color.fromARGB(255, 0, 47, 255).withOpacity(0.08) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        dense: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.all(isSmall ? 6 : 8),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selecionado ? corPrincipal : corPrincipal.withOpacity(0.3),
              width: selecionado ? 2 : 1.1,
            ),
          ),
          child: Icon(
            icone,
            size: isSmall ? 22 : 25,
            color: selecionado ? corPrincipal : corIcone,
          ),
        ),
        title: Text(
          titulo,
          style: TextStyle(
            color: selecionado ? corPrincipal : (widget.isDark ? Colors.white70 : Colors.black87),
            fontWeight: selecionado ? FontWeight.bold : FontWeight.w500,
            fontSize: isSmall ? 14 : 18,
          ),
        ),
        trailing: selecionado
            ? Container(
                width: 3,
                height: 20,
                decoration: BoxDecoration(
                  color: corPrincipal,
                  borderRadius: BorderRadius.circular(10),
                ),
              )
            : null,
        onTap: () {
          AudioService.playClickSound();  // 🔥 SOM: click.mp3
          setState(() => _abaAtiva = titulo);
          Navigator.pop(context);
        },
      ),
    );
  }

  Widget _buildDashboard(bool isSmall, bool isMedium, bool isLarge, Function fs, Function padding, Function margin) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: isSmall ? 16 : 20, vertical: isSmall ? 16 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: isSmall ? 5 : 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Início", style: TextStyle(fontSize: isSmall ? 24 : (isMedium ? 36 : 50), fontWeight: FontWeight.bold)),
                    Text("Visão geral do seu mercado", style: TextStyle(color: Colors.grey, fontSize: isSmall ? 12 : (isMedium ? 15 : 20))),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00C3FF), Color(0xFF0084FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00C3FF).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: () => setState(() => _abaAtiva = "Vendas"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    minimumSize: Size(isSmall ? 90 : 120, isSmall ? 30 : 54),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    padding: EdgeInsets.symmetric(horizontal: isSmall ? 8 : 10),
                  ),
                  icon: Icon(Icons.point_of_sale_rounded, size: isSmall ? 16 : 20, color: const Color.fromARGB(255, 49, 255, 30)),
                  label: Text("VENDER", style: TextStyle(fontWeight: FontWeight.w900, fontSize: isSmall ? 12 : (isMedium ? 16 : 20), letterSpacing: 1.2)),
                ),
              )
            ],
          ),
          SizedBox(height: isSmall ? 20 : 25),
          LayoutBuilder(
            builder: (context, constraints) {
              int crossAxisCount = isSmall ? 2 : (isMedium ? 3 : 4);
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: isSmall ? 12 : 18,
                mainAxisSpacing: isSmall ? 12 : 18,
                childAspectRatio: isSmall ? 1 : 1.1,
                children: [
                  _buildCard("VENDAS HOJE", "${formatarKz(totalVendasHoje)} Kz", Icons.monetization_on_outlined, Colors.green, "$qtdVendasHoje Vendas", isSmall),
                  _buildCard("PRODUTOS", "$totalProdutosCadastrados", Icons.layers_outlined, Colors.blue, "Itens Cadastrados", isSmall),     
                  _buildCard("ESTOQUE BAIXO", "${listaAlertas.length}", Icons.error_outline_rounded, Colors.orange, "Produtos em Alerta", isSmall),
                  _buildCard("VALOR ESTOQUE", "${formatarKz(valorTotalEstoque)} Kz", Icons.account_balance_wallet_outlined, Colors.indigo, "Valor em Produtos", isSmall),
                ],
              );
            },
          ),
          SizedBox(height: isSmall ? 25 : 35),
          _buildSecaoLista(
            titulo: "Alertas de Estoque",
            icone: Icons.warning_amber_rounded,
            cor: Colors.orange,
            badge: "${listaAlertas.length}",
            itens: listaAlertas.isEmpty 
              ? [Text("Nenhum alerta no momento", style: TextStyle(color: Colors.grey, fontSize: isSmall ? 13 : 14))]
              : listaAlertas.map((p) => _buildLinhaItem(p.nome, p.categoria, "${p.estoqueAtual} un.", "Mín: ${p.estoqueMinimo}", critico: p.estoqueAtual == 0, temLinha: p != listaAlertas.last, isSmall: isSmall)).toList(),
            isSmall: isSmall,
          ),
          SizedBox(height: isSmall ? 15 : 20),
          _buildSecaoLista(
            titulo: "Vendas Recentes",
            icone: Icons.receipt_long_outlined,
            cor: Colors.green,
            itens: historicoVendasGlobal.isEmpty
                ? [Text("Nenhuma venda realizada", style: TextStyle(fontSize: isSmall ? 13 : 14))]
                : [
                    SizedBox(height: isSmall ? 5 : 10),
                    for (int i = 0; i < (historicoVendasGlobal.length > 5 ? 5 : historicoVendasGlobal.length); i++)
                      Builder(builder: (context) {
                        int somaItens = historicoVendasGlobal[i].itens.fold(0, (total, item) => total + item.quantidade);
                        String dataF = "${historicoVendasGlobal[i].data.day.toString().padLeft(2,'0')}/${historicoVendasGlobal[i].data.month.toString().padLeft(2,'0')} ${historicoVendasGlobal[i].data.hour.toString().padLeft(2,'0')}:${historicoVendasGlobal[i].data.minute.toString().padLeft(2,'0')}";
                        return _buildLinhaVenda(somaItens, dataF, "${formatarKz(historicoVendasGlobal[i].total)} Kz", historicoVendasGlobal[i].metodoPagamento, temLinha: false, isSmall: isSmall);
                      }),
                  ],
            isSmall: isSmall,
          ),
        ],
      ),
    );
  }

  Widget _buildCard(String t, String v, IconData i, Color c, String s, bool isSmall) {
  List<String> quebrarTexto(String texto, int maxLength) {
    List<String> resultado = [];
    String textoRestante = texto;
    
    while (textoRestante.isNotEmpty && resultado.length < 4) {  // 🔥 MÁXIMO 4 LINHAS
      if (textoRestante.length <= maxLength) {
        resultado.add(textoRestante);
        break;
      } else {
        int quebra = textoRestante.lastIndexOf(' ', maxLength);
        if (quebra == -1) quebra = maxLength;
        resultado.add(textoRestante.substring(0, quebra));
        textoRestante = textoRestante.substring(quebra).trim();
      }
    }
    return resultado;
  }
  
  bool isMobile = isSmall;
  List<String> linhas = [];
  
  if (isMobile && v.length > 12) {
    linhas = quebrarTexto(v, 12);  // 🔥 AUMENTEI PARA 12 CARACTERES POR LINHA
  } else {
    linhas = [v];
  }
  
  return Container(
    padding: EdgeInsets.all(isSmall ? 10 : 12),
    decoration: BoxDecoration(
      color: widget.isDark ? const Color(0xFF1A1D23) : Colors.white,
      borderRadius: BorderRadius.circular(isSmall ? 16 : 20),
      border: Border.all(
        color: widget.isDark ? Colors.grey.withOpacity(1) : const Color.fromARGB(255, 26, 25, 25).withOpacity(0.2),
        width: isSmall ? 1.5 : 2,
      ),
      boxShadow: widget.isDark ? [] : [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: Text(t, style: TextStyle(fontSize: isSmall ? 11 : 13, color: Colors.grey, fontWeight: FontWeight.bold))),
            Container(
              padding: EdgeInsets.all(isSmall ? 3 : 4),
              decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(isSmall ? 6 : 8)),
              child: Icon(i, color: c, size: isSmall ? 22 : 26),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...linhas.asMap().entries.map((entry) {
              return Text(
                entry.value,
                style: TextStyle(
                  fontSize: isSmall ? 18 : 20,
                  fontWeight: FontWeight.w900,
                  color: widget.isDark ? Colors.white : Colors.black,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              );
            }).toList(),
            const SizedBox(height: 4),  // 🔥 AUMENTEI O ESPAÇO
            Text(
              s,
              style: TextStyle(
                fontSize: isSmall ? 9 : 11,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

  Widget _buildSecaoLista({
    required String titulo,
    required IconData icone,
    required Color cor,
    String? badge,
    required List<Widget> itens,
    required bool isSmall,
  }) {
    return Container(
      padding: EdgeInsets.all(isSmall ? 16 : 20),
      decoration: BoxDecoration(
        color: widget.isDark ? const Color(0xFF1A1D23) : Colors.white,
        borderRadius: BorderRadius.circular(isSmall ? 18 : 22),
        border: Border.all(color: widget.isDark ? Colors.grey.withOpacity(1) : const Color.fromARGB(255, 26, 25, 25).withOpacity(0.2), width: isSmall ? 1.5 : 2),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icone, color: cor, size: isSmall ? 20 : 24),
              SizedBox(width: isSmall ? 10 : 12),
              Text(titulo, style: TextStyle(fontSize: isSmall ? 14 : 15, fontWeight: FontWeight.bold, color: widget.isDark ? Colors.white : Colors.black)),
              const Spacer(),
              if (badge != null)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: isSmall ? 8 : 10, vertical: isSmall ? 3 : 4),
                  decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(15)),
                  child: Text(badge, style: TextStyle(color: Colors.white, fontSize: isSmall ? 11 : 12, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
          SizedBox(height: isSmall ? 8 : 10),
          ...itens,
        ],
      ),
    );
  }

  Widget _buildLinhaItem(String nome, String cat, String qtd, String min, {bool critico = false, bool temLinha = true, required bool isSmall}) {
    Color corTexto = widget.isDark ? Colors.white : Colors.black87;
    String textoExibido = (qtd == "0 un." || qtd == "0") ? "Sem estoque" : qtd;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: isSmall ? 10 : 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nome, style: TextStyle(fontWeight: FontWeight.bold, fontSize: isSmall ? 13 : 18, color: corTexto)),
                    Text(cat, style: TextStyle(color: const Color.fromARGB(255, 101, 186, 255), fontSize: isSmall ? 10 : 12)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: isSmall ? 6 : 8, vertical: isSmall ? 4 : 5),
                    decoration: BoxDecoration(
                      color: critico ? Colors.red.withOpacity(0.15) : const Color.fromARGB(255, 255, 145, 0).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: critico ? Colors.red : const Color.fromARGB(255, 255, 145, 0), width: 1.2),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(critico ? Icons.error : Icons.warning_amber_rounded, size: isSmall ? 10 : 12, color: critico ? Colors.red : const Color.fromARGB(255, 255, 145, 0)),
                        SizedBox(width: isSmall ? 3 : 4),
                        Text(textoExibido, style: TextStyle(fontSize: isSmall ? 9 : 10, fontWeight: FontWeight.w900, color: critico ? Colors.red : const Color.fromARGB(255, 255, 145, 0))),
                      ],
                    ),
                  ),
                  SizedBox(height: isSmall ? 3 : 4),
                  Text(min, style: TextStyle(color: const Color.fromARGB(255, 255, 111, 111), fontSize: isSmall ? 7 : 8)),
                ],
              ),
            ],
          ),
        ),
        if (temLinha) Divider(color: Colors.grey.withOpacity(0.9), height: 1),
      ],
    );
  }

  IconData iconePagamento(String metodo) {
    final m = metodo.toLowerCase();
    if (m.contains("dinheiro")) return Icons.attach_money;
    if (m.contains("multicaixa")) return Icons.credit_card;
    if (m.contains("express")) return Icons.phone_iphone;
    return Icons.payments;
  }

  Widget _buildLinhaVenda(int totalItens, String data, String valor, String tipo, {bool temLinha = true, required bool isSmall}) {
    Color corTextoBase = widget.isDark ? Colors.white : Colors.black;

    Color corMetodo;
    String tipoLower = tipo.toLowerCase();

    if (tipoLower.contains("dinheiro")) {
      corMetodo = Colors.green;
    } else if (tipoLower.contains("tpa") || tipoLower.contains("cartão") || tipoLower.contains("multicaixa")) {
      corMetodo = const Color(0xFF00C3FF);
    } else {
      corMetodo = Colors.orange;
    }

    String tipoFormatado = tipo.isNotEmpty ? "${tipo[0].toUpperCase()}${tipo.substring(1).toLowerCase()}" : tipo;

    return Container(
      margin: EdgeInsets.only(bottom: isSmall ? 10 : 12),
      padding: EdgeInsets.all(isSmall ? 10 : 14),
      decoration: BoxDecoration(
        color: widget.isDark ? Colors.white.withOpacity(0.04) : const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(isSmall ? 12 : 15),
        border: Border.all(color: widget.isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(isSmall ? 6 : 8),
                decoration: BoxDecoration(color: corMetodo.withOpacity(0.1), shape: BoxShape.circle),
                child: Icon(iconePagamento(tipo), size: isSmall ? 14 : 16, color: corMetodo),
              ),
              SizedBox(width: isSmall ? 10 : 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("$totalItens ${totalItens > 1 ? 'itens' : 'item'}", style: TextStyle(fontWeight: FontWeight.bold, color: corTextoBase, fontSize: isSmall ? 12 : 14)),
                  SizedBox(height: isSmall ? 3 : 4),
                  Text(data, style: TextStyle(color: widget.isDark ? Colors.white : Colors.black, fontSize: isSmall ? 10 : 12, fontWeight: FontWeight.w600)),
                ],
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(valor, style: TextStyle(color: Colors.green, fontWeight: FontWeight.w900, fontSize: isSmall ? 13 : 15)),
              SizedBox(height: isSmall ? 1 : 1),
              Container(
                padding: EdgeInsets.symmetric(horizontal: isSmall ? 6 : 8, vertical: isSmall ? 2 : 2),
                decoration: BoxDecoration(color: corMetodo.withOpacity(0.1), borderRadius: BorderRadius.circular(10), border: Border.all(color: corMetodo, width: 1)),
                child: Text(tipoFormatado, style: TextStyle(color: corMetodo, fontSize: isSmall ? 7 : 8, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaginaGenerica() {
    final isSmall = MediaQuery.of(context).size.width < 600;
    return Center(
      child: Text(
        "Tela de $_abaAtiva em desenvolvimento.", 
        style: TextStyle(color: widget.isDark ? Colors.white : Colors.black, fontSize: isSmall ? 14 : 16),
      ),
    );
  }
}

class Produto {
  final String id;
  String nome;
  String codigoPrincipal;
  List<String> codigos;
  String categoria;
  double precoCusto;
  double precoVenda;
  int estoqueAtual;
  int estoqueMinimo;
  DateTime? dataValidade;  // 🔥 NOVO CAMPO

  Produto({
    required this.id,
    required this.nome,
    required this.codigoPrincipal,
    List<String>? codigos,
    required this.categoria,
    required this.precoCusto,
    required this.precoVenda,
    required this.estoqueAtual,
    required this.estoqueMinimo,
    this.dataValidade,  // 🔥 NOVO
  }) : codigos = codigos ?? [codigoPrincipal];
}

String formatarKz(double valor) {
  String valorString = valor.toInt().toString();
  RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
  return valorString.replaceAllMapped(reg, (Match m) => '${m[1]}.');
}

class ItemCarrinho {
  final Produto produto;
  int quantidade;
  ItemCarrinho({required this.produto, this.quantidade = 1});
  double get subtotal => produto.precoVenda * quantidade;
}