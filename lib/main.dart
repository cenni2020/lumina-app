import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MiAppConsumo());
}

// -----------------------------------------------------------------------------
// TEMA DE COLORES OFICIAL DE LUMINA Y GESTIÓN DE TEMA DINÁMICO (TIPOGRAFÍA SUAVE)
// -----------------------------------------------------------------------------
class AppTheme {
  static const Color smalt = Color(0xFF042C8F);
  static const Color havelsock = Color(0xFF4891E7);
  static const Color celestialBlue = Color(0xFF86D0FD);
  static const Color morningDew = Color(0xFFC1E5FB);
  static const Color pearGreen = Color(0xFFBBE11A);

  static TextTheme _crearTipografiaSuave(
    Color colorPrincipal,
    Color colorSecundario,
  ) {
    return TextTheme(
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
        color: colorPrincipal,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.25,
        color: colorPrincipal,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
        color: colorPrincipal,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.2,
        height: 1.4,
        color: colorPrincipal,
      ),
      bodyMedium: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.15,
        height: 1.35,
        color: colorSecundario,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
        color: colorPrincipal,
      ),
    );
  }

  static ThemeData get lightTheme {
    const Color textoSuaveClaro = Color(0xFF1E293B);
    const Color textoSecundarioClaro = Color(0xFF475569);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: smalt,
      scaffoldBackgroundColor: const Color(0xFFF4F8FA),
      textTheme: _crearTipografiaSuave(textoSuaveClaro, textoSecundarioClaro),
      appBarTheme: const AppBarTheme(
        backgroundColor: smalt,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.4,
          color: Colors.white,
        ),
      ),
      colorScheme: const ColorScheme.light(
        primary: smalt,
        secondary: havelsock,
        surface: morningDew,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: havelsock,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w500,
            letterSpacing: 0.3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    const Color textoSuaveOscuro = Color(0xFFE2E8F0);
    const Color textoSecundarioOscuro = Color(0xFF94A3B8);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: smalt,
      scaffoldBackgroundColor: const Color(0xFF121212),
      textTheme: _crearTipografiaSuave(textoSuaveOscuro, textoSecundarioOscuro),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1F1F1F),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.4,
          color: Colors.white,
        ),
      ),
      colorScheme: const ColorScheme.dark(
        primary: havelsock,
        secondary: celestialBlue,
        surface: Color(0xFF1E1E1E),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: havelsock,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w500,
            letterSpacing: 0.3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

class MiAppConsumo extends StatefulWidget {
  const MiAppConsumo({super.key});

  static MiAppConsumoState? of(BuildContext context) =>
      context.findAncestorStateOfType<MiAppConsumoState>();

  @override
  State<MiAppConsumo> createState() => MiAppConsumoState();
}

class MiAppConsumoState extends State<MiAppConsumo> {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  void cambiarTema(ThemeMode modo) {
    setState(() {
      _themeMode = modo;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LUMINA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      home: const PrivacyWrapper(child: AuthWrapper()),
    );
  }
}

// -----------------------------------------------------------------------------
// PRIVACY WRAPPER PARA DIFUMINAR AL MINIMIZAR LA APP
// -----------------------------------------------------------------------------
class PrivacyWrapper extends StatefulWidget {
  final Widget child;
  const PrivacyWrapper({super.key, required this.child});

  static bool blurEnabled = false;

  @override
  State<PrivacyWrapper> createState() => _PrivacyWrapperState();
}

class _PrivacyWrapperState extends State<PrivacyWrapper>
    with WidgetsBindingObserver {
  bool _isBlurred = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!PrivacyWrapper.blurEnabled) {
      if (_isBlurred) setState(() => _isBlurred = false);
      return;
    }
    setState(() {
      _isBlurred =
          state == AppLifecycleState.paused ||
          state == AppLifecycleState.inactive ||
          state == AppLifecycleState.hidden;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_isBlurred)
          Container(
            color: Colors.black.withValues(alpha: 0.92),
            child: const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock, size: 64, color: AppTheme.pearGreen),
                  SizedBox(height: 16),
                  Text(
                    'LUMINA Protegido',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// LÓGICA DE CÁLCULO, FECHAS MENSUALES, MONEDA Y ALERTAS DE LÍMITE
// -----------------------------------------------------------------------------
class CalculadoraConsumo {
  static double calcularKWh(double watts, double horasDiarias, int dias) {
    return (watts * horasDiarias * dias) / 1000.0;
  }

  static double calcularCostoEstimado(double totalKWh) {
    if (totalKWh <= 150) {
      return totalKWh * 1.015;
    } else if (totalKWh <= 280) {
      return (150 * 1.015) + ((totalKWh - 150) * 1.239);
    } else {
      return (150 * 1.015) + (130 * 1.239) + ((totalKWh - 280) * 3.620);
    }
  }

  static double convertirMoneda(double costoMXN, String monedaStr) {
    if (monedaStr.contains('USD')) {
      return costoMXN * 0.05;
    }
    if (monedaStr.contains('EUR')) return costoMXN * 0.045;
    if (monedaStr.contains('COP')) return costoMXN * 240.0;
    if (monedaStr.contains('ARS')) return costoMXN * 40.0;
    if (monedaStr.contains('CLP')) return costoMXN * 55.0;
    if (monedaStr.contains('BRL')) return costoMXN * 0.30;
    return costoMXN;
  }

  static String obtenerSimboloMoneda(String monedaStr) {
    if (monedaStr.contains('USD')) return 'US\$';
    if (monedaStr.contains('EUR')) return '€';
    if (monedaStr.contains('BRL')) return 'R\$';
    return '\$';
  }

  static String nombreMesActual(DateTime fecha) {
    const List<String> meses = [
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre',
    ];
    return '${meses[fecha.month - 1]} ${fecha.year}';
  }

  static bool esDelMesActual(dynamic campoFecha, DateTime ahora) {
    if (campoFecha is Timestamp) {
      final DateTime fechaReg = campoFecha.toDate();
      return fechaReg.year == ahora.year && fechaReg.month == ahora.month;
    }
    return false;
  }

  static String? evaluarAlertaLimite({
    required Map<String, dynamic>? userData,
    required double totalKWhMes,
    required double totalCostoConvertidoMes,
    required String simbolo,
    required String codigoMoneda,
  }) {
    if (userData == null) return null;
    final bool alertasActivas = userData['alertasActivas'] != false;
    if (!alertasActivas) return null;

    final double? limiteKwh = (userData['limiteKwh'] as num?)?.toDouble();
    final double? limiteDinero = (userData['limiteDinero'] as num?)?.toDouble();

    final List<String> motivos = [];
    if (limiteKwh != null && limiteKwh > 0 && totalKWhMes > limiteKwh) {
      motivos.add(
        'Consumo: ${totalKWhMes.toStringAsFixed(2)} kWh supera tu límite de ${limiteKwh.toStringAsFixed(2)} kWh',
      );
    }
    if (limiteDinero != null &&
        limiteDinero > 0 &&
        totalCostoConvertidoMes > limiteDinero) {
      motivos.add(
        'Gasto: $simbolo${totalCostoConvertidoMes.toStringAsFixed(2)} $codigoMoneda supera tu límite de $simbolo${limiteDinero.toStringAsFixed(2)} $codigoMoneda',
      );
    }

    if (motivos.isEmpty) return null;
    return motivos.join('\n');
  }
}

String mensajeErrorGoogleAmigable(Object error, {bool esVinculacion = false}) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'credential-already-in-use':
      case 'account-exists-with-different-credential':
      case 'email-already-in-use':
        return 'Esta cuenta de Google ya está vinculada o en uso en otra cuenta.';
      case 'network-request-failed':
        return 'Sin conexión a internet. Revisa tu red e inténtalo de nuevo.';
      case 'user-disabled':
        return 'Esta cuenta ha sido deshabilitada.';
      default:
        return esVinculacion
            ? 'No se pudo vincular la cuenta de Google. Inténtalo de nuevo.'
            : 'No se pudo iniciar sesión con Google. Inténtalo de nuevo.';
    }
  }

  if (error is GoogleSignInException) {
    final String detalle = (error.description ?? '').toLowerCase();
    if (detalle.contains('already') ||
        detalle.contains('in use') ||
        detalle.contains('exists')) {
      return 'Esta cuenta de Google ya está vinculada o en uso en otra cuenta.';
    }
    return esVinculacion
        ? 'No se pudo completar la vinculación con Google.'
        : 'No se pudo iniciar sesión con Google.';
  }

  final String texto = error.toString().toLowerCase();
  if (texto.contains('credential-already-in-use') ||
      texto.contains('account-exists-with-different-credential') ||
      texto.contains('email-already-in-use') ||
      texto.contains('already in use')) {
    return 'Esta cuenta de Google ya está vinculada o en uso en otra cuenta.';
  }

  return esVinculacion
      ? 'No se pudo vincular la cuenta de Google. Inténtalo de nuevo.'
      : 'No se pudo iniciar sesión con Google. Inténtalo de nuevo.';
}

Widget construirBannerAlertaLimite({
  required String mensaje,
  required bool esOscuro,
}) {
  return Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: esOscuro
          ? Colors.red.shade900.withValues(alpha: 0.45)
          : Colors.red.shade50,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: esOscuro ? Colors.redAccent : Colors.red.shade300,
        width: 1.2,
      ),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.warning_amber_rounded,
          color: esOscuro ? Colors.amberAccent : Colors.red.shade700,
          size: 24,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '¡Alerta de Límite Mensual Superado!',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14.5,
                  color: esOscuro ? Colors.white : Colors.red.shade900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                mensaje,
                style: TextStyle(
                  fontSize: 12.5,
                  color: esOscuro ? Colors.white70 : Colors.red.shade800,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

// -----------------------------------------------------------------------------
// HELPER VISUAL PARA AVATAR DE USUARIO (SOPORTA URL O BASE64)
// -----------------------------------------------------------------------------
Widget construirAvatarUsuario({
  String? photoUrl,
  String? photoBase64,
  double radius = 20,
  double iconSize = 24,
}) {
  Uint8List? bytesImagen;
  if (photoBase64 != null && photoBase64.trim().isNotEmpty) {
    try {
      bytesImagen = base64Decode(photoBase64.trim());
    } catch (_) {
      bytesImagen = null;
    }
  }

  if (bytesImagen != null) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppTheme.morningDew,
      backgroundImage: MemoryImage(bytesImagen),
    );
  }

  final String urlLimpia = photoUrl?.trim() ?? '';
  final bool tieneFoto = urlLimpia.isNotEmpty;

  return CircleAvatar(
    radius: radius,
    backgroundColor: AppTheme.morningDew,
    backgroundImage: tieneFoto ? NetworkImage(urlLimpia) : null,
    onBackgroundImageError: tieneFoto ? (_, _) {} : null,
    child: !tieneFoto
        ? Icon(Icons.person, size: iconSize, color: AppTheme.smalt)
        : null,
  );
}

// -----------------------------------------------------------------------------
// COMPROBADOR DE ESTADO DE AUTENTICACIÓN
// -----------------------------------------------------------------------------
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          return const PantallaPrincipal();
        }
        return const PantallaLogin();
      },
    );
  }
}

// -----------------------------------------------------------------------------
// PANTALLA DE INICIO DE SESIÓN
// -----------------------------------------------------------------------------
class PantallaLogin extends StatefulWidget {
  const PantallaLogin({super.key});

  @override
  State<PantallaLogin> createState() => _PantallaLoginState();
}

class _PantallaLoginState extends State<PantallaLogin> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _cargando = false;
  bool _cargandoGoogle = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _iniciarSesion() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _mostrarSnackBar('Por favor completa todos los campos.');
      return;
    }

    setState(() => _cargando = true);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      String mensaje = 'Error al iniciar sesión';
      if (e.code == 'user-not-found') mensaje = 'Usuario no encontrado';
      if (e.code == 'wrong-password') mensaje = 'Contraseña incorrecta';
      if (e.code == 'invalid-email') mensaje = 'Correo electrónico no válido';
      _mostrarSnackBar(mensaje);
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _iniciarSesionConGoogle() async {
    setState(() => _cargandoGoogle = true);
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn.instance;
      await googleSignIn.initialize();

      final GoogleSignInAccount googleUser = await googleSignIn.authenticate();
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      final GoogleSignInClientAuthorization? authz = await googleUser
          .authorizationClient
          .authorizationForScopes(['email', 'profile']);

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: authz?.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await FirebaseAuth.instance
          .signInWithCredential(credential);

      final User? usuario = userCredential.user;
      if (usuario != null) {
        final String? fotoGoogle = googleUser.photoUrl ?? usuario.photoURL;
        final String? nombreGoogle =
            googleUser.displayName ?? usuario.displayName;

        if (fotoGoogle != null &&
            fotoGoogle.trim().isNotEmpty &&
            (usuario.photoURL == null || usuario.photoURL!.trim().isEmpty)) {
          await usuario.updatePhotoURL(fotoGoogle.trim());
        }
        if (nombreGoogle != null &&
            nombreGoogle.trim().isNotEmpty &&
            (usuario.displayName == null ||
                usuario.displayName!.trim().isEmpty)) {
          await usuario.updateDisplayName(nombreGoogle.trim());
        }

        final Map<String, dynamic> datosUsuario = {
          if (usuario.email != null && usuario.email!.trim().isNotEmpty)
            'email': usuario.email!.trim(),
          if (fotoGoogle != null && fotoGoogle.trim().isNotEmpty)
            'photoUrl': fotoGoogle.trim(),
          if (nombreGoogle != null && nombreGoogle.trim().isNotEmpty)
            'nombreGoogle': nombreGoogle.trim(),
        };

        if (datosUsuario.isNotEmpty) {
          await FirebaseFirestore.instance
              .collection('usuarios')
              .doc(usuario.uid)
              .set(datosUsuario, SetOptions(merge: true));
        }
      }
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return;
      }
      if (mounted) {
        _mostrarSnackBar(mensajeErrorGoogleAmigable(e, esVinculacion: false));
      }
    } catch (e) {
      if (mounted) {
        _mostrarSnackBar(mensajeErrorGoogleAmigable(e, esVinculacion: false));
      }
    } finally {
      if (mounted) setState(() => _cargandoGoogle = false);
    }
  }

  void _mostrarSnackBar(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    final bool bloqueado = _cargando || _cargandoGoogle;
    final bool esOscuro = Theme.of(context).brightness == Brightness.dark;
    final Color colorAcento = esOscuro
        ? AppTheme.celestialBlue
        : AppTheme.smalt;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.electric_bolt, size: 80, color: colorAcento),
              const SizedBox(height: 10),
              Text(
                'LUMINA',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                  color: colorAcento,
                ),
              ),
              const Text(
                'Gestión Eficiente de Consumo Eléctrico',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 30),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: 'Correo Electrónico',
                          prefixIcon: Icon(Icons.email, color: colorAcento),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          prefixIcon: Icon(Icons.lock, color: colorAcento),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 20),
                      _cargando
                          ? const CircularProgressIndicator()
                          : SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                onPressed: bloqueado ? null : _iniciarSesion,
                                child: const Text(
                                  'Iniciar Sesión',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(child: Divider(color: Colors.grey.shade400)),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              'o',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                          Expanded(child: Divider(color: Colors.grey.shade400)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: bloqueado ? null : _iniciarSesionConGoogle,
                          icon: _cargandoGoogle
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Icons.g_mobiledata,
                                  size: 28,
                                  color: AppTheme.smalt,
                                ),
                          label: Text(
                            _cargandoGoogle
                                ? 'Conectando con Google...'
                                : 'Iniciar sesión con Google',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.smalt,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            side: const BorderSide(
                              color: AppTheme.smalt,
                              width: 1.3,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 15),
              TextButton(
                onPressed: bloqueado
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PantallaRegistro(),
                          ),
                        );
                      },
                child: Text(
                  '¿No tienes cuenta? Regístrate aquí',
                  style: TextStyle(color: colorAcento),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// PANTALLA DE REGISTRO
// -----------------------------------------------------------------------------
class PantallaRegistro extends StatefulWidget {
  const PantallaRegistro({super.key});

  @override
  State<PantallaRegistro> createState() => _PantallaRegistroState();
}

class _PantallaRegistroState extends State<PantallaRegistro> {
  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _cargando = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    final nombre = _nombreController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (nombre.isEmpty || email.isEmpty || password.isEmpty) {
      _mostrarSnackBar('Por favor llena todos los campos');
      return;
    }

    setState(() => _cargando = true);

    try {
      UserCredential userCred = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      if (userCred.user != null) {
        await FirebaseFirestore.instance
            .collection('usuarios')
            .doc(userCred.user!.uid)
            .set({
              'nombre': nombre,
              'email': email,
              'apodo': nombre,
              'moneda': 'MXN - Peso Mexicano',
              'preferenciaRed': 'Ambos',
              'alertasActivas': true,
              'fechaCreacion': Timestamp.now(),
            });
      }

      if (mounted) Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      String mensaje = 'Error al registrar usuario';
      if (e.code == 'weak-password') mensaje = 'La contraseña es muy débil';
      if (e.code == 'email-already-in-use') {
        mensaje = 'Esta cuenta de correo ya está en uso.';
      }
      _mostrarSnackBar(mensaje);
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _mostrarSnackBar(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear Cuenta LUMINA')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  TextField(
                    controller: _nombreController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre Completo',
                      prefixIcon: Icon(Icons.person, color: AppTheme.smalt),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Correo Electrónico',
                      prefixIcon: Icon(Icons.email, color: AppTheme.smalt),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Contraseña (mínimo 6 caracteres)',
                      prefixIcon: Icon(Icons.lock, color: AppTheme.smalt),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _cargando
                      ? const CircularProgressIndicator()
                      : SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _registrar,
                            child: const Text(
                              'Registrarse',
                              style: TextStyle(fontSize: 16),
                            ),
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

// -----------------------------------------------------------------------------
// PANTALLA PRINCIPAL (SCAFFOLD GLOBAL CON DRAWER Y APPBAR DINÁMICA)
// -----------------------------------------------------------------------------
class PantallaPrincipal extends StatefulWidget {
  const PantallaPrincipal({super.key});

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const TabInicio(),
    const TabConsumos(),
    const TabDispositivos(),
  ];

  final List<String> _titulos = ['Inicio', 'Registros', 'Listado'];

  void _mostrarSelectorTema(BuildContext context) {
    final ThemeMode modoActual =
        MiAppConsumo.of(context)?.themeMode ?? ThemeMode.system;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Seleccionar Tema'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.light_mode),
              title: const Text('Blanco (Claro)'),
              trailing: modoActual == ThemeMode.light
                  ? const Icon(Icons.check, color: AppTheme.havelsock)
                  : null,
              onTap: () {
                MiAppConsumo.of(context)?.cambiarTema(ThemeMode.light);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.dark_mode),
              title: const Text('Oscuro'),
              trailing: modoActual == ThemeMode.dark
                  ? const Icon(Icons.check, color: AppTheme.havelsock)
                  : null,
              onTap: () {
                MiAppConsumo.of(context)?.cambiarTema(ThemeMode.dark);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings_system_daydream),
              title: const Text('Igual que el sistema'),
              trailing: modoActual == ThemeMode.system
                  ? const Icon(Icons.check, color: AppTheme.havelsock)
                  : null,
              onTap: () {
                MiAppConsumo.of(context)?.cambiarTema(ThemeMode.system);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _guardarPreferenciaRed(
    BuildContext context,
    String valorRed,
    String mensajeSnack,
  ) async {
    final User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).set(
        {'preferenciaRed': valorRed},
        SetOptions(merge: true),
      );
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensajeSnack)));
    }
  }

  void _mostrarSelectorRed(BuildContext context, String redActual) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Preferencia de Red'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(42),
                backgroundColor: redActual == 'Red Móvil'
                    ? AppTheme.smalt
                    : AppTheme.havelsock,
              ),
              onPressed: () async {
                Navigator.pop(ctx);
                await _guardarPreferenciaRed(
                  context,
                  'Red Móvil',
                  'Red guardada en tu cuenta: Solo Red Móvil',
                );
              },
              icon: const Icon(Icons.signal_cellular_alt),
              label: const Text('Red Móvil'),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(42),
                backgroundColor: redActual == 'Wi-Fi'
                    ? AppTheme.smalt
                    : AppTheme.havelsock,
              ),
              onPressed: () async {
                Navigator.pop(ctx);
                await _guardarPreferenciaRed(
                  context,
                  'Wi-Fi',
                  'Red guardada en tu cuenta: Solo Wi-Fi',
                );
              },
              icon: const Icon(Icons.wifi),
              label: const Text('Wi-Fi'),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(42),
                backgroundColor: redActual == 'Ambos'
                    ? AppTheme.smalt
                    : AppTheme.havelsock,
              ),
              onPressed: () async {
                Navigator.pop(ctx);
                await _guardarPreferenciaRed(
                  context,
                  'Ambos',
                  'Red guardada en tu cuenta: Ambos (Móvil y Wi-Fi)',
                );
              },
              icon: const Icon(Icons.devices_other),
              label: const Text('Ambos'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;
    final bool esOscuro = Theme.of(context).brightness == Brightness.dark;

    return StreamBuilder<DocumentSnapshot>(
      stream: user == null
          ? null
          : FirebaseFirestore.instance
                .collection('usuarios')
                .doc(user.uid)
                .snapshots(),
      builder: (context, snapshot) {
        String apodoMostrar = user?.displayName ?? 'Usuario LUMINA';
        String? fotoMostrar = user?.photoURL;
        String? fotoBase64;
        String preferenciaRed = 'Ambos';

        if (snapshot.hasData &&
            snapshot.data != null &&
            snapshot.data!.exists) {
          var data = snapshot.data!.data() as Map<String, dynamic>?;
          if (data != null) {
            if (data['apodo'] != null &&
                data['apodo'].toString().trim().isNotEmpty) {
              apodoMostrar = data['apodo'];
            }
            if (data.containsKey('photoUrl')) {
              final String rawUrl = data['photoUrl']?.toString().trim() ?? '';
              fotoMostrar = rawUrl.isNotEmpty ? rawUrl : null;
            }
            if (data.containsKey('photoBase64')) {
              final String rawB64 =
                  data['photoBase64']?.toString().trim() ?? '';
              fotoBase64 = rawB64.isNotEmpty ? rawB64 : null;
            }
            if (data['preferenciaRed'] != null &&
                data['preferenciaRed'].toString().trim().isNotEmpty) {
              preferenciaRed = data['preferenciaRed'].toString().trim();
            }
          }
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(_titulos[_currentIndex]),
            leading: Builder(
              builder: (context) => IconButton(
                icon: construirAvatarUsuario(
                  photoUrl: fotoMostrar,
                  photoBase64: fotoBase64,
                  radius: 18,
                  iconSize: 22,
                ),
                onPressed: () => Scaffold.of(context).openDrawer(),
                tooltip: 'Menú de Usuario',
              ),
            ),
          ),
          drawer: Drawer(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                UserAccountsDrawerHeader(
                  decoration: const BoxDecoration(color: AppTheme.smalt),
                  accountName: Text(apodoMostrar),
                  accountEmail: Text(user?.email ?? 'correo@lumina.com'),
                  currentAccountPicture: construirAvatarUsuario(
                    photoUrl: fotoMostrar,
                    photoBase64: fotoBase64,
                    radius: 36,
                    iconSize: 40,
                  ),
                ),
                ListTile(
                  leading: Icon(
                    Icons.person_outline,
                    color: esOscuro ? AppTheme.celestialBlue : AppTheme.smalt,
                  ),
                  title: const Text('Perfil'),
                  subtitle: const Text('Apodo, foto y correo'),
                  onTap: () async {
                    Navigator.pop(context);
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PaginaPerfil(),
                      ),
                    );
                    setState(() {});
                  },
                ),
                ListTile(
                  leading: Icon(
                    Icons.notifications_outlined,
                    color: esOscuro ? AppTheme.celestialBlue : AppTheme.smalt,
                  ),
                  title: const Text('Notificaciones'),
                  subtitle: const Text('Límites de consumo y alertas'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PaginaNotificaciones(),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: Icon(
                    Icons.security,
                    color: esOscuro ? AppTheme.celestialBlue : AppTheme.smalt,
                  ),
                  title: const Text('Seguridad'),
                  subtitle: const Text('Contraseña, Google Auth y privacidad'),
                  onTap: () async {
                    Navigator.pop(context);
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PaginaSeguridad(),
                      ),
                    );
                    setState(() {});
                  },
                ),
                ExpansionTile(
                  leading: Icon(
                    Icons.settings_outlined,
                    color: esOscuro ? AppTheme.celestialBlue : AppTheme.smalt,
                  ),
                  title: const Text('Ajustes'),
                  children: [
                    ListTile(
                      title: const Text('General'),
                      subtitle: const Text('Moneda, país y borrar historial'),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PaginaAjustesGeneral(),
                          ),
                        );
                      },
                    ),
                    ListTile(
                      title: const Text('Tema'),
                      subtitle: const Text('Blanco, Oscuro, Sistema'),
                      onTap: () {
                        Navigator.pop(context);
                        _mostrarSelectorTema(context);
                      },
                    ),
                    ListTile(
                      title: const Text('Preferencia de red'),
                      subtitle: Text('Actual: $preferenciaRed'),
                      onTap: () {
                        Navigator.pop(context);
                        _mostrarSelectorRed(context, preferenciaRed);
                      },
                    ),
                    ListTile(
                      title: const Text('Acerca de esta app'),
                      subtitle: const Text(
                        'Versión, licencias y certificación',
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PaginaAcercaDe(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text(
                    'Cerrar Sesión',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () async {
                    Navigator.pop(context);
                    await GoogleSignIn.instance.signOut();
                    await FirebaseAuth.instance.signOut();
                  },
                ),
              ],
            ),
          ),
          body: _pages[_currentIndex],
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            selectedItemColor: esOscuro
                ? AppTheme.celestialBlue
                : AppTheme.smalt,
            unselectedItemColor: Colors.grey,
            backgroundColor: esOscuro ? const Color(0xFF1F1F1F) : Colors.white,
            type: BottomNavigationBarType.fixed,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'INICIO'),
              BottomNavigationBarItem(
                icon: Icon(Icons.calculate),
                label: 'CONSUMOS',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.devices),
                label: 'DISPOSITIVOS',
              ),
            ],
          ),
        );
      },
    );
  }
}

// -----------------------------------------------------------------------------
// PÁGINA ANIDADA: PERFIL DE USUARIO (Subida y eliminación real de foto)
// -----------------------------------------------------------------------------
class PaginaPerfil extends StatefulWidget {
  const PaginaPerfil({super.key});

  @override
  State<PaginaPerfil> createState() => _PaginaPerfilState();
}

class _PaginaPerfilState extends State<PaginaPerfil> {
  final _apodoController = TextEditingController();
  final User? user = FirebaseAuth.instance.currentUser;
  final ImagePicker _picker = ImagePicker();
  String? _fotoPerfilUrl;
  String? _fotoBase64;
  bool _cargando = false;
  bool _seleccionandoFoto = false;
  bool _quitandoFoto = false;

  @override
  void initState() {
    super.initState();
    _fotoPerfilUrl = user?.photoURL;
    _cargarDatos();
  }

  @override
  void dispose() {
    _apodoController.dispose();
    super.dispose();
  }

  Future<void> _cargarDatos() async {
    if (user == null) return;
    var doc = await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(user!.uid)
        .get();

    final Map<String, dynamic>? data = doc.data();
    final String? fotoFirestore = data?['photoUrl']?.toString();
    final String? base64Firestore = data?['photoBase64']?.toString();

    if (mounted) {
      setState(() {
        if (doc.exists && data?['apodo'] != null) {
          _apodoController.text = data!['apodo'];
        } else {
          _apodoController.text = user?.displayName ?? '';
        }

        if (base64Firestore != null && base64Firestore.trim().isNotEmpty) {
          _fotoBase64 = base64Firestore.trim();
        } else if (data != null && data.containsKey('photoBase64')) {
          _fotoBase64 = null;
        }

        if (fotoFirestore != null && fotoFirestore.trim().isNotEmpty) {
          _fotoPerfilUrl = fotoFirestore.trim();
        } else if (data != null && data.containsKey('photoUrl')) {
          _fotoPerfilUrl = null;
        } else if (user?.photoURL != null &&
            user!.photoURL!.trim().isNotEmpty) {
          _fotoPerfilUrl = user!.photoURL!.trim();
        }
      });
    }
  }

  Future<void> _seleccionarFotoGaleria() async {
    if (user == null) return;
    setState(() => _seleccionandoFoto = true);
    try {
      final XFile? archivo = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 400,
        maxHeight: 400,
        imageQuality: 70,
      );

      if (archivo == null) return;

      final Uint8List bytes = await archivo.readAsBytes();
      final String encoded = base64Encode(bytes);

      if (encoded.length > 750000) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'La imagen es muy pesada. Elige una foto más ligera.',
              ),
            ),
          );
        }
        return;
      }

      setState(() {
        _fotoBase64 = encoded;
      });

      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(user!.uid)
          .set({'photoBase64': encoded}, SetOptions(merge: true));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Foto de perfil actualizada desde tu galería.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo abrir la galería. Inténtalo de nuevo.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _seleccionandoFoto = false);
    }
  }

  Future<void> _quitarFotoPerfil() async {
    if (user == null) return;
    setState(() => _quitandoFoto = true);
    try {
      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(user!.uid)
          .set({
            'photoUrl': FieldValue.delete(),
            'photoBase64': FieldValue.delete(),
          }, SetOptions(merge: true));

      try {
        await FirebaseAuth.instance.currentUser?.updatePhotoURL(null);
      } catch (_) {}

      if (mounted) {
        setState(() {
          _fotoPerfilUrl = null;
          _fotoBase64 = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Foto de perfil quitada.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo quitar la foto de perfil.')),
        );
      }
    } finally {
      if (mounted) setState(() => _quitandoFoto = false);
    }
  }

  Future<void> _guardarPerfil() async {
    if (user == null) return;
    setState(() => _cargando = true);
    try {
      String nuevoApodo = _apodoController.text.trim();
      final Map<String, dynamic> payload = {
        'apodo': nuevoApodo,
        'photoUrl':
            (_fotoPerfilUrl != null && _fotoPerfilUrl!.trim().isNotEmpty)
            ? _fotoPerfilUrl!.trim()
            : FieldValue.delete(),
        'photoBase64': (_fotoBase64 != null && _fotoBase64!.trim().isNotEmpty)
            ? _fotoBase64!.trim()
            : FieldValue.delete(),
      };

      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(user!.uid)
          .set(payload, SetOptions(merge: true));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Perfil actualizado correctamente')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al actualizar el perfil.')),
        );
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool ocupandoFoto = _seleccionandoFoto || _quitandoFoto;
    final bool tieneFoto =
        (_fotoBase64 != null && _fotoBase64!.trim().isNotEmpty) ||
        (_fotoPerfilUrl != null && _fotoPerfilUrl!.trim().isNotEmpty);

    return Scaffold(
      appBar: AppBar(title: const Text('Perfil de Usuario')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            construirAvatarUsuario(
              photoUrl: _fotoPerfilUrl,
              photoBase64: _fotoBase64,
              radius: 50,
              iconSize: 60,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: ocupandoFoto ? null : _seleccionarFotoGaleria,
              icon: _seleccionandoFoto
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.photo_library),
              label: Text(
                _seleccionandoFoto
                    ? 'Abriendo galería...'
                    : 'Cambiar foto de perfil',
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: (!ocupandoFoto && tieneFoto)
                  ? _quitarFotoPerfil
                  : null,
              icon: _quitandoFoto
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.delete_outline),
              label: Text(
                _quitandoFoto ? 'Quitando foto...' : 'Quitar foto de perfil',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              initialValue: user?.email ?? 'No registrado',
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Correo Registrado (Solo lectura)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _apodoController,
              decoration: const InputDecoration(
                labelText: 'Apodo / Nombre visible',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.badge),
              ),
            ),
            const SizedBox(height: 24),
            _cargando
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _guardarPerfil,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: const Text('Guardar Cambios'),
                  ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// PÁGINA ANIDADA: NOTIFICACIONES (Guardar y borrar límites reales en Firestore)
// -----------------------------------------------------------------------------
class PaginaNotificaciones extends StatefulWidget {
  const PaginaNotificaciones({super.key});

  @override
  State<PaginaNotificaciones> createState() => _PaginaNotificacionesState();
}

class _PaginaNotificacionesState extends State<PaginaNotificaciones> {
  bool _activas = true;
  bool _cargandoDatos = true;
  bool _guardando = false;
  bool _borrando = false;
  String _monedaStr = 'MXN - Peso Mexicano';
  final _limiteKwhController = TextEditingController();
  final _limiteDineroController = TextEditingController();
  final User? _user = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _cargarConfiguracionAlertas();
  }

  @override
  void dispose() {
    _limiteKwhController.dispose();
    _limiteDineroController.dispose();
    super.dispose();
  }

  Future<void> _cargarConfiguracionAlertas() async {
    if (_user == null) {
      if (mounted) setState(() => _cargandoDatos = false);
      return;
    }
    try {
      final doc = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(_user.uid)
          .get();

      if (doc.exists && doc.data() != null && mounted) {
        final data = doc.data()!;
        setState(() {
          if (data['moneda'] != null) {
            _monedaStr = data['moneda'];
          }
          if (data['alertasActivas'] != null) {
            _activas = data['alertasActivas'] == true;
          }
          _limiteKwhController.text = data['limiteKwh'] != null
              ? data['limiteKwh'].toString()
              : '';
          _limiteDineroController.text = data['limiteDinero'] != null
              ? data['limiteDinero'].toString()
              : '';
        });
      }
    } finally {
      if (mounted) setState(() => _cargandoDatos = false);
    }
  }

  Future<void> _guardarLimites() async {
    if (_user == null) return;
    final double? limiteKwh = double.tryParse(_limiteKwhController.text.trim());
    final double? limiteDinero = double.tryParse(
      _limiteDineroController.text.trim(),
    );

    if (limiteKwh == null ||
        limiteDinero == null ||
        limiteKwh <= 0 ||
        limiteDinero <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresa límites numéricos válidos mayores a cero.'),
        ),
      );
      return;
    }

    setState(() => _guardando = true);
    try {
      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(_user.uid)
          .set({
            'alertasActivas': _activas,
            'limiteKwh': limiteKwh,
            'limiteDinero': limiteDinero,
            'actualizacionAlertas': Timestamp.now(),
          }, SetOptions(merge: true));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Alerta LUMINA! Límites guardados en tu cuenta.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudieron guardar los límites.')),
        );
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _borrarLimites() async {
    if (_user == null) return;

    final bool? confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Borrar Límites Configurados'),
        content: const Text(
          'Se eliminarán tus límites de kWh y costo estimado. Ya no se mostrarán alertas por límite superado.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Borrar Límites'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    setState(() => _borrando = true);
    try {
      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(_user.uid)
          .set({
            'limiteKwh': FieldValue.delete(),
            'limiteDinero': FieldValue.delete(),
            'actualizacionAlertas': Timestamp.now(),
          }, SetOptions(merge: true));

      if (mounted) {
        _limiteKwhController.clear();
        _limiteDineroController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Límites eliminados correctamente.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudieron borrar los límites.')),
        );
      }
    } finally {
      if (mounted) setState(() => _borrando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool esOscuro = Theme.of(context).brightness == Brightness.dark;
    final Color colorIcono = esOscuro ? AppTheme.celestialBlue : AppTheme.smalt;
    final String codigoMoneda = _monedaStr.split(' ')[0];
    final bool ocupados = _guardando || _borrando;

    return Scaffold(
      appBar: AppBar(title: const Text('Notificaciones y Alertas')),
      body: _cargandoDatos
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text(
                      'Activar Notificaciones de Alerta',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'Recibe alertas cuando tu consumo mensual supere tus límites',
                    ),
                    value: _activas,
                    activeThumbColor: AppTheme.havelsock,
                    onChanged: (val) {
                      setState(() => _activas = val);
                    },
                  ),
                  const Divider(height: 30),
                  TextField(
                    controller: _limiteKwhController,
                    enabled: _activas && !ocupados,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Límite de Consumo (kWh)',
                      hintText: 'Ej. 200',
                      border: const OutlineInputBorder(),
                      prefixIcon: Icon(Icons.bolt, color: colorIcono),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _limiteDineroController,
                    enabled: _activas && !ocupados,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Límite de Costo Estimado ($codigoMoneda)',
                      hintText: 'Ej. 1500',
                      border: const OutlineInputBorder(),
                      prefixIcon: Icon(Icons.attach_money, color: colorIcono),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (ocupados)
                    const CircularProgressIndicator()
                  else ...[
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: _guardarLimites,
                      icon: const Icon(Icons.save),
                      label: const Text('Guardar Límites'),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _borrarLimites,
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Borrar Límites'),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

// -----------------------------------------------------------------------------
// PÁGINA ANIDADA: SEGURIDAD
// -----------------------------------------------------------------------------
class PaginaSeguridad extends StatefulWidget {
  const PaginaSeguridad({super.key});

  @override
  State<PaginaSeguridad> createState() => _PaginaSeguridadState();
}

class _PaginaSeguridadState extends State<PaginaSeguridad> {
  final _passController = TextEditingController();
  bool _cargandoGoogle = false;

  @override
  void dispose() {
    _passController.dispose();
    super.dispose();
  }

  Future<void> _cambiarPassword() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null && _passController.text.trim().length >= 6) {
        await user.updatePassword(_passController.text.trim());
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Contraseña cambiada exitosamente')),
          );
          _passController.clear();
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('La contraseña debe tener al menos 6 caracteres'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reautentícate para cambiar la contraseña.'),
          ),
        );
      }
    }
  }

  Future<void> _conectarGoogle() async {
    setState(() => _cargandoGoogle = true);
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn.instance;
      await googleSignIn.initialize();

      final GoogleSignInAccount googleUser = await googleSignIn.authenticate();

      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      final GoogleSignInClientAuthorization? authz = await googleUser
          .authorizationClient
          .authorizationForScopes(['email', 'profile']);

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: authz?.accessToken,
        idToken: googleAuth.idToken,
      );

      final User? currentUser = FirebaseAuth.instance.currentUser;
      final bool yaVinculado =
          currentUser?.providerData.any(
            (info) => info.providerId == GoogleAuthProvider.PROVIDER_ID,
          ) ??
          false;

      if (yaVinculado) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Esta cuenta de Google ya está vinculada o en uso en tu perfil.',
              ),
            ),
          );
        }
        return;
      }

      UserCredential userCredential;

      if (currentUser != null) {
        userCredential = await currentUser.linkWithCredential(credential);
      } else {
        userCredential = await FirebaseAuth.instance.signInWithCredential(
          credential,
        );
      }

      final User? usuarioAutenticado =
          userCredential.user ?? FirebaseAuth.instance.currentUser;

      final String? fotoGoogle =
          googleUser.photoUrl ?? usuarioAutenticado?.photoURL;
      final String? nombreGoogle =
          googleUser.displayName ?? usuarioAutenticado?.displayName;

      if (usuarioAutenticado != null) {
        if (fotoGoogle != null && fotoGoogle.trim().isNotEmpty) {
          await usuarioAutenticado.updatePhotoURL(fotoGoogle.trim());
        }
        if (nombreGoogle != null &&
            nombreGoogle.trim().isNotEmpty &&
            (usuarioAutenticado.displayName == null ||
                usuarioAutenticado.displayName!.trim().isEmpty)) {
          await usuarioAutenticado.updateDisplayName(nombreGoogle.trim());
        }

        final Map<String, dynamic> datosUsuario = {
          if (fotoGoogle != null && fotoGoogle.trim().isNotEmpty)
            'photoUrl': fotoGoogle.trim(),
          if (nombreGoogle != null && nombreGoogle.trim().isNotEmpty)
            'nombreGoogle': nombreGoogle.trim(),
        };

        if (datosUsuario.isNotEmpty) {
          await FirebaseFirestore.instance
              .collection('usuarios')
              .doc(usuarioAutenticado.uid)
              .set(datosUsuario, SetOptions(merge: true));
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              '¡Cuenta vinculada con Google y foto cargada en LUMINA!',
            ),
          ),
        );
      }
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return;
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(mensajeErrorGoogleAmigable(e, esVinculacion: true)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(mensajeErrorGoogleAmigable(e, esVinculacion: true)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _cargandoGoogle = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Seguridad y Privacidad')),
      body: ListView(
        padding: const EdgeInsets.all(20.0),
        children: [
          const Text(
            'Cambiar Contraseña de Acceso',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _passController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Nueva Contraseña',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.lock_reset),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _cambiarPassword,
            child: const Text('Actualizar Contraseña'),
          ),
          const Divider(height: 40),
          const Text(
            'Autenticación con Google',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          const SizedBox(height: 8),
          _cargandoGoogle
              ? const Center(child: CircularProgressIndicator())
              : OutlinedButton.icon(
                  onPressed: _conectarGoogle,
                  icon: const Icon(Icons.g_mobiledata, size: 30),
                  label: const Text('Vincular / Iniciar sesión con Google'),
                ),
          const Divider(height: 40),
          const Text(
            'Privacidad de la App',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          SwitchListTile(
            title: const Text('Difuminar al minimizar la app'),
            subtitle: const Text(
              'Oculta el contenido al salir a segundo plano',
            ),
            value: PrivacyWrapper.blurEnabled,
            onChanged: (val) {
              setState(() {
                PrivacyWrapper.blurEnabled = val;
              });
            },
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// PÁGINA ANIDADA: AJUSTES GENERALES (Borrado real de mes actual e historial)
// -----------------------------------------------------------------------------
class PaginaAjustesGeneral extends StatefulWidget {
  const PaginaAjustesGeneral({super.key});

  @override
  State<PaginaAjustesGeneral> createState() => _PaginaAjustesGeneralState();
}

class _PaginaAjustesGeneralState extends State<PaginaAjustesGeneral> {
  String _monedaSeleccionada = 'MXN - Peso Mexicano';
  bool _guardandoMoneda = false;
  bool _procesandoBorrado = false;
  final User? user = FirebaseAuth.instance.currentUser;

  final List<String> _paisesMonedas = [
    'MXN - Peso Mexicano',
    'USD - Dólar Estadounidense',
    'EUR - Euro',
    'COP - Peso Colombiano',
    'ARS - Peso Argentino',
    'CLP - Peso Chileno',
    'BRL - Real Brasileño',
  ];

  @override
  void initState() {
    super.initState();
    _cargarMonedaActual();
  }

  Future<void> _cargarMonedaActual() async {
    if (user == null) return;
    var doc = await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(user!.uid)
        .get();
    if (doc.exists && doc.data()!['moneda'] != null && mounted) {
      setState(() {
        _monedaSeleccionada = doc.data()!['moneda'];
      });
    }
  }

  Future<void> _guardarMoneda() async {
    if (user == null) return;
    setState(() => _guardandoMoneda = true);
    try {
      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(user!.uid)
          .set({'moneda': _monedaSeleccionada}, SetOptions(merge: true));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Moneda guardada: $_monedaSeleccionada. ¡Cálculos actualizados!',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo guardar la moneda.')),
        );
      }
    } finally {
      if (mounted) setState(() => _guardandoMoneda = false);
    }
  }

  Future<bool> _confirmarAccion(String titulo, String mensaje) async {
    final bool? confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titulo),
        content: Text(mensaje),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
    return confirmado ?? false;
  }

  Future<void> _borrarHistorialGeneral() async {
    if (user == null) return;
    final DateTime ahora = DateTime.now();
    final String mesActualStr = CalculadoraConsumo.nombreMesActual(ahora);

    final bool ok = await _confirmarAccion(
      'Reiniciar Resumen del Mes',
      'Se eliminarán los aparatos registrados en $mesActualStr para dejar en cero el Resumen General Simplificado. ¿Deseas continuar?',
    );
    if (!ok) return;

    setState(() => _procesandoBorrado = true);
    try {
      final snapshots = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(user!.uid)
          .collection('consumos')
          .get();

      final batch = FirebaseFirestore.instance.batch();
      int eliminados = 0;

      for (var doc in snapshots.docs) {
        final data = doc.data();
        if (CalculadoraConsumo.esDelMesActual(data['fecha'], ahora)) {
          batch.delete(doc.reference);
          eliminados++;
        }
      }

      if (eliminados > 0) {
        await batch.commit();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              eliminados > 0
                  ? 'Resumen de $mesActualStr restablecido ($eliminados registros eliminados).'
                  : 'No había registros en $mesActualStr para limpiar.',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo limpiar el resumen.')),
        );
      }
    } finally {
      if (mounted) setState(() => _procesandoBorrado = false);
    }
  }

  Future<void> _borrarHistorialConsumos() async {
    if (user == null) return;
    final bool ok = await _confirmarAccion(
      'Borrar Todo el Historial',
      'Se eliminarán permanentemente todos los aparatos registrados de todos los meses. ¿Deseas continuar?',
    );
    if (!ok) return;

    setState(() => _procesandoBorrado = true);
    try {
      var batch = FirebaseFirestore.instance.batch();
      var snapshots = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(user!.uid)
          .collection('consumos')
          .get();
      for (var doc in snapshots.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Historial completo de consumos borrado con éxito'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo borrar el historial.')),
        );
      }
    } finally {
      if (mounted) setState(() => _procesandoBorrado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes Generales')),
      body: ListView(
        padding: const EdgeInsets.all(20.0),
        children: [
          const Text(
            'Preferencia de Moneda y País',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _monedaSeleccionada,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            items: _paisesMonedas.map((String val) {
              return DropdownMenuItem<String>(value: val, child: Text(val));
            }).toList(),
            onChanged: (newValue) {
              if (newValue != null) {
                setState(() {
                  _monedaSeleccionada = newValue;
                });
              }
            },
          ),
          const SizedBox(height: 12),
          _guardandoMoneda
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.havelsock,
                  ),
                  onPressed: _guardarMoneda,
                  icon: const Icon(Icons.save, color: Colors.white),
                  label: const Text(
                    'Guardar Moneda y Cálculos',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
          const Divider(height: 40),
          const Text(
            'Gestión de Historial',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          const SizedBox(height: 12),
          if (_procesandoBorrado)
            const Center(child: CircularProgressIndicator())
          else ...[
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              onPressed: _borrarHistorialGeneral,
              icon: const Icon(Icons.cleaning_services, color: Colors.white),
              label: const Text(
                'Borrar Historial General Simplificado',
                style: TextStyle(color: Colors.white),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: _borrarHistorialConsumos,
              icon: const Icon(Icons.delete_forever, color: Colors.white),
              label: const Text(
                'Borrar Historial de Consumos (Aparatos)',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// PÁGINA ANIDADA: ACERCA DE ESTA APP
// -----------------------------------------------------------------------------
class PaginaAcercaDe extends StatelessWidget {
  const PaginaAcercaDe({super.key});

  @override
  Widget build(BuildContext context) {
    final bool esOscuro = Theme.of(context).brightness == Brightness.dark;
    final Color colorTitulo = esOscuro
        ? AppTheme.celestialBlue
        : AppTheme.smalt;

    return Scaffold(
      appBar: AppBar(title: const Text('Acerca de esta app')),
      body: ListView(
        padding: const EdgeInsets.all(20.0),
        children: [
          Text(
            'Acerca de esta app',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 18,
              color: colorTitulo,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'LUMINA es una solución avanzada de software desarrollada para el control, cálculo y visualización del consumo eléctrico y optimización de dispositivos.',
          ),
          const Divider(height: 30),
          Text(
            'Licencias de código',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 18,
              color: colorTitulo,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '• firebase_core\n• cloud_firestore\n• firebase_auth\n• fl_chart\n• intl\n• google_sign_in\n• image_picker',
          ),
          const Divider(height: 30),
          Text(
            'Versión de LUMINA',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 18,
              color: colorTitulo,
            ),
          ),
          const SizedBox(height: 6),
          const Text('1.0.0 (Release 2026)'),
          const Divider(height: 30),
          Text(
            'Certificación',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 18,
              color: colorTitulo,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '[ En proceso de validación de seguridad / Play Protect ]',
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// TAB 1: INICIO (Alerta de límite superado + Resumen mensual + Gráfica)
// -----------------------------------------------------------------------------
class TabInicio extends StatelessWidget {
  const TabInicio({super.key});

  @override
  Widget build(BuildContext context) {
    final User? usuario = FirebaseAuth.instance.currentUser;
    final bool esOscuro = Theme.of(context).brightness == Brightness.dark;
    final DateTime ahora = DateTime.now();
    final String etiquetaMesActual = CalculadoraConsumo.nombreMesActual(ahora);
    final Color colorTextoEjes = esOscuro
        ? Colors.white70
        : const Color(0xFF334155);

    return StreamBuilder<DocumentSnapshot>(
      stream: usuario == null
          ? null
          : FirebaseFirestore.instance
                .collection('usuarios')
                .doc(usuario.uid)
                .snapshots(),
      builder: (context, userSnapshot) {
        final Map<String, dynamic>? userData =
            (userSnapshot.hasData &&
                userSnapshot.data != null &&
                userSnapshot.data!.exists)
            ? userSnapshot.data!.data() as Map<String, dynamic>?
            : null;

        String monedaStr = 'MXN - Peso Mexicano';
        if (userData != null && userData['moneda'] != null) {
          monedaStr = userData['moneda'];
        }
        String simbolo = CalculadoraConsumo.obtenerSimboloMoneda(monedaStr);
        String codigoMoneda = monedaStr.split(' ')[0];

        return StreamBuilder<QuerySnapshot>(
          stream: usuario == null
              ? null
              : FirebaseFirestore.instance
                    .collection('usuarios')
                    .doc(usuario.uid)
                    .collection('consumos')
                    .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final todosDocs = snapshot.data?.docs ?? [];

            final docsMesActual = todosDocs.where((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return CalculadoraConsumo.esDelMesActual(data['fecha'], ahora);
            }).toList();

            double totalKWh = 0;
            double totalCostoMXN = 0;
            double maxValorGrafica = 0;

            for (var doc in docsMesActual) {
              final data = doc.data() as Map<String, dynamic>;
              final double kwhItem = (data['kwh'] ?? 0.0).toDouble();
              final double costoItemMXN = (data['costoEstimado'] ?? 0.0)
                  .toDouble();
              final double costoItemConv = CalculadoraConsumo.convertirMoneda(
                costoItemMXN,
                monedaStr,
              );

              totalKWh += kwhItem;
              totalCostoMXN += costoItemMXN;

              if (kwhItem > maxValorGrafica) maxValorGrafica = kwhItem;
              if (costoItemConv > maxValorGrafica) {
                maxValorGrafica = costoItemConv;
              }
            }

            double totalCostoConvertido = CalculadoraConsumo.convertirMoneda(
              totalCostoMXN,
              monedaStr,
            );

            final double techoY = maxValorGrafica <= 0
                ? 1.0
                : maxValorGrafica * 1.28;

            final String? mensajeAlerta =
                CalculadoraConsumo.evaluarAlertaLimite(
                  userData: userData,
                  totalKWhMes: totalKWh,
                  totalCostoConvertidoMes: totalCostoConvertido,
                  simbolo: simbolo,
                  codigoMoneda: codigoMoneda,
                );

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (mensajeAlerta != null)
                    construirBannerAlertaLimite(
                      mensaje: mensajeAlerta,
                      esOscuro: esOscuro,
                    ),
                  Card(
                    elevation: 4,
                    color: AppTheme.smalt,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.bolt,
                            size: 48,
                            color: AppTheme.pearGreen,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Resumen General • $etiquetaMesActual',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${totalKWh.toStringAsFixed(2)} kWh',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Est. $simbolo${totalCostoConvertido.toStringAsFixed(2)} ($codigoMoneda)',
                                  style: const TextStyle(
                                    color: AppTheme.pearGreen,
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  docsMesActual.isEmpty
                                      ? 'Sin aparatos agregados este mes'
                                      : '${docsMesActual.length} ${docsMesActual.length == 1 ? 'aparato agregado' : 'aparatos agregados'} este mes',
                                  style: const TextStyle(
                                    color: Colors.white60,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Consumo General Simplificado',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                      color: esOscuro ? AppTheme.celestialBlue : AppTheme.smalt,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 14, 18, 14),
                    decoration: BoxDecoration(
                      color: esOscuro ? const Color(0xFF1E1E1E) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: esOscuro
                            ? AppTheme.havelsock.withValues(alpha: 0.5)
                            : AppTheme.celestialBlue,
                      ),
                    ),
                    child: docsMesActual.isEmpty
                        ? SizedBox(
                            height: 240,
                            child: Center(
                              child: Text(
                                'No hay consumos registrados en $etiquetaMesActual para mostrar.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: esOscuro
                                      ? Colors.white60
                                      : Colors.grey.shade600,
                                ),
                              ),
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 12,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          color: esOscuro
                                              ? AppTheme.celestialBlue
                                              : AppTheme.havelsock,
                                          borderRadius: BorderRadius.circular(
                                            3,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Consumo (kWh)',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: colorTextoEjes,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 12,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          color: AppTheme.pearGreen,
                                          borderRadius: BorderRadius.circular(
                                            3,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Costo ($simbolo $codigoMoneda)',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: colorTextoEjes,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              SizedBox(
                                height: 220,
                                child: BarChart(
                                  BarChartData(
                                    minY: 0,
                                    maxY: techoY,
                                    borderData: FlBorderData(show: false),
                                    gridData: FlGridData(
                                      show: true,
                                      drawVerticalLine: false,
                                      getDrawingHorizontalLine: (value) =>
                                          FlLine(
                                            color: esOscuro
                                                ? Colors.white12
                                                : Colors.grey.shade200,
                                            strokeWidth: 1,
                                          ),
                                    ),
                                    barTouchData: BarTouchData(
                                      enabled: true,
                                      touchTooltipData: BarTouchTooltipData(
                                        getTooltipColor: (_) => esOscuro
                                            ? const Color(0xFF2C2C2C)
                                            : AppTheme.smalt,
                                        getTooltipItem:
                                            (group, groupIndex, rod, rodIndex) {
                                              final data =
                                                  docsMesActual[group.x.toInt()]
                                                          .data()
                                                      as Map<String, dynamic>;
                                              final String nombre =
                                                  data['dispositivo'] ??
                                                  'Aparato';
                                              final double kwhVal =
                                                  (data['kwh'] ?? 0.0)
                                                      .toDouble();
                                              final double costoVal =
                                                  CalculadoraConsumo.convertirMoneda(
                                                    (data['costoEstimado'] ??
                                                            0.0)
                                                        .toDouble(),
                                                    monedaStr,
                                                  );
                                              return BarTooltipItem(
                                                '$nombre\n',
                                                const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 12,
                                                ),
                                                children: [
                                                  TextSpan(
                                                    text:
                                                        '${kwhVal.toStringAsFixed(2)} kWh  •  $simbolo${costoVal.toStringAsFixed(2)} $codigoMoneda',
                                                    style: const TextStyle(
                                                      color: AppTheme.pearGreen,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      fontSize: 11.5,
                                                    ),
                                                  ),
                                                ],
                                              );
                                            },
                                      ),
                                    ),
                                    titlesData: FlTitlesData(
                                      topTitles: const AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: false,
                                        ),
                                      ),
                                      rightTitles: const AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: false,
                                        ),
                                      ),
                                      leftTitles: AxisTitles(
                                        axisNameWidget: Text(
                                          'kWh / $simbolo',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w500,
                                            color: colorTextoEjes,
                                          ),
                                        ),
                                        axisNameSize: 20,
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          reservedSize: 46,
                                          getTitlesWidget: (value, meta) {
                                            if (value == meta.max) {
                                              return const SizedBox.shrink();
                                            }
                                            final String etiqueta = techoY < 10
                                                ? value.toStringAsFixed(2)
                                                : value.toStringAsFixed(1);
                                            return Text(
                                              etiqueta,
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: colorTextoEjes,
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                      bottomTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          reservedSize: 42,
                                          getTitlesWidget: (value, meta) {
                                            int index = value.toInt();
                                            if (index >= 0 &&
                                                index < docsMesActual.length) {
                                              final data =
                                                  docsMesActual[index].data()
                                                      as Map<String, dynamic>;
                                              String disp =
                                                  data['dispositivo'] ??
                                                  'Aparato';
                                              if (disp.length > 8) {
                                                disp =
                                                    '${disp.substring(0, 7)}.';
                                              }
                                              final double kwhItem =
                                                  (data['kwh'] ?? 0.0)
                                                      .toDouble();
                                              final double costoItem =
                                                  CalculadoraConsumo.convertirMoneda(
                                                    (data['costoEstimado'] ??
                                                            0.0)
                                                        .toDouble(),
                                                    monedaStr,
                                                  );

                                              return Padding(
                                                padding: const EdgeInsets.only(
                                                  top: 6.0,
                                                ),
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Text(
                                                      disp,
                                                      style: TextStyle(
                                                        fontSize: 10.5,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: colorTextoEjes,
                                                      ),
                                                    ),
                                                    Text(
                                                      '${kwhItem.toStringAsFixed(2)} | $simbolo${costoItem.toStringAsFixed(2)}',
                                                      style: TextStyle(
                                                        fontSize: 9,
                                                        color: esOscuro
                                                            ? Colors.white54
                                                            : Colors
                                                                  .grey
                                                                  .shade600,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            }
                                            return const Text('');
                                          },
                                        ),
                                      ),
                                    ),
                                    barGroups: docsMesActual.asMap().entries.map(
                                      (entry) {
                                        int index = entry.key;
                                        var data =
                                            entry.value.data()
                                                as Map<String, dynamic>;
                                        double kwh = (data['kwh'] ?? 0.0)
                                            .toDouble();
                                        double costoConv =
                                            CalculadoraConsumo.convertirMoneda(
                                              (data['costoEstimado'] ?? 0.0)
                                                  .toDouble(),
                                              monedaStr,
                                            );

                                        final double minVisual = techoY * 0.03;
                                        final double barraKwh =
                                            kwh > 0 && kwh < minVisual
                                            ? minVisual
                                            : kwh;
                                        final double barraCosto =
                                            costoConv > 0 &&
                                                costoConv < minVisual
                                            ? minVisual
                                            : costoConv;

                                        return BarChartGroupData(
                                          x: index,
                                          barsSpace: 6,
                                          barRods: [
                                            BarChartRodData(
                                              toY: barraKwh,
                                              color: esOscuro
                                                  ? AppTheme.celestialBlue
                                                  : AppTheme.havelsock,
                                              width: 13,
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            BarChartRodData(
                                              toY: barraCosto,
                                              color: AppTheme.pearGreen,
                                              width: 13,
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                          ],
                                        );
                                      },
                                    ).toList(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// -----------------------------------------------------------------------------
// TAB 2: CONSUMOS / REGISTROS (Alerta de límite + Moneda dinámica + Gráfica)
// -----------------------------------------------------------------------------
class TabConsumos extends StatefulWidget {
  const TabConsumos({super.key});

  @override
  State<TabConsumos> createState() => _TabConsumosState();
}

class _TabConsumosState extends State<TabConsumos> {
  final TextEditingController _dispositivoController = TextEditingController();
  final TextEditingController _wattsController = TextEditingController();
  final TextEditingController _horasController = TextEditingController();
  final TextEditingController _diasController = TextEditingController(
    text: '30',
  );

  String _filtroOrden = 'reciente';
  String _tipoGrafica = 'general';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final User? _usuarioActual = FirebaseAuth.instance.currentUser;

  @override
  void dispose() {
    _dispositivoController.dispose();
    _wattsController.dispose();
    _horasController.dispose();
    _diasController.dispose();
    super.dispose();
  }

  Future<void> _guardarConsumo() async {
    final String dispositivo = _dispositivoController.text.trim();
    final double? watts = double.tryParse(_wattsController.text.trim());
    final double? horas = double.tryParse(_horasController.text.trim());
    final int? dias = int.tryParse(_diasController.text.trim());

    if (dispositivo.isEmpty ||
        watts == null ||
        horas == null ||
        dias == null ||
        watts <= 0 ||
        horas <= 0 ||
        dias <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor completa todos los campos correctamente.'),
        ),
      );
      return;
    }

    if (_usuarioActual == null) return;

    final double kwhCalculado = CalculadoraConsumo.calcularKWh(
      watts,
      horas,
      dias,
    );
    final double costoEstimado = CalculadoraConsumo.calcularCostoEstimado(
      kwhCalculado,
    );

    await _firestore
        .collection('usuarios')
        .doc(_usuarioActual.uid)
        .collection('consumos')
        .add({
          'dispositivo': dispositivo,
          'watts': watts,
          'horasDia': horas,
          'diasMes': dias,
          'kwh': double.parse(kwhCalculado.toStringAsFixed(2)),
          'costoEstimado': double.parse(costoEstimado.toStringAsFixed(2)),
          'fecha': Timestamp.now(),
        });

    _dispositivoController.clear();
    _wattsController.clear();
    _horasController.clear();
    _diasController.text = '30';

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '¡$dispositivo registrado! (${kwhCalculado.toStringAsFixed(2)} kWh)',
          ),
          backgroundColor: AppTheme.smalt,
        ),
      );
    }
  }

  InputDecoration _decoracionCampo(
    String etiqueta,
    IconData icono,
    bool esOscuro,
  ) {
    final Color colorAcento = esOscuro
        ? AppTheme.celestialBlue
        : AppTheme.smalt;
    return InputDecoration(
      labelText: etiqueta,
      labelStyle: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        color: esOscuro ? Colors.white70 : const Color(0xFF475569),
      ),
      fillColor: esOscuro ? const Color(0xFF2A2A2A) : Colors.white,
      filled: true,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: esOscuro ? Colors.white24 : Colors.grey.shade400,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: colorAcento, width: 1.5),
      ),
      prefixIcon: Icon(icono, color: colorAcento, size: 20),
    );
  }

  InputDecoration _decoracionSelector(bool esOscuro) {
    return InputDecoration(
      filled: true,
      fillColor: esOscuro ? const Color(0xFF242424) : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: esOscuro
              ? AppTheme.havelsock.withValues(alpha: 0.5)
              : Colors.grey.shade400,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: esOscuro ? AppTheme.celestialBlue : AppTheme.smalt,
          width: 1.4,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool esOscuro = Theme.of(context).brightness == Brightness.dark;
    final Color colorTitulo = esOscuro
        ? AppTheme.celestialBlue
        : AppTheme.smalt;
    final Color colorTextoEjes = esOscuro
        ? Colors.white70
        : const Color(0xFF334155);
    final DateTime ahora = DateTime.now();

    return StreamBuilder<DocumentSnapshot>(
      stream: _usuarioActual == null
          ? null
          : _firestore
                .collection('usuarios')
                .doc(_usuarioActual.uid)
                .snapshots(),
      builder: (context, userSnapshot) {
        final Map<String, dynamic>? userData =
            (userSnapshot.hasData &&
                userSnapshot.data != null &&
                userSnapshot.data!.exists)
            ? userSnapshot.data!.data() as Map<String, dynamic>?
            : null;

        String monedaStr = 'MXN - Peso Mexicano';
        if (userData != null && userData['moneda'] != null) {
          monedaStr = userData['moneda'];
        }
        final String simbolo = CalculadoraConsumo.obtenerSimboloMoneda(
          monedaStr,
        );
        final String codigoMoneda = monedaStr.split(' ')[0];

        return StreamBuilder<QuerySnapshot>(
          stream: _usuarioActual == null
              ? null
              : _firestore
                    .collection('usuarios')
                    .doc(_usuarioActual.uid)
                    .collection('consumos')
                    .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            List<QueryDocumentSnapshot> docs = snapshot.data?.docs ?? [];

            double totalKWhMes = 0;
            double totalCostoMXNMes = 0;
            for (var doc in docs) {
              final data = doc.data() as Map<String, dynamic>;
              if (CalculadoraConsumo.esDelMesActual(data['fecha'], ahora)) {
                totalKWhMes += (data['kwh'] ?? 0.0).toDouble();
                totalCostoMXNMes += (data['costoEstimado'] ?? 0.0).toDouble();
              }
            }
            final double totalCostoConvMes = CalculadoraConsumo.convertirMoneda(
              totalCostoMXNMes,
              monedaStr,
            );

            final String? mensajeAlerta =
                CalculadoraConsumo.evaluarAlertaLimite(
                  userData: userData,
                  totalKWhMes: totalKWhMes,
                  totalCostoConvertidoMes: totalCostoConvMes,
                  simbolo: simbolo,
                  codigoMoneda: codigoMoneda,
                );

            docs.sort((a, b) {
              var dataA = a.data() as Map<String, dynamic>;
              var dataB = b.data() as Map<String, dynamic>;
              if (_filtroOrden == 'consumo') {
                double kwhA = (dataA['kwh'] ?? 0.0).toDouble();
                double kwhB = (dataB['kwh'] ?? 0.0).toDouble();
                return kwhB.compareTo(kwhA);
              } else {
                Timestamp timeA = dataA['fecha'] ?? Timestamp.now();
                Timestamp timeB = dataB['fecha'] ?? Timestamp.now();
                return timeB.compareTo(timeA);
              }
            });

            double maxValor = 0;
            for (var doc in docs) {
              final data = doc.data() as Map<String, dynamic>;
              final double val = _tipoGrafica == 'general'
                  ? (data['kwh'] ?? 0.0).toDouble()
                  : CalculadoraConsumo.convertirMoneda(
                      (data['costoEstimado'] ?? 0.0).toDouble(),
                      monedaStr,
                    );
              if (val > maxValor) maxValor = val;
            }
            final double techoY = maxValor <= 0 ? 1.0 : maxValor * 1.25;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (mensajeAlerta != null)
                    construirBannerAlertaLimite(
                      mensaje: mensajeAlerta,
                      esOscuro: esOscuro,
                    ),

                  // FORMULARIO DE REGISTRO
                  Card(
                    elevation: 3,
                    color: esOscuro
                        ? const Color(0xFF1E1E1E)
                        : AppTheme.morningDew,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Registrar Aparato',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.2,
                              color: colorTitulo,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _dispositivoController,
                            style: TextStyle(
                              fontSize: 14.5,
                              color: esOscuro ? Colors.white : Colors.black87,
                            ),
                            decoration: _decoracionCampo(
                              'Nombre del Dispositivo',
                              Icons.devices,
                              esOscuro,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _wattsController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    color: esOscuro
                                        ? Colors.white
                                        : Colors.black87,
                                  ),
                                  decoration: _decoracionCampo(
                                    'Watts (W)',
                                    Icons.flash_on,
                                    esOscuro,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextField(
                                  controller: _horasController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    color: esOscuro
                                        ? Colors.white
                                        : Colors.black87,
                                  ),
                                  decoration: _decoracionCampo(
                                    'Horas/Día',
                                    Icons.access_time,
                                    esOscuro,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _diasController,
                            keyboardType: TextInputType.number,
                            style: TextStyle(
                              fontSize: 14.5,
                              color: esOscuro ? Colors.white : Colors.black87,
                            ),
                            decoration: _decoracionCampo(
                              'Días al mes',
                              Icons.calendar_today,
                              esOscuro,
                            ),
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton.icon(
                            onPressed: _guardarConsumo,
                            icon: const Icon(Icons.calculate),
                            label: const Text('Calcular y Guardar'),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // ENCABEZADO Y SELECTOR DE GRÁFICA
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Detalle Gráfico',
                          style: TextStyle(
                            fontSize: 17.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                            color: colorTitulo,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 155,
                        child: DropdownButtonFormField<String>(
                          initialValue: _tipoGrafica,
                          dropdownColor: esOscuro
                              ? const Color(0xFF2C2C2C)
                              : Colors.white,
                          iconEnabledColor: colorTitulo,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: esOscuro
                                ? Colors.white
                                : const Color(0xFF1E293B),
                          ),
                          decoration: _decoracionSelector(esOscuro),
                          items: const [
                            DropdownMenuItem(
                              value: 'general',
                              child: Text('Consumo (kWh)'),
                            ),
                            DropdownMenuItem(
                              value: 'dispositivo',
                              child: Text('Costo Dinero'),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _tipoGrafica = val);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // CONTENEDOR DE GRÁFICA CON CONTRASTE CLARO/OSCURO
                  Container(
                    height: 245,
                    padding: const EdgeInsets.fromLTRB(12, 14, 16, 12),
                    decoration: BoxDecoration(
                      color: esOscuro ? const Color(0xFF1E1E1E) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: esOscuro
                            ? AppTheme.havelsock.withValues(alpha: 0.5)
                            : AppTheme.celestialBlue,
                      ),
                    ),
                    child: docs.isEmpty
                        ? Center(
                            child: Text(
                              'Sin datos para graficar.',
                              style: TextStyle(
                                color: esOscuro
                                    ? Colors.white60
                                    : Colors.grey.shade600,
                              ),
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 11,
                                    height: 11,
                                    decoration: BoxDecoration(
                                      color: _tipoGrafica == 'general'
                                          ? (esOscuro
                                                ? AppTheme.celestialBlue
                                                : AppTheme.havelsock)
                                          : AppTheme.pearGreen,
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _tipoGrafica == 'general'
                                        ? 'Consumo por dispositivo (kWh)'
                                        : 'Costo estimado ($simbolo $codigoMoneda)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: colorTextoEjes,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Expanded(
                                child: BarChart(
                                  BarChartData(
                                    minY: 0,
                                    maxY: techoY,
                                    borderData: FlBorderData(show: false),
                                    gridData: FlGridData(
                                      show: true,
                                      drawVerticalLine: false,
                                      getDrawingHorizontalLine: (value) =>
                                          FlLine(
                                            color: esOscuro
                                                ? Colors.white12
                                                : Colors.grey.shade200,
                                            strokeWidth: 1,
                                          ),
                                    ),
                                    barTouchData: BarTouchData(
                                      enabled: true,
                                      touchTooltipData: BarTouchTooltipData(
                                        getTooltipColor: (_) => esOscuro
                                            ? const Color(0xFF2C2C2C)
                                            : AppTheme.smalt,
                                        getTooltipItem:
                                            (group, groupIndex, rod, rodIndex) {
                                              final data =
                                                  docs[group.x.toInt()].data()
                                                      as Map<String, dynamic>;
                                              final String nombre =
                                                  data['dispositivo'] ?? '';
                                              final double kwhVal =
                                                  (data['kwh'] ?? 0.0)
                                                      .toDouble();
                                              final double costoVal =
                                                  CalculadoraConsumo.convertirMoneda(
                                                    (data['costoEstimado'] ??
                                                            0.0)
                                                        .toDouble(),
                                                    monedaStr,
                                                  );
                                              return BarTooltipItem(
                                                '$nombre\n',
                                                const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 12,
                                                ),
                                                children: [
                                                  TextSpan(
                                                    text:
                                                        '${kwhVal.toStringAsFixed(2)} kWh • $simbolo${costoVal.toStringAsFixed(2)} $codigoMoneda',
                                                    style: const TextStyle(
                                                      color: AppTheme.pearGreen,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      fontSize: 11.5,
                                                    ),
                                                  ),
                                                ],
                                              );
                                            },
                                      ),
                                    ),
                                    titlesData: FlTitlesData(
                                      topTitles: const AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: false,
                                        ),
                                      ),
                                      rightTitles: const AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: false,
                                        ),
                                      ),
                                      leftTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          reservedSize: 44,
                                          getTitlesWidget: (value, meta) {
                                            if (value == meta.max) {
                                              return const SizedBox.shrink();
                                            }
                                            final String txt = techoY < 10
                                                ? value.toStringAsFixed(2)
                                                : value.toStringAsFixed(1);
                                            return Text(
                                              txt,
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: colorTextoEjes,
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                      bottomTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          reservedSize: 28,
                                          getTitlesWidget: (value, meta) {
                                            int index = value.toInt();
                                            if (index >= 0 &&
                                                index < docs.length) {
                                              final data =
                                                  docs[index].data()
                                                      as Map<String, dynamic>;
                                              String name =
                                                  data['dispositivo'] ?? '';
                                              if (name.length > 6) {
                                                name =
                                                    '${name.substring(0, 5)}.';
                                              }
                                              return Padding(
                                                padding: const EdgeInsets.only(
                                                  top: 8.0,
                                                ),
                                                child: Text(
                                                  name,
                                                  style: TextStyle(
                                                    fontSize: 10.5,
                                                    color: colorTextoEjes,
                                                  ),
                                                ),
                                              );
                                            }
                                            return const Text('');
                                          },
                                        ),
                                      ),
                                    ),
                                    barGroups: docs.asMap().entries.map((
                                      entry,
                                    ) {
                                      int idx = entry.key;
                                      var data =
                                          entry.value.data()
                                              as Map<String, dynamic>;
                                      double val = _tipoGrafica == 'general'
                                          ? (data['kwh'] ?? 0.0).toDouble()
                                          : CalculadoraConsumo.convertirMoneda(
                                              (data['costoEstimado'] ?? 0.0)
                                                  .toDouble(),
                                              monedaStr,
                                            );
                                      final double minVisual = techoY * 0.03;
                                      final double barraVal =
                                          val > 0 && val < minVisual
                                          ? minVisual
                                          : val;

                                      return BarChartGroupData(
                                        x: idx,
                                        barRods: [
                                          BarChartRodData(
                                            toY: barraVal,
                                            color: _tipoGrafica == 'general'
                                                ? (esOscuro
                                                      ? AppTheme.celestialBlue
                                                      : AppTheme.havelsock)
                                                : AppTheme.pearGreen,
                                            width: 15,
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                        ],
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 22),

                  // ENCABEZADO Y SELECTOR DE ORDEN DEL HISTORIAL
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Historial de Registros',
                          style: TextStyle(
                            fontSize: 17.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                            color: colorTitulo,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 155,
                        child: DropdownButtonFormField<String>(
                          initialValue: _filtroOrden,
                          dropdownColor: esOscuro
                              ? const Color(0xFF2C2C2C)
                              : Colors.white,
                          iconEnabledColor: colorTitulo,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: esOscuro
                                ? Colors.white
                                : const Color(0xFF1E293B),
                          ),
                          decoration: _decoracionSelector(esOscuro),
                          items: const [
                            DropdownMenuItem(
                              value: 'reciente',
                              child: Text('Más reciente'),
                            ),
                            DropdownMenuItem(
                              value: 'consumo',
                              child: Text('Mayor consumo'),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _filtroOrden = val);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // LISTA DEL HISTORIAL CON MONEDA DINÁMICA Y CONTRASTE
                  Container(
                    height: 270,
                    decoration: BoxDecoration(
                      color: esOscuro ? const Color(0xFF1E1E1E) : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: esOscuro ? Colors.white12 : Colors.grey.shade300,
                      ),
                    ),
                    child: docs.isEmpty
                        ? Center(
                            child: Text(
                              'Aún no hay aparatos registrados.',
                              style: TextStyle(
                                color: esOscuro
                                    ? Colors.white60
                                    : Colors.grey.shade600,
                              ),
                            ),
                          )
                        : ListView.separated(
                            itemCount: docs.length,
                            separatorBuilder: (_, _) => Divider(
                              height: 1,
                              color: esOscuro
                                  ? Colors.white10
                                  : Colors.grey.shade200,
                            ),
                            itemBuilder: (context, index) {
                              final data =
                                  docs[index].data() as Map<String, dynamic>;
                              final String dispositivo =
                                  data['dispositivo'] ?? 'Dispositivo';
                              final double kwh = (data['kwh'] ?? 0.0)
                                  .toDouble();
                              final double costoMXN =
                                  (data['costoEstimado'] ?? 0.0).toDouble();
                              final double costoConvertido =
                                  CalculadoraConsumo.convertirMoneda(
                                    costoMXN,
                                    monedaStr,
                                  );
                              final double watts = (data['watts'] ?? 0.0)
                                  .toDouble();
                              final double horas = (data['horasDia'] ?? 0.0)
                                  .toDouble();

                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: esOscuro
                                      ? AppTheme.smalt
                                      : AppTheme.morningDew,
                                  child: Icon(
                                    Icons.bolt,
                                    color: esOscuro
                                        ? AppTheme.pearGreen
                                        : AppTheme.smalt,
                                    size: 18,
                                  ),
                                ),
                                title: Text(
                                  dispositivo,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: esOscuro
                                        ? Colors.white
                                        : const Color(0xFF1E293B),
                                  ),
                                ),
                                subtitle: Text(
                                  '${watts.toStringAsFixed(0)} W • $horas hrs/día',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: esOscuro
                                        ? Colors.white60
                                        : const Color(0xFF64748B),
                                  ),
                                ),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${kwh.toStringAsFixed(2)} kWh',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                        color: colorTitulo,
                                      ),
                                    ),
                                    Text(
                                      '$simbolo${costoConvertido.toStringAsFixed(2)} $codigoMoneda',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: esOscuro
                                            ? AppTheme.pearGreen
                                            : Colors.green.shade700,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// -----------------------------------------------------------------------------
// TAB 3: DISPOSITIVOS / LISTADO (Editar sin pantalla roja, eliminar y filtrar)
// -----------------------------------------------------------------------------
class TabDispositivos extends StatefulWidget {
  const TabDispositivos({super.key});

  @override
  State<TabDispositivos> createState() => _TabDispositivosState();
}

class _TabDispositivosState extends State<TabDispositivos> {
  bool _soloMesActual = true;

  Future<void> _editarDispositivo(
    BuildContext context,
    String uid,
    String docId,
    Map<String, dynamic> dataActual,
  ) async {
    final nombreCtrl = TextEditingController(
      text: dataActual['dispositivo']?.toString() ?? '',
    );
    final wattsCtrl = TextEditingController(
      text: (dataActual['watts'] ?? 0).toString(),
    );
    final horasCtrl = TextEditingController(
      text: (dataActual['horasDia'] ?? 0).toString(),
    );
    final diasCtrl = TextEditingController(
      text: (dataActual['diasMes'] ?? 30).toString(),
    );

    bool guardando = false;

    final bool? guardado = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Editar Dispositivo'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nombreCtrl,
                  enabled: !guardando,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del Dispositivo',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: wattsCtrl,
                  enabled: !guardando,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Potencia (Watts)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: horasCtrl,
                  enabled: !guardando,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Uso diario (Horas)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: diasCtrl,
                  enabled: !guardando,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Días al mes',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: guardando ? null : () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: guardando
                  ? null
                  : () async {
                      final String nombre = nombreCtrl.text.trim();
                      final double? watts = double.tryParse(
                        wattsCtrl.text.trim(),
                      );
                      final double? horas = double.tryParse(
                        horasCtrl.text.trim(),
                      );
                      final int? dias = int.tryParse(diasCtrl.text.trim());

                      if (nombre.isEmpty ||
                          watts == null ||
                          horas == null ||
                          dias == null ||
                          watts <= 0 ||
                          horas <= 0 ||
                          dias <= 0) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Completa todos los valores correctamente.',
                            ),
                          ),
                        );
                        return;
                      }

                      setDialogState(() => guardando = true);

                      final double kwhNuevo = CalculadoraConsumo.calcularKWh(
                        watts,
                        horas,
                        dias,
                      );
                      final double costoNuevo =
                          CalculadoraConsumo.calcularCostoEstimado(kwhNuevo);

                      try {
                        await FirebaseFirestore.instance
                            .collection('usuarios')
                            .doc(uid)
                            .collection('consumos')
                            .doc(docId)
                            .update({
                              'dispositivo': nombre,
                              'watts': watts,
                              'horasDia': horas,
                              'diasMes': dias,
                              'kwh': double.parse(kwhNuevo.toStringAsFixed(2)),
                              'costoEstimado': double.parse(
                                costoNuevo.toStringAsFixed(2),
                              ),
                            });

                        if (ctx.mounted) Navigator.pop(ctx, true);
                      } catch (e) {
                        if (ctx.mounted) {
                          setDialogState(() => guardando = false);
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content: Text('Error al actualizar el aparato.'),
                            ),
                          );
                        }
                      }
                    },
              child: guardando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Guardar'),
            ),
          ],
        ),
      ),
    );

    if (guardado == true && mounted) {
      ScaffoldMessenger.of(this.context).showSnackBar(
        const SnackBar(content: Text('Dispositivo actualizado correctamente.')),
      );
    }

    Future.delayed(const Duration(milliseconds: 300), () {
      nombreCtrl.dispose();
      wattsCtrl.dispose();
      horasCtrl.dispose();
      diasCtrl.dispose();
    });
  }

  Future<void> _eliminarDispositivo(
    BuildContext context,
    String uid,
    String docId,
    String nombre,
  ) async {
    final bool? confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Dispositivo'),
        content: Text('¿Deseas eliminar "$nombre" de tus registros?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(uid)
          .collection('consumos')
          .doc(docId)
          .delete();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"$nombre" eliminado del listado.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final User? usuario = FirebaseAuth.instance.currentUser;
    final bool esOscuro = Theme.of(context).brightness == Brightness.dark;
    final DateTime ahora = DateTime.now();
    final String nombreMes = CalculadoraConsumo.nombreMesActual(ahora);
    final Color colorTitulo = esOscuro
        ? AppTheme.celestialBlue
        : AppTheme.smalt;

    return StreamBuilder<DocumentSnapshot>(
      stream: usuario == null
          ? null
          : FirebaseFirestore.instance
                .collection('usuarios')
                .doc(usuario.uid)
                .snapshots(),
      builder: (context, userSnapshot) {
        String monedaStr = 'MXN - Peso Mexicano';
        if (userSnapshot.hasData &&
            userSnapshot.data != null &&
            userSnapshot.data!.exists) {
          var userData = userSnapshot.data!.data() as Map<String, dynamic>?;
          if (userData != null && userData['moneda'] != null) {
            monedaStr = userData['moneda'];
          }
        }
        final String simbolo = CalculadoraConsumo.obtenerSimboloMoneda(
          monedaStr,
        );
        final String codigoMoneda = monedaStr.split(' ')[0];

        return StreamBuilder<QuerySnapshot>(
          stream: usuario == null
              ? null
              : FirebaseFirestore.instance
                    .collection('usuarios')
                    .doc(usuario.uid)
                    .collection('consumos')
                    .orderBy('fecha', descending: true)
                    .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final todosDocs = snapshot.data?.docs ?? [];
            final docsFiltrados = _soloMesActual
                ? todosDocs.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return CalculadoraConsumo.esDelMesActual(
                      data['fecha'],
                      ahora,
                    );
                  }).toList()
                : todosDocs;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _soloMesActual
                              ? 'Aparatos • $nombreMes'
                              : 'Todos los Aparatos (${docsFiltrados.length})',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: colorTitulo,
                          ),
                        ),
                      ),
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment<bool>(
                            value: true,
                            label: Text(
                              'Mes actual',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                          ButtonSegment<bool>(
                            value: false,
                            label: Text(
                              'Todos',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                        selected: {_soloMesActual},
                        onSelectionChanged: (Set<bool> seleccion) {
                          setState(() {
                            _soloMesActual = seleccion.first;
                          });
                        },
                        style: ButtonStyle(
                          visualDensity: VisualDensity.compact,
                          backgroundColor: WidgetStateProperty.resolveWith((
                            states,
                          ) {
                            if (states.contains(WidgetState.selected)) {
                              return esOscuro
                                  ? AppTheme.havelsock
                                  : AppTheme.smalt;
                            }
                            return esOscuro
                                ? const Color(0xFF1E1E1E)
                                : Colors.white;
                          }),
                          foregroundColor: WidgetStateProperty.resolveWith((
                            states,
                          ) {
                            if (states.contains(WidgetState.selected)) {
                              return Colors.white;
                            }
                            return esOscuro
                                ? Colors.white70
                                : const Color(0xFF334155);
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: docsFiltrados.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Text(
                              _soloMesActual
                                  ? 'No hay dispositivos registrados en $nombreMes.'
                                  : 'No hay dispositivos registrados en tu cuenta.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: esOscuro
                                    ? Colors.white60
                                    : Colors.grey.shade600,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                          itemCount: docsFiltrados.length,
                          itemBuilder: (context, index) {
                            final doc = docsFiltrados[index];
                            final data = doc.data() as Map<String, dynamic>;
                            final String dispositivo =
                                data['dispositivo'] ?? 'Dispositivo';
                            final double watts = (data['watts'] ?? 0.0)
                                .toDouble();
                            final double horas = (data['horasDia'] ?? 0.0)
                                .toDouble();
                            final int dias = (data['diasMes'] ?? 30).toInt();
                            final double kwh = (data['kwh'] ?? 0.0).toDouble();
                            final double costoMXN =
                                (data['costoEstimado'] ?? 0.0).toDouble();
                            final double costoConvertido =
                                CalculadoraConsumo.convertirMoneda(
                                  costoMXN,
                                  monedaStr,
                                );

                            return Card(
                              elevation: 2,
                              color: esOscuro
                                  ? const Color(0xFF1E1E1E)
                                  : Colors.white,
                              margin: const EdgeInsets.symmetric(vertical: 7),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(
                                  color: esOscuro
                                      ? Colors.white12
                                      : Colors.grey.shade200,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(15.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.devices,
                                          color: colorTitulo,
                                          size: 22,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            dispositivo,
                                            style: TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.w600,
                                              color: colorTitulo,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: 'Editar aparato',
                                          icon: Icon(
                                            Icons.edit_outlined,
                                            size: 20,
                                            color: esOscuro
                                                ? AppTheme.celestialBlue
                                                : AppTheme.havelsock,
                                          ),
                                          onPressed: usuario == null
                                              ? null
                                              : () => _editarDispositivo(
                                                  context,
                                                  usuario.uid,
                                                  doc.id,
                                                  data,
                                                ),
                                        ),
                                        IconButton(
                                          tooltip: 'Eliminar aparato',
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            size: 20,
                                            color: Colors.redAccent,
                                          ),
                                          onPressed: usuario == null
                                              ? null
                                              : () => _eliminarDispositivo(
                                                  context,
                                                  usuario.uid,
                                                  doc.id,
                                                  dispositivo,
                                                ),
                                        ),
                                      ],
                                    ),
                                    const Divider(height: 16),
                                    Text(
                                      '• Potencia: ${watts.toStringAsFixed(0)} Watts',
                                    ),
                                    Text('• Uso diario: $horas horas'),
                                    Text('• Días al mes: $dias días'),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Consumo: ${kwh.toStringAsFixed(2)} kWh',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: esOscuro
                                                ? AppTheme.celestialBlue
                                                : AppTheme.havelsock,
                                          ),
                                        ),
                                        Text(
                                          'Gasto: $simbolo${costoConvertido.toStringAsFixed(2)} $codigoMoneda',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: esOscuro
                                                ? AppTheme.pearGreen
                                                : Colors.green.shade700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
