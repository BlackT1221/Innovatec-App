import 'package:flutter/material.dart';
import 'package:innovatec_app/screens/admin_listar_grupos_screen.dart';
import '../core/constants.dart';
import 'admin_asignaciones_screen.dart';
import 'admin_plantillas_csv_screen.dart';
import 'admin_crear_area_screen.dart';
import 'admin_crear_programa_screen.dart';
import 'admin_crear_evaluador_screen.dart';
import 'admin_qr_export_screen.dart';
import 'admin_ranking_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Al quitar el Scaffold y AppBar, esta vista se integra perfectamente 
    // dentro del BottomNavigationBar de DashboardScreen.
    return GridView.count(
      padding: EdgeInsets.all(20),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        _buildMenuCard(
          context,
          title: "Nuevo Evaluador",
          subtitle: "Registrar instructor",
          icon: Icons.person_add,
          color: Colors.teal.shade700,
          screen: AdminCrearEvaluadorScreen(),
        ),
        _buildMenuCard(
          context,
          title: "Proyectos",
          subtitle: "Crear y listar grupos y aprendices",
          icon: Icons.group_add,
          color: Colors.blue.shade700,
          screen: AdminGruposScreen(),
        ),
        _buildMenuCard(
          context,
          title: "Asignar",
          subtitle: "Vincular grupo y evaluador",
          icon: Icons.assignment_ind,
          color: Colors.orange.shade800,
          screen: AdminAsignacionesScreen(),
        ),
        _buildMenuCard(
          context,
          title: "Importar Rúbrica",
          subtitle: "Carga CSV de criterios",
          icon: Icons.file_upload,
          color: AppColors.senaGreenDark,
          screen: AdminPlantillasCsvScreen(),
        ),
        _buildMenuCard(
          context,
          title: "Nueva Área",
          subtitle: "Áreas de conocimiento",
          icon: Icons.category,
          color: Colors.purple.shade600,
          screen: AdminCrearAreaScreen(),
        ),
        _buildMenuCard(
          context,
          title: "Nuevo Programa",
          subtitle: "Programas de formación",
          icon: Icons.school,
          color: Colors.red.shade700,
          screen: AdminCrearProgramaScreen(),
        ),
        _buildMenuCard(
          context,
          title: "Exportar QR",
          subtitle: "Generar códigos QR para stans",
          icon: Icons.qr_code_2,
          color: Colors.green.shade700,
          screen: AdminQrExportScreen(),
        ),
        _buildMenuCard(
          context,
          title: "Ranking",
          subtitle: "Top proyectos por área",
          icon: Icons.emoji_events,
          color: Colors.amber.shade600,
          screen: AdminRankingScreen(),
        ),
      ],
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Widget screen,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: color.withOpacity(0.1),
                child: Icon(icon, color: color, size: 28),
              ),
              SizedBox(height: 10),
              Text(title, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              SizedBox(height: 4),
              Text(subtitle, textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}