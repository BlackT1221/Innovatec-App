import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/constants.dart';

class AdminRankingScreen extends StatefulWidget {
  @override
  _AdminRankingScreenState createState() => _AdminRankingScreenState();
}

class _AdminRankingScreenState extends State<AdminRankingScreen> {
  final Dio _dio = Dio();
  final String baseUrl = "https://innovatec-api.onrender.com/api/v1";

  List<dynamic> _rankingPorAreas = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarRanking();
  }

  Future<void> _cargarRanking() async {
    setState(() => _isLoading = true);
    try {
      final response = await _dio.get("$baseUrl/evaluaciones/ranking");
      setState(() {
        _rankingPorAreas = response.data ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error al obtener el ranking de proyectos"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // WIDGET HELPER: Avatar / Logo del Proyecto
  Widget _buildProjectLogo(String? logoUrl, String nombreProyecto) {
    const double size = 44.0;
    if (logoUrl != null && logoUrl.trim().isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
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
        color: AppColors.senaGreen.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Text(
          inicial,
          style: TextStyle(
            color: AppColors.senaGreenDark,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
    );
  }

  // Medallas o insignias para los 3 primeros lugares
  Widget _buildPosicionBadge(int posicion) {
    if (posicion == 1) {
      return Container(
        padding: EdgeInsets.all(6),
        decoration: BoxDecoration(color: Colors.amber.shade100, shape: BoxShape.circle),
        child: Icon(Icons.emoji_events, color: Colors.amber.shade800, size: 20),
      );
    } else if (posicion == 2) {
      return Container(
        padding: EdgeInsets.all(6),
        decoration: BoxDecoration(color: Colors.grey.shade200, shape: BoxShape.circle),
        child: Icon(Icons.emoji_events, color: Colors.grey.shade700, size: 20),
      );
    } else if (posicion == 3) {
      return Container(
        padding: EdgeInsets.all(6),
        decoration: BoxDecoration(color: Colors.orange.shade100, shape: BoxShape.circle),
        child: Icon(Icons.emoji_events, color: Colors.brown.shade400, size: 20),
      );
    }
    return Container(
      width: 32,
      alignment: Alignment.center,
      child: Text(
        "#$posicion",
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text("Ranking por Áreas", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.senaGreenDark,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: AppColors.senaGreen))
          : _rankingPorAreas.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.leaderboard_outlined, size: 64, color: Colors.grey.shade400),
                      SizedBox(height: 12),
                      Text("Aún no hay resultados de evaluación disponibles", style: TextStyle(color: AppColors.textSecondary)),
                    ],
                  ),
                )
              : RefreshIndicator(
                  color: AppColors.senaGreen,
                  onRefresh: _cargarRanking,
                  child: ListView.builder(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 30),
                    itemCount: _rankingPorAreas.length,
                    itemBuilder: (context, indexArea) {
                      final areaData = _rankingPorAreas[indexArea];
                      final String areaNombre = areaData['area'] ?? 'General';
                      final List proyectos = areaData['proyectos'] ?? [];

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ENCABEZADO DE ÁREA DE CONOCIMIENTO
                          Padding(
                            padding: const EdgeInsets.only(left: 4, top: 12, bottom: 8),
                            child: Row(
                              children: [
                                Icon(Icons.category_outlined, color: AppColors.senaGreenDark, size: 18),
                                SizedBox(width: 8),
                                Text(
                                  areaNombre,
                                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.senaGreenDark),
                                ),
                              ],
                            ),
                          ),

                          // LISTA DE PROYECTOS POSICIONADOS
                          ...proyectos.asMap().entries.map((entry) {
                            int pos = entry.key + 1;
                            var p = entry.value;
                            final num promedio = p['puntaje_final'] ?? 0.0;
                            final int numJurados = p['total_evaluaciones'] ?? 1;

                            return Card(
                              elevation: pos <= 3 ? 3 : 1,
                              shadowColor: Colors.black12,
                              margin: EdgeInsets.only(bottom: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(
                                  color: pos == 1 ? Colors.amber.shade300 : Colors.grey.shade200,
                                  width: pos == 1 ? 1.5 : 1,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                child: Row(
                                  children: [
                                    // Insignia de posición (#1, #2, #3...)
                                    _buildPosicionBadge(pos),
                                    SizedBox(width: 10),

                                    // Logo del proyecto
                                    _buildProjectLogo(p['logo_url'], p['nombre_proyecto'] ?? ""),
                                    SizedBox(width: 12),

                                    // Título y detalles
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            p['nombre_proyecto'] ?? "Sin Nombre",
                                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Text(
                                                "Trimestre ${p['trimestre'] ?? 'N/A'}",
                                                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                              ),
                                              SizedBox(width: 8),
                                              // Indicador de número de jurados
                                              Container(
                                                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                                decoration: BoxDecoration(
                                                  color: Colors.blue.shade50,
                                                  borderRadius: BorderRadius.circular(6),
                                                  border: Border.all(color: Colors.blue.shade200),
                                                ),
                                                child: Text(
                                                  "$numJurados ${numJurados == 1 ? 'jurado' : 'jurados'}",
                                                  style: TextStyle(fontSize: 10, color: Colors.blue.shade800, fontWeight: FontWeight.bold),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Nota Promedio Final
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text("Promedio", style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                                        Text(
                                          "$promedio",
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.senaGreenDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                          SizedBox(height: 12),
                        ],
                      );
                    }),
            ),
    );
  }
}