import 'package:shared_preferences/shared_preferences.dart';

enum PlanoTipo { basic, premium }

class AdminService {
  static const String _chavePlano = 'plano';
  static const String _chaveBloqueado = 'bloqueado';

  static Future<PlanoTipo> getPlano() async {
    final prefs = await SharedPreferences.getInstance();
    final index = prefs.getInt(_chavePlano) ?? 1; // Padrão Premium
    return PlanoTipo.values[index];
  }

  static Future<void> setPlano(PlanoTipo plano) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_chavePlano, plano.index);
  }

  static Future<bool> isBloqueado() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_chaveBloqueado) ?? false;
  }

  static Future<void> setBloqueado(bool bloqueado) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_chaveBloqueado, bloqueado);
  }

  static Future<bool> podeAcessar() async {
    return !await isBloqueado();
  }
}