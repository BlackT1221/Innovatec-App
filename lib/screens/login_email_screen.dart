import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/constants.dart';
import 'login_otp_screen.dart';

class LoginEmailScreen extends StatefulWidget {
  @override
  _LoginEmailScreenState createState() => _LoginEmailScreenState();
}

class _LoginEmailScreenState extends State<LoginEmailScreen> {
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;

  // Instancia de Dio con la URL base correctamente configurada
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: "https://innovatec-api.onrender.com/api/v1",
      connectTimeout: const Duration(seconds: 45), // Tiempo amplio para Render
      receiveTimeout: const Duration(seconds: 45),
    ),
  );

  Future<void> _solicitarCodigo() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      print(
        "Enviando petición a: ${_dio.options.baseUrl}/auth/request-otp con email: $email",
      );

      final response = await _dio.post(
        "/auth/request-otp",
        data: {"email": email},
      );

      print("¡Respuesta exitosa del servidor!: ${response.data}");

      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => LoginOtpScreen(email: email)),
      );
    } on DioException catch (e) {
      // --- IMPRIMIR EL ERROR REAL EN LA CONSOLA DE FLUTTER ---
      print("--- ERROR DETALLADO DE DIO ---");
      print("Tipo de error: ${e.type}");
      print("Mensaje: ${e.message}");
      print("Error nativo/socket: ${e.error}");
      print("Respuesta del servidor: ${e.response?.data}");
      print("---------------------------------");

      String msg = "Error al conectar con el servidor";

      if (e.type == DioExceptionType.connectionError) {
        msg =
            "Error de conexión: El móvil no puede alcanzar a Render (¿Problema de internet/DNS?)";
      } else if (e.response?.data != null &&
          e.response?.data['detail'] != null) {
        msg = e.response?.data['detail'];
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg, style: TextStyle(color: Colors.white)),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 5),
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/logo_sena.png',
                  height: 120,
                  errorBuilder: (context, error, stackTrace) =>
                      Icon(Icons.school, size: 100, color: AppColors.senaGreen),
                ),
                SizedBox(height: 30),
                Text(
                  "Innovatec CBA",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.senaGreenDark,
                  ),
                ),
                Text(
                  "Evaluación de Proyectos Formativos",
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: 40),

                // TARJETA DE INGRESO
                Container(
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        "Acceso para Instructores",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 20),
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: "Correo Electrónico",
                          prefixIcon: Icon(
                            Icons.email_outlined,
                            color: AppColors.senaGreen,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: AppColors.senaGreen,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 24),
                      _isLoading
                          ? Column(
                              children: [
                                CircularProgressIndicator(
                                  color: AppColors.senaGreen,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  "Conectando con el servidor...",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            )
                          : ElevatedButton(
                              onPressed: _solicitarCodigo,
                              child: Text("Solicitar Acceso"),
                            ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
