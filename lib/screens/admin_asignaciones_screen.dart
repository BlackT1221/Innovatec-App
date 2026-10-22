import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/constants.dart';

class AdminAsignacionesScreen extends StatefulWidget {
  @override
  _AdminAsignacionesScreenState createState() => _AdminAsignacionesScreenState();
}

class _AdminAsignacionesScreenState extends State<AdminAsignacionesScreen> {
  final Dio _dio = Dio();
  final String baseUrl = "https://innovatec-api.onrender.com/api/v1";

  // Datos
  List<dynamic> _evaluadores = [];
  List<dynamic> _gruposSinAsignar = [];
  
  // Estado del Evaluador Seleccionado
  String? _selectedEvaluadorId;
  List<dynamic> _asignacionesActuales = [];
  List<dynamic> _gruposCompatibles = [];
  String? _selectedGrupoCompatibleId;

  // Cargas
  bool _isLoadingGeneral = true;
  bool _isLoadingDetalle = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _cargarDatosBase();
  }

  Future<void> _cargarDatosBase() async {
    try {
      final resEvaluadores = await _dio.get("$baseUrl/evaluadores/");
      final resSinAsignar = await _dio.get("$baseUrl/grupos/estado/sin-asignar");

      setState(() {
        _evaluadores = resEvaluadores.data is List ? resEvaluadores.data : resEvaluadores.data['items'] ?? [];
        _gruposSinAsignar = resSinAsignar.data;
        _isLoadingGeneral = false;
      });
    } catch (e) {
      setState(() => _isLoadingGeneral = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error al cargar datos base")));
    }
  }

  Future<void> _cargarDetalleEvaluador(String evaluadorId) async {
    setState(() {
      _selectedEvaluadorId = evaluadorId;
      _isLoadingDetalle = true;
      _selectedGrupoCompatibleId = null;
    });

    try {
      // 1. Obtener asignaciones actuales
      final resActuales = await _dio.get("$baseUrl/evaluadores/evaluador/$evaluadorId/asignaciones");
      // 2. Obtener grupos compatibles que aún no tiene
      final resCompatibles = await _dio.get("$baseUrl/evaluadores/$evaluadorId/grupos-compatibles");

      setState(() {
        _asignacionesActuales = resActuales.data;
        _gruposCompatibles = resCompatibles.data;
        _isLoadingDetalle = false;
      });
    } catch (e) {
      setState(() => _isLoadingDetalle = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error al cargar el detalle del evaluador")));
    }
  }

  Future<void> _crearAsignacion() async {
    if (_selectedEvaluadorId == null || _selectedGrupoCompatibleId == null) return;
    setState(() => _isSubmitting = true);

    try {
      await _dio.post(
        "$baseUrl/evaluadores/asignar/",
        data: {"evaluador_id": _selectedEvaluadorId, "grupo_id": _selectedGrupoCompatibleId},
      );
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("¡Asignación creada!"), backgroundColor: AppColors.senaGreen));
      
      // Recargar la vista actual para reflejar cambios
      await _cargarDetalleEvaluador(_selectedEvaluadorId!);
      await _cargarDatosBase(); // Para actualizar la lista de "Sin asignar"
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error al crear asignación"), backgroundColor: Colors.red));
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  Future<void> _eliminarAsignacion(String asignacionId) async {
    bool confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Eliminar Asignación"),
        content: Text("¿Estás seguro de quitarle este proyecto al evaluador?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text("Cancelar")),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true), 
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text("Eliminar")
          )
        ],
      )
    ) ?? false;

    if (!confirm) return;

    try {
      await _dio.delete("$baseUrl/evaluadores/asignar/$asignacionId");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Asignación eliminada")));
      await _cargarDetalleEvaluador(_selectedEvaluadorId!);
      await _cargarDatosBase();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error al eliminar"), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text("Gestión de Asignaciones"),
          bottom: TabBar(
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.person), text: "Por Evaluador"),
              Tab(
                icon: Badge(
                  label: Text(_gruposSinAsignar.length.toString()),
                  isLabelVisible: _gruposSinAsignar.isNotEmpty,
                  child: Icon(Icons.warning_amber_rounded),
                ), 
                text: "Prioridad (Sin Asignar)"
              ),
            ],
          ),
        ),
        body: _isLoadingGeneral
            ? Center(child: CircularProgressIndicator(color: AppColors.senaGreen))
            : TabBarView(
                children: [
                  _buildPestanaEvaluador(),
                  _buildPestanaPendientes(),
                ],
              ),
      ),
    );
  }

  Widget _buildPestanaEvaluador() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. SELECTOR DE EVALUADOR
          DropdownButtonFormField<String>(
            value: _selectedEvaluadorId,
            decoration: InputDecoration(
              labelText: "Seleccione un Instructor",
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              prefixIcon: Icon(Icons.person_search),
            ),
            items: _evaluadores.map<DropdownMenuItem<String>>((e) {
              return DropdownMenuItem<String>(
                value: e['id'],
                child: Text("${e['nombre_completo']}"),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) _cargarDetalleEvaluador(val);
            },
          ),
          
          SizedBox(height: 20),

          // 2. DETALLE DEL EVALUADOR
          if (_selectedEvaluadorId != null)
            Expanded(
              child: _isLoadingDetalle
                  ? Center(child: CircularProgressIndicator(color: AppColors.senaGreen))
                  : ListView(
                      children: [
                        // A. ASIGNACIONES ACTUALES
                        Text("Proyectos ya asignados:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.senaGreenDark)),
                        SizedBox(height: 10),
                        _asignacionesActuales.isEmpty
                            ? Text("No tiene proyectos asignados.", style: TextStyle(color: Colors.grey))
                            : ListView.builder(
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                itemCount: _asignacionesActuales.length,
                                itemBuilder: (context, index) {
                                  final asig = _asignacionesActuales[index];
                                  final proy = asig['proyecto'];
                                  return Card(
                                    elevation: 1,
                                    margin: EdgeInsets.only(bottom: 8),
                                    child: ListTile(
                                      leading: Icon(Icons.check_circle, color: asig['estado'] == "PROCESADA" ? Colors.green : Colors.grey),
                                      title: Text(proy['nombre_proyecto'], style: TextStyle(fontWeight: FontWeight.bold)),
                                      subtitle: Text(asig['estado']),
                                      trailing: IconButton(
                                        icon: Icon(Icons.delete_outline, color: Colors.red),
                                        onPressed: () => _eliminarAsignacion(asig['asignacion_id']),
                                      ),
                                    ),
                                  );
                                }
                              ),

                        Divider(height: 40),

                        // B. AGREGAR NUEVA ASIGNACIÓN (SOLO COMPATIBLES)
                        Text("Asignar Nuevo Proyecto:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        SizedBox(height: 10),
                        if (_gruposCompatibles.isEmpty)
                          Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(8)),
                            child: Text("No hay más proyectos del área de especialidad de este instructor disponibles.", style: TextStyle(color: Colors.orange.shade800)),
                          )
                        else ...[
                          DropdownButtonFormField<String>(
                            value: _selectedGrupoCompatibleId,
                            isExpanded: true,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                            items: _gruposCompatibles.map<DropdownMenuItem<String>>((g) {
                              return DropdownMenuItem<String>(
                                value: g['id'],
                                child: Text("${g['nombre_proyecto']} (Trimestre ${g['trimestre']})", overflow: TextOverflow.ellipsis),
                              );
                            }).toList(),
                            onChanged: (val) => setState(() => _selectedGrupoCompatibleId = val),
                            hint: Text("Seleccione grupo compatible"),
                          ),
                          SizedBox(height: 15),
                          _isSubmitting
                              ? Center(child: CircularProgressIndicator())
                              : ElevatedButton.icon(
                                  onPressed: _selectedGrupoCompatibleId == null ? null : _crearAsignacion,
                                  icon: Icon(Icons.add_task),
                                  label: Text("Asignar Proyecto al Instructor"),
                                )
                        ]
                      ],
                    ),
            )
        ],
      ),
    );
  }

  Widget _buildPestanaPendientes() {
    if (_gruposSinAsignar.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.celebration, size: 80, color: AppColors.senaGreen),
            SizedBox(height: 16),
            Text("¡Excelente!", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text("Todos los proyectos tienen al menos un evaluador.", style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: _gruposSinAsignar.length,
      itemBuilder: (context, index) {
        final g = _gruposSinAsignar[index];
        return Card(
          elevation: 2,
          margin: EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: EdgeInsets.all(16),
            leading: CircleAvatar(backgroundColor: Colors.red.shade100, child: Icon(Icons.warning, color: Colors.red)),
            title: Text(g['nombre_proyecto'], style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 4),
                Text("Programa: ${g['programa']}"),
                Text("Trimestre: ${g['trimestre']}"),
              ],
            ),
            trailing: OutlinedButton(
              onPressed: () {
                // Cambia automáticamente a la pestaña de gestión para que el admin lo asigne
                DefaultTabController.of(context).animateTo(0);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Busca un evaluador del área de ${g['programa']}")));
              },
              child: Text("Solucionar"),
            ),
          ),
        );
      },
    );
  }
}