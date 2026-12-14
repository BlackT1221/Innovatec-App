import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/constants.dart';
import 'admin_crear_grupo_screen.dart';

class AdminGruposScreen extends StatefulWidget {
  @override
  _AdminGruposScreenState createState() => _AdminGruposScreenState();
}

class _AdminGruposScreenState extends State<AdminGruposScreen> {
  final Dio _dio = Dio();
  final String baseUrl = "https://innovatec-api.onrender.com/api/v1";

  List<dynamic> _todosLosGrupos = [];
  List<dynamic> _gruposFiltrados = [];
  bool _isLoading = true;
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _cargarGrupos();
  }

  Future<void> _cargarGrupos() async {
    setState(() => _isLoading = true);
    try {
      final res = await _dio.get("$baseUrl/grupos/");
      setState(() {
        _todosLosGrupos = res.data ?? [];
        _filtrarGrupos(_searchQuery);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error al cargar la lista de proyectos"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _filtrarGrupos(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _gruposFiltrados = _todosLosGrupos;
      } else {
        _gruposFiltrados = _todosLosGrupos.where((grupo) {
          final nombre = (grupo['nombre_proyecto'] ?? '').toString().toLowerCase();
          final programa = (grupo['programa']?['nombre'] ?? '').toString().toLowerCase();
          final search = query.toLowerCase();
          return nombre.contains(search) || programa.contains(search);
        }).toList();
      }
    });
  }

  // Comprueba si un grupo ya cuenta con evaluación final procesada
  bool _esGrupoEvaluado(dynamic grupo) {
    if (grupo['evaluado'] != null) return grupo['evaluado'] == true;
    if (grupo['estado'] != null) return grupo['estado'] == "EVALUADO" || grupo['estado'] == "PROCESADA";
    return grupo['nota_promedio'] != null || grupo['puntaje_final'] != null;
  }

  // WIDGET HELPER: Avatar o Logo del Proyecto
  Widget _buildProjectLogo(String? logoUrl, String nombreProyecto) {
    const double size = 48.0;

    if (logoUrl != null && logoUrl.trim().isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          logoUrl,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildFallbackLogo(nombreProyecto, size),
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
            fontSize: 20,
          ),
        ),
      ),
    );
  }

  // CONSTRUCTOR DE LISTA DE PROYECTOS
  Widget _buildListaProyectos(List<dynamic> listaGrupos, {required bool esEvaluado}) {
    if (listaGrupos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              esEvaluado ? Icons.verified_outlined : Icons.pending_actions_outlined,
              size: 60,
              color: Colors.grey.shade300,
            ),
            SizedBox(height: 12),
            Text(
              esEvaluado ? "No hay proyectos evaluados aún" : "No hay proyectos pendientes",
              style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.senaGreen,
      onRefresh: _cargarGrupos,
      child: ListView.builder(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 80),
        itemCount: listaGrupos.length,
        itemBuilder: (context, index) {
          final grupo = listaGrupos[index];
          final String nombre = grupo['nombre_proyecto'] ?? 'Sin nombre';
          final String programaNombre = grupo['programa']?['nombre'] ?? 'Programa sin asignar';
          final String trimestre = grupo['trimestre'] ?? 'N/A';
          final String? logoUrl = grupo['logo_url'];
          final List aprendices = grupo['aprendices'] ?? [];
          final num? nota = grupo['nota_promedio'] ?? grupo['puntaje_final'];

          return Card(
            elevation: 2,
            shadowColor: Colors.black.withOpacity(0.05),
            margin: EdgeInsets.only(bottom: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Colors.grey.shade200),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Fila Superior: Logo + Título + Trimestre
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildProjectLogo(logoUrl, nombre),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nombre,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 4),
                            Text(
                              programaNombre,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.senaGreenDark,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: esEvaluado ? Colors.green.shade50 : Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: esEvaluado ? Colors.green.shade300 : Colors.orange.shade300,
                          ),
                        ),
                        child: Text(
                          esEvaluado ? "Evaluado" : "Pendiente",
                          style: TextStyle(
                            color: esEvaluado ? Colors.green.shade800 : Colors.orange.shade800,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),

                  Divider(height: 20, color: Colors.grey.shade200),

                  // Fila Inferior: Integrantes + Trimestre + Nota (Si aplica)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.groups_outlined, size: 16, color: AppColors.textSecondary),
                          SizedBox(width: 4),
                          Text(
                            "${aprendices.length} aprendices",
                            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                          ),
                          SizedBox(width: 12),
                          Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.textSecondary),
                          SizedBox(width: 4),
                          Text(
                            "Trimestre $trimestre",
                            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      if (esEvaluado && nota != null)
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.senaGreen.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Text(
                                "Nota: ",
                                style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                              ),
                              Text(
                                "$nota",
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.senaGreenDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Separar proyectos por estado
    final pendientes = _gruposFiltrados.where((g) => !_esGrupoEvaluado(g)).toList();
    final evaluados = _gruposFiltrados.where((g) => _esGrupoEvaluado(g)).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: AppBar(
          backgroundColor: AppColors.senaGreenDark,
          foregroundColor: Colors.white,
          elevation: 0,
          title: Text("Proyectos de la Feria", style: TextStyle(fontWeight: FontWeight.bold)),
          bottom: TabBar(
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            unselectedLabelStyle: TextStyle(fontWeight: FontWeight.normal),
            tabs: [
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Pendientes",style: TextStyle(color: Colors.white) ),
                    SizedBox(width: 6),
                    CircleAvatar(
                      radius: 10,
                      backgroundColor: Colors.orange,
                      child: Text(
                        "${pendientes.length}",
                        style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    )
                  ],
                ),
              ),
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Evaluados",style: TextStyle(color: Colors.white)),
                    SizedBox(width: 6),
                    CircleAvatar(
                      radius: 10,
                      backgroundColor: Colors.green,
                      child: Text(
                        "${evaluados.length}",
                        style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            // BARRA DE BÚSQUEDA
            Container(
              color: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: TextField(
                onChanged: _filtrarGrupos,
                decoration: InputDecoration(
                  hintText: "Buscar proyecto o programa...",
                  prefixIcon: Icon(Icons.search, color: AppColors.senaGreen),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            // PESTAÑAS CON LAS DOS LISTAS
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator(color: AppColors.senaGreen))
                  : TabBarView(
                      children: [
                        _buildListaProyectos(pendientes, esEvaluado: false),
                        _buildListaProyectos(evaluados, esEvaluado: true),
                      ],
                    ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () async {
            final creado = await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => AdminCrearGrupoScreen()),
            );
            if (creado == true) _cargarGrupos();
          },
          backgroundColor: AppColors.senaGreen,
          icon: Icon(Icons.add, color: Colors.white),
          label: Text("Nuevo Proyecto", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}