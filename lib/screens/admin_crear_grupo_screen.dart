import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/constants.dart';

class AdminCrearGrupoScreen extends StatefulWidget {
  @override
  _AdminCrearGrupoScreenState createState() => _AdminCrearGrupoScreenState();
}

class _AdminCrearGrupoScreenState extends State<AdminCrearGrupoScreen> {
  final _formKey = GlobalKey<FormState>();
  final Dio _dio = Dio();
  final String baseUrl = "https://innovatec-api.onrender.com/api/v1";

  final TextEditingController _nombreProyectoCtrl = TextEditingController();
  final TextEditingController _trimestreCtrl = TextEditingController();
  final TextEditingController _logoUrlCtrl = TextEditingController();

  List<dynamic> _programas = [];
  String? _selectedProgramaId;
  bool _isLoadingProgramas = true;
  bool _isSubmitting = false;

  // Lista dinámica de aprendices a inscribir en el grupo
  List<Map<String, TextEditingController>> _aprendicesCtrls = [];

  @override
  void initState() {
    super.initState();
    _cargarProgramas();
    _agregarCamposAprendiz(); // Agregar el primer aprendiz por defecto
  }

  Future<void> _cargarProgramas() async {
    try {
      final res = await _dio.get("$baseUrl/academico/programas");
      setState(() {
        _programas = res.data ?? [];
        _isLoadingProgramas = false;
      });
    } catch (e) {
      setState(() => _isLoadingProgramas = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al cargar programas de formación")),
      );
    }
  }

  void _agregarCamposAprendiz() {
    setState(() {
      _aprendicesCtrls.add({
        "doc": TextEditingController(),
        "nombre": TextEditingController(),
      });
    });
  }

  void _eliminarCamposAprendiz(int index) {
    if (_aprendicesCtrls.length > 1) {
      setState(() {
        _aprendicesCtrls.removeAt(index);
      });
    }
  }

  Future<void> _guardarGrupo() async {
    if (!_formKey.currentState!.validate() || _selectedProgramaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Por favor complete todos los campos requeridos"),
          backgroundColor: Colors.orange.shade800,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    List<Map<String, dynamic>> aprendicesPayload = _aprendicesCtrls.map((mapa) {
      return {
        "documento_identidad": mapa["doc"]!.text.trim(),
        "nombre_completo": mapa["nombre"]!.text.trim(),
      };
    }).toList();

    String? logoUrl = _logoUrlCtrl.text.trim();

    Map<String, dynamic> payload = {
      "nombre_proyecto": _nombreProyectoCtrl.text.trim(),
      "programa_id": _selectedProgramaId,
      "trimestre": _trimestreCtrl.text.trim(),
      "logo_url": logoUrl.isEmpty ? null : logoUrl,
      "aprendices": aprendicesPayload
    };

    try {
      await _dio.post("$baseUrl/grupos/", data: payload);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("¡Proyecto y aprendices registrados exitosamente!"), 
          backgroundColor: AppColors.senaGreen
        ),
      );
      Navigator.pop(context, true);
    } on DioException catch (e) {
      final msg = e.response?.data['detail'] ?? "Error al registrar el proyecto";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  // HELPER: Estilo uniforme de los TextInputs
  InputDecoration _customInputDecoration({
    required String labelText,
    required IconData icon,
    String? hintText,
  }) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      prefixIcon: Icon(icon, color: AppColors.senaGreen, size: 22),
      filled: true,
      fillColor: Colors.grey.shade50,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.senaGreen, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red.shade300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text("Nuevo Proyecto Formativo", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.senaGreenDark,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoadingProgramas
          ? Center(child: CircularProgressIndicator(color: AppColors.senaGreen))
          : Form(
              key: _formKey,
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, 20, 16, 40),
                children: [
                  // --- SECCIÓN 1: DATOS DEL PROYECTO ---
                  Card(
                    elevation: 2,
                    shadowColor: Colors.black12,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(18.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.rocket_launch_outlined, color: AppColors.senaGreenDark, size: 22),
                              SizedBox(width: 8),
                              Text(
                                "Información del Proyecto", 
                                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.senaGreenDark)
                              ),
                            ],
                          ),
                          Divider(height: 24, color: Colors.grey.shade200),
                          
                          // Nombre del proyecto
                          TextFormField(
                            controller: _nombreProyectoCtrl,
                            decoration: _customInputDecoration(
                              labelText: "Nombre del Proyecto", 
                              icon: Icons.assignment_outlined,
                              hintText: "Ej. MechTrace, Sistema de Gestión..."
                            ),
                            validator: (v) => v == null || v.trim().isEmpty ? "Ingrese el nombre del proyecto" : null,
                          ),
                          SizedBox(height: 16),

                          // Dropdown Programa de Formación (CON FIX DE OVERFLOW)
                          DropdownButtonFormField<String>(
                            isExpanded: true, // EVITA EL OVERFLOW HORIZONTAL
                            value: _selectedProgramaId,
                            decoration: _customInputDecoration(
                              labelText: "Programa de Formación", 
                              icon: Icons.school_outlined
                            ),
                            // Renderizado compacto cuando el item está seleccionado
                            selectedItemBuilder: (BuildContext context) {
                              return _programas.map<Widget>((p) {
                                final nombre = p['nombre'] ?? '';
                                final codigo = p['codigo_sofia'] != null ? "[${p['codigo_sofia']}] " : "";
                                return Text(
                                  "$codigo$nombre",
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                  style: TextStyle(color: AppColors.textPrimary),
                                );
                              }).toList();
                            },
                            // Lista desplegable
                            items: _programas.map<DropdownMenuItem<String>>((p) {
                              final nombre = p['nombre'] ?? '';
                              final codigo = p['codigo_sofia'] != null ? "[${p['codigo_sofia']}] " : "";
                              return DropdownMenuItem<String>(
                                value: p['id'],
                                child: Text(
                                  "$codigo$nombre",
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 2,
                                  style: TextStyle(fontSize: 14),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) => setState(() => _selectedProgramaId = val),
                            validator: (v) => v == null ? "Seleccione un programa" : null,
                          ),
                          SizedBox(height: 16),

                          // Trimestre y Logo URL
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  controller: _trimestreCtrl,
                                  decoration: _customInputDecoration(
                                    labelText: "Trimestre", 
                                    icon: Icons.calendar_today_outlined,
                                    hintText: "2026-4"
                                  ),
                                  validator: (v) => v == null || v.trim().isEmpty ? "Requerido" : null,
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                flex: 3,
                                child: TextFormField(
                                  controller: _logoUrlCtrl,
                                  keyboardType: TextInputType.url,
                                  decoration: _customInputDecoration(
                                    labelText: "URL Logo (Opcional)", 
                                    icon: Icons.image_outlined,
                                    hintText: "https://..."
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 20),

                  // --- SECCIÓN 2: APRENDICES INTEGRANTES ---
                  Card(
                    elevation: 2,
                    shadowColor: Colors.black12,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(18.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.groups_outlined, color: AppColors.senaGreenDark, size: 24),
                                  SizedBox(width: 8),
                                  Text(
                                    "Integrantes", 
                                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.senaGreenDark)
                                  ),
                                  SizedBox(width: 8),
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.senaGreen.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      "${_aprendicesCtrls.length}",
                                      style: TextStyle(color: AppColors.senaGreenDark, fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                  )
                                ],
                              ),
                              TextButton.icon(
                                onPressed: _agregarCamposAprendiz,
                                icon: Icon(Icons.add, size: 18, color: AppColors.senaGreen),
                                label: Text("Agregar", style: TextStyle(color: AppColors.senaGreen, fontWeight: FontWeight.bold)),
                              )
                            ],
                          ),
                          Divider(height: 16, color: Colors.grey.shade200),
                          SizedBox(height: 8),

                          // Lista Dinámica de Aprendices
                          ..._aprendicesCtrls.asMap().entries.map((entry) {
                            int idx = entry.key;
                            var ctrls = entry.value;

                            return Container(
                              margin: EdgeInsets.only(bottom: 14),
                              padding: EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade200),
                                boxShadow: [
                                  BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: Offset(0, 2))
                                ]
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 12,
                                            backgroundColor: AppColors.senaGreen.withOpacity(0.2),
                                            child: Text(
                                              "${idx + 1}", 
                                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.senaGreenDark)
                                            ),
                                          ),
                                          SizedBox(width: 8),
                                          Text("Aprendiz ${idx + 1}", style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                                        ],
                                      ),
                                      if (_aprendicesCtrls.length > 1)
                                        IconButton(
                                          constraints: BoxConstraints(),
                                          padding: EdgeInsets.zero,
                                          icon: Icon(Icons.delete_outline, color: Colors.red.shade400, size: 20),
                                          onPressed: () => _eliminarCamposAprendiz(idx),
                                          tooltip: "Eliminar aprendiz",
                                        )
                                    ],
                                  ),
                                  SizedBox(height: 12),
                                  TextFormField(
                                    controller: ctrls["doc"],
                                    keyboardType: TextInputType.number,
                                    decoration: _customInputDecoration(
                                      labelText: "Documento de Identidad", 
                                      icon: Icons.badge_outlined
                                    ),
                                    validator: (v) => v == null || v.trim().isEmpty ? "Requerido" : null,
                                  ),
                                  SizedBox(height: 10),
                                  TextFormField(
                                    controller: ctrls["nombre"],
                                    textCapitalization: TextCapitalization.words,
                                    decoration: _customInputDecoration(
                                      labelText: "Nombre Completo", 
                                      icon: Icons.person_outline
                                    ),
                                    validator: (v) => v == null || v.trim().isEmpty ? "Requerido" : null,
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 24),

                  // --- BOTÓN GUARDAR ---
                  _isSubmitting
                      ? Center(child: CircularProgressIndicator(color: AppColors.senaGreen))
                      : ElevatedButton.icon(
                          onPressed: _guardarGrupo,
                          icon: Icon(Icons.check_circle_outline, size: 20),
                          label: Text("Registrar Proyecto Formativo", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.senaGreen,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            elevation: 3,
                          ),
                        )
                ],
              ),
            ),
    );
  }
}

