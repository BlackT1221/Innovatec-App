import 'package:dio/dio.dart';

class EvaluationService {
  final String baseUrl = "https://innovatec-api.onrender.com/api/v1"; 
  final Dio _dio = Dio();

  Future<Map<String, dynamic>> desbloquearFormulario(String grupoId, String evaluadorId) async {
    try {
      final response = await _dio.get(
        "$baseUrl/evaluaciones/desbloquear-formulario",
        queryParameters: {
          "grupo_id": grupoId,
          "evaluador_id": evaluadorId,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.response?.data['detail'] ?? "No autorizado o QR inválido.");
    }
  }

  Future<Map<String, dynamic>> enviarEvaluacion(Map<String, dynamic> payload) async {
    try {
      final response = await _dio.post(
        "$baseUrl/evaluaciones/guardar-digital",
        data: payload,
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.response?.data['detail'] ?? "Error al guardar la evaluación.");
    }
  }
}