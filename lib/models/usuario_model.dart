// lib/models/usuario_model.dart
class UsuarioModel {
  final String id;
  final String nomeUtilizador;  // Nome de usuário (login)
  final String nomeLoja;        // Nome da loja
  final String telefone;
  final String endereco;
  final String nif;
  final String senha;
  final DateTime dataCriacao;
  DateTime dataUltimoLogin;
  int tentativasFalhas;
  bool bloqueado;
  DateTime? dataBloqueio;

  UsuarioModel({
    required this.id,
    required this.nomeUtilizador,
    required this.nomeLoja,
    required this.telefone,
    required this.endereco,
    required this.nif,
    required this.senha,
    required this.dataCriacao,
    required this.dataUltimoLogin,
    this.tentativasFalhas = 0,
    this.bloqueado = false,
    this.dataBloqueio,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nomeUtilizador': nomeUtilizador,
      'nomeLoja': nomeLoja,
      'telefone': telefone,
      'endereco': endereco,
      'nif': nif,
      'senha': senha,
      'dataCriacao': dataCriacao.toIso8601String(),
      'dataUltimoLogin': dataUltimoLogin.toIso8601String(),
      'tentativasFalhas': tentativasFalhas,
      'bloqueado': bloqueado,
      'dataBloqueio': dataBloqueio?.toIso8601String(),
    };
  }

  factory UsuarioModel.fromMap(Map<String, dynamic> map) {
    return UsuarioModel(
      id: map['id'],
      nomeUtilizador: map['nomeUtilizador'],
      nomeLoja: map['nomeLoja'],
      telefone: map['telefone'],
      endereco: map['endereco'],
      nif: map['nif'],
      senha: map['senha'],
      dataCriacao: DateTime.parse(map['dataCriacao']),
      dataUltimoLogin: DateTime.parse(map['dataUltimoLogin']),
      tentativasFalhas: map['tentativasFalhas'] ?? 0,
      bloqueado: map['bloqueado'] ?? false,
      dataBloqueio: map['dataBloqueio'] != null 
          ? DateTime.parse(map['dataBloqueio']) 
          : null,
    );
  }
}