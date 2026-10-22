import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import '../core/constants.dart';

class AdminPlantillasCsvScreen extends StatefulWidget {
  const AdminPlantillasCsvScreen({super.key});

  @override
  AdminPlantillasCsvScreenState createState() => AdminPlantillasCsvScreenState();
}

class AdminPlantillasCsvScreenState extends State<AdminPlantillasCsvScreen> {
  PlatformFile? _archivoSeleccionado;
  bool _isUploading = false;
  Map<String, dynamic>? _resultado;
  final Dio _dio = Dio();
  final String baseUrl = "https://innovatec-api.onrender.com/api/v1";

  Future<void> _seleccionarArchivo() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );

    if (files.isNotEmpty) {
      setState(() {
        _archivoSeleccionado = files.first;
        _resultado = null;
      });
    }
  }

  Future<void> _subirCsvPlantillas() async {
    if (_archivoSeleccionado == null || _archivoSeleccionado!.path == null) return;

    setState(() => _isUploading = true);

    try {
      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(
          _archivoSeleccionado!.path!,
          filename: _archivoSeleccionado!.name,
        ),
      });

      final response = await _dio.post(
        "$baseUrl/plantillas/cargar-csv",
        data: formData,
      );

      setState(() {
        _resultado = response.data;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.response?.data['detail'] ?? "Error subiendo archivo",
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Importar Rúbricas (CSV)")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
                side: BorderSide(color: Colors.grey.shade300),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Icon(Icons.rule, size: 60, color: AppColors.senaGreen),
                    SizedBox(height: 10),
                    Text(
                      _archivoSeleccionado != null
                          ? _archivoSeleccionado!.name
                          : "Seleccione el CSV con los criterios de la rúbrica",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 20),
                    OutlinedButton.icon(
                      onPressed: _seleccionarArchivo,
                      icon: Icon(Icons.folder_open),
                      label: Text("Buscar CSV"),
                    )
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            if (_archivoSeleccionado != null)
              _isUploading
                  ? Center(child: CircularProgressIndicator(color: AppColors.senaGreen))
                  : ElevatedButton.icon(
                      onPressed: _subirCsvPlantillas,
                      icon: Icon(Icons.cloud_upload),
                      label: Text("Procesar Rúbrica"),
                    ),
            SizedBox(height: 20),
            if (_resultado != null) ...[
              Text(
                _resultado!['mensaje'],
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green[800]),
              ),
              SizedBox(height: 10),
              if ((_resultado!['errores'] as List).isNotEmpty) ...[
                Text("Observaciones / Errores:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red[800])),
                Expanded(
                  child: ListView.builder(
                    itemCount: _resultado!['errores'].length,
                    itemBuilder: (context, index) {
                      return Text("• ${_resultado!['errores'][index]}", style: TextStyle(color: Colors.red[700], fontSize: 13));
                    },
                  ),
                )
              ]
            ]
          ],
        ),
      ),
    );
  }
}