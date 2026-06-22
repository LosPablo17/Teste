import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'main.dart';
import 'package:flutter/services.dart';
import 'audio_service.dart';


class ProdutoModal extends StatefulWidget {
  final Function(Produto) onSalvar;
  final Produto? produtoParaEditar;
  final List<Produto>? produtosExistentes;
  final String? codigoPreenchido;
  final List<String>? categorias;

  const ProdutoModal({
    super.key,
    required this.onSalvar,
    this.produtoParaEditar,
    this.produtosExistentes,
    this.codigoPreenchido,
    this.categorias,
  });

  @override
  State<ProdutoModal> createState() => _ProdutoModalState();
}

class _ProdutoModalState extends State<ProdutoModal> {
  final _formKey = GlobalKey<FormState>();
  final _uuid = const Uuid();

  late TextEditingController _nomeController;
  late TextEditingController _categoriaController;
  late TextEditingController _codigoController;
  late TextEditingController _precoCustoController;
  late TextEditingController _precoVendaController;
  late TextEditingController _estoqueAtualController;
  late TextEditingController _estoqueMinimoController;
  
  // 🔥 NOVOS CONTROLADORES
  DateTime? _dataValidade;
  bool _temValidade = false;

  @override
  void initState() {
    super.initState();
    _nomeController = TextEditingController(text: widget.produtoParaEditar?.nome ?? "");
    _categoriaController = TextEditingController(text: widget.produtoParaEditar?.categoria ?? "Outros");
    
    if (widget.codigoPreenchido != null && widget.codigoPreenchido!.isNotEmpty) {
      _codigoController = TextEditingController(text: widget.codigoPreenchido);
    } else {
      _codigoController = TextEditingController(text: widget.produtoParaEditar?.codigoPrincipal ?? "");
    }
    
    _precoCustoController = TextEditingController(
        text: widget.produtoParaEditar != null ? widget.produtoParaEditar!.precoCusto.toString() : "");
    
    _precoVendaController = TextEditingController(
        text: widget.produtoParaEditar != null ? widget.produtoParaEditar!.precoVenda.toString() : "");
    
    _estoqueAtualController = TextEditingController(
        text: widget.produtoParaEditar != null ? widget.produtoParaEditar!.estoqueAtual.toString() : "");
        
    _estoqueMinimoController = TextEditingController(text: widget.produtoParaEditar?.estoqueMinimo.toString() ?? "5");
    
    // 🔥 CARREGA DATA DE VALIDADE
    if (widget.produtoParaEditar?.dataValidade != null) {
      _dataValidade = widget.produtoParaEditar!.dataValidade;
      _temValidade = true;
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _categoriaController.dispose();
    _codigoController.dispose();
    _precoCustoController.dispose();
    _precoVendaController.dispose();
    _estoqueAtualController.dispose();
    _estoqueMinimoController.dispose();
    super.dispose();
  }

  Future<void> _selecionarDataValidade() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dataValidade ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: const Color(0xFF00C3FF),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null) {
      setState(() {
        _dataValidade = picked;
        _temValidade = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmall = size.width < 600;
    final isMedium = size.width >= 600 && size.width < 900;
    
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bgCor = isDark ? const Color.fromARGB(255, 18, 21, 31) : Colors.white;
    final Color textoCor = isDark ? Colors.white : Colors.black;
    final Color campoCor = isDark ? const Color(0xFF1A1D23) : Colors.grey.shade50;
    final Color bordaCor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;

    final double fontSizeTitulo = isSmall ? 16 : 22;
    final double fontSizeLabel = isSmall ? 11 : 14;
    final double fontSizeCampo = isSmall ? 12 : 14;
    final double alturaCampo = isSmall ? 42 : 55;
    final double paddingModal = isSmall ? 14 : 25;
    final double espacamento = isSmall ? 10 : 18;

    return Dialog(
      elevation: 10,
      insetPadding: EdgeInsets.symmetric(horizontal: isSmall ? 12 : 20, vertical: isSmall ? 12 : 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isSmall ? 16 : 20),
      ),
      backgroundColor: bgCor,
      child: Container(
        width: isSmall ? size.width * 0.95 : (isMedium ? 600 : 700),
        constraints: BoxConstraints(
          maxWidth: 700,
          minWidth: isSmall ? size.width * 0.95 : 500,
        ),
        padding: EdgeInsets.all(paddingModal),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(width: isSmall ? 20 : 30),
                    Text(
                      widget.produtoParaEditar != null ? "Editar Produto" : "Novo Produto",
                      style: TextStyle(
                        fontSize: fontSizeTitulo, 
                        fontWeight: FontWeight.bold, 
                        color: textoCor
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: isDark ? Colors.grey : Colors.grey, size: isSmall ? 20 : 24),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                SizedBox(height: espacamento),

                _buildLabel("Nome do Produto *", textoCor, fontSizeLabel),
                _buildTextField(
                  _nomeController, 
                  "Ex: Arroz Tio João", 
                  campoCor, bordaCor, textoCor, 
                  isObrigatorio: true,
                  altura: alturaCampo,
                  fontSize: fontSizeCampo,
                  isSmall: isSmall,
                ),
                SizedBox(height: espacamento),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel("Código (opcional)", textoCor, fontSizeLabel),
                          _buildTextField(
                            _codigoController, "EAN-13 - Deixe vazio se não tiver", campoCor, bordaCor, textoCor,
                            altura: alturaCampo,
                            fontSize: fontSizeCampo,
                            isSmall: isSmall,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: isSmall ? 8 : 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel("Categoria", textoCor, fontSizeLabel),
                          _buildDropdownCategoria(campoCor, bordaCor, textoCor, alturaCampo, fontSizeCampo, isSmall),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: espacamento),

                // 🔥 NOVO CAMPO: DATA DE VALIDADE
                Container(
                  padding: EdgeInsets.all(isSmall ? 10 : 12),
                  decoration: BoxDecoration(
                    color: campoCor,
                    borderRadius: BorderRadius.circular(isSmall ? 8 : 10),
                    border: Border.all(color: bordaCor, width: 1.2),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: _temValidade,
                            onChanged: (value) {
                              setState(() {
                                _temValidade = value ?? false;
                                if (!_temValidade) {
                                  _dataValidade = null;
                                }
                              });
                            },
                            activeColor: const Color(0xFF00C3FF),
                          ),
                          const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "Produto tem data de validade?",
                              style: TextStyle(
                                fontSize: fontSizeCampo,
                                color: textoCor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      if (_temValidade) ...[
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: _selecionarDataValidade,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: isSmall ? 12 : 16,
                              vertical: isSmall ? 10 : 12,
                            ),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF0F1115) : Colors.white,
                              borderRadius: BorderRadius.circular(isSmall ? 8 : 10),
                              border: Border.all(color: const Color(0xFF00C3FF), width: 1),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.event, color: const Color(0xFF00C3FF), size: isSmall ? 18 : 20),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _dataValidade == null
                                        ? "Selecionar data de validade"
                                        : "Vence em: ${_formatarData(_dataValidade!)}",
                                    style: TextStyle(
                                      fontSize: fontSizeCampo,
                                      color: _dataValidade == null ? Colors.grey : textoCor,
                                    ),
                                  ),
                                ),
                                if (_dataValidade != null)
                                  IconButton(
                                    icon: Icon(Icons.clear, size: isSmall ? 16 : 18, color: Colors.grey),
                                    onPressed: () {
                                      setState(() {
                                        _dataValidade = null;
                                      });
                                    },
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        
                        // 🔥 ALERTA DE VENCIMENTO PRÓXIMO
                        if (_dataValidade != null)
                          _buildAlertaVencimento(_dataValidade!, isSmall),
                      ],
                    ],
                  ),
                ),
                SizedBox(height: espacamento),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel("Valor de Custo (Kz)", textoCor, fontSizeLabel),
                          _buildTextField(
                            _precoCustoController, "0", campoCor, bordaCor, textoCor,
                            isNumber: true,
                            altura: alturaCampo,
                            fontSize: fontSizeCampo,
                            isSmall: isSmall,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: isSmall ? 8 : 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel("Valor de Venda (Kz) *", textoCor, fontSizeLabel),
                          _buildTextField(
                            _precoVendaController, "0", campoCor, bordaCor, textoCor,
                            isNumber: true, isObrigatorio: true,
                            altura: alturaCampo,
                            fontSize: fontSizeCampo,
                            isSmall: isSmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: espacamento),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel("Estoque *", textoCor, fontSizeLabel),
                          _buildTextField(
                            _estoqueAtualController, "0", campoCor, bordaCor, textoCor,
                            isNumber: true, isObrigatorio: true,
                            altura: alturaCampo,
                            fontSize: fontSizeCampo,
                            isSmall: isSmall,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: isSmall ? 8 : 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel("Mínimo", textoCor, fontSizeLabel),
                          _buildTextField(
                            _estoqueMinimoController, "5", campoCor, bordaCor, textoCor,
                            isNumber: true,
                            altura: alturaCampo,
                            fontSize: fontSizeCampo,
                            isSmall: isSmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: espacamento * 2),

                Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _confirmarSalvar,
                        icon: Icon(Icons.save_outlined, color: Colors.white, size: isSmall ? 16 : 22),
                        label: Text(
                          "Salvar", 
                          style: TextStyle(
                            color: Colors.white, 
                            fontSize: isSmall ? 13 : 16, 
                            fontWeight: FontWeight.bold
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00C3FF),
                          padding: EdgeInsets.symmetric(vertical: isSmall ? 10 : 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(isSmall ? 8 : 10),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: isSmall ? 8 : 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(Icons.close, color: textoCor, size: isSmall ? 16 : 22),
                        label: Text(
                          "Cancelar", 
                          style: TextStyle(color: textoCor, fontSize: isSmall ? 13 : 16),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: isSmall ? 10 : 14),
                          side: BorderSide(color: bordaCor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(isSmall ? 8 : 10),
                          ),
                        ),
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

  // 🔥 MÉTODO PARA MOSTRAR ALERTA DE VENCIMENTO
  // 🔥 MÉTODO PARA MOSTRAR ALERTA DE VENCIMENTO (CORRIGIDO)
Widget _buildAlertaVencimento(DateTime dataValidade, bool isSmall) {
  final diasRestantes = dataValidade.difference(DateTime.now()).inDays;
  
  Color corAlerta;
  String mensagem;
  IconData icone;
  
  if (diasRestantes < 0) {
    corAlerta = Colors.red;
    mensagem = "⚠️ PRODUTO VENCIDO!";
    icone = Icons.warning_rounded;
  } else if (diasRestantes <= 7) {
    corAlerta = Colors.orange;
    mensagem = "⚠️ Vence em $diasRestantes dias (URGENTE!)";
    icone = Icons.alarm;  // 🔥 CORRIGIDO
  } else if (diasRestantes <= 30) {
    corAlerta = Colors.yellow.shade700;
    mensagem = "⚠️ Vence em $diasRestantes dias";
    icone = Icons.calendar_today;  // 🔥 CORRIGIDO
  } else {
    corAlerta = Colors.green;
    mensagem = "✅ Vence em $diasRestantes dias";
    icone = Icons.check_circle;
  }
  
  return Container(
    margin: const EdgeInsets.only(top: 8),
    padding: EdgeInsets.all(isSmall ? 8 : 10),
    decoration: BoxDecoration(
      color: corAlerta.withOpacity(0.1),
      borderRadius: BorderRadius.circular(isSmall ? 8 : 10),
      border: Border.all(color: corAlerta.withOpacity(0.3)),
    ),
    child: Row(
      children: [
        Icon(icone, color: corAlerta, size: isSmall ? 16 : 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            mensagem,
            style: TextStyle(
              fontSize: isSmall ? 10 : 12,
              color: corAlerta,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

  String _formatarData(DateTime data) {
    return "${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}";
  }

  Widget _buildLabel(String texto, Color cor, double fontSize) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        texto, 
        style: TextStyle(
          fontWeight: FontWeight.w600, 
          fontSize: fontSize, 
          color: cor
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller, 
    String hint, 
    Color fill, 
    Color border, 
    Color text, 
    {
      bool isNumber = false, 
      bool isObrigatorio = false,
      required double altura,
      required double fontSize,
      required bool isSmall,
    }) {
      
    return TextFormField(
      controller: controller,
      style: TextStyle(color: text, fontSize: fontSize),
      keyboardType: isNumber 
          ? const TextInputType.numberWithOptions(decimal: true) 
          : TextInputType.text,
      inputFormatters: isNumber 
          ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))] 
          : null,
      validator: (value) {
        if (isObrigatorio) {
          if (value == null || value.trim().isEmpty) {
            return "Campo obrigatório";
          }
          if (isNumber && (value == "." || value == ",")) {
            return "Valor inválido";
          }
        }
        return null;
      },
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: fontSize - 2),
        contentPadding: EdgeInsets.symmetric(horizontal: isSmall ? 12 : 16, vertical: isSmall ? 10 : 14),
        filled: true,
        fillColor: fill,
        isDense: true,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(isSmall ? 8 : 10),
          borderSide: BorderSide(color: border, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(isSmall ? 8 : 10),
          borderSide: const BorderSide(color: Color(0xFF00C3FF), width: 2),
        ),
        errorStyle: const TextStyle(fontSize: 10, color: Colors.redAccent),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(isSmall ? 8 : 10),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.2),
        ),
      ),
    );
  }

  Widget _buildDropdownCategoria(Color fill, Color border, Color text, double altura, double fontSize, bool isSmall) {
    final List<String> listaCategorias = widget.categorias ?? [
      "Bebidas", "Congelados", "Enlatados", "Frutas", "Grãos",
      "Higiene", "Limpeza", "Laticínios", "Padaria", "Snacks", "Outros"
    ];
    
    String valorAtual = _categoriaController.text;
    if (!listaCategorias.contains(valorAtual) && listaCategorias.isNotEmpty) {
      valorAtual = listaCategorias.first;
      _categoriaController.text = valorAtual;
    }
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isSmall ? 12 : 16),
      height: altura,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(isSmall ? 8 : 10),
        border: Border.all(color: border, width: 1.2),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: valorAtual,
          dropdownColor: fill,
          style: TextStyle(color: text, fontSize: fontSize),
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey, size: isSmall ? 16 : 20),
          items: listaCategorias.map((String value) {
            return DropdownMenuItem<String>(value: value, child: Text(value));
          }).toList(),
          onChanged: (novoValor) => setState(() => _categoriaController.text = novoValor!),
        ),
      ),
    );
  }

  void _confirmarSalvar() {
    if (_formKey.currentState!.validate()) {
      final codigo = _codigoController.text.trim();
      
      if (widget.produtosExistentes != null && codigo.isNotEmpty) {
        for (var p in widget.produtosExistentes!) {
          if (widget.produtoParaEditar?.id == p.id) continue;
          
          if (p.codigoPrincipal == codigo || p.codigos.contains(codigo)) {
            AudioService.playErrorSound();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("❌ Este código já está cadastrado em outro produto!"),
                backgroundColor: Colors.red,
              ),
            );
            return;
          }
        }
      }
      
      final p = Produto(
        id: widget.produtoParaEditar?.id ?? _uuid.v4(),
        nome: _nomeController.text.trim(),
        categoria: _categoriaController.text,
        codigoPrincipal: codigo.isEmpty ? "" : codigo,
        codigos: codigo.isEmpty ? [] : [codigo],
        precoCusto: double.tryParse(_precoCustoController.text.replaceAll(',', '.')) ?? 0,
        precoVenda: double.tryParse(_precoVendaController.text.replaceAll(',', '.')) ?? 0,
        estoqueAtual: int.tryParse(_estoqueAtualController.text) ?? 1,
        estoqueMinimo: int.tryParse(_estoqueMinimoController.text) ?? 5,
        dataValidade: _temValidade ? _dataValidade : null,  // 🔥 NOVO
      );

      widget.onSalvar(p);
      Navigator.pop(context);
    }
  }
}