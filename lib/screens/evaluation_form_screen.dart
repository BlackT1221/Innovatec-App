import 'package:flutter/material.dart';
import '../services/evaluation_service.dart';
import '../core/constants.dart';

class EvaluationFormScreen extends StatefulWidget {
  final String grupoId;
  final String evaluadorId;
  final Map<String, dynamic> datosFormulario;

  EvaluationFormScreen({
    required this.grupoId,
    required this.evaluadorId,
    required this.datosFormulario,
  });

  @override
  _EvaluationFormScreenState createState() => _EvaluationFormScreenState();
}

class _EvaluationFormScreenState extends State<EvaluationFormScreen> {
  final EvaluationService _evalService = EvaluationService();
  bool _isSubmitting = false;
  
  // Mapa para guardar las calificaciones temporales: {indice_criterio: calificacion}
  Map<int, int> _calificaciones = {};
  List<dynamic> _criterios = [];

  @override
  void initState() {
    super.initState();
    _criterios = widget.datosFormulario['criterios'];
    // Inicializar todo en 0 (sin calificar)
    for (int i = 0; i < _criterios.length; i++) {
      _calificaciones[i] = 0;
    }
  }

  Future<void> _enviarEvaluacion() async {
    // 1. Validar que todos los criterios tengan una nota asignada
    if (_calificaciones.values.contains(0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Por favor califique todos los criterios del 1 al 5.")),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // 2. Armar el payload exacto que pide FastAPI (EnviarEvaluacionDigital)
      List<Map<String, dynamic>> respuestasPayload = [];
      _calificaciones.forEach((indice, nota) {
        respuestasPayload.add({
          "criterio_indice": indice,
          "calificacion": nota,
        });
      });

      Map<String, dynamic> payload = {
        "grupo_id": widget.grupoId,
        "evaluador_id": widget.evaluadorId,
        "respuestas": respuestasPayload,
      };

      // 3. Enviar al backend
      final resultado = await _evalService.enviarEvaluacion(payload);

      // 4. Mostrar éxito y devolver a dashboard
      _mostrarDialogoExito(resultado['puntaje_final'].toString());

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  void _mostrarDialogoExito(String nota) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text("¡Evaluación Guardada!", textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, color: AppColors.senaGreen, size: 60),
            SizedBox(height: 20),
            Text("La nota calculada es:", style: TextStyle(fontSize: 16)),
            Text(nota, style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: AppColors.senaGreenDark)),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx); // Cierra modal
              Navigator.pop(context, true); // Vuelve al Dashboard pidiendo recargar
            },
            style: ElevatedButton.styleFrom(minimumSize: Size(double.infinity, 45)),
            child: Text("Volver al Inicio"),
          )
        ],
      ),
    );
  }

  Widget _buildSelectorNota(int criterioIndex) {
    int notaActual = _calificaciones[criterioIndex] ?? 0;
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(5, (index) {
        int valor = index + 1;
        bool seleccionado = notaActual == valor;
        return GestureDetector(
          onTap: () => setState(() => _calificaciones[criterioIndex] = valor),
          child: Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: seleccionado ? AppColors.senaGreen : Colors.grey[200],
              shape: BoxShape.circle,
              border: Border.all(color: seleccionado ? AppColors.senaGreenDark : Colors.grey[400]!),
            ),
            child: Center(
              child: Text(
                valor.toString(),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: seleccionado ? Colors.white : Colors.black87,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    String nombreProyecto = widget.datosFormulario['proyecto'] ?? "Proyecto";

    return Scaffold(
      appBar: AppBar(title: Text("Evaluando: $nombreProyecto")),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16),
            color: Colors.white,
            child: Text(
              "Seleccione una calificación del 1 (Mínimo) al 5 (Máximo) para cada ítem.",
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: _criterios.length,
              itemBuilder: (context, index) {
                final crit = _criterios[index];
                return Card(
                  elevation: 2,
                  margin: EdgeInsets.only(bottom: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${index + 1}. ${crit['titulo']} (${crit['peso_porcentual']}%)",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                        ),
                        SizedBox(height: 8),
                        if (crit['descripcion'] != null) ...[
                          Text(crit['descripcion'], style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                          SizedBox(height: 16),
                        ],
                        _buildSelectorNota(index),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: _isSubmitting
              ? Center(child: CircularProgressIndicator(color: AppColors.senaGreen))
              : ElevatedButton.icon(
                  onPressed: _enviarEvaluacion,
                  icon: Icon(Icons.send),
                  label: Text("Guardar Evaluación"),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
        ),
      ),
    );
  }
}