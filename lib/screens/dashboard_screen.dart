import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/constants.dart';
import '../core/session_manager.dart';
import 'qr_scanner_screen.dart';
import 'login_email_screen.dart';
import 'admin_dashboard_screen.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0; // 0 = Modo Evaluador, 1 = Modo Administrador
  List<dynamic> _asignaciones = [];
  bool _isLoading = true;
  String _nombreEvaluador = "";
  String _rolUsuario = "EVALUADOR";

  final Dio _dio = Dio();
  final String baseUrl = "https://innovatec-api.onrender.com/api/v1";

  @override
  void initState() {
    super.initState();
    _cargarDatosYAsignaciones();
  }

  Future<void> _cargarDatosYAsignaciones() async {
    final nombre = await SessionManager.getEvaluadorNombre();
    final id = await SessionManager.getEvaluadorId();
    final rol = await SessionManager.getEvaluadorRol();

    setState(() {
      _nombreEvaluador = nombre ?? "Instructor";
      _rolUsuario = rol ?? "EVALUADOR";
    });

    if (id != null) {
      try {
        final response = await _dio.get("$baseUrl/evaluadores/evaluador/$id/asignaciones");
        setState(() {
          _asignaciones = response.data;
          _isLoading = false;
        });
      } catch (e) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _cerrarSesion() async {
    await SessionManager.cerrarSesion();
    Navigator.pushAndRemoveUntil(
      context, 
      MaterialPageRoute(builder: (context) => LoginEmailScreen()), 
      (route) => false
    );
  }

  // VISTA 1: MODO EVALUADOR
  Widget _buildEvaluadorMode() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.senaGreen,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(30), 
              bottomRight: Radius.circular(30)
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Bienvenido,", style: TextStyle(color: Colors.white70, fontSize: 16)),
              Text(_nombreEvaluador, style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              if (_rolUsuario == "ADMINISTRADOR")
                Container(
                  margin: EdgeInsets.only(top: 6),
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    "ADMINISTRADOR",
                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              SizedBox(height: 10),
            ],
          ),
        ),
        
        Padding(
          padding: const EdgeInsets.all(20.0),
          child: Text("Proyectos en Feria:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        ),
        
        Expanded(
          child: _isLoading
              ? Center(child: CircularProgressIndicator(color: AppColors.senaGreen))
              : _asignaciones.isEmpty
                  ? Center(child: Text("No tienes grupos asignados aún.", style: TextStyle(color: AppColors.textSecondary, fontSize: 16)))
                  : RefreshIndicator(
                      color: AppColors.senaGreen,
                      onRefresh: _cargarDatosYAsignaciones,
                      child: ListView.builder(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _asignaciones.length,
                        itemBuilder: (context, index) {
                          final item = _asignaciones[index];
                          final proyecto = item['proyecto'];
                          final estado = item['estado'];
                          final puntaje = item['puntaje_final'];
                          bool procesada = estado == "PROCESADA";

                          return Card(
                            elevation: 0,
                            margin: EdgeInsets.only(bottom: 16),
                            color: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                              side: BorderSide(color: Colors.grey.shade200),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          proyecto['nombre_proyecto'],
                                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.senaGreenDark),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Container(
                                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: procesada ? Colors.green.shade50 : Colors.orange.shade50,
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(
                                            color: procesada ? Colors.green.shade200 : Colors.orange.shade200,
                                          ),
                                        ),
                                        child: Text(
                                          procesada ? "Evaluado" : "Pendiente",
                                          style: TextStyle(color: procesada ? Colors.green.shade700 : Colors.orange.shade700, fontWeight: FontWeight.bold, fontSize: 12),
                                        ),
                                      )
                                    ],
                                  ),
                                  SizedBox(height: 8),
                                  Text("Trimestre: ${proyecto['trimestre']}", style: TextStyle(color: AppColors.textSecondary)),
                                  SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      if (puntaje != null)
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text("Nota Final", style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                            Text("$puntaje", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                                          ],
                                        )
                                      else
                                        Text("Sin calificar", style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
                                        
                                      ElevatedButton.icon(
                                        onPressed: () async {
                                          final recargar = await Navigator.push(
                                            context, 
                                            MaterialPageRoute(builder: (context) => QrScannerScreen())
                                          );
                                          if (recargar == true) _cargarDatosYAsignaciones();
                                        },
                                        icon: Icon(Icons.qr_code_scanner, size: 18),
                                        label: Text(procesada ? "Re-Escanear" : "Escanear QR"),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: procesada ? Colors.white : AppColors.senaGreen,
                                          foregroundColor: procesada ? AppColors.senaGreen : Colors.white,
                                          side: procesada ? BorderSide(color: AppColors.senaGreen) : null,
                                          elevation: procesada ? 0 : 2,
                                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        ),
                                      )
                                    ],
                                  )
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    bool esAdmin = _rolUsuario == "ADMINISTRADOR";

    return Scaffold(
      appBar: AppBar(
        title: Text(_currentIndex == 0 ? "Mis Evaluaciones" : "Consola Admin", style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(Icons.logout), 
            onPressed: _cerrarSesion, 
            tooltip: "Cerrar Sesión"
          )
        ],
      ),
      body: _currentIndex == 0 ? _buildEvaluadorMode() : AdminDashboardScreen(),
      bottomNavigationBar: esAdmin
          ? BottomNavigationBar(
              currentIndex: _currentIndex,
              selectedItemColor: AppColors.senaGreen,
              onTap: (index) => setState(() => _currentIndex = index),
              items: [
                BottomNavigationBarItem(
                  icon: Icon(Icons.fact_check_outlined),
                  activeIcon: Icon(Icons.fact_check),
                  label: "Modo Evaluador",
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.admin_panel_settings_outlined),
                  activeIcon: Icon(Icons.admin_panel_settings),
                  label: "Modo Admin",
                ),
              ],
            )
          : null,
    );
  }
}