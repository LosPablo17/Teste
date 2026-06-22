import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ChoicePage extends StatelessWidget {
  const ChoicePage({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmall = size.width < 600;
    
    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(isSmall ? 24 : 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                Container(
                  width: isSmall ? 100 : 120,
                  height: isSmall ? 100 : 120,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00C3FF), Color(0xFF0084FF)],
                    ),
                    borderRadius: BorderRadius.circular(isSmall ? 25 : 30),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00C3FF).withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(isSmall ? 25 : 30),
                    child: Image.asset(
                      'assets/icon/icon.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(Icons.store, color: Colors.white, size: 50),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                
                // Título
                Text(
                  "SmartStock",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: isSmall ? 28 : 34,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                
                // Subtítulo
                Text(
                  "Gestão de Inventário",
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: isSmall ? 14 : 16,
                  ),
                ),
                const SizedBox(height: 48),
                
                // Botão ENTRAR
                SizedBox(
                  width: double.infinity,
                  height: isSmall ? 55 : 60,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, '/login');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00C3FF),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(isSmall ? 12 : 14),
                      ),
                    ),
                    child: const Text(
                      "ENTRAR",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Botão CRIAR CONTA
                SizedBox(
                  width: double.infinity,
                  height: isSmall ? 55 : 60,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, '/criar_conta');
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF00C3FF), width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(isSmall ? 12 : 14),
                      ),
                    ),
                    child: const Text(
                      "CRIAR CONTA",
                      style: TextStyle(
                        color: Color(0xFF00C3FF),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Versão
                Text(
                  "Versão 1.0.0",
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: isSmall ? 11 : 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}