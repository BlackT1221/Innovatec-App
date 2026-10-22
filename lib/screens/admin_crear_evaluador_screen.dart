import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/constants.dart';

class AdminCrearEvaluadorScreen extends StatefulWidget {
  @override
  _AdminCrearEvaluadorScreenState createState() => _AdminCrearEvaluadorScreenState();
}

class _AdminCrearEvaluadorScreenState extends State<AdminCrearEvaluadorScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nombreCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  
  final Dio _dio = Dio();
  final String baseUrl = "https://innovatec-api.onrender.com/api/v1";

  List<dynamic> _areas = [];
  List<String> _selectedAreasIds = [];
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _cargarAreas();
  }

  Future<void> _cargarAreas() async {
    try {
      final res = await _dio.get("$baseUrl/academico/areas");
      setState(() {
        _areas = res.data is List ? res.data : res.data['items'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _guardarEvaluador() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedAreasIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Seleccione al menos un área de conocimiento")));
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await _dio.post(
        "$baseUrl/evaluadores/",
        data: {
          "nombre_completo": _nombreCtrl.text.trim(),
          "email": _emailCtrl.text.trim(),
          "areas_ids": _selectedAreasIds
        },
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Evaluador registrado exitosamente"), backgroundColor: AppColors.senaGreen),
      );
      Navigator.pop(context);
    } on DioException catch (e) {
      final msg = e.response?.data['detail'] ?? "Error al registrar el evaluador";
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Registrar Evaluador")),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: AppColors.senaGreen))
          : Form(
              key: _formKey,
              child: ListView(
                padding: EdgeInsets.all(20),
                children: [
                  TextFormField(
                    controller: _nombreCtrl,
                    decoration: InputDecoration(
                      labelText: "Nombre Completo",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (v) => v == null || v.isEmpty ? "Requerido" : null,
                  ),
                  SizedBox(height: 15),
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: "Correo Electrónico",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (v) => v == null || !v.contains("@") ? "Correo inválido" : null,
                  ),
                  SizedBox(height: 20),
                  Text("Áreas de Especialidad:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  SizedBox(height: 10),
                  ..._areas.map((area) {
                    return CheckboxListTile(
                      title: Text(area['nombre']),
                      value: _selectedAreasIds.contains(area['id']),
                      activeColor: AppColors.senaGreen,
                      onChanged: (bool? selected) {
                        setState(() {
                          if (selected == true) {
                            _selectedAreasIds.add(area['id']);
                          } else {
                            _selectedAreasIds.remove(area['id']);
                          }
                        });
                      },
                    );
                  }).toList(),
                  SizedBox(height: 30),
                  _isSubmitting
                      ? Center(child: CircularProgressIndicator(color: AppColors.senaGreen))
                      : ElevatedButton.icon(
                          onPressed: _guardarEvaluador,
                          icon: Icon(Icons.person_add),
                          label: Text("Guardar Evaluador"),
                        )
                ],
              ),
            ),
    );
  }
}