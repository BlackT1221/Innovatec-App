import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/constants.dart';

class AdminCrearProgramaScreen extends StatefulWidget {
  @override
  _AdminCrearProgramaScreenState createState() =>
      _AdminCrearProgramaScreenState();
}

class _AdminCrearProgramaScreenState extends State<AdminCrearProgramaScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nombreCtrl = TextEditingController();
  final TextEditingController _codigoSofiaCtrl = TextEditingController();
  final Dio _dio = Dio();
  final String baseUrl = "https://innovatec-api.onrender.com/api/v1";

  List<dynamic> _areas = [];
  String? _selectedAreaId;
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
        // Manejamos posible paginación
        _areas = res.data is List ? res.data : res.data['items'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _guardarPrograma() async {
    if (!_formKey.currentState!.validate() || _selectedAreaId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Complete todos los campos")));
      return;
    }
    setState(() => _isSubmitting = true);

    try {
      await _dio.post(
        "$baseUrl/academico/programas/",
        data: {"codigo_sofia": _codigoSofiaCtrl.text.trim(), "nombre": _nombreCtrl.text.trim(), "area_id": _selectedAreaId},
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Programa creado exitosamente"),
          backgroundColor: AppColors.senaGreen,
        ),
      );
      Navigator.pop(context);
    } on DioException catch (e) {
      final msg = e.response?.data['detail'] ?? "Error al crear el programa";
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Nuevo Programa de Formación")),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: AppColors.senaGreen))
          : Form(
              key: _formKey,
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _codigoSofiaCtrl,
                      decoration: InputDecoration(
                        labelText: "Código del Programa (Sofia Plus)",
                        prefixIcon: Icon(Icons.numbers),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) => value!.isEmpty
                          ? "Ingrese el código de Sofia Plus"
                          : null,
                    ),
                    TextFormField(
                      controller: _nombreCtrl,
                      decoration: InputDecoration(
                        labelText: "Nombre del Programa (Ej. ADSO)",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (v) =>
                          v == null || v.isEmpty ? "Requerido" : null,
                    ),
                    SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      value: _selectedAreaId,
                      decoration: InputDecoration(
                        labelText: "Área de Conocimiento",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: _areas.map<DropdownMenuItem<String>>((a) {
                        return DropdownMenuItem<String>(
                          value: a['id'],
                          child: Text(a['nombre']),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedAreaId = val),
                    ),
                    SizedBox(height: 30),
                    _isSubmitting
                        ? Center(
                            child: CircularProgressIndicator(
                              color: AppColors.senaGreen,
                            ),
                          )
                        : ElevatedButton.icon(
                            onPressed: _guardarPrograma,
                            icon: Icon(Icons.save),
                            label: Text("Guardar Programa"),
                          ),
                  ],
                ),
              ),
            ),
    );
  }
}
