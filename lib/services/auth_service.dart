import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/usuario_model.dart';

class AuthService {
  // Chaves para SharedPreferences
  static const String _keyAppAtivado = 'app_ativado';
  static const String _keyDataAtivacao = 'data_ativacao';
  static const String _keyUsuarios = 'usuarios';
  static const String _keyPrimeiroAdminCriado = 'primeiro_admin_criado';
  static const String _keyUsuarioLogado = 'usuario_logado';
  static const String _keyToken = 'auth_token';
  static const String _keyUltimoLogin = 'ultimo_login';
  static const String _keyWelcomeJaVisto = 'welcome_ja_visto'; // 🔥 NOVO
  
  // CÓDIGO DE ATIVAÇÃO
  static const String _codigoAtivacao = 'SMARTSTOCK2026_1';
  
  // DIAS PARA REAUTENTICAR (LOGIN)
  static const int DIAS_PARA_REAUTENTICAR = 10;
  
  // DIAS PARA EXPIRAR ATIVAÇÃO (31 DIAS)
  static const int DIAS_PARA_EXPIRAR_ATIVACAO = 31;

  // ========== PARTE 1: ATIVAÇÃO ==========
  
  Future<bool> isAppAtivado() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyAppAtivado) ?? false;
  }

  Future<bool> verificarCodigoAtivacao(String codigo) async {
    return codigo == _codigoAtivacao;
  }

  Future<void> ativarApp() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyAppAtivado, true);
    await prefs.setString(_keyDataAtivacao, DateTime.now().toIso8601String());
  }

  Future<DateTime?> getDataAtivacao() async {
    final prefs = await SharedPreferences.getInstance();
    final dataStr = prefs.getString(_keyDataAtivacao);
    if (dataStr == null) return null;
    return DateTime.parse(dataStr);
  }
  
  // VERIFICAR SE ATIVAÇÃO EXPIROU (31 DIAS)
  Future<bool> isAtivacaoExpirada() async {
    final prefs = await SharedPreferences.getInstance();
    final dataAtivacaoStr = prefs.getString(_keyDataAtivacao);
    
    if (dataAtivacaoStr == null) {
      return true;
    }
    
    final dataAtivacao = DateTime.parse(dataAtivacaoStr);
    final diasPassados = DateTime.now().difference(dataAtivacao).inDays;
    
    print("📅 Data de ativação: $dataAtivacao");
    print("📅 Dias passados desde ativação: $diasPassados");
    print("📅 Dias para expirar ativação: $DIAS_PARA_EXPIRAR_ATIVACAO");
    
    return diasPassados >= DIAS_PARA_EXPIRAR_ATIVACAO;
  }
  
  // OBTER DIAS RESTANTES DA ATIVAÇÃO
  Future<int> getDiasRestantesAtivacao() async {
    final prefs = await SharedPreferences.getInstance();
    final dataAtivacaoStr = prefs.getString(_keyDataAtivacao);
    
    if (dataAtivacaoStr == null) {
      return 0;
    }
    
    final dataAtivacao = DateTime.parse(dataAtivacaoStr);
    final diasPassados = DateTime.now().difference(dataAtivacao).inDays;
    final diasRestantes = DIAS_PARA_EXPIRAR_ATIVACAO - diasPassados;
    
    return diasRestantes > 0 ? diasRestantes : 0;
  }

  // ========== PARTE 2: CRIAR PRIMEIRO ADMIN ==========

  Future<bool> registrarPrimeiroAdmin(UsuarioModel usuario) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final primeiroAdminCriado = prefs.getBool(_keyPrimeiroAdminCriado) ?? false;
      
      if (primeiroAdminCriado) {
        print("⚠️ Já existe um admin cadastrado!");
        return false;
      }
      
      final usuariosJson = <String>[];
      usuariosJson.add(jsonEncode(usuario.toMap()));
      
      await prefs.setStringList(_keyUsuarios, usuariosJson);
      await prefs.setBool(_keyPrimeiroAdminCriado, true);
      
      print("✅ Admin criado com sucesso: ${usuario.nomeUtilizador}");
      return true;
    } catch (e) {
      print("❌ Erro ao criar admin: $e");
      return false;
    }
  }

  // ========== PARTE 3: LOGIN ==========

  Future<List<UsuarioModel>> getUsuarios() async {
    final prefs = await SharedPreferences.getInstance();
    final usuariosJson = prefs.getStringList(_keyUsuarios) ?? [];
    
    final List<UsuarioModel> usuarios = [];
    for (String json in usuariosJson) {
      try {
        final Map<String, dynamic> map = jsonDecode(json);
        usuarios.add(UsuarioModel.fromMap(map));
      } catch (e) {
        print("Erro ao decodificar usuário: $e");
      }
    }
    return usuarios;
  }

  Future<bool> hasAdminCadastrado() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyPrimeiroAdminCriado) ?? false;
  }

  Future<bool> login(String telefone, String senha) async {
    try {
      final usuarios = await getUsuarios();
      
      print("📱 Tentando login com telefone: $telefone");
      
      UsuarioModel? usuarioEncontrado;
      
      for (var u in usuarios) {
        if (u.telefone == telefone) {
          usuarioEncontrado = u;
          break;
        }
      }
      
      if (usuarioEncontrado == null) {
        print("❌ Usuário não encontrado: $telefone");
        return false;
      }
      
      if (usuarioEncontrado.senha != senha) {
        print("❌ Senha incorreta para: $telefone");
        return false;
      }
      
      if (usuarioEncontrado.bloqueado) {
        print("⚠️ Usuário bloqueado: $telefone");
        return false;
      }
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyUsuarioLogado, jsonEncode(usuarioEncontrado.toMap()));
      await prefs.setString(_keyToken, DateTime.now().millisecondsSinceEpoch.toString());
      await prefs.setString('nome_loja', usuarioEncontrado.nomeLoja);
      await prefs.setString(_keyUltimoLogin, DateTime.now().toIso8601String());
      
      print("✅ Login realizado: ${usuarioEncontrado.nomeUtilizador}");
      return true;
      
    } catch (e) {
      print("❌ Erro no login: $e");
      return false;
    }
  }

  Future<bool> precisaReautenticar() async {
    final prefs = await SharedPreferences.getInstance();
    final ultimoLoginStr = prefs.getString(_keyUltimoLogin);
    
    if (ultimoLoginStr == null) {
      return true;
    }
    
    final ultimoLogin = DateTime.parse(ultimoLoginStr);
    final diasPassados = DateTime.now().difference(ultimoLogin).inDays;
    
    print("📅 Último login: $ultimoLogin");
    print("📅 Dias passados: $diasPassados");
    print("📅 Dias para reautenticar: $DIAS_PARA_REAUTENTICAR");
    
    return diasPassados >= DIAS_PARA_REAUTENTICAR;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUsuarioLogado);
    await prefs.remove(_keyToken);
    print("✅ Usuário deslogado com sucesso");
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_keyToken);
    final usuario = prefs.getString(_keyUsuarioLogado);
    return token != null && usuario != null;
  }

  Future<UsuarioModel?> getUsuarioAtual() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usuarioJson = prefs.getString(_keyUsuarioLogado);
      
      if (usuarioJson == null) return null;
      
      final map = jsonDecode(usuarioJson);
      return UsuarioModel.fromMap(map);
    } catch (e) {
      print("Erro ao obter usuário atual: $e");
      return null;
    }
  }
  
  Future<int> getDiasRestantes() async {
    final prefs = await SharedPreferences.getInstance();
    final ultimoLoginStr = prefs.getString(_keyUltimoLogin);
    
    if (ultimoLoginStr == null) {
      return 0;
    }
    
    final ultimoLogin = DateTime.parse(ultimoLoginStr);
    final diasPassados = DateTime.now().difference(ultimoLogin).inDays;
    final diasRestantes = DIAS_PARA_REAUTENTICAR - diasPassados;
    
    return diasRestantes > 0 ? diasRestantes : 0;
  }

  // ========== PARTE 4: CONTROLE DO WELCOME PAGE ==========
  
  // 🔥 MARCAR QUE O WELCOME JÁ FOI VISTO
  Future<void> marcarWelcomeComoVisto() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyWelcomeJaVisto, true);
    print("✅ Welcome marcado como visto");
  }
  
  // 🔥 VERIFICAR SE O WELCOME JÁ FOI VISTO
  Future<bool> welcomeJaFoiVisto() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyWelcomeJaVisto) ?? false;
  }
  
  // 🔥 RESETAR O WELCOME (para testes)
  Future<void> resetarWelcome() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyWelcomeJaVisto);
    print("🔄 Welcome resetado");
  }

  // ========== 🔥 MÉTODOS NOVOS (SÓ ESTES 2) ==========
  
  // ATUALIZAR NOME DO USUÁRIO
  Future<bool> atualizarNomeUsuario(String novoNome) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Pega o usuário logado atual
      final usuarioJson = prefs.getString(_keyUsuarioLogado);
      if (usuarioJson == null) {
        return false;
      }
      
      // Atualiza o usuário logado
      Map<String, dynamic> usuarioMap = jsonDecode(usuarioJson);
      final telefoneUsuario = usuarioMap['telefone'];
      usuarioMap['nomeUtilizador'] = novoNome;
      
      // Salva o usuário logado atualizado
      await prefs.setString(_keyUsuarioLogado, jsonEncode(usuarioMap));
      
      // Atualiza também na lista de usuários
      final usuariosList = prefs.getStringList(_keyUsuarios) ?? [];
      List<String> usuariosAtualizados = [];
      
      for (String json in usuariosList) {
        Map<String, dynamic> user = jsonDecode(json);
        if (user['telefone'] == telefoneUsuario) {
          user['nomeUtilizador'] = novoNome;
        }
        usuariosAtualizados.add(jsonEncode(user));
      }
      
      await prefs.setStringList(_keyUsuarios, usuariosAtualizados);
      
      return true;
      
    } catch (e) {
      print("❌ Erro ao atualizar nome: $e");
      return false;
    }
  }
  
  // BUSCAR NOME DO USUÁRIO ATUAL
  Future<String> getNomeUsuarioAtual() async {
    final usuario = await getUsuarioAtual();
    return usuario?.nomeUtilizador ?? "Admin";
  }
}