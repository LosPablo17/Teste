import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'audio_service.dart';
import 'admin_service.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'services/auth_service.dart';

class ConfiguracoesPage extends StatefulWidget {
  final bool isDark;
  final VoidCallback onThemeChanged;
  final Function(String)? onNomeLojaChanged;
  final VoidCallback? onNavigateToHome;
  final VoidCallback onCorChanged;

  const ConfiguracoesPage({
    super.key,
    required this.isDark,
    required this.onThemeChanged,
    required this.onCorChanged,
    this.onNomeLojaChanged,
    this.onNavigateToHome,
  });

  @override
  State<ConfiguracoesPage> createState() => _ConfiguracoesPageState();
}

class _ConfiguracoesPageState extends State<ConfiguracoesPage> {
  // Informações da Loja
  String _nomeLoja = "Mini Mercado";
  String _moeda = "Kz";
  String _idioma = "PT";
  bool _mostrarRecibo = true;
  bool _ivaAtivo = false;
  double _percentagemIVA = 14;
  
  // Perfil - 🔥 AGORA USA SÓ UMA VARIÁVEL
  String _nomeUsuarioLogado = "Carregando...";
  String? _fotoPath;

  // Aparencia 
  String _corDestaque = "blue";
  
  // Preferências
  bool _somAtivo = false;
  double _volume = 0.8;
  bool _somVenda = true;
  
  // Categorias
  List<String> _categorias = [];
  
  // Admin
  String _planoAtual = "basic";

  // Cores customizadas
  Color get _primaryColor {
    switch (_corDestaque) {
      case "purple": return Colors.purple;
      case "green": return Colors.green;
      case "yellow": return Colors.amber;
      case "red": return Colors.red;
      default: return Colors.blue;
    }
  }

  @override
  void initState() {
    super.initState();
    _carregarTodasConfiguracoes();
    _carregarNomeUsuario();
    
    // 🔥 FORÇA O SOM DESATIVADO NO AUDIO SERVICE
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AudioService.setSomAtivo(false);
    });
  }

  // 🔥 MÉTODO PARA CARREGAR NOME DO USUÁRIO DO AuthService
  Future<void> _carregarNomeUsuario() async {
    try {
      final authService = AuthService();
      final nome = await authService.getNomeUsuarioAtual();
      
      if (mounted) {
        setState(() {
          _nomeUsuarioLogado = nome;
        });
      }
    } catch (e) {
      print("Erro ao carregar nome do usuário: $e");
      if (mounted) {
        setState(() {
          _nomeUsuarioLogado = "Admin";
        });
      }
    }
  }

  Future<void> _carregarTodasConfiguracoes() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _mostrarRecibo = prefs.getBool('mostrar_recibo') ?? true;
      _nomeLoja = prefs.getString('nome_loja') ?? "Mini Mercado";
      _moeda = prefs.getString('moeda') ?? "Kz";
      _idioma = prefs.getString('idioma') ?? "PT";
      _fotoPath = prefs.getString('foto_usuario');
      _somAtivo = prefs.getBool('som_ativo') ?? false;
      _volume = prefs.getDouble('volume') ?? 0.8;
      _somVenda = prefs.getBool('som_venda') ?? true;
      _corDestaque = prefs.getString('cor_destaque') ?? "blue";
      _ivaAtivo = prefs.getBool('iva_ativo') ?? false;
      _percentagemIVA = prefs.getDouble('percentagem_iva') ?? 14;
    });
    
    // Carregar categorias
    final categoriasSalvas = prefs.getStringList('categorias');
    if (categoriasSalvas != null) {
      _categorias = categoriasSalvas;
    } else {
      _categorias = [
        "Bebidas", "Congelados", "Enlatados", "Frutas", "Grãos",
        "Higiene", "Limpeza", "Laticínios", "Padaria", "Snacks", "Outros"
      ];
    }
    
    final plano = await AdminService.getPlano();
    setState(() {
      _planoAtual = plano == PlanoTipo.basic ? "Basic" : "Premium";
    });
  }

  Future<void> _confirmarLogout() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final confirm = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (context) => TweenAnimationBuilder(
        duration: const Duration(milliseconds: 300),
        tween: Tween<double>(begin: 0.8, end: 1),
        builder: (context, scale, child) {
          return Transform.scale(
            scale: scale,
            child: AlertDialog(
              backgroundColor: isDark ? const Color(0xFF1A1D23) : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.logout_rounded, color: Colors.red, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    "Sair da Conta",
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              content: Text(
                "Tem certeza que deseja sair? Você precisará fazer login novamente para acessar o sistema.",
                style: TextStyle(
                  color: isDark ? Colors.grey : Colors.black54,
                  fontSize: 13,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(
                    "Cancelar",
                    style: TextStyle(color: isDark ? const Color(0xFF00C3FF) : Colors.blue),
                  ),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text("Sair", style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          );
        },
      ),
    );
    
    if (confirm == true) {
      final authService = AuthService();
      await authService.logout();
      
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      }
    }
  }

  Future<void> _escolherFoto(ImageSource source) async {
    final picker = ImagePicker();
    final imagem = await picker.pickImage(source: source);
    if (imagem != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('foto_usuario', imagem.path);
      setState(() => _fotoPath = imagem.path);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Foto atualizada!"), backgroundColor: Colors.green),
        );
      }
    }
  }

  Future<void> _atualizarSom(bool valor) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('som_ativo', valor);
    setState(() {
      _somAtivo = valor;
    });
    AudioService.setSomAtivo(valor);
  }

  Future<void> _atualizarVolume(double valor) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('volume', valor);
    setState(() {
      _volume = valor;
    });
    AudioService.setVolume(valor);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmall = size.width < 600;
    final isTablet = size.width >= 600 && size.width < 1200;
    final isDark = widget.isDark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F1115) : const Color(0xFFF5F7FA),
      appBar: AppBar(
        toolbarHeight: 75,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: false,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: isDark ? Colors.white : Colors.black,
          ),
          onPressed: () {
            if (widget.onNavigateToHome != null) {
              widget.onNavigateToHome!();
            } else {
              Navigator.pop(context);
            }
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Configurações",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            Text(
              "Personalize seu sistema",
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: isSmall ? 16 : (isTablet ? 32 : 40)),
        children: [
          const SizedBox(height: 16),
          _buildProfileHeader(isSmall, isDark),
          const SizedBox(height: 24),
          _buildMenuItem(
            icon: Icons.store,
            title: "Informações da Loja",
            subtitle: "Nome, moeda, Impostos",
            onTap: () => _showLojaModal(),
            isDark: isDark,
          ),
          _buildMenuItem(
            icon: Icons.volume_up,
            title: "Configurações de Som",
            subtitle: "Ativar sons, volume, testar",
            onTap: () => _showSomModal(),
            isDark: isDark,
          ),
          _buildMenuItem(
            icon: Icons.palette,
            title: "Aparência",
            subtitle: "Tema, cor de destaque",
            onTap: () => _showAparienciaModal(),
            isDark: isDark,
          ),
          _buildMenuItem(
            icon: Icons.shopping_cart,
            title: "Configurações de Vendas",
            subtitle: "Imprimir recibo, som de venda",
            onTap: () => _showVendasModal(),
            isDark: isDark,
          ),
          _buildMenuItem(
            icon: Icons.category,
            title: "Categorias",
            subtitle: "Gerenciar categorias de produtos",
            onTap: () => _showCategoriasModal(),
            isDark: isDark,
          ),
          _buildMenuItem(
            icon: Icons.logout,
            title: "Sair da Conta",
            subtitle: "Terminar sessão atual",
            onTap: () => _confirmarLogout(),
            isDark: isDark,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(bool isSmall, bool isDark) {
    return Container(
      padding: EdgeInsets.all(isSmall ? 18 : 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_primaryColor, _primaryColor.withBlue(150)],
        ),
        boxShadow: [
          BoxShadow(
            color: _primaryColor.withOpacity(0.35),
            blurRadius: 35,
            spreadRadius: 2,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                width: isSmall ? 72 : 82,
                height: isSmall ? 72 : 82,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  gradient: LinearGradient(
                    colors: [Colors.white.withOpacity(0.4), Colors.white.withOpacity(0.1)],
                  ),
                ),
                child: ClipOval(
                  child: (_fotoPath != null && _fotoPath!.isNotEmpty)
                      ? kIsWeb
                          ? Image.network(_fotoPath!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Icon(Icons.person, size: 38, color: Colors.white))
                          : Image.file(File(_fotoPath!), fit: BoxFit.cover, errorBuilder: (_, __, ___) => Icon(Icons.person, size: 38, color: Colors.white))
                      : Icon(Icons.person, size: 38, color: Colors.white),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      showDragHandle: true,
                      backgroundColor: isDark ? const Color(0xFF161B22) : Colors.white,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
                      ),
                      builder: (context) => Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text("Foto de Perfil", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 20),
                            ListTile(
                              leading: Icon(Icons.photo_library, color: _primaryColor),
                              title: const Text("Escolher da galeria"),
                              onTap: () {
                                Navigator.pop(context);
                                _escolherFoto(ImageSource.gallery);
                              },
                            ),
                            ListTile(
                              leading: Icon(Icons.camera_alt, color: _primaryColor),
                              title: const Text("Tirar foto"),
                              onTap: () {
                                Navigator.pop(context);
                                _escolherFoto(ImageSource.camera);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10)],
                    ),
                    child: Icon(Icons.camera_alt, size: 18, color: _primaryColor),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _nomeUsuarioLogado,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white, fontSize: isSmall ? 20 : 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _planoAtual == "Premium" ? Colors.amber : Colors.green.shade600,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: (_planoAtual == "Premium" ? Colors.amber : Colors.green).withOpacity(0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _planoAtual == "Premium" 
                            ? Icons.workspace_premium_rounded 
                            : Icons.verified_rounded,
                        size: 15,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        _planoAtual == "Premium" ? "PREMIUM" : "BASIC",
                        style: const TextStyle(
                          color: Colors.white,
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
          // 🔥 BOTÃO DE EDITAR NOME - CORRIGIDO
          Container(
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.12), borderRadius: BorderRadius.circular(16)),
            child: IconButton(
              icon: const Icon(Icons.edit_rounded, color: Colors.white),
              onPressed: () => _editarNomeUsuario(),
            ),
          ),
        ],
      ),
    );
  }

  // 🔥 NOVO MÉTODO SEPARADO PARA EDITAR NOME DO USUÁRIO
  Future<void> _editarNomeUsuario() async {
    final controller = TextEditingController(text: _nomeUsuarioLogado);
    
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Alterar Nome de Utilizador"),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: "Digite o novo nome",
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.person),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false), 
            child: const Text("Cancelar")
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              elevation: 0, 
              backgroundColor: _primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)
              )
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Salvar", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    
    if (result == true) {
      final novoNome = controller.text.trim();
      
      if (novoNome.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Nome não pode estar vazio!"),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      
      // 🔥 USA O AUTH SERVICE PARA ATUALIZAR
      final authService = AuthService();
      final sucesso = await authService.atualizarNomeUsuario(novoNome);
      
      if (sucesso) {
        // Recarrega o nome atualizado
        await _carregarNomeUsuario();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Nome alterado para $novoNome!"),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Erro ao alterar nome!"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          splashColor: _primaryColor.withOpacity(0.08),
          highlightColor: Colors.transparent,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF161B22) : Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: isDark ? Colors.white.withOpacity(0.03) : Colors.black.withOpacity(0.03)),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.25 : 0.06), blurRadius: 24, spreadRadius: 1, offset: const Offset(0, 10))],
            ),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [_primaryColor, _primaryColor.withBlue(150)],
                    ),
                    boxShadow: [BoxShadow(color: _primaryColor.withOpacity(0.35), blurRadius: 18, offset: const Offset(0, 8))],
                  ),
                  child: Icon(icon, color: Colors.white, size: 26),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black87)),
                      const SizedBox(height: 6),
                      Text(subtitle, style: TextStyle(fontSize: 13, height: 1.35, color: isDark ? Colors.grey[400] : Colors.grey[600])),
                    ],
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withOpacity(0.04) : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: isDark ? Colors.white70 : Colors.black54),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCategoriasModal() {
    List<String> categoriasTemp = List.from(_categorias);
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            padding: const EdgeInsets.all(20),
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Gerenciar Categorias", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text("Categorias dos produtos", style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 16),
                
                if (_planoAtual == "Premium")
                  ElevatedButton.icon(
                    onPressed: () {
                      final controller = TextEditingController();
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text("Nova Categoria"),
                          content: TextField(
                            controller: controller,
                            autofocus: true,
                            decoration: const InputDecoration(hintText: "Nome da categoria", border: OutlineInputBorder()),
                          ),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
                            ElevatedButton(
                              onPressed: () {
                                if (controller.text.isNotEmpty) {
                                  categoriasTemp.add(controller.text);
                                  setModalState(() {});
                                  _salvarCategoriasLista(categoriasTemp);
                                  setState(() => _categorias = List.from(categoriasTemp));
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text("Categoria ${controller.text} adicionada!"), backgroundColor: Colors.green),
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(backgroundColor: _primaryColor),
                              child: const Text("Adicionar"),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text("Nova Categoria"),
                    style: ElevatedButton.styleFrom(backgroundColor: _primaryColor, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 45)),
                  ),
                
                if (_planoAtual != "Premium")
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.lock, color: Colors.grey[600], size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Recurso bloqueado", style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey[700])),
                              Text("Faça upgrade para Premium para gerenciar categorias", style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [_primaryColor, _primaryColor.withBlue(150)]),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text("UPGRADE", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                
                const SizedBox(height: 16),
                
                Expanded(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: categoriasTemp.length,
                    itemBuilder: (context, index) {
                      final isPremium = _planoAtual == "Premium";
                      return Opacity(
                        opacity: isPremium ? 1.0 : 0.6,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: widget.isDark ? const Color(0xFF1A1D23) : Colors.grey[50],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: Icon(Icons.category, color: isPremium ? _primaryColor : Colors.grey),
                            title: Text(categoriasTemp[index], style: TextStyle(color: isPremium ? null : Colors.grey[600])),
                            trailing: isPremium
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: Icon(Icons.edit, size: 18, color: _primaryColor),
                                        onPressed: () {
                                          final controller = TextEditingController(text: categoriasTemp[index]);
                                          showDialog(
                                            context: context,
                                            builder: (context) => AlertDialog(
                                              title: const Text("Editar Categoria"),
                                              content: TextField(
                                                controller: controller,
                                                autofocus: true,
                                                decoration: const InputDecoration(hintText: "Novo nome", border: OutlineInputBorder()),
                                              ),
                                              actions: [
                                                TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
                                                ElevatedButton(
                                                  onPressed: () {
                                                    if (controller.text.isNotEmpty) {
                                                      setState(() => categoriasTemp[index] = controller.text);
                                                      setModalState(() {});
                                                      _salvarCategoriasLista(categoriasTemp);
                                                      setState(() => _categorias = List.from(categoriasTemp));
                                                      Navigator.pop(context);
                                                      ScaffoldMessenger.of(context).showSnackBar(
                                                        SnackBar(content: Text("Categoria alterada para ${controller.text}!"), backgroundColor: Colors.green),
                                                      );
                                                    }
                                                  },
                                                  style: ElevatedButton.styleFrom(backgroundColor: _primaryColor),
                                                  child: const Text("Salvar"),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                                        onPressed: () {
                                          showDialog(
                                            context: context,
                                            builder: (context) => AlertDialog(
                                              title: const Text("Remover Categoria"),
                                              content: Text("Remover \"${categoriasTemp[index]}\"?"),
                                              actions: [
                                                TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
                                                ElevatedButton(
                                                  onPressed: () {
                                                    categoriasTemp.removeAt(index);
                                                    setModalState(() {});
                                                    _salvarCategoriasLista(categoriasTemp);
                                                    setState(() => _categorias = List.from(categoriasTemp));
                                                    Navigator.pop(context);
                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                      const SnackBar(content: Text("Categoria removida!"), backgroundColor: Colors.red),
                                                    );
                                                  },
                                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                                  child: const Text("Remover", style: TextStyle(color: Colors.white)),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  )
                                : const Icon(Icons.lock, size: 16, color: Colors.grey),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[300], minimumSize: const Size(double.infinity, 45)),
                  child: const Text("Fechar"),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _salvarCategoriasLista(List<String> categorias) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('categorias', categorias);
  }

  void _showAparienciaModal() async {
    bool temaTemp = widget.isDark;
    final prefs = await SharedPreferences.getInstance();
    String corTemp = prefs.getString('cor_destaque') ?? "blue";
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Aparência", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                const Text("Tema", style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _buildOpcaoTema(titulo: "Claro", icone: Icons.light_mode, ativo: !temaTemp, onTap: () async {
                      temaTemp = false;
                      setModalState(() {});
                      final prefs2 = await SharedPreferences.getInstance();
                      await prefs2.setBool('modo_escuro', false);
                      widget.onThemeChanged();
                    })),
                    const SizedBox(width: 16),
                    Expanded(child: _buildOpcaoTema(titulo: "Escuro", icone: Icons.dark_mode, ativo: temaTemp, onTap: () async {
                      temaTemp = true;
                      setModalState(() {});
                      final prefs2 = await SharedPreferences.getInstance();
                      await prefs2.setBool('modo_escuro', true);
                      widget.onThemeChanged();
                    })),
                  ],
                ),
                const SizedBox(height: 24),
                const Text("Cor de Destaque", style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    _buildOpcaoCor("Azul", Colors.blue, corTemp == "blue", () async {
                      corTemp = "blue";
                      setModalState(() {});
                      final prefs2 = await SharedPreferences.getInstance();
                      await prefs2.setString('cor_destaque', "blue");
                      setState(() => _corDestaque = "blue");
                      widget.onCorChanged();
                    }),
                    _buildOpcaoCor("Roxo", Colors.purple, corTemp == "purple", () async {
                      corTemp = "purple";
                      setModalState(() {});
                      final prefs2 = await SharedPreferences.getInstance();
                      await prefs2.setString('cor_destaque', "purple");
                      setState(() => _corDestaque = "purple");
                      widget.onCorChanged();
                    }),
                    _buildOpcaoCor("Verde", Colors.green, corTemp == "green", () async {
                      corTemp = "green";
                      setModalState(() {});
                      final prefs2 = await SharedPreferences.getInstance();
                      await prefs2.setString('cor_destaque', "green");
                      setState(() => _corDestaque = "green");
                      widget.onCorChanged();
                    }),
                    _buildOpcaoCor("Amarelo", Colors.amber, corTemp == "yellow", () async {
                      corTemp = "yellow";
                      setModalState(() {});
                      final prefs2 = await SharedPreferences.getInstance();
                      await prefs2.setString('cor_destaque', "yellow");
                      setState(() => _corDestaque = "yellow");
                      widget.onCorChanged();
                    }),
                    _buildOpcaoCor("Vermelho", Colors.red, corTemp == "red", () async {
                      corTemp = "red";
                      setModalState(() {});
                      final prefs2 = await SharedPreferences.getInstance();
                      await prefs2.setString('cor_destaque', "red");
                      setState(() => _corDestaque = "red");
                      widget.onCorChanged();
                    }),
                  ],
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(backgroundColor: _primaryColor, minimumSize: const Size(double.infinity, 45)),
                  child: const Text("Fechar", style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOpcaoTema({required String titulo, required IconData icone, required bool ativo, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: ativo ? _primaryColor.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ativo ? _primaryColor : Colors.grey.withOpacity(0.3), width: ativo ? 2 : 1),
        ),
        child: Column(
          children: [
            Icon(icone, size: 32, color: ativo ? _primaryColor : Colors.grey),
            const SizedBox(height: 8),
            Text(titulo, style: TextStyle(color: ativo ? _primaryColor : Colors.grey, fontWeight: ativo ? FontWeight.bold : FontWeight.normal)),
          ],
        ),
      ),
    );
  }

  Widget _buildOpcaoCor(String nome, Color cor, bool ativo, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: cor,
              shape: BoxShape.circle,
              border: ativo ? Border.all(color: Colors.white, width: 3) : null,
              boxShadow: ativo ? [BoxShadow(color: cor.withOpacity(0.5), blurRadius: 8, spreadRadius: 2)] : [],
            ),
            child: ativo ? const Icon(Icons.check, color: Colors.white, size: 28) : null,
          ),
          const SizedBox(height: 4),
          Text(nome, style: TextStyle(fontSize: 11, color: ativo ? cor : Colors.grey, fontWeight: ativo ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }

  void _showSomModal() {
    bool somTemp = _somAtivo;
    double volumeTemp = _volume;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Configurações de Som", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                SwitchListTile(
                  title: const Text("Sons Ativos"),
                  subtitle: const Text("Ativar ou desativar todos os sons"),
                  value: somTemp,
                  activeColor: _primaryColor,
                  onChanged: (value) async {
                    somTemp = value;
                    setModalState(() {});
                    await _atualizarSom(value);
                  },
                ),
                
                // 🔥 VOLUME SÓ APARECE SE O SOM ESTIVER ATIVO
                if (somTemp) ...[
                  ListTile(
                    title: const Text("Volume"),
                    subtitle: Slider(
                      value: volumeTemp,
                      min: 0,
                      max: 1,
                      divisions: 10,
                      activeColor: _primaryColor,
                      onChanged: (value) async {
                        volumeTemp = value;
                        setModalState(() {});
                        await _atualizarVolume(value);
                      },
                    ),
                  ),
                  const Divider(),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text("Testar Sons", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  _buildTestSoundTile("Scanner", () => AudioService.playAlertSound()),
                  _buildTestSoundTile("Caixa", () => AudioService.playCashSound()),
                  _buildTestSoundTile("Carrinho", () => AudioService.playAddSound()),
                  _buildTestSoundTile("Erro", () => AudioService.playErrorSound()),
                  _buildTestSoundTile("Clique", () => AudioService.playClickSound()),
                ] else ...[
                  // 🔥 MENSAGEM QUANDO SOM ESTÁ DESATIVADO
                  Container(
                    margin: const EdgeInsets.only(top: 20),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.volume_off, color: Colors.grey, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            "Ative os sons para testar e ajustar o volume",
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColor, 
                    minimumSize: const Size(double.infinity, 45)
                  ),
                  child: const Text("Fechar", style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTestSoundTile(String nome, VoidCallback onTap) {
    return ListTile(
      title: Text(nome),
      trailing: IconButton(
        icon: Icon(Icons.play_arrow, color: _primaryColor), 
        onPressed: onTap,
      ),
    );
  }

  void _showLojaModal() {
    final nomeController = TextEditingController(text: _nomeLoja);
    String moedaTemp = _moeda;
    String idiomaTemp = _idioma;
    bool ivaTemp = _ivaAtivo;
    double percentagemTemp = _percentagemIVA;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            decoration: BoxDecoration(
              color: widget.isDark ? const Color(0xFF1A1D23) : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            ),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 20,
              right: 20,
              top: 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF00C3FF), Color(0xFF0084FF)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.store, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        "Informações da Loja",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  _buildTextField(
                    controller: nomeController,
                    label: "Nome da Loja",
                    icon: Icons.store_outlined,
                  ),
                  const SizedBox(height: 16),
                  
                  _buildDropdown(
                    value: moedaTemp,
                    label: "Moeda",
                    icon: Icons.attach_money,
                    items: const [
                      DropdownMenuItem(value: "Kz", child: Text("Kz (Kwanza)")),
                      DropdownMenuItem(value: "BRL", child: Text("RS (Real)")),
                      DropdownMenuItem(value: "USD", child: Text("USD (Dólar)")),
                    ],
                    onChanged: (value) async {
                      if (value != null) {
                        moedaTemp = value;
                        setModalState(() {});
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setString('moeda', value);
                        setState(() => _moeda = value);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  _buildDropdown(
                    value: idiomaTemp,
                    label: "Idioma",
                    icon: Icons.language,
                    items: const [
                      DropdownMenuItem(value: "PT", child: Text("Português")),
                      DropdownMenuItem(value: "EN", child: Text("English")),
                    ],
                    onChanged: (value) async {
                      if (value != null) {
                        idiomaTemp = value;
                        setModalState(() {});
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setString('idioma', value);
                        setState(() => _idioma = value);
                      }
                    },
                  ),
                  
                  const Divider(height: 32),
                  
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00C3FF).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.percent, color: Color(0xFF00C3FF), size: 18),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        "Configurações de Impostos",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      "Ativar IVA",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      ivaTemp ? "IVA será aplicado nas vendas" : "Sem IVA nas vendas",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    value: ivaTemp,
                    activeColor: const Color(0xFF00C3FF),
                    onChanged: (value) {
                      ivaTemp = value;
                      setModalState(() {});
                    },
                  ),
                  
                  if (ivaTemp) ...[
                    const SizedBox(height: 16),
                    
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: widget.isDark ? const Color(0xFF0F1115) : const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Percentagem do IVA",
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              if (_planoAtual != "Premium")
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFFFFD54F), Color(0xFFFFB300)],
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    "PREMIUM",
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          
                          if (_planoAtual == "Premium") ...[
                            Row(
                              children: [
                                Expanded(
                                  child: Slider(
                                    value: percentagemTemp,
                                    min: 0,
                                    max: 30,
                                    divisions: 30,
                                    label: "${percentagemTemp.toInt()}%",
                                    activeColor: const Color(0xFF00C3FF),
                                    onChanged: (value) {
                                      percentagemTemp = value;
                                      setModalState(() {});
                                    },
                                  ),
                                ),
                                Container(
                                  width: 60,
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF00C3FF).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    "${percentagemTemp.toInt()}%",
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF00C3FF),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ] else ...[
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: widget.isDark ? const Color(0xFF1A1D23) : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.grey.withOpacity(0.3),
                                ),
                              ),
                              child: Center(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.lock, size: 14, color: Colors.grey),
                                    const SizedBox(width: 8),
                                    Text(
                                      "IVA fixo de 14%",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFD54F).withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text(
                                        "Premium",
                                        style: TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFFFFB300),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  
                  const SizedBox(height: 24),
                  
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setString('nome_loja', nomeController.text);
                        await prefs.setBool('iva_ativo', ivaTemp);
                        
                        if (_planoAtual == "Premium") {
                          await prefs.setDouble('percentagem_iva', percentagemTemp);
                        }
                        
                        setState(() {
                          _nomeLoja = nomeController.text;
                          _ivaAtivo = ivaTemp;
                          if (_planoAtual == "Premium") {
                            _percentagemIVA = percentagemTemp;
                          }
                        });
                        
                        if (widget.onNomeLojaChanged != null) {
                          widget.onNomeLojaChanged!(nomeController.text);
                        }
                        
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Informações salvas!"),
                            backgroundColor: Colors.green,
                            behavior: SnackBarBehavior.floating,
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00C3FF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        "SALVAR",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.white
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      style: TextStyle(color: widget.isDark ? Colors.white : Colors.black),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF00C3FF)),
        border: const OutlineInputBorder(),
      ),
    );
  }
  
  Widget _buildDropdown<T>({
    required T value,
    required String label,
    required IconData icon,
    required List<DropdownMenuItem<T>> items,
    required Function(T?) onChanged,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF00C3FF)),
        border: const OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: widget.isDark ? Colors.white.withOpacity(0.2) : Colors.black.withOpacity(0.2),
          ),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF00C3FF), width: 1.5),
        ),
      ),
      dropdownColor: widget.isDark ? const Color(0xFF1A1D23) : Colors.white,
      style: TextStyle(color: widget.isDark ? Colors.white : Colors.black87),
      items: items,
      onChanged: onChanged,
    );
  }

  void _showVendasModal() {
    bool mostrarReciboTemp = _mostrarRecibo;
    bool somVendaTemp = _somVenda;
    
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Configurações de Vendas", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                SwitchListTile(
                  title: const Text("Som de Venda"),
                  subtitle: const Text("Tocar som de caixa registadora ao confirmar venda"),
                  value: somVendaTemp,
                  activeColor: _primaryColor,
                  onChanged: (value) async {
                    somVendaTemp = value;
                    setModalState(() {});
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setBool('som_venda', value);
                    setState(() => _somVenda = value);
                  },
                ),
                SwitchListTile(
                  title: const Text("Mostrar Recibo"),
                  subtitle: const Text("Exibir recibo após cada venda"),
                  value: mostrarReciboTemp,
                  activeColor: _primaryColor,
                  onChanged: (value) async {
                    mostrarReciboTemp = value;
                    setModalState(() {});
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setBool('mostrar_recibo', value);
                    setState(() => _mostrarRecibo = value);
                  },
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(backgroundColor: _primaryColor, minimumSize: const Size(double.infinity, 45)),
                  child: const Text("Fechar", style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}