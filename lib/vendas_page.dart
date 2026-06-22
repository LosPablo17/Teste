import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';
import 'main.dart';
import 'modal_pagamento.dart';
import 'impressora_service.dart';
import 'package:google_fonts/google_fonts.dart';
import 'audio_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'admin_service.dart';
import 'services/auth_service.dart';

class VendasPage extends StatefulWidget {
  final List<Produto> produtos;
  final Function(VendaFinalizada) onVendaConcluida;
  final Function(String) onTrocarAba;
  final List<ItemCarrinho>? carrinhoExterno;
  final String enderecoLoja;

  const VendasPage({
    super.key,
    required this.produtos,
    required this.onVendaConcluida,
    required this.onTrocarAba,
    this.carrinhoExterno,
    required this.enderecoLoja,
  });

  @override
  State<VendasPage> createState() => _VendasPageState();
}

class _VendasPageState extends State<VendasPage> {
  late List<ItemCarrinho> _carrinho;
  
  // 🔥 ENDEREÇO FIXO DA LOJA
  String get _enderecoLoja => widget.enderecoLoja;
  String _nifLoja = "";
  String _nomeLoja = "";

  // 🔥 NOVAS VARIÁVEIS PARA IVA
  bool _ivaAtivo = false;
  double _percentagemIVA = 14;
  PlanoTipo? _plano;

  // VARIAVEIS EXISTENTES
  bool _somVenda = true;
  String _filtroPesquisa = "";
  String _categoriaSelecionada = "Todos";
  bool _mostrarRecibo = true;

  // Getters com cálculo do IVA
  double get _subtotalCarrinho =>
      _carrinho.fold(0, (sum, item) => sum + item.subtotal);
  
  double get _valorIVA {
    if (!_ivaAtivo) return 0;
    double percentagem = _percentagemIVA;
    if (_plano != PlanoTipo.premium) percentagem = 14;
    return _subtotalCarrinho * (percentagem / 100);
  }
  
  double get _totalCarrinho => _subtotalCarrinho + _valorIVA;

  int get _quantidadeItens =>
      _carrinho.fold(0, (sum, item) => sum + item.quantidade);

  @override
  void initState() {
    super.initState();
    _carrinho = widget.carrinhoExterno ?? [];
    _carregarTodasConfiguracoes();
    _carregarNomeLoja();
    _carregarNif();
  }

  Future<void> _carregarTodasConfiguracoes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final plano = await AdminService.getPlano();
      
      setState(() {
        _plano = plano;
        _somVenda = prefs.getBool('som_venda') ?? true;
        _mostrarRecibo = prefs.getBool('mostrar_recibo') ?? true;
        _ivaAtivo = prefs.getBool('iva_ativo') ?? false;
        
        // Se for Premium, carrega percentagem personalizada
        if (plano == PlanoTipo.premium) {
          _percentagemIVA = prefs.getDouble('percentagem_iva') ?? 14;
        } else {
          _percentagemIVA = 14; // Fixo para Basic
        }
      });
    } catch (e) {
      print("Erro ao carregar configurações: $e");
    }
  }

  Future<void> _carregarNif() async {
    try {
      final authService = AuthService();
      final usuario = await authService.getUsuarioAtual();
      setState(() {
        _nifLoja = usuario?.nif ?? "NIF não informado";
      });
    } catch (e) {
      print("Erro ao carregar NIF: $e");
      setState(() {
        _nifLoja = "NIF não informado";
      });
    }
  }

  Future<void> _carregarNomeLoja() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final nome = prefs.getString('nome_loja') ?? "SmartStock";
      setState(() {
        _nomeLoja = nome;
      });
    } catch (e) {
      print("Erro ao carregar nome da loja: $e");
    }
  }

  Future<List<String>> _getCategorias() async {
    final prefs = await SharedPreferences.getInstance();
    
    if (_plano == PlanoTipo.basic) {
      return [
        "Bebidas", "Congelados", "Enlatados", "Frutas", "Grãos",
        "Higiene", "Limpeza", "Laticínios", "Padaria", "Snacks", "Outros"
      ];
    }
    
    final categoriasSalvas = prefs.getStringList('categorias');
    if (categoriasSalvas != null && categoriasSalvas.isNotEmpty) {
      return categoriasSalvas;
    }
    return [
      "Bebidas", "Congelados", "Enlatados", "Frutas", "Grãos",
      "Higiene", "Limpeza", "Laticínios", "Padaria", "Snacks", "Outros"
    ];
  }

  void adicionarProdutoDoScanner(Produto produto) {
    _adicionar(produto);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("✅ ${produto.nome} adicionado ao carrinho"), duration: Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmall = size.width < 600;
    final isMedium = size.width >= 600 && size.width < 900;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(isSmall),
            _buildCategorias(isSmall),
            _buildGridProdutos(isSmall, isMedium),
            _carrinho.isNotEmpty 
                ? _buildCarrinho(isSmall) 
                : _buildCarrinhoVazio(isSmall),
          ],
        ),
      ),
    );
  }

  final Color azulApp = const Color(0xFF00C3FF);
  bool _isHovering = false;

  Widget _buildHeader(bool isSmall) {
    return Padding(
      padding: EdgeInsets.fromLTRB(isSmall ? 12 : 16, isSmall ? 12 : 20, isSmall ? 12 : 16, isSmall ? 8 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(isSmall ? 6 : 8),
                    decoration: BoxDecoration(
                      color: azulApp.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(isSmall ? 8 : 10),
                    ),
                    child: Icon(Icons.shopping_cart_outlined,
                      color: azulApp,
                      size: isSmall ? 20 : 28),
                  ),
                  SizedBox(width: isSmall ? 10 : 15),
                  Text(
                    "Frente de Caixa",
                    style: TextStyle(
                      fontSize: isSmall ? 18 : 25, 
                      fontWeight: FontWeight.bold
                    ),
                  ),
                ],
              ),
              Material(
                color: Colors.transparent,
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [azulApp, azulApp.withOpacity(0.7)],
                    ),
                    borderRadius: BorderRadius.circular(isSmall ? 8 : 10),
                    boxShadow: [
                      BoxShadow(
                        color: azulApp.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: InkWell(
                    onTap: () => widget.onTrocarAba("Produtos"),
                    borderRadius: BorderRadius.circular(isSmall ? 8 : 10),
                    splashColor: Colors.white24,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: isSmall ? 10 : 20, vertical: isSmall ? 8 : 12),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add_circle_outline, color: Colors.white, size: isSmall ? 16 : 20),
                          SizedBox(width: isSmall ? 4 : 8),
                          Text(
                            isSmall ? "NOVO PRODUTO" : "NOVO PRODUTO",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: isSmall ? 11 : 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: isSmall ? 4 : 8),
          Text(
            "Selecione os produtos para o carrinho",
            style: TextStyle(color: Colors.grey, fontSize: isSmall ? 10 : 12),
          ),
          SizedBox(height: isSmall ? 12 : 16),
          
          Row(
            children: [
              Expanded(
                child: Focus(
                  onFocusChange: (focused) {
                    setState(() => _isHovering = focused);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: isSmall ? 42 : 50,
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(isSmall ? 10 : 14),
                      border: Border.all(
                        color: _isHovering ? azulApp : Colors.grey.shade400,
                        width: _isHovering ? 1.8 : 1.1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _isHovering ? azulApp.withOpacity(0.12) : Colors.black.withOpacity(0.04),
                          blurRadius: _isHovering ? 12 : 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: TextField(
                      textAlignVertical: TextAlignVertical.center,
                      style: TextStyle(fontSize: isSmall ? 13 : 15, height: 1.0),
                      onChanged: (v) => setState(() => _filtroPesquisa = v),
                      decoration: InputDecoration(
                        hintText: "Pesquisar produto...",
                        hintStyle: TextStyle(color: Colors.grey, fontSize: isSmall ? 12 : 14, height: 1.0),
                        prefixIcon: Icon(Icons.search, color: azulApp, size: isSmall ? 18 : 21),
                        border: InputBorder.none,
                        isCollapsed: true,
                        contentPadding: EdgeInsets.symmetric(vertical: isSmall ? 13 : 15),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: isSmall ? 6 : 10),
              Container(
                height: isSmall ? 42 : 50,
                width: isSmall ? 42 : 50,
                decoration: BoxDecoration(
                  color: azulApp,
                  borderRadius: BorderRadius.circular(isSmall ? 10 : 14),
                  boxShadow: [
                    BoxShadow(
                      color: azulApp.withOpacity(0.20),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: IconButton(
                  padding: EdgeInsets.zero,
                  icon: Icon(Icons.qr_code_scanner, color: Colors.white, size: isSmall ? 22 : 24),
                  onPressed: () async {
                    final status = await Permission.camera.request();
                    if (!status.isGranted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Permissão de câmera necessária")),
                      );
                      return;
                    }
                    final codigo = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const _CameraScannerPage()),
                    );
                    if (codigo != null && codigo is String) {
                      final codigoLimpo = codigo.replaceAll(RegExp(r'[^0-9]'), '');
                      Produto? encontrado;
                      for (var p in widget.produtos) {
                        if (p.codigoPrincipal == codigoLimpo || p.codigos.contains(codigoLimpo)) {
                          encontrado = p;
                          break;
                        }
                      }
                      if (encontrado != null) {
                        adicionarProdutoDoScanner(encontrado);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Produto não encontrado: $codigoLimpo")),
                        );
                      }
                    }
                  },
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
  
  Widget _buildCategorias(bool isSmall) {
    return FutureBuilder<List<String>>(
      future: _getCategorias(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }
        
        final categorias = ["Todos", ...snapshot.data!];
        
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: isSmall ? 8 : 10, vertical: isSmall ? 4 : 5),
          child: SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.center,
              runAlignment: WrapAlignment.center,
              spacing: isSmall ? 4 : 6,
              runSpacing: isSmall ? 4 : 6,
              children: categorias.map((cat) {
                final bool ativo = cat == _categoriaSelecionada;
                bool isHovered = false;
                return StatefulBuilder(
                  builder: (context, setItemState) {
                    return MouseRegion(
                      cursor: SystemMouseCursors.click,
                      onEnter: (_) => setItemState(() => isHovered = true),
                      onExit: (_) => setItemState(() => isHovered = false),
                      child: GestureDetector(
                        onTap: () => setState(() => _categoriaSelecionada = cat),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: EdgeInsets.symmetric(horizontal: isSmall ? 6 : 8, vertical: isSmall ? 3 : 4),
                          decoration: BoxDecoration(
                            color: ativo ? azulApp : (isHovered ? Theme.of(context).hoverColor : Theme.of(context).cardColor),
                            borderRadius: BorderRadius.circular(isSmall ? 16 : 20),
                            border: Border.all(color: ativo ? azulApp : Theme.of(context).dividerColor),
                          ),
                          child: Text(
                            cat,
                            style: TextStyle(
                              color: ativo ? Colors.white : Theme.of(context).textTheme.bodyMedium!.color,
                              fontWeight: ativo ? FontWeight.bold : FontWeight.w500,
                              fontSize: isSmall ? 9 : 11,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGridProdutos(bool isSmall, bool isMedium) {
    final lista = widget.produtos.where((p) {
      return p.nome.toLowerCase().contains(_filtroPesquisa.toLowerCase()) &&
          (_categoriaSelecionada == "Todos" || p.categoria == _categoriaSelecionada);
    }).toList();

    if (lista.isEmpty) {
      return SizedBox(
        height: isSmall ? 250 : 300,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off, size: isSmall ? 50 : 70, color: Theme.of(context).textTheme.bodyMedium!.color!.withOpacity(0.7)),
              SizedBox(height: isSmall ? 12 : 16),
              Text(
                "Nenhum produto encontrado",
                style: TextStyle(fontSize: isSmall ? 14 : 18, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge!.color),
              ),
              SizedBox(height: isSmall ? 4 : 6),
              Text(
                _filtroPesquisa.isNotEmpty ? "Resultado para \"$_filtroPesquisa\"" : "Categoria: $_categoriaSelecionada",
                style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color!.withOpacity(0.9), fontSize: isSmall ? 11 : 14),
              ),
              SizedBox(height: isSmall ? 6 : 10),
              Text(
                "Tente outro nome ou categoria",
                style: TextStyle(color: Theme.of(context).textTheme.bodySmall!.color!.withOpacity(0.8), fontSize: isSmall ? 10 : 12),
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount;
        if (isSmall) {
          crossAxisCount = 2;
        } else if (isMedium) {
          crossAxisCount = 3;
        } else {
          crossAxisCount = (constraints.maxWidth / 220).floor();
          if (crossAxisCount < 2) crossAxisCount = 2;
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: isSmall ? 12 : 16, vertical: isSmall ? 8 : 10),
          itemCount: lista.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: isSmall ? 0.65 : 0.7,
            crossAxisSpacing: isSmall ? 8 : 12,
            mainAxisSpacing: isSmall ? 8 : 12,
          ),
          itemBuilder: (_, i) => _cardProduto(lista[i], isSmall),
        );
      },
    );
  }

  Widget _cardProduto(Produto p, bool isSmall) {
    final itemNoCarrinho = _carrinho
        .where((e) => e.produto.id == p.id)
        .cast<ItemCarrinho?>()
        .firstOrNull;

    final int qtdNoCarrinho = itemNoCarrinho?.quantidade ?? 0;
    final bool podeAdicionarMais = p.estoqueAtual > qtdNoCarrinho;

    return MouseRegion(
      cursor: podeAdicionarMais ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(isSmall ? 12 : 18),
          border: Border.all(
            color: !podeAdicionarMais ? Colors.red.withOpacity(0.4) : (qtdNoCarrinho > 0 ? azulApp : Colors.grey.shade600),
            width: qtdNoCarrinho > 0 ? 2 : 1,
          ),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Opacity(
          opacity: podeAdicionarMais ? 1.0 : 0.5,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(isSmall ? 12 : 18),
            child: InkWell(
              onTap: podeAdicionarMais ? () => _adicionar(p) : null,
              splashColor: azulApp.withOpacity(0.1),
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: isSmall ? 3 : 4,
                        child: Container(
                          width: double.infinity,
                          color: const Color(0xFFF3F4F6),
                          child: Center(
                            child: Icon(Icons.inventory_2_outlined, size: isSmall ? 30 : 38, color: const Color(0xFFBDBDBD)),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(isSmall ? 8 : 12, isSmall ? 6 : 10, isSmall ? 8 : 12, isSmall ? 4 : 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.nome,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: isSmall ? 13 : 18, color: Theme.of(context).textTheme.bodyLarge?.color),
                            ),
                            SizedBox(height: isSmall ? 1 : 2),
                            Text(p.categoria, style: TextStyle(fontSize: isSmall ? 9 : 13, color: azulApp)),
                            SizedBox(height: isSmall ? 4 : 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  formatarKz(p.precoVenda),
                                  style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: isSmall ? 14 : 18),
                                ),
                                Container(
                                  height: isSmall ? 26 : 32,
                                  width: isSmall ? 26 : 32,
                                  decoration: BoxDecoration(
                                    color: podeAdicionarMais ? azulApp : Colors.grey[400],
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(podeAdicionarMais ? Icons.add : Icons.block, color: Colors.white, size: isSmall ? 14 : 18),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(isSmall ? 8 : 12, 0, isSmall ? 8 : 12, isSmall ? 6 : 10),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: isSmall ? 6 : 10, vertical: isSmall ? 2 : 4),
                          decoration: BoxDecoration(
                            color: podeAdicionarMais ? const Color(0xFFF9FAFB) : Colors.red[50],
                            borderRadius: BorderRadius.circular(isSmall ? 12 : 20),
                            border: Border.all(color: podeAdicionarMais ? Colors.grey.shade300 : Colors.red[100]!, width: 1.5),
                          ),
                          child: Text(
                            p.estoqueAtual > 0 ? (podeAdicionarMais ? "${p.estoqueAtual} un." : "Limite") : "Sem stock",
                            style: TextStyle(fontSize: isSmall ? 8 : 10, color: podeAdicionarMais ? Colors.black87 : Colors.red[700], fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (qtdNoCarrinho > 0)
                    Positioned(
                      top: isSmall ? 4 : 8,
                      right: isSmall ? 4 : 8,
                      child: Container(
                        constraints: BoxConstraints(minWidth: isSmall ? 28 : 36, minHeight: isSmall ? 28 : 36),
                        padding: EdgeInsets.symmetric(horizontal: isSmall ? 8 : 12, vertical: isSmall ? 4 : 6),
                        decoration: BoxDecoration(color: azulApp, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                        child: Center(child: Text("$qtdNoCarrinho", style: TextStyle(color: Colors.white, fontSize: isSmall ? 18 : 20, fontWeight: FontWeight.bold))),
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

  Widget _buildCarrinho(bool isSmall) {
    return Container(
      padding: EdgeInsets.all(isSmall ? 12 : 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text("Carrinho", style: TextStyle(fontSize: isSmall ? 14 : 16, fontWeight: FontWeight.bold)),
                  SizedBox(width: isSmall ? 4 : 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: isSmall ? 6 : 10, vertical: isSmall ? 2 : 4),
                    decoration: BoxDecoration(color: azulApp.withOpacity(0.1), borderRadius: BorderRadius.circular(isSmall ? 12 : 20)),
                    child: Text("$_quantidadeItens itens", style: TextStyle(fontSize: isSmall ? 10 : 12)),
                  ),
                ],
              ),
              TextButton.icon(
                onPressed: () => setState(() => _carrinho.clear()),
                icon: Icon(Icons.delete_outline, color: Colors.red, size: isSmall ? 16 : 20),
                label: Text(isSmall ? "Limpar" : "Limpar Tudo", style: TextStyle(color: Colors.red, fontSize: isSmall ? 11 : 14)),
              )
            ],
          ),
          SizedBox(height: isSmall ? 6 : 10),
          ..._carrinho.map((item) {
            double preco = item.produto.precoVenda;
            return Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.produto.nome, style: TextStyle(fontWeight: FontWeight.w600, fontSize: isSmall ? 12 : 14), maxLines: 2, overflow: TextOverflow.ellipsis),
                          Text("${formatarKz(preco)}/un.", style: TextStyle(fontSize: isSmall ? 11 : 14, color: Theme.of(context).textTheme.bodySmall!.color)),
                        ],
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark ? const Color.fromARGB(255, 43, 42, 42) : const Color.fromARGB(255, 219, 219, 219),
                        borderRadius: BorderRadius.circular(isSmall ? 12 : 20),
                      ),
                      child: Row(
                        children: [
                          _btnQtd(icon: Icons.remove, onTap: () { setState(() { item.quantidade--; if (item.quantidade <= 0) _carrinho.remove(item); }); }, context: context, isSmall: isSmall),
                          Padding(padding: EdgeInsets.symmetric(horizontal: isSmall ? 4 : 6), child: Text("${item.quantidade}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: isSmall ? 12 : 14, color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black87))),
                          _btnQtd(icon: Icons.add, onTap: item.quantidade < item.produto.estoqueAtual ? () => setState(() => item.quantidade++) : null, context: context, isSmall: isSmall),
                        ],
                      ),
                    ),
                    SizedBox(width: isSmall ? 4 : 8),
                    Container(
                      decoration: BoxDecoration(color: Colors.red.withOpacity(0.01), shape: BoxShape.circle),
                      child: IconButton(padding: EdgeInsets.all(isSmall ? 4 : 8), icon: Icon(Icons.delete_outline, size: isSmall ? 16 : 20), color: Colors.red, onPressed: () => setState(() => _carrinho.remove(item))),
                    ),
                    SizedBox(width: isSmall ? 4 : 8),
                    Text(formatarKz(preco * item.quantidade), style: TextStyle(fontWeight: FontWeight.bold, fontSize: isSmall ? 12 : 14)),
                  ],
                ),
                Divider(height: isSmall ? 12 : 20),
              ],
            );
          }),
          SizedBox(height: isSmall ? 6 : 10),
          
          // 🔥 EXIBIÇÃO DO SUBTOTAL, IVA E TOTAL

          
          Container(
            padding: EdgeInsets.all(isSmall ? 8 : 10),
            decoration: BoxDecoration(
              color: azulApp,
              borderRadius: BorderRadius.circular(isSmall ? 8 : 10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Total", style: TextStyle(color: Colors.white70, fontSize: isSmall ? 10 : 12)),
                    SizedBox(height: isSmall ? 2 : 4),
                    Text(formatarKz(_totalCarrinho), style: TextStyle(color: Colors.white, fontSize: isSmall ? 18 : 24, fontWeight: FontWeight.bold)),
                  ],
                ),
                Builder(
                  builder: (contextBotao) {
                    return ElevatedButton.icon(
                      onPressed: () => _abrirModalPagamento(contextBotao),
                      icon: Icon(Icons.check_circle_outline, size: isSmall ? 16 : 20),
                      label: Text(isSmall ? "Finalizar" : "Finalizar", style: TextStyle(fontSize: isSmall ? 12 : 15)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: azulApp,
                        padding: EdgeInsets.symmetric(horizontal: isSmall ? 20 : 26, vertical: isSmall ? 12 : 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(isSmall ? 10 : 15)),
                      ),
                    );
                  },
                )
              ],
            ),
          )
        ],
      ),
    );
  }


  Widget _buildCarrinhoVazio(bool isSmall) {
    return Container(
      margin: EdgeInsets.all(isSmall ? 12 : 16),
      padding: EdgeInsets.all(isSmall ? 16 : 20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(isSmall ? 16 : 20),
        border: Border.all(color: Colors.grey.withOpacity(0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text("Carrinho", style: TextStyle(fontSize: isSmall ? 16 : 18, fontWeight: FontWeight.bold)),
          ),
          SizedBox(height: isSmall ? 16 : 20),
          Icon(Icons.shopping_cart_outlined, size: isSmall ? 50 : 60, color: Colors.green.withOpacity(0.9)),
          SizedBox(height: isSmall ? 12 : 16),
          Text("Carrinho vazio", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w600, fontSize: isSmall ? 14 : 16)),
          SizedBox(height: isSmall ? 2 : 4),
          Text("Clique num produto para adicionar", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: isSmall ? 11 : 13)),
        ],
      ),
    );
  }

  Widget _btnQtd({required IconData icon, VoidCallback? onTap, required BuildContext context, required bool isSmall}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: EdgeInsets.all(isSmall ? 4 : 6),
        child: Icon(icon, size: isSmall ? 16 : 18, color: onTap == null ? Colors.grey.withOpacity(0.3) : azulApp),
      ),
    );
  }

  void _adicionar(Produto p) {
    final indexNoCarrinho = _carrinho.indexWhere((e) => e.produto.id == p.id);
    int qtdNoCarrinho = indexNoCarrinho != -1 ? _carrinho[indexNoCarrinho].quantidade : 0;

    if (qtdNoCarrinho >= p.estoqueAtual) {
      AudioService.playErrorSound();
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Limite de stock atingido para ${p.nome}!"), backgroundColor: Colors.orange, duration: const Duration(milliseconds: 800)),
      );
      return;
    }

    setState(() {
      if (indexNoCarrinho != -1) {
        _carrinho[indexNoCarrinho].quantidade++;
      } else {
        _carrinho.add(ItemCarrinho(produto: p, quantidade: 1));
      }
    });
    AudioService.playAddSound();
  }

  void _abrirModalPagamento(BuildContext ctx) {
    showDialog(
      context: ctx,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return ModalPagamento(
          total: _totalCarrinho,
          itensCarrinho: _carrinho,
          onConfirmar: (String metodo, double valorFinal) async {
            if (_somVenda) {
              AudioService.playCashSound();
            }
            
            // 🔥 ATUALIZAR ESTOQUE COM DETALHES DO IVA
            for (var item in _carrinho) {
              setState(() {
                item.produto.estoqueAtual -= item.quantidade;
              });
            }

            final novaVenda = VendaFinalizada(
              id: "VEN-${DateTime.now().millisecondsSinceEpoch}",
              itens: List.from(_carrinho),
              total: valorFinal,
              metodoPagamento: metodo,
              data: DateTime.now(),
              subtotal: _subtotalCarrinho,  // Adicionar no model
              valorIVA: _valorIVA,          // Adicionar no model
              percentagemIVA: _ivaAtivo ? (_plano == PlanoTipo.premium ? _percentagemIVA : 14) : 0,
            );

            widget.onVendaConcluida(novaVenda);

            setState(() {
              _carrinho.clear();
            });

            Navigator.pop(context);
            if (_mostrarRecibo) {
              _mostrarReciboFinal(context, novaVenda);
            }
          },
        );
      },
    );
  }

  // 🔥 RECIBO COM EXIBIÇÃO DO IVA
  void _mostrarReciboFinal(BuildContext context, VendaFinalizada venda) {
    final size = MediaQuery.of(context).size;
    final isSmall = size.width < 600;
    final isMedium = size.width >= 600 && size.width < 900;
    
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0F1115) : const Color(0xFFF5F5F5);
    final cardColor = isDark ? const Color(0xFF1A1D23) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return TweenAnimationBuilder<double>(
          duration: const Duration(milliseconds: 250),
          tween: Tween(begin: 0.9, end: 1),
          builder: (context, value, child) {
            return Transform.scale(
              scale: value,
              child: Opacity(
                opacity: value,
                child: Container(
                  padding: EdgeInsets.all(isSmall ? 12 : 16),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  child: SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Recibo da Venda",
                              style: TextStyle(fontSize: isSmall ? 16 : (isMedium ? 17 : 18), fontWeight: FontWeight.bold, color: textColor),
                            ),
                            IconButton(onPressed: () => Navigator.pop(ctx), icon: Icon(Icons.close, color: textColor, size: isSmall ? 20 : 24)),
                          ],
                        ),
                        SizedBox(height: isSmall ? 8 : 10),
                        
                        Container(
                          padding: EdgeInsets.symmetric(vertical: isSmall ? 12 : 16, horizontal: isSmall ? 10 : 12),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(isSmall ? 14 : (isMedium ? 16 : 18)),
                            border: Border.all(color: Colors.grey.withOpacity(0.5), width: 2),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 3))],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Center(child: Text(_nomeLoja.toUpperCase(), style: GoogleFonts.poppins(fontSize: isSmall ? 18 : (isMedium ? 20 : 22), fontWeight: FontWeight.bold, color: textColor))),
                              Center(child: Text("Mini Mercado", style: TextStyle(fontSize: isSmall ? 10 : (isMedium ? 11 : 12), color: isDark ? Colors.grey : Colors.black54))),
                              SizedBox(height: isSmall ? 4 : 6),
                              
                              Container(
                                padding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                                decoration: BoxDecoration(color: azulApp.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                                child: Center(child: Text(_enderecoLoja, textAlign: TextAlign.center, style: TextStyle(fontSize: isSmall ? 9 : 10, color: textColor))),
                              ),
                              
                              SizedBox(height: isSmall ? 8 : 10),
                              const LinhaTracejada(),
                              SizedBox(height: isSmall ? 8 : 10),
                              
                              _itemLinhaResponsivo(context, "Data:", "${venda.data.day}/${venda.data.month}/${venda.data.year} ${venda.data.hour}:${venda.data.minute.toString().padLeft(2, '0')}", isSmall, textColor),
                              _itemLinhaResponsivo(context, "Método de Pagamento:", venda.metodoPagamento, isSmall, textColor),
                              if (_nifLoja.isNotEmpty) _itemLinhaResponsivo(context, "NIF:", _nifLoja, isSmall, textColor),
                              SizedBox(height: isSmall ? 8 : 10),
                              const LinhaTracejada(),
                              SizedBox(height: isSmall ? 8 : 10),
                              
                              ...List.generate(venda.itens.length, (index) {
                                final item = venda.itens[index];
                                final isLast = index == venda.itens.length - 1;
                                return Column(
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.symmetric(vertical: isSmall ? 6 : 10),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            flex: 3,
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(item.produto.nome, style: TextStyle(fontSize: isSmall ? 13 : (isMedium ? 15 : 16), fontWeight: FontWeight.bold, color: textColor), maxLines: 2, overflow: TextOverflow.ellipsis),
                                                Text("${item.quantidade} x ${formatarKz(item.produto.precoVenda)}", style: TextStyle(fontSize: isSmall ? 11 : (isMedium ? 13 : 14), color: isDark ? Colors.grey : Colors.black)),
                                              ],
                                            ),
                                          ),
                                          Text(formatarKz(item.quantidade * item.produto.precoVenda), style: TextStyle(fontSize: isSmall ? 14 : (isMedium ? 15 : 16), fontWeight: FontWeight.w900, color: textColor)),
                                        ],
                                      ),
                                    ),
                                    if (!isLast) const LinhaTracejada(),
                                  ],
                                );
                              }),
                              
                              SizedBox(height: isSmall ? 8 : 10),
                              const LinhaTracejada(),
                              SizedBox(height: isSmall ? 10 : 12),
                              
                              // 🔥 EXIBIÇÃO DO SUBTOTAL, IVA E TOTAL NO RECIBO
                              _itemLinhaResponsivo(context, "SUBTOTAL:", formatarKz(venda.subtotal), isSmall, textColor, negrito: true),
                              if (venda.percentagemIVA > 0) ...[
                                _itemLinhaResponsivo(context, "IVA (${venda.percentagemIVA.toInt()}%):", formatarKz(venda.valorIVA), isSmall, textColor, negrito: true),
                              ],
                              //const LinhaTracejada(),
                              _itemLinhaResponsivo(context, "TOTAL:", "${formatarKz(venda.total)} (AOA)", isSmall, azulApp, negrito: true, tamanhoMaior: true),
                              SizedBox(height: isSmall ? 10 : 12),
                              Center(child: Text("Volte sempre!", style: TextStyle(fontSize: isSmall ? 9 : (isMedium ? 10 : 11), color: isDark ? Colors.grey[500] : Colors.black54))),
                            ],
                          ),
                        ),
                        
                        SizedBox(height: isSmall ? 16 : 20),
                        
                        // BOTÃO IMPRIMIR
                        StatefulBuilder(
                          builder: (context, setStateBtn) {
                            final ValueNotifier<bool> loading = ValueNotifier(false);
                            return ValueListenableBuilder<bool>(
                              valueListenable: loading,
                              builder: (context, isLoading, _) {
                                return SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: azulApp,
                                      padding: EdgeInsets.symmetric(vertical: isSmall ? 12 : (isMedium ? 13 : 14)),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(isSmall ? 10 : (isMedium ? 11 : 12))),
                                    ),
                                    icon: isLoading ? SizedBox(width: isSmall ? 16 : (isMedium ? 17 : 18), height: isSmall ? 16 : (isMedium ? 17 : 18), child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Icon(Icons.print, color: Colors.white, size: isSmall ? 18 : (isMedium ? 19 : 20)),
                                    label: Text(isLoading ? "A imprimir..." : "Imprimir", style: TextStyle(color: Colors.white, fontSize: isSmall ? 13 : (isMedium ? 14 : 15))),
                                    onPressed: isLoading ? null : () async {
                                      loading.value = true;
                                      await ImpressoraService.imprimirTalaoCompleto(
                                        venda: venda,
                                        nomeLoja: _nomeLoja,
                                        endereco: _enderecoLoja,
                                        nif: _nifLoja,
                                      );
                                      loading.value = false;
                                    },
                                  ),
                                );
                              },
                            );
                          },
                        ),
                        
                        SizedBox(height: isSmall ? 8 : 10),
                        
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: isSmall ? 12 : (isMedium ? 13 : 14)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(isSmall ? 10 : (isMedium ? 11 : 12))),
                              side: BorderSide(color: azulApp),
                            ),
                            icon: Icon(Icons.close, color: azulApp, size: isSmall ? 18 : (isMedium ? 19 : 20)),
                            label: Text("Fechar", style: TextStyle(color: azulApp, fontSize: isSmall ? 13 : (isMedium ? 14 : 15))),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ========== FUNÇÕES E CLASSES AUXILIARES ==========

Widget _itemLinhaResponsivo(BuildContext context, String titulo, String valor, bool isSmall, dynamic corValor, {bool negrito = false, bool tamanhoMaior = false}) {
  final size = MediaQuery.of(context).size;
  final isMedium = size.width >= 600 && size.width < 900;
  final corFinal = corValor is Color ? corValor : (corValor is String ? Colors.white : Colors.white);
  
  return Padding(
    padding: EdgeInsets.symmetric(vertical: isSmall ? 2 : 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          titulo,
          style: TextStyle(
            fontSize: tamanhoMaior ? (isSmall ? 14 : (isMedium ? 15 : 16)) : (isSmall ? 12 : (isMedium ? 13 : 14)),
            fontWeight: negrito ? FontWeight.bold : FontWeight.w500,
          ),
        ),
        Flexible(
          child: Text(
            valor,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: tamanhoMaior ? (isSmall ? 16 : (isMedium ? 17 : 18)) : (isSmall ? 12 : (isMedium ? 13 : 14)),
              fontWeight: negrito ? FontWeight.bold : FontWeight.w600,
              color: corFinal,
            ),
          ),
        ),
      ],
    ),
  );
}

class LinhaTracejada extends StatelessWidget {
  const LinhaTracejada({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark ? Colors.white38 : Colors.black26;

    return LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashWidth = 5.0;
        const dashSpace = 3.0;
        final dashCount = (boxWidth / (dashWidth + dashSpace)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(dashCount, (_) => Container(width: dashWidth, height: 1, color: color)),
        );
      },
    );
  }
}

class _CameraScannerPage extends StatefulWidget {
  const _CameraScannerPage();

  @override
  State<_CameraScannerPage> createState() => _CameraScannerPageState();
}

class _CameraScannerPageState extends State<_CameraScannerPage> {
  MobileScannerController? _controller;
  bool _scanRealizado = false;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Escanear"),
        centerTitle: true,
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
        actions: [IconButton(icon: const Icon(Icons.flash_on), onPressed: () => _controller?.toggleTorch())],
      ),
      body: _controller == null
          ? const Center(child: CircularProgressIndicator())
          : MobileScanner(
              controller: _controller,
              onDetect: (capture) {
                if (_scanRealizado) return;
                for (final barcode in capture.barcodes) {
                  if (barcode.rawValue != null) {
                    _scanRealizado = true;
                    Navigator.pop(context, barcode.rawValue);
                    return;
                  }
                }
              },
            ),
    );
  }
}