// lib/audio_service.dart
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class AudioService {
  static final AudioPlayer _player = AudioPlayer();
  static bool _somAtivo = true;
  static double _volume = 1.0;

  static void setSomAtivo(bool ativo) {
    _somAtivo = ativo;
  }

  static void setVolume(double volume) {
    _volume = volume;
    _player.setVolume(volume);
  }
  
  static Future<void> playAlertSound() async {
    if (!_somAtivo) return;
    try {
      await _player.play(AssetSource('sounds/alert.mp3'));
    } catch (e) {
      debugPrint("Erro ao tocar som de alerta: $e");
    }
  }
  
  static Future<void> playAddSound() async {
    if (!_somAtivo) return;
    try {
      await _player.play(AssetSource('sounds/add.mp3'));
    } catch (e) {
      debugPrint("Erro ao tocar som de adicionar: $e");
    }
  }

  static Future<void> playCashSound() async {
    if (!_somAtivo) return;
    try {
      await _player.play(AssetSource('sounds/cash.mp3'));
    } catch (e) {
      debugPrint("Erro ao tocar som de caixa: $e");
    }
  }
  
  static Future<void> playClickSound() async {
    if (!_somAtivo) return;
    try {
      await _player.play(AssetSource('sounds/click.mp3'));
    } catch (e) {
      debugPrint("Erro ao tocar som de clique: $e");
    }
  }
  
  static Future<void> playErrorSound() async {
    if (!_somAtivo) return;
    try {
      await _player.play(AssetSource('sounds/error.mp3'));
    } catch (e) {
      debugPrint("Erro ao tocar som de erro: $e");
    }
  }
  
  static Future<void> playNotificationSound() async {
    if (!_somAtivo) return;
    try {
      await _player.play(AssetSource('sounds/notification.mp3'));
    } catch (e) {
      debugPrint("Erro ao tocar som de notificação: $e");
    }
  }

  static Future<void> playCelebrationSound() async {
    if (!_somAtivo) return;
    try {
      await _player.play(AssetSource('sounds/celebration.mp3'));
    } catch (e) {
      debugPrint("Erro ao tocar som de celebração: $e");
    }
  }
  
  static Future<void> playNormalSound() async {
    if (!_somAtivo) return;
    try {
      await _player.play(AssetSource('sounds/normal.mp3'));
    } catch (e) {
      debugPrint("Erro ao tocar som normal: $e");
    }
  }
  
  // 🔥 MÉTODO PARA O WELCOME (BOAS-VINDAS)
  static Future<void> playWelcomeSound() async {
    if (!_somAtivo) return;
    try {
      await _player.play(AssetSource('sounds/welcome.mp3'));
    } catch (e) {
      debugPrint("Erro ao tocar som de boas-vindas: $e");
    }
  }
  
  static Future<void> stopAll() async {
    await _player.stop();
  }
  
  static void dispose() {
    _player.dispose();
  }
}