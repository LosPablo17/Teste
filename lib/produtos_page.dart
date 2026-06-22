import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main.dart';
import 'produto_modal.dart';

class ProdutosPage extends StatefulWidget {
  final List<Produto> produtos;
  final bool isDark;
  final Function(Produto) onNovoProduto;
  final Function(Produto) onEditarProduto;
  final Function(Produto) onEliminarProduto;
  final Function(String) onTrocarAba; 

  const ProdutosPage({
    super.key,
    required this.produtos,
    required this.isDark,
    required this.onNovoProduto,
    required this.onEditarProduto,
    required this.onEliminarProduto,
    required this.onTrocarAba, 
  });

  @override
  State<ProdutosPage> createState() => _ProdutosPageState();
}

class _ProdutosPageState extends State<ProdutosPage> {
  String busca = "";
  bool isHoveringSearch = false;
  bool isFocusedSearch = false;
  List<String> _categorias = [];

  @override
  void initState() {
    super.initState();
    _carregarCategorias();
  }

  Future<void> _carregarCategorias() async {
    final prefs = await SharedPreferences.getInstance();
    final categoriasSalvas = prefs.getStringList('categorias');
    if (categoriasSalvas != null && categoriasSalvas.isNotEmpty) {
      setState(() {
        _categorias = categoriasSalvas;
      });
    } else {
      setState(() {
        _categorias = [
          "Bebidas", "Congelados", "Enlatados", "Frutas", "Grãos",
          "Higiene", "Limpeza", "Laticínios", "Padaria", "Snacks", "Outros"
        ];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmall = size.width < 600;
    
    final double fontSizeTitulo = isSmall ? 18 : 28;
    final double fontSizeHeader = isSmall ? 11 : 14;
    final double fontSizeNome = isSmall ? 12 : 15;
    final double fontSizeCategoria = isSmall ? 10 : 12;
    final double paddingGeral = isSmall ? 12 : 20;
    final double espacamento = isSmall ? 8 : 10;
    
    List<Produto> produtosFiltrados = widget.produtos
        .where((p) =>
            p.nome.toLowerCase().contains(busca.toLowerCase()) ||
            p.codigoPrincipal.contains(busca) ||
            p.categoria.toLowerCase().contains(busca.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: widget.isDark ? const Color(0xFF0F1115) : const Color(0xFFF5F5F5),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(paddingGeral),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // CABEÇALHO
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(isSmall ? 6 : 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00C3FF).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(isSmall ? 8 : 10),
                          ),
                          child: Icon(Icons.inventory_2_outlined,
                              color: const Color(0xFF00C3FF),
                              size: isSmall ? 20 : 28),
                        ),
                        SizedBox(width: isSmall ? 10 : 15),
                        Expanded(
                          child: Text(
                            "Produtos",
                            style: TextStyle(
                                fontSize: fontSizeTitulo,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            gradient: const LinearGradient(
                              colors: [Color(0xFF00C3FF), Color(0xFF0084FF)],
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
                            onPressed: () => widget.onTrocarAba("Vendas"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              minimumSize: Size(isSmall ? 60 : 140, isSmall ? 30 : 54),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(isSmall ? 10 : 15),
                              ),
                              padding: EdgeInsets.symmetric(horizontal: isSmall ? 10 : 20),
                            ),
                            icon: Icon(
                              Icons.point_of_sale_rounded,
                              size: isSmall ? 16 : 26,
                              color: const Color.fromARGB(255, 145, 255, 0),
                            ),
                            label: Text(
                              isSmall ? "VENDER" : "VENDER",
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: isSmall ? 11 : 16,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    SizedBox(height: espacamento),
                    
                    Text("${widget.produtos.length} produtos cadastrados",
                        style: TextStyle(color: Colors.grey, fontSize: isSmall ? 12 : 16)),
                    
                    SizedBox(height: isSmall ? 12 : 20),
                    
                    SizedBox(
                      width: double.infinity,
                      height: isSmall ? 40 : 50,
                      child: ElevatedButton.icon(
                        onPressed: () => _abrirModalCadastro(context),
                        icon: Icon(Icons.add, size: isSmall ? 16 : 20),
                        label: Text("Novo Produto", style: TextStyle(fontSize: isSmall ? 13 : 16)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00C3FF),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(isSmall ? 10 : 12),
                          ),
                        ),
                      ),
                    ),
                    
                    SizedBox(height: isSmall ? 12 : 20),
                    
                    // PESQUISA E SCANNER
                    Row(
                      children: [
                        Expanded(
                          child: Focus(
                            onFocusChange: (focused) {
                              setState(() => isFocusedSearch = focused);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              height: isSmall ? 40 : 50,
                              padding: EdgeInsets.symmetric(horizontal: isSmall ? 12 : 15),
                              decoration: BoxDecoration(
                                color: widget.isDark
                                    ? const Color(0xFF1A1D23)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(isSmall ? 10 : 12),
                                border: Border.all(
                                  color: isFocusedSearch
                                      ? const Color(0xFF00C3FF)
                                      : Colors.grey.withOpacity(0.5),
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.search,
                                    color: const Color(0xFF00C3FF),
                                    size: isSmall ? 18 : 22,
                                  ),

                                  const SizedBox(width: 8),

                                  Expanded(
                                    child: TextField(
                                      onChanged: (val) => setState(() => busca = val),

                                      style: TextStyle(
                                        fontSize: isSmall ? 13 : 15,
                                      ),

                                      decoration: InputDecoration(
                                        hintText: "Buscar por nome, código ou categoria...",

                                        hintStyle: TextStyle(
                                          color: Colors.grey,
                                          fontSize: isSmall ? 10 : 14,
                                        ),

                                        border: InputBorder.none,
                                        isDense: true,
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: isSmall ? 8 : 12),
                        Container(
                          height: isSmall ? 40 : 50,
                          width: isSmall ? 40 : 50,
                          decoration: BoxDecoration(
                            color: const Color(0xFF00C3FF),
                            borderRadius: BorderRadius.circular(isSmall ? 10 : 12),
                          ),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: Icon(Icons.qr_code_scanner_rounded,
                                color: Colors.white, size: isSmall ? 20 : 24),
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
                                MaterialPageRoute(builder: (context) => const _CameraScannerPageProdutos()),
                              );

                              if (codigo != null && codigo is String) {
                                final codigoLimpo = codigo.replaceAll(RegExp(r'[^0-9]'), '');
                                
                                Produto? produtoExistente;
                                for (var p in widget.produtos) {
                                  if (p.codigoPrincipal == codigoLimpo || p.codigos.contains(codigoLimpo)) {
                                    produtoExistente = p;
                                    break;
                                  }
                                }
                                
                                if (produtoExistente != null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text("✅ ${produtoExistente.nome} já está cadastrado"), backgroundColor: Colors.green),
                                  );
                                } else {
                                  _perguntarAssociarOuCadastrar(codigoLimpo);
                                }
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    
                    SizedBox(height: isSmall ? 12 : 20),
                    
                    // HEADER DA TABELA
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isSmall ? 10 : 20, 
                        vertical: isSmall ? 8 : 15,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(isSmall ? 10 : 14),
                      ),
                      child: Row(
                        children: [
                          Expanded(flex: 3, child: Text("Produto", style: TextStyle(fontWeight: FontWeight.bold, fontSize: fontSizeHeader))),
                          Expanded(flex: 2, child: Text("Preço", style: TextStyle(fontWeight: FontWeight.bold, fontSize: fontSizeHeader))),
                          Expanded(flex: 1, child: Text("Estoque", style: TextStyle(fontWeight: FontWeight.bold, fontSize: fontSizeHeader), textAlign: TextAlign.center)),
                          SizedBox(width: isSmall ? 70 : 100, child: Text("Ações", style: TextStyle(fontWeight: FontWeight.bold, fontSize: fontSizeHeader), textAlign: TextAlign.center)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            produtosFiltrados.isEmpty 
              ? SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inventory_2_outlined, size: isSmall ? 80 : 100, color: widget.isDark ? Colors.blueGrey : Colors.grey),
                        SizedBox(height: isSmall ? 12 : 16),
                        Text(busca.isEmpty ? "Nenhum produto cadastrado" : "Nenhum resultado para '$busca'",
                          style: TextStyle(fontSize: isSmall ? 16 : 18, fontWeight: FontWeight.bold, color: widget.isDark ? Colors.white : Colors.black87),
                        ),
                        SizedBox(height: isSmall ? 6 : 8),
                        Text(busca.isEmpty ? "Clique em 'Novo Produto' para começar." : "Tente buscar por outro termo.",
                          style: TextStyle(color: Colors.grey[500], fontSize: isSmall ? 12 : 14),
                        ),
                      ],
                    ),
                  ),
                )
              : SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final p = produtosFiltrados[index];
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: paddingGeral, vertical: isSmall ? 4 : 6),
                      child: Container(
                        padding: EdgeInsets.all(isSmall ? 10 : 14),
                        decoration: BoxDecoration(
                          color: widget.isDark ? const Color(0xFF1A1D23) : Colors.white,
                          borderRadius: BorderRadius.circular(isSmall ? 10 : 14),
                          border: Border.all(
                            color: widget.isDark ? Colors.white.withOpacity(0.6) : const Color.fromARGB(255, 85, 85, 85).withOpacity(0.3), 
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(p.nome,
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: fontSizeNome, color: widget.isDark ? Colors.white : Colors.black87),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(height: isSmall ? 2 : 4),
                                  Text(p.categoria,
                                    style: TextStyle(fontSize: fontSizeCategoria, color: const Color(0xFF00C3FF)),
                                  ),
                                  Text(p.codigoPrincipal.isEmpty ? "Sem código" : p.codigoPrincipal,
                                    style: TextStyle(fontSize: isSmall ? 9 : 10, color: Colors.grey, fontWeight: FontWeight.w900),
                                  ),
                                ],
                              ),
                            ),

                            Expanded(
                              flex: 2,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("${formatarKz(p.precoVenda)} Kz",
                                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: isSmall ? 12 : 14, color: Colors.green),
                                  ),
                                  SizedBox(height: isSmall ? 1 : 2),
                                  Text("Custo: ${formatarKz(p.precoCusto)} Kz",
                                    style: TextStyle(fontSize: isSmall ? 8 : 10, color: Colors.grey, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),

                            Expanded(
                              flex: 1,
                              child: Container(
                                alignment: Alignment.center,
                                child: _buildBadgeEstoque(p, isSmall),
                              ),
                            ),

                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.only(right: 0.01),
                                  icon: Icon(Icons.edit_outlined, color: const Color.fromARGB(255, 131, 141, 146), size: isSmall ? 18 : 22),
                                  onPressed: () => _abrirModalEdicao(context, p),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                  icon: Icon(Icons.delete_outline, color: Colors.redAccent, size: isSmall ? 18 : 22),
                                  onPressed: () => _confirmarExclusao(context, p),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  childCount: produtosFiltrados.length,
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _abrirModalCadastroComCodigo(String codigo) {
    showDialog(
      context: context,
      builder: (context) => ProdutoModal(
        produtosExistentes: widget.produtos,
        codigoPreenchido: codigo,
        categorias: _categorias,
        onSalvar: (novo) {
          widget.onNovoProduto(novo);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("${novo.nome} cadastrado"), backgroundColor: Colors.green),
          );
        },
      ),
    );
  }

  Widget _buildBadgeEstoque(Produto p, bool isSmall) {
    Color cor = p.estoqueAtual <= p.estoqueMinimo ? Colors.orange : Colors.blue;
    if (p.estoqueAtual == 0) cor = Colors.red;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: isSmall ? 6 : 10, vertical: isSmall ? 3 : 5),
      decoration: BoxDecoration(
        color: cor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(isSmall ? 8 : 12),
      ),
      child: Text("${p.estoqueAtual} un.",
          style: TextStyle(
            color: cor, 
            fontWeight: FontWeight.bold, 
            fontSize: isSmall ? 10 : 12
          )),
    );
  }

  void _abrirModalCadastro(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => ProdutoModal(
        produtosExistentes: widget.produtos,
        categorias: _categorias,
        onSalvar: widget.onNovoProduto,
      ),
    );
  }

  void _abrirModalEdicao(BuildContext context, Produto p) {
    showDialog(
      context: context,
      builder: (context) => ProdutoModal(
        produtosExistentes: widget.produtos,
        categorias: _categorias,
        onSalvar: widget.onEditarProduto,
        produtoParaEditar: p,
      ),
    );
  }

  void _perguntarAssociarOuCadastrar(String novoCodigo) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSmall = MediaQuery.of(context).size.width < 600;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(isSmall ? 20 : 24)),
        child: Container(
          padding: EdgeInsets.all(isSmall ? 20 : 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.qr_code_scanner,
                  size: isSmall ? 40 : 48,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "Código não cadastrado",
                style: TextStyle(
                  fontSize: isSmall ? 18 : 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[800] : Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  novoCodigo,
                  style: TextStyle(
                    fontSize: isSmall ? 14 : 16,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "Este código não está registrado no sistema.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isSmall ? 13 : 14,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    _mostrarProdutosParaAssociar(novoCodigo);
                  },
                  icon: Icon(Icons.link, size: isSmall ? 18 : 20),
                  label: Text(
                    "Associar a produto existente",
                    style: TextStyle(fontSize: isSmall ? 14 : 15),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.blue,
                    side: BorderSide(color: Colors.blue.withOpacity(0.5)),
                    padding: EdgeInsets.symmetric(vertical: isSmall ? 12 : 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    _abrirModalCadastroComCodigo(novoCodigo);
                  },
                  icon: Icon(Icons.add, size: isSmall ? 18 : 20),
                  label: Text(
                    "Cadastrar novo produto",
                    style: TextStyle(fontSize: isSmall ? 14 : 15),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00C3FF),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: isSmall ? 12 : 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(
                  "Cancelar",
                  style: TextStyle(
                    fontSize: isSmall ? 13 : 14,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _mostrarProdutosParaAssociar(String novoCodigo) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSmall = MediaQuery.of(context).size.width < 600;
    String busca = "";
    
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final produtosFiltrados = widget.produtos.where((p) =>
            busca.isEmpty ||
            p.nome.toLowerCase().contains(busca.toLowerCase()) ||
            p.codigoPrincipal.contains(busca)
          ).toList();
          
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(isSmall ? 20 : 24)),
            child: Container(
              width: double.maxFinite,
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.all(isSmall ? 16 : 20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00C3FF).withOpacity(0.1),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF00C3FF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.link,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Associar código",
                                    style: TextStyle(
                                      fontSize: isSmall ? 16 : 18,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                  Text(
                                    "Código: $novoCodigo",
                                    style: TextStyle(
                                      fontSize: isSmall ? 11 : 12,
                                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          autofocus: false,
                          onChanged: (value) {
                            setDialogState(() {
                              busca = value;
                            });
                          },
                          decoration: InputDecoration(
                            hintText: "Buscar produto...",
                            prefixIcon: Icon(Icons.search, size: isSmall ? 18 : 20, color: const Color(0xFF00C3FF)),
                            suffixIcon: busca.isNotEmpty
                                ? IconButton(
                                    icon: Icon(Icons.clear, size: isSmall ? 16 : 18),
                                    onPressed: () {
                                      setDialogState(() {
                                        busca = "";
                                      });
                                    },
                                  )
                                : null,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: isSmall ? 10 : 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: isSmall ? 16 : 20, vertical: 8),
                    child: Row(
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: isSmall ? 14 : 16,
                          color: isDark ? Colors.grey[500] : Colors.grey[400],
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "${produtosFiltrados.length} ${produtosFiltrados.length == 1 ? 'produto' : 'produtos'}",
                          style: TextStyle(
                            fontSize: isSmall ? 11 : 12,
                            color: isDark ? Colors.grey[500] : Colors.grey[400],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  Expanded(
                    child: produtosFiltrados.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.search_off,
                                  size: isSmall ? 50 : 60,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  "Nenhum produto encontrado",
                                  style: TextStyle(
                                    color: Colors.grey[500],
                                    fontSize: isSmall ? 13 : 14,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: EdgeInsets.zero,
                            itemCount: produtosFiltrados.length,
                            itemBuilder: (context, index) {
                              final p = produtosFiltrados[index];
                              return _buildProdutoTile(p, novoCodigo, dialogContext, isSmall, isDark);
                            },
                          ),
                  ),
                  
                  Padding(
                    padding: EdgeInsets.all(isSmall ? 12 : 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: isSmall ? 10 : 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          "Fechar",
                          style: TextStyle(
                            fontSize: isSmall ? 13 : 14,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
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
    );
  }

  Widget _buildProdutoTile(Produto p, String novoCodigo, BuildContext dialogContext, bool isSmall, bool isDark) {
    final codigoJaExiste = p.codigos.contains(novoCodigo);
    
    return Container(
      margin: EdgeInsets.symmetric(horizontal: isSmall ? 12 : 16, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1D23) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: codigoJaExiste ? Colors.green.withOpacity(0.3) : Colors.transparent,
          width: 1,
        ),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: Container(
          width: isSmall ? 44 : 48,
          height: isSmall ? 44 : 48,
          decoration: BoxDecoration(
            color: const Color(0xFF00C3FF).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.inventory_2_outlined,
            color: const Color(0xFF00C3FF),
            size: isSmall ? 22 : 24,
          ),
        ),
        title: Text(
          p.nome,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: isSmall ? 14 : 15,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              p.categoria,
              style: TextStyle(
                fontSize: isSmall ? 10 : 11,
                color: const Color(0xFF00C3FF),
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              p.codigoPrincipal,
              style: TextStyle(
                fontSize: isSmall ? 10 : 11,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            if (codigoJaExiste)
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  "✓ Código já associado",
                  style: TextStyle(
                    fontSize: isSmall ? 9 : 10,
                    color: Colors.green,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
        trailing: codigoJaExiste
            ? Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 20,
                ),
              )
            : ElevatedButton(
                onPressed: () {
                  if (!codigoJaExiste) {
                    p.codigos.add(novoCodigo);
                    widget.onEditarProduto(p);
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      SnackBar(
                        content: Text("✅ Código associado a ${p.nome}"),
                        backgroundColor: Colors.green,
                        duration: const Duration(seconds: 1),
                      ),
                    );
                    Navigator.pop(dialogContext);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00C3FF),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Text(
                  "Associar",
                  style: TextStyle(fontSize: isSmall ? 11 : 12),
                ),
              ),
        onTap: codigoJaExiste
            ? null
            : () {
                p.codigos.add(novoCodigo);
                widget.onEditarProduto(p);
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  SnackBar(
                    content: Text("✅ Código associado a ${p.nome}"),
                    backgroundColor: Colors.green,
                    duration: const Duration(seconds: 1),
                  ),
                );
                Navigator.pop(dialogContext);
              },
      ),
    );
  }

  void _confirmarExclusao(BuildContext context, Produto p) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Apagar?"),
        content: Text("Apagar ${p.nome}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Não")),
          TextButton(
            onPressed: () {
              widget.onEliminarProduto(p);
              Navigator.pop(context);
            },
            child: const Text("Sim", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

// ========== CÂMERA PARA PRODUTOS ==========
class _CameraScannerPageProdutos extends StatefulWidget {
  const _CameraScannerPageProdutos();

  @override
  State<_CameraScannerPageProdutos> createState() => _CameraScannerPageProdutosState();
}

class _CameraScannerPageProdutosState extends State<_CameraScannerPageProdutos> {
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
        title: const Text("Escanear Código"),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: () => _controller?.toggleTorch(),
          ),
        ],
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