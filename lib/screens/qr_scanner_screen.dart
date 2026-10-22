import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/evaluation_service.dart';
import '../core/session_manager.dart';
import '../core/constants.dart';
import 'evaluation_form_screen.dart';

class QrScannerScreen extends StatefulWidget {
  @override
  _QrScannerScreenState createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final EvaluationService _evalService = EvaluationService();
  bool _isProcessing = false;
  MobileScannerController cameraController = MobileScannerController();

  Future<void> _procesarQrLeido(String grupoId) async {
    if (_isProcessing) return; // Evitar lecturas duplicadas
    setState(() => _isProcessing = true);

    try {
      final evaluadorId = await SessionManager.getEvaluadorId();
      if (evaluadorId == null) throw Exception("Sesión inválida.");

      // Llamar al backend para validar y traer la rúbrica
      final data = await _evalService.desbloquearFormulario(grupoId, evaluadorId);

      // Detener cámara y navegar al formulario
      cameraController.stop();
      
      // Navigate.pushReplacement para que no pueda volver a la cámara sin querer
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => EvaluationFormScreen(
            grupoId: grupoId,
            evaluadorId: evaluadorId,
            datosFormulario: data,
          ),
        ),
      );
    } catch (e) {
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
      // Retardar un poco antes de permitir otra lectura tras un error
      await Future.delayed(Duration(seconds: 2));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Escanear Stand'),
        actions: [
          ValueListenableBuilder(
            valueListenable: cameraController,
            builder: (context, state, child) {
              final isTorchOn = state.torchState == TorchState.on;
              return IconButton(
                icon: Icon(isTorchOn ? Icons.flash_on : Icons.flash_off),
                onPressed: () => cameraController.toggleTorch(),
              );
            },
          )
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: cameraController,
            onDetect: (capture) {
              final List<Barcode> barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                if (barcode.rawValue != null) {
                  _procesarQrLeido(barcode.rawValue!);
                  break; // Procesar solo el primero
                }
              }
            },
          ),
          // Interfaz superpuesta (marco central)
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.senaGreen, width: 3),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _isProcessing ? "Verificando autorización..." : "Enfoque el QR del proyecto",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}