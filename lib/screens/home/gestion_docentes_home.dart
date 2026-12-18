import 'dart:io';

import 'package:flutter/material.dart';
import '../categorias/categorias_list_screen.dart';
import '../departamentos/departamentos_list_screen.dart';
import '../regimen/regimen_list_screen.dart';
import '../docentes/docentes_list_screen.dart';

class GestionDocentesHome extends StatelessWidget {
  const GestionDocentesHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // 🔵 Encabezado azul con flecha y título
            _buildHeader(context),

            const SizedBox(height: 30),

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildBigButton(
                      icon: Icons.desktop_mac_outlined,
                      title: "DOCENTES",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DocentesListScreen(),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 20),

                    _buildBigButton(
                      icon: Icons.grid_view_outlined,
                      title: "CATEGORÍA DE DOCENTES",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CategoriasListScreen(),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 25),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 25),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildSmallButton(
                              icon: Icons.account_balance_outlined,
                              title: "RÉGIMEN DE\nDOCENTES",
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const RegimenListScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: _buildSmallButton(
                              icon: Icons.school_outlined,
                              title: "DEPARTAMENTOS\nACADÉMICOS",
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const DepartamentosListScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // *************************************************************
  // HEADER
  // *************************************************************
  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0A6DFF), Color(0xFF1FA0FF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator,
            child: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
          ),
          const Spacer(),
          const Text(
            "GESTIÓN DE\nDOCENTES",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(flex: 2),
        ],
      ),
    );
  }

  // *************************************************************
  // BOTÓN GRANDE
  // *************************************************************
  Widget _buildBigButton({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 270,
        height: 150,
        decoration: _gradientBox(),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 55, color: Colors.white.withOpacity(0.9)),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.fade,
              style: TextStyle(
                color: Colors.white.withOpacity(0.95),
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // *************************************************************
  // BOTÓN PEQUEÑO (GRID)
  // *************************************************************
  Widget _buildSmallButton({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 130,
        decoration: _gradientBox(),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 42, color: Colors.white.withOpacity(0.9)),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.fade,
              style: TextStyle(
                color: Colors.white.withOpacity(0.95),
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // *************************************************************
  // GRADIENTE GLOBAL
  // *************************************************************
  BoxDecoration _gradientBox() {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: const LinearGradient(
        colors: [Color(0xFF13BFF5), Color(0xFF0A72FF)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
  }
}
