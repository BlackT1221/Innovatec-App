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

  List<dynamic> _rankingPorArea = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarRanking();
  }

  Future<void> _cargarRanking() async {
    try {
      final res = await _dio.get("$baseUrl/evaluaciones/ranking");
      setState(() {
        _rankingPorArea = res.data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al cargar el ranking"), backgroundColor: Colors.red),
      );
    }
  }

  Widget _getMedalla(int index) {
    if (index == 0) return Text("🥇", style: TextStyle(fontSize: 24));
    if (index == 1) return Text("🥈", style: TextStyle(fontSize: 24));
    if (index == 2) return Text("🥉", style: TextStyle(fontSize: 24));
    return CircleAvatar(
      radius: 12,
      backgroundColor: Colors.grey.shade300,
      child: Text("${index + 1}", style: TextStyle(fontSize: 12, color: Colors.black87, fontWeight: FontWeight.bold)),
    );
  }

  void _mostrarTodosLosProyectos(String areaNombre, List<dynamic> proyectos) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    "Ranking: $areaNombre",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.senaGreenDark),
                    textAlign: TextAlign.center,
                  ),
                ),
                Divider(),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: proyectos.length,
                    itemBuilder: (context, index) {
                      final p = proyectos[index];
                      return ListTile(
                        leading: _getMedalla(index),
                        title: Text(p['nombre_proyecto'], style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("Trimestre ${p['trimestre']}"),
                        trailing: Text(
                          "${p['puntaje_final']}",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.senaGreen),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Tabla de Posiciones"),
        actions: [
          IconButton(icon: Icon(Icons.refresh), onPressed: _cargarRanking)
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: AppColors.senaGreen))
          : _rankingPorArea.isEmpty
              ? Center(child: Text("Aún no hay proyectos evaluados.", style: TextStyle(color: Colors.grey, fontSize: 16)))
              : ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: _rankingPorArea.length,
                  itemBuilder: (context, index) {
                    final areaData = _rankingPorArea[index];
                    final String areaNombre = areaData['area'];
                    final List<dynamic> proyectos = areaData['proyectos'];
                    
                    // Tomamos solo los 3 primeros para la vista principal
                    final top3 = proyectos.take(3).toList();

                    return Card(
                      elevation: 3,
                      margin: EdgeInsets.only(bottom: 20),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                            decoration: BoxDecoration(
                              color: AppColors.senaGreen,
                              borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
                            ),
                            child: Text(
                              areaNombre,
                              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ),
                          ...top3.asMap().entries.map((entry) {
                            int pos = entry.key;
                            var p = entry.value;
                            return ListTile(
                              leading: _getMedalla(pos),
                              title: Text(p['nombre_proyecto'], style: TextStyle(fontWeight: FontWeight.bold)),
                              trailing: Text(
                                "${p['puntaje_final']}",
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.senaGreenDark),
                              ),
                            );
                          }).toList(),
                          if (proyectos.length > 3) ...[
                            Divider(height: 1),
                            InkWell(
                              onTap: () => _mostrarTodosLosProyectos(areaNombre, proyectos),
                              borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Text(
                                  "Ver los ${proyectos.length} proyectos",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.blue.shade700, fontWeight: FontWeight.bold),
                                ),
                              ),
                            )
                          ] else
                            SizedBox(height: 8),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}