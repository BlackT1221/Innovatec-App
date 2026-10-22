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
        _programas = res.data;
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
        SnackBar(content: Text("Complete todos los campos requeridos")),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    List<Map<String, String>> aprendicesPayload = _aprendicesCtrls.map((mapa) {
      return {
        "documento_identidad": mapa["doc"]!.text.trim(),
        "nombre_completo": mapa["nombre"]!.text.trim(),
      };
    }).toList();

    Map<String, dynamic> payload = {
      "nombre_proyecto": _nombreProyectoCtrl.text.trim(),
      "programa_id": _selectedProgramaId,
      "trimestre": _trimestreCtrl.text.trim(),
      "logo_url": null,
      "aprendices": aprendicesPayload
    };

    try {
      await _dio.post("$baseUrl/grupos/", data: payload);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("¡Proyecto y aprendices registrados exitosamente!"), backgroundColor: AppColors.senaGreen),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Nuevo Proyecto Formativo")),
      body: _isLoadingProgramas
          ? Center(child: CircularProgressIndicator(color: AppColors.senaGreen))
          : Form(
              key: _formKey,
              child: ListView(
                padding: EdgeInsets.all(20),
                children: [
                  Text("Datos del Proyecto", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.senaGreenDark)),
                  SizedBox(height: 15),
                  TextFormField(
                    controller: _nombreProyectoCtrl,
                    decoration: InputDecoration(
                      labelText: "Nombre del Proyecto",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (v) => v == null || v.isEmpty ? "Campo requerido" : null,
                  ),
                  SizedBox(height: 15),
                  DropdownButtonFormField<String>(
                    value: _selectedProgramaId,
                    decoration: InputDecoration(
                      labelText: "Programa de Formación",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: _programas.map<DropdownMenuItem<String>>((p) {
                      return DropdownMenuItem<String>(
                        value: p['id'],
                        child: Text(p['nombre'], overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedProgramaId = val),
                    validator: (v) => v == null ? "Seleccione un programa" : null,
                  ),
                  SizedBox(height: 15),
                  TextFormField(
                    controller: _trimestreCtrl,
                    decoration: InputDecoration(
                      labelText: "Trimestre (Ej. Trimestre V)",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (v) => v == null || v.isEmpty ? "Campo requerido" : null,
                  ),
                  SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Aprendices Integrantes", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.senaGreenDark)),
                      IconButton(
                        icon: Icon(Icons.add_circle, color: AppColors.senaGreen, size: 28),
                        onPressed: _agregarCamposAprendiz,
                      )
                    ],
                  ),
                  SizedBox(height: 10),
                  ..._aprendicesCtrls.asMap().entries.map((entry) {
                    int idx = entry.key;
                    var ctrls = entry.value;
                    return Card(
                      margin: EdgeInsets.only(bottom: 15),
                      elevation: 1,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("Aprendiz ${idx + 1}", style: TextStyle(fontWeight: FontWeight.bold)),
                                if (_aprendicesCtrls.length > 1)
                                  IconButton(
                                    icon: Icon(Icons.remove_circle_outline, color: Colors.red),
                                    onPressed: () => _eliminarCamposAprendiz(idx),
                                  )
                              ],
                            ),
                            TextFormField(
                              controller: ctrls["doc"],
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(labelText: "Documento de Identidad"),
                              validator: (v) => v == null || v.isEmpty ? "Requerido" : null,
                            ),
                            TextFormField(
                              controller: ctrls["nombre"],
                              decoration: InputDecoration(labelText: "Nombre Completo"),
                              validator: (v) => v == null || v.isEmpty ? "Requerido" : null,
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                  SizedBox(height: 20),
                  _isSubmitting
                      ? Center(child: CircularProgressIndicator(color: AppColors.senaGreen))
                      : ElevatedButton.icon(
                          onPressed: _guardarGrupo,
                          icon: Icon(Icons.save),
                          label: Text("Registrar Proyecto Formativo"),
                        )
                ],
              ),
            ),
    );
  }
}