import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/constants.dart';
import '../core/session_manager.dart';
import 'qr_scanner_screen.dart';
import 'login_pin_screen.dart';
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
    setState(() => _isLoading = true);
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
          _asignaciones = response.data ?? [];
          _isLoading = false;
        });
      } catch (e) {
        setState(() => _isLoading = false);
      }
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _cerrarSesion() async {
    await SessionManager.cerrarSesion();
    Navigator.pushAndRemoveUntil(
      context, 
      MaterialPageRoute(builder: (context) => LoginPinScreen()), 
      (route) => false
    );
  }

  // WIDGET HELPER: Renders the project logo or a fallback placeholder avatar
  Widget _buildProjectLogo(String? logoUrl, String nombreProyecto) {
    const double size = 52.0;

    if (logoUrl != null && logoUrl.trim().isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          logoUrl,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildFallbackLogo(nombreProyecto, size),
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.senaGreen,
                  ),
                ),
              ),
            );
          },
        ),
      );
    }
    return _buildFallbackLogo(nombreProyecto, size);
  }

  Widget _buildFallbackLogo(String nombre, double size) {
    final inicial = nombre.isNotEmpty ? nombre[0].toUpperCase() : "P";
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.senaGreen.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.senaGreen.withOpacity(0.3), width: 1.5),
      ),
      child: Center(
        child: Text(
          inicial,
          style: TextStyle(
            color: AppColors.senaGreenDark,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
      ),
    );
  }

  // VISTA 1: MODO EVALUADOR
  Widget _buildEvaluadorMode() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Encabezado con Gradiente
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(20, 16, 20, 24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.senaGreenDark, AppColors.senaGreen],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(28), 
              bottomRight: Radius.circular(28)
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.senaGreen.withOpacity(0.25),
                blurRadius: 12,
                offset: Offset(0, 6),
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Bienvenido,", style: TextStyle(color: Colors.white70, fontSize: 15)),
                  if (_rolUsuario == "ADMINISTRADOR")
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white30),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.shield, color: Colors.white, size: 12),
                          SizedBox(width: 4),
                          Text(
                            "ADMINISTRADOR",
                            style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              SizedBox(height: 4),
              Text(
                _nombreEvaluador, 
                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Proyectos en Feria", 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)
              ),
              if (!_isLoading)
                Text(
                  "${_asignaciones.length} asignados",
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                )
            ],
          ),
        ),

        Expanded(
          child: _isLoading
              ? Center(child: CircularProgressIndicator(color: AppColors.senaGreen))
              : _asignaciones.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.assignment_outlined, size: 64, color: Colors.grey.shade400),
                          SizedBox(height: 12),
                          Text(
                            "No tienes grupos asignados aún.", 
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 16)
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      color: AppColors.senaGreen,
                      onRefresh: _cargarDatosYAsignaciones,
                      child: ListView.builder(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        itemCount: _asignaciones.length,
                        itemBuilder: (context, index) {
                          final item = _asignaciones[index];
                          final proyecto = item['proyecto'] ?? {};
                          final estado = item['estado'];
                          final puntaje = item['puntaje_final'];
                          bool procesada = estado == "PROCESADA";

                          return Card(
                            elevation: 2,
                            shadowColor: Colors.black.withOpacity(0.06),
                            margin: EdgeInsets.only(bottom: 14),
                            color: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(color: Colors.grey.shade200),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Fila Superior: Logo + Título + Badge Estado
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _buildProjectLogo(proyecto['logo_url'], proyecto['nombre_proyecto'] ?? ""),
                                      SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              proyecto['nombre_proyecto'] ?? "Sin Nombre",
                                              style: TextStyle(
                                                fontSize: 17, 
                                                fontWeight: FontWeight.bold, 
                                                color: AppColors.textPrimary,
                                                height: 1.2
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            SizedBox(height: 6),
                                            Row(
                                              children: [
                                                Icon(Icons.calendar_today_outlined, size: 13, color: AppColors.textSecondary),
                                                SizedBox(width: 4),
                                                Text(
                                                  "Trimestre ${proyecto['trimestre'] ?? 'N/A'}", 
                                                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13)
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Container(
                                        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: procesada ? Colors.green.shade50 : Colors.orange.shade50,
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(
                                            color: procesada ? Colors.green.shade300 : Colors.orange.shade300,
                                          ),
                                        ),
                                        child: Text(
                                          procesada ? "Evaluado" : "Pendiente",
                                          style: TextStyle(
                                            color: procesada ? Colors.green.shade800 : Colors.orange.shade800, 
                                            fontWeight: FontWeight.bold, 
                                            fontSize: 11
                                          ),
                                        ),
                                      )
                                    ],
                                  ),

                                  Divider(height: 24, color: Colors.grey.shade200),

                                  // Fila Inferior: Nota Final + Botón de Acción
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      if (puntaje != null)
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text("Nota Final", style: TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                                            Text(
                                              "$puntaje", 
                                              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.senaGreenDark)
                                            ),
                                          ],
                                        )
                                      else
                                        Row(
                                          children: [
                                            Icon(Icons.pending_actions, size: 16, color: Colors.grey),
                                            SizedBox(width: 4),
                                            Text("Sin calificar", style: TextStyle(color: Colors.grey.shade600, fontSize: 13, fontStyle: FontStyle.italic)),
                                          ],
                                        ),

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
                                          side: procesada ? BorderSide(color: AppColors.senaGreen, width: 1.5) : null,
                                          elevation: procesada ? 0 : 2,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
        elevation: 0,
        backgroundColor: AppColors.senaGreenDark,
        foregroundColor: Colors.white,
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
              unselectedItemColor: Colors.grey,
              backgroundColor: Colors.white,
              elevation: 8,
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