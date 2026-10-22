import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/constants.dart';

class AdminCrearAreaScreen extends StatefulWidget {
  @override
  _AdminCrearAreaScreenState createState() => _AdminCrearAreaScreenState();
}

class _AdminCrearAreaScreenState extends State<AdminCrearAreaScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nombreCtrl = TextEditingController();
  final Dio _dio = Dio();
  final String baseUrl = "https://innovatec-api.onrender.com/api/v1";
  bool _isSubmitting = false;

  Future<void> _guardarArea() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    try {
      await _dio.post(
        "$baseUrl/academico/areas/",
        data: {"nombre": _nombreCtrl.text.trim()},
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Área creada exitosamente"), backgroundColor: AppColors.senaGreen),
      );
      Navigator.pop(context);
    } on DioException catch (e) {
      final msg = e.response?.data['detail'] ?? "Error al crear el área";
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
      appBar: AppBar(title: Text("Nueva Área de Conocimiento")),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nombreCtrl,
                decoration: InputDecoration(
                  labelText: "Nombre del Área",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (v) => v == null || v.isEmpty ? "Requerido" : null,
              ),
              SizedBox(height: 20),
              _isSubmitting
                  ? Center(child: CircularProgressIndicator(color: AppColors.senaGreen))
                  : ElevatedButton.icon(
                      onPressed: _guardarArea,
                      icon: Icon(Icons.save),
                      label: Text("Guardar Área"),
                    )
            ],
          ),
        ),
      ),
    );
  }
}