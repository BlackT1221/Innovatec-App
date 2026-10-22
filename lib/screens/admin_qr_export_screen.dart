import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../core/constants.dart';

class AdminQrExportScreen extends StatefulWidget {
  @override
  _AdminQrExportScreenState createState() => _AdminQrExportScreenState();
}

class _AdminQrExportScreenState extends State<AdminQrExportScreen> {
  final Dio _dio = Dio();
  final String baseUrl = "https://innovatec-api.onrender.com/api/v1";

  List<dynamic> _grupos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarGrupos();
  }

  Future<void> _cargarGrupos() async {
    try {
      final res = await _dio.get("$baseUrl/grupos/");
      setState(() {
        _grupos = res.data is List ? res.data : res.data['items'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al cargar los grupos")),
      );
    }
  }

  Future<void> _exportarQR(String grupoId, String nombreProyecto) async {
    try {
      // 1. Crear el dibujante del QR
      final painter = QrPainter(
        data: grupoId,
        version: QrVersions.auto,
        errorCorrectionLevel: QrErrorCorrectLevel.Q,
        color: const Color(0xFF000000), // QR en negro
        emptyColor: const Color(0xFFFFFFFF), // Fondo blanco
        gapless: true,
      );

      // 2. Generar la imagen en memoria (resolución 1024x1024)
      final picData = await painter.toImageData(1024, format: ui.ImageByteFormat.png);
      if (picData == null) throw Exception("Error generando imagen");

      // 3. Guardar temporalmente en el dispositivo
      final tempDir = await getTemporaryDirectory();
      
      // Limpiar el nombre del archivo (quitar espacios y caracteres raros)
      final nombreLimpio = nombreProyecto.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
      final file = File('${tempDir.path}/QR_$nombreLimpio.png');
      
      await file.writeAsBytes(picData.buffer.asUint8List());

      // 4. Abrir menú nativo para compartir/guardar (ShareSheet)
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Código QR para el stand del proyecto: $nombreProyecto',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al exportar el QR: $e"), backgroundColor: Colors.red),
      );
    }
  }

void _mostrarDialogoQR(Map<String, dynamic> grupo) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          grupo['nombre_proyecto'],
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        // LA SOLUCIÓN: Envolver el Column en un SizedBox con un ancho definido
        content: SizedBox(
          width: MediaQuery.of(context).size.width * 0.8, // 80% del ancho de la pantalla
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Trimestre ${grupo['trimestre']}", style: TextStyle(color: Colors.grey)),
              SizedBox(height: 20),
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: AppColors.senaGreen, width: 3),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: QrImageView(
                  data: grupo['id'],
                  version: QrVersions.auto,
                  size: 200.0,
                  backgroundColor: Colors.white,
                ),
              ),
              SizedBox(height: 10),
              Text("ID: ${grupo['id']}", style: TextStyle(fontSize: 9, color: Colors.grey)),
            ],
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text("Cerrar", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              _exportarQR(grupo['id'], grupo['nombre_proyecto']);
            },
            icon: Icon(Icons.share),
            label: Text("Guardar / Compartir"),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.senaGreen, padding: EdgeInsets.symmetric(horizontal: 10, vertical: 12)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Códigos QR de Stands")),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: AppColors.senaGreen))
          : _grupos.isEmpty
              ? Center(child: Text("No hay proyectos registrados aún.", style: TextStyle(fontSize: 16, color: Colors.grey)))
              : ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: _grupos.length,
                  itemBuilder: (context, index) {
                    final grupo = _grupos[index];
                    return Card(
                      elevation: 2,
                      margin: EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade300)
                          ),
                          child: Icon(Icons.qr_code_2, size: 30, color: AppColors.textPrimary),
                        ),
                        title: Text(grupo['nombre_proyecto'], style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("Trimestre ${grupo['trimestre']}"),
                        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                        onTap: () => _mostrarDialogoQR(grupo),
                      ),
                    );
                  },
                ),
    );
  }
}