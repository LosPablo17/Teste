import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'main.dart';
import 'produto_modal.dart';
import 'audio_service.dart';
class ScannerPage extends StatefulWidget {
  final List<Produto> produtos;
  final Function(Produto) onAdicionarAoCarrinho;
  final Function(Produto) onEditarProduto;
  final Function(Produto) onNovoProduto;
  final Function(String) onTrocarAba;

  const ScannerPage({
    super.key,
    required this.produtos,
    required this.onAdicionarAoCarrinho,
    required this.onEditarProduto,
    required this.onNovoProduto,
    required this.onTrocarAba,
  });

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Produto> _sugestoes = [];
  bool _mostrarSugestoes = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final texto = _searchController.text;
    if (texto.isEmpty) {
      setState(() {
        _sugestoes = [];
        _mostrarSugestoes = false;
      });
    } else {
      setState(() {
        _sugestoes = widget.produtos.where((p) =>
          p.nome.toLowerCase().contains(texto.toLowerCase()) ||
          p.codigoPrincipal.contains(texto) ||
          p.codigos.any((c) => c.contains(texto))
        ).take(5).toList();
        _mostrarSugestoes = true;
      });
    }
  }

  void _abrirScanner() async {
    AudioService.playClickSound();  // 🔥 SOM CLICK
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      _mostrarMensagem("Permissão de câmera necessária", Colors.red);
      return;
    }

    final codigo = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const _ScannerCameraPage()),
    );

    if (codigo != null && codigo is String) {
      _processarCodigo(codigo);
    }
  }

  void _processarCodigo(String raw) {
    final codigo = raw.replaceAll(RegExp(r'[^0-9]'), '');
    
    if (codigo.isEmpty) {
      _mostrarMensagem("Código inválido", Colors.red);
      return;
    }

    Produto? encontrado;
    for (var p in widget.produtos) {
      if (p.codigoPrincipal == codigo || p.codigos.contains(codigo)) {
        encontrado = p;
        break;
      }
    }

    if (encontrado != null) {
      AudioService.playAlertSound();  // 🔥 SOM: alert.mp3
      widget.onAdicionarAoCarrinho(encontrado);
      //_mostrarMensagem("${encontrado.nome} adicionado", Colors.green);
      widget.onTrocarAba("Vendas");
    } else {
      AudioService.playErrorSound();  // 🔥 SOM: error.mp3
      _perguntarAssociarOuCadastrar(codigo);  // 🔥 MUDA AQUI
    }
  }
  //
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
              // Ícone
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
              
              // Título
              Text(
                "Código não cadastrado",
                style: TextStyle(
                  fontSize: isSmall ? 18 : 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              
              // Código em destaque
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
              
              // Mensagem
              Text(
                "Este código não está registrado no sistema.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isSmall ? 13 : 14,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
              const SizedBox(height: 24),
              
              // Botão Associar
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
              
              // Botão Cadastrar
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    _abrirCadastro(novoCodigo);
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
              
              // Botão Cancelar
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
    builder: (BuildContext dialogContext) => StatefulBuilder(
      builder: (context, setDialogState) {
        final produtosFiltrados = widget.produtos.where((p) =>
          busca.isEmpty ||
          p.nome.toLowerCase().contains(busca.toLowerCase()) ||
          p.codigoPrincipal.contains(busca)
        ).toList();
        
        return AlertDialog(
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF00C3FF).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.link, color: Color(0xFF00C3FF), size: 22),
              ),
              const SizedBox(width: 12),
              const Text("Associar código"),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            height: 450,
            child: Column(
              children: [
                // 🔥 INPUT DE BUSCA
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
                const SizedBox(height: 12),
                
                // Contador
                Row(
                  children: [
                    Icon(Icons.inventory_2_outlined, size: isSmall ? 14 : 16, color: Colors.grey),
                    const SizedBox(width: 6),
                    Text(
                      "${produtosFiltrados.length} ${produtosFiltrados.length == 1 ? 'produto' : 'produtos'}",
                      style: TextStyle(fontSize: isSmall ? 11 : 12, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                
                // Lista de produtos
                Expanded(
                  child: produtosFiltrados.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.search_off, size: 50, color: Colors.grey[400]),
                              const SizedBox(height: 12),
                              Text("Nenhum produto encontrado", style: TextStyle(color: Colors.grey[500])),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: produtosFiltrados.length,
                          itemBuilder: (context, index) {
                            final p = produtosFiltrados[index];
                            final codigoJaExiste = p.codigos.contains(novoCodigo);
                            
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF1A1D23) : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: codigoJaExiste 
                                      ? Colors.green.withOpacity(0.3) 
                                      : Colors.grey.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                leading: Container(
                                  width: 45,
                                  height: 45,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF00C3FF).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    Icons.inventory_2_outlined,
                                    color: const Color(0xFF00C3FF),
                                    size: 24,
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
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
                                    ? const Icon(Icons.check_circle, color: Colors.green, size: 24)
                                    : ElevatedButton(
                                        onPressed: () {
                                          setState(() {
                                            p.codigos.add(novoCodigo);
                                          });
                                          widget.onEditarProduto(p);
                                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                                            SnackBar(
                                              content: Text("✅ Código associado a ${p.nome}"),
                                              backgroundColor: Colors.green,
                                              duration: const Duration(seconds: 1),
                                            ),
                                          );
                                          Navigator.pop(dialogContext);
                                          _searchController.clear();
                                          setState(() {
                                            _sugestoes = [];
                                            _mostrarSugestoes = false;
                                          });
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF00C3FF),
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
                                        setState(() {
                                          p.codigos.add(novoCodigo);
                                        });
                                        widget.onEditarProduto(p);
                                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                                          SnackBar(
                                            content: Text("✅ Código associado a ${p.nome}"),
                                            backgroundColor: Colors.green,
                                            duration: const Duration(seconds: 1),
                                          ),
                                        );
                                        Navigator.pop(dialogContext);
                                        _searchController.clear();
                                        setState(() {
                                          _sugestoes = [];
                                          _mostrarSugestoes = false;
                                        });
                                      },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Fechar"),
            ),
          ],
        );
      },
    ),
  );
}
  //
  void _adicionarProduto(Produto p) {
    AudioService.playAddSound();
    widget.onAdicionarAoCarrinho(p);
    //_mostrarMensagem("${p.nome} adicionado", Colors.green);
    _searchController.clear();
    setState(() {
      _sugestoes = [];
      _mostrarSugestoes = false;
    });
    widget.onTrocarAba("Vendas");
  }

  void _abrirCadastro(String codigo) {
    showDialog(
      context: context,
      builder: (context) => ProdutoModal(
        produtosExistentes: widget.produtos,
        codigoPreenchido: codigo,
        onSalvar: (novo) {
          if (novo.codigoPrincipal != codigo && !novo.codigos.contains(codigo)) {
            novo.codigos.add(codigo);
          }
          widget.onNovoProduto(novo);
          _mostrarMensagem("${novo.nome} cadastrado", Colors.green);
          Navigator.pop(context);  // 🔥 FECHA O MODAL DO PRODUTO
          _perguntarAdicionarAoCarrinho(novo);
        },
      ),
    );
  }

  void _perguntarAdicionarAoCarrinho(Produto produto) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Produto cadastrado!"),
        content: Text("Adicionar ${produto.nome} ao carrinho?"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Só fecha o dialog, não faz mais nada
            },
            child: const Text("Agora não"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Fecha o dialog
              widget.onAdicionarAoCarrinho(produto);
              widget.onTrocarAba("Vendas");
            },
            child: const Text("Adicionar"),
          ),
        ],
      ),
    );
  }

  void _mostrarMensagem(String msg, Color cor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: cor, duration: const Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmall = size.width < 600;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F1115) : const Color(0xFFF5F7FA),
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: isSmall ? 20 : 30, vertical: 20),
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Escanear",
                      style: TextStyle(
                        fontSize: isSmall ? 28 : 34,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    Text(
                      "Aponte ou busque um produto",
                      style: TextStyle(
                        fontSize: isSmall ? 13 : 15,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00C3FF).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.qr_code_scanner,
                    size: isSmall ? 30 : 36,
                    color: const Color(0xFF00C3FF),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 30),
            
            // Botão Scanner Grande
            Center(
              child: GestureDetector(
                onTap: _abrirScanner,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: isSmall ? 180 : 220,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF00C3FF), Color(0xFF0084FF)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00C3FF).withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.qr_code_scanner_rounded,
                        size: isSmall ? 60 : 80,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "Tocar para escanear",
                        style: TextStyle(
                          fontSize: isSmall ? 16 : 20,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Aponte a câmera para o código",
                        style: TextStyle(
                          fontSize: isSmall ? 11 : 13,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Campo de Busca
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1A1D23) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onTap: () => setState(() => _mostrarSugestoes = _sugestoes.isNotEmpty),
                    decoration: InputDecoration(
                      hintText: "Buscar por nome ou código...",
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      prefixIcon: Icon(Icons.search, color: const Color(0xFF00C3FF), size: 24),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, color: Colors.grey[400]),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _sugestoes = [];
                                  _mostrarSugestoes = false;
                                });
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: isDark ? const Color(0xFF1A1D23) : Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                    ),
                  ),
                ),
                
                // Sugestões
                if (_mostrarSugestoes && _sugestoes.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1A1D23) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: _sugestoes.map((p) => Column(
                        children: [
                          ListTile(
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFF00C3FF).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.inventory, color: Color(0xFF00C3FF)),
                            ),
                            title: Text(
                              p.nome,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.codigoPrincipal,
                                  style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                                ),
                                Text(
                                  "${formatarKz(p.precoVenda)} Kz",
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.green),
                                ),
                              ],
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF00C3FF),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                "ADD",
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ),
                            onTap: () => _adicionarProduto(p),
                          ),
                          if (p != _sugestoes.last)
                            Divider(height: 1, color: Colors.grey[300]),
                        ],
                      )).toList(),
                    ),
                  ),
                
                // Opção "Cadastrar" quando não tem resultados
                // Opções quando não tem resultados
if (_mostrarSugestoes && _sugestoes.isEmpty && _searchController.text.isNotEmpty)
  Container(
    margin: const EdgeInsets.only(top: 8),
    decoration: BoxDecoration(
      color: isDark ? const Color(0xFF1A1D23) : Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      children: [
        // OPÇÃO 1: Associar a produto existente
        ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.link, color: Colors.blue),
          ),
          title: const Text(
            "Associar a produto existente",
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            "Código: ${_searchController.text}",
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          onTap: () => _mostrarProdutosParaAssociar(_searchController.text),
        ),
        const Divider(height: 1, indent: 60),
        // OPÇÃO 2: Cadastrar novo produto
        ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.add, color: Colors.orange),
          ),
          title: const Text(
            "Cadastrar novo produto",
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            "Código: ${_searchController.text}",
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          onTap: () => _abrirCadastro(_searchController.text),
        ),
      ],
    ),
  ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Dois Botões Inferiores
            Row(
              children: [
                Expanded(
                  child: _buildBotaoInferior(
                    icon: Icons.inventory_2_outlined,
                    label: "Produtos",
                    cor: Colors.blue,
                    onTap: () => widget.onTrocarAba("Produtos"),
                    isSmall: isSmall,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildBotaoInferior(
                    icon: Icons.shopping_cart_outlined,
                    label: "Vendas",
                    cor: Colors.green,
                    onTap: () => widget.onTrocarAba("Vendas"),
                    isSmall: isSmall,
                    isDark: isDark,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildBotaoInferior({
    required IconData icon,
    required String label,
    required Color cor,
    required VoidCallback onTap,
    required bool isSmall,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: isSmall ? 14 : 16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A1D23) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cor.withOpacity(0.3), width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: cor, size: isSmall ? 22 : 24),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: isSmall ? 14 : 16,
                fontWeight: FontWeight.w600,
                color: cor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ========== PÁGINA DA CÂMERA ==========
class _ScannerCameraPage extends StatefulWidget {
  const _ScannerCameraPage();

  @override
  State<_ScannerCameraPage> createState() => __ScannerCameraPageState();
}

class __ScannerCameraPageState extends State<_ScannerCameraPage> {
  MobileScannerController? _controller;
  bool _cameraPronta = false;
  bool _scanRealizado = false;

  @override
  void initState() {
    super.initState();
    _iniciarCamera();
  }

  Future<void> _iniciarCamera() async {
    try {
      _controller = MobileScannerController(facing: CameraFacing.back);
      await Future.delayed(const Duration(milliseconds: 300));
      if (mounted) setState(() => _cameraPronta = true);
    } catch (e) {
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSmall = MediaQuery.of(context).size.width < 600;
    
    return Scaffold(
      appBar: AppBar(
        title: Text("Escanear", style: TextStyle(fontSize: isSmall ? 18 : 20)),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.close, size: isSmall ? 22 : 24),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.flash_on, size: isSmall ? 22 : 24),
            onPressed: () => _controller?.toggleTorch(),
          ),
        ],
      ),
      body: !_cameraPronta || _controller == null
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