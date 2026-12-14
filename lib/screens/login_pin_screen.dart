import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';
import '../core/constants.dart';
import '../core/session_manager.dart';
import 'dashboard_screen.dart';

class LoginPinScreen extends StatefulWidget {
  final String? initialPin;
  const LoginPinScreen({Key? key, this.initialPin}) : super(key: key);

  @override
  _LoginPinScreenState createState() => _LoginPinScreenState();
}

class _LoginPinScreenState extends State<LoginPinScreen> {
  final TextEditingController _pinController = TextEditingController();
  bool _isLoading = false;

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: "https://innovatec-api.onrender.com/api/v1",
      connectTimeout: const Duration(seconds: 45),
      receiveTimeout: const Duration(seconds: 45),
    ),
  );

  @override
  void initState() {
    super.initState();
    // Soporte opcional para enlace directo / QR: https://tu-app.web.app/?pin=196499
    final uriPin = Uri.base.queryParameters['pin'];
    final prefill = widget.initialPin ?? uriPin;
    if (prefill != null && prefill.trim().length == 6) {
      _pinController.text = prefill.trim();
      WidgetsBinding.instance.addPostFrameCallback((_) => _iniciarSesionConPin());
    }
  }

  Future<void> _iniciarSesionConPin() async {
    final pin = _pinController.text.trim();
    if (pin.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Por favor ingresa los 6 dígitos de tu PIN."),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      final response = await _dio.post(
        "/auth/login-pin",
        data: {"pin": pin},
      );

      final evaluador = response.data['evaluador'];

      await SessionManager.guardarEvaluador(
        evaluador['id'],
        evaluador['nombre_completo'],
        evaluador['email'],
        evaluador['rol'] ?? 'EVALUADOR',
      );

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => DashboardScreen()),
        (route) => false,
      );
    } on DioException catch (e) {
      String msg = "Error al conectar con el servidor";
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        msg = "No se pudo conectar con el servidor. Verifica tu conexión a internet.";
      } else if (e.response?.data != null &&
          e.response?.data['detail'] != null) {
        msg = e.response?.data['detail'];
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg, style: const TextStyle(color: Colors.white)),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/logo_sena.png',
                    height: 110,
                    errorBuilder: (context, error, stackTrace) => Icon(
                      Icons.school,
                      size: 96,
                      color: AppColors.senaGreen,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "Innovatec CBA",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.senaGreenDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Evaluación de Proyectos Formativos",
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 36),

                  // TARJETA DE ACCESO POR PIN
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.badge_outlined, color: AppColors.senaGreen),
                            const SizedBox(width: 8),
                            Text(
                              "Acceso para Jurados",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Ingresa el PIN de 6 dígitos asignado en tu escarapela o listado de mesa.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 24),
                        TextField(
                          controller: _pinController,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          textAlign: TextAlign.center,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          onChanged: (value) {
                            if (value.length == 6 && !_isLoading) {
                              _iniciarSesionConPin();
                            }
                          },
                          onSubmitted: (_) => _iniciarSesionConPin(),
                          style: TextStyle(
                            fontSize: 30,
                            letterSpacing: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.senaGreenDark,
                          ),
                          decoration: InputDecoration(
                            counterText: "",
                            hintText: "••••••",
                            hintStyle: TextStyle(
                              color: Colors.grey.shade400,
                              letterSpacing: 12,
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: AppColors.senaGreen,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        _isLoading
                            ? Column(
                                children: [
                                  CircularProgressIndicator(
                                    color: AppColors.senaGreen,
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    "Validando credenciales...",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              )
                            : ElevatedButton(
                                onPressed: _iniciarSesionConPin,
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  "Ingresar a Evaluar",
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}