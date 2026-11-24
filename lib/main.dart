import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MiAppConsumo());
}

// -----------------------------------------------------------------------------
// TEMA DE COLORES OFICIAL DE LUMINA Y GESTIÓN DE TEMA DINÁMICO
// -----------------------------------------------------------------------------
class AppTheme {
  static const Color smalt = Color(0xFF042C8F);
  static const Color havelsock = Color(0xFF4891E7);
  static const Color celestialBlue = Color(0xFF86D0FD);
  static const Color morningDew = Color(0xFFC1E5FB);
  static const Color pearGreen = Color(0xFFBBE11A);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: smalt,
      scaffoldBackgroundColor: const Color(0xFFF4F8FA),
      appBarTheme: const AppBarTheme(
        backgroundColor: smalt,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: smalt,
      scaffoldBackgroundColor: const Color(0xFF121212),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1F1F1F),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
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
  ThemeMode _themeMode = ThemeMode.light;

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
    if (!PrivacyWrapper.blurEnabled) return;
    setState(() {
      _isBlurred =
          state == AppLifecycleState.paused ||
          state == AppLifecycleState.inactive;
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
                      fontWeight: FontWeight.bold,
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
// LÓGICA DE CÁLCULO Y CONVERSIÓN DE MONEDA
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
      return costoMXN * 0.05; // Tasa estimada 1 USD = 20 MXN
    }
    if (monedaStr.contains('EUR')) return costoMXN * 0.045;
    if (monedaStr.contains('COP')) return costoMXN * 240.0;
    if (monedaStr.contains('ARS')) return costoMXN * 40.0;
    if (monedaStr.contains('CLP')) return costoMXN * 55.0;
    if (monedaStr.contains('BRL')) return costoMXN * 0.30;
    return costoMXN; // MXN por defecto
  }

  static String obtenerSimboloMoneda(String monedaStr) {
    if (monedaStr.contains('USD')) return 'US\$';
    if (monedaStr.contains('EUR')) return '€';
    if (monedaStr.contains('BRL')) return 'R\$';
    return '\$';
  }
}

// -----------------------------------------------------------------------------
// HELPER VISUAL PARA AVATAR DE USUARIO EN LUMINA
// -----------------------------------------------------------------------------
Widget construirAvatarUsuario({
  String? photoUrl,
  double radius = 20,
  double iconSize = 24,
}) {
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
        _mostrarSnackBar(
          'Error al iniciar sesión con Google: ${e.description ?? e}',
        );
      }
    } catch (e) {
      if (mounted) {
        _mostrarSnackBar('Error al iniciar sesión con Google: $e');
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

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.electric_bolt, size: 80, color: AppTheme.smalt),
              const SizedBox(height: 10),
              const Text(
                'LUMINA',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.smalt,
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
                          labelText: 'Contraseña',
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
                              fontWeight: FontWeight.bold,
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
                child: const Text(
                  '¿No tienes cuenta? Regístrate aquí',
                  style: TextStyle(color: AppTheme.smalt),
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
              'fechaCreacion': Timestamp.now(),
            });
      }

      if (mounted) Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      String mensaje = 'Error al registrar usuario';
      if (e.code == 'weak-password') mensaje = 'La contraseña es muy débil';
      if (e.code == 'email-already-in-use') {
        mensaje = 'El correo ya está registrado';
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
              onTap: () {
                MiAppConsumo.of(context)?.cambiarTema(ThemeMode.light);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.dark_mode),
              title: const Text('Oscuro'),
              onTap: () {
                MiAppConsumo.of(context)?.cambiarTema(ThemeMode.dark);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings_system_daydream),
              title: const Text('Igual que el sistema'),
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

  void _mostrarSelectorRed(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Preferencia de Red'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(40),
              ),
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Red establecida a: Solo Red Móvil'),
                  ),
                );
              },
              child: const Text('Red Móvil'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(40),
              ),
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Red establecida a: Solo Wi-Fi'),
                  ),
                );
              },
              child: const Text('Wi-Fi'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(40),
              ),
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Red establecida a: Ambos (Móvil y Wi-Fi)'),
                  ),
                );
              },
              child: const Text('Ambos'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;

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

        if (snapshot.hasData &&
            snapshot.data != null &&
            snapshot.data!.exists) {
          var data = snapshot.data!.data() as Map<String, dynamic>?;
          if (data != null) {
            if (data['apodo'] != null &&
                data['apodo'].toString().trim().isNotEmpty) {
              apodoMostrar = data['apodo'];
            }
            if (data['photoUrl'] != null &&
                data['photoUrl'].toString().trim().isNotEmpty) {
              fotoMostrar = data['photoUrl'].toString().trim();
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
                    radius: 36,
                    iconSize: 40,
                  ),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.person_outline,
                    color: AppTheme.smalt,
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
                  leading: const Icon(
                    Icons.notifications_outlined,
                    color: AppTheme.smalt,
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
                  leading: const Icon(Icons.security, color: AppTheme.smalt),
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
                  leading: const Icon(
                    Icons.settings_outlined,
                    color: AppTheme.smalt,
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
                      subtitle: const Text('Móvil, Wi-Fi o Ambos'),
                      onTap: () {
                        Navigator.pop(context);
                        _mostrarSelectorRed(context);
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
                      fontWeight: FontWeight.bold,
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
            selectedItemColor: AppTheme.smalt,
            unselectedItemColor: Colors.grey,
            backgroundColor: Colors.white,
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
// PÁGINA ANIDADA: PERFIL DE USUARIO
// -----------------------------------------------------------------------------
class PaginaPerfil extends StatefulWidget {
  const PaginaPerfil({super.key});

  @override
  State<PaginaPerfil> createState() => _PaginaPerfilState();
}

class _PaginaPerfilState extends State<PaginaPerfil> {
  final _apodoController = TextEditingController();
  final User? user = FirebaseAuth.instance.currentUser;
  String? _fotoPerfilUrl;
  bool _cargando = false;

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

    if (mounted) {
      setState(() {
        if (doc.exists && data?['apodo'] != null) {
          _apodoController.text = data!['apodo'];
        } else {
          _apodoController.text = user?.displayName ?? '';
        }

        if (fotoFirestore != null && fotoFirestore.trim().isNotEmpty) {
          _fotoPerfilUrl = fotoFirestore.trim();
        } else if (user?.photoURL != null &&
            user!.photoURL!.trim().isNotEmpty) {
          _fotoPerfilUrl = user!.photoURL!.trim();
        }
      });
    }
  }

  Future<void> _guardarPerfil() async {
    if (user == null) return;
    setState(() => _cargando = true);
    try {
      String nuevoApodo = _apodoController.text.trim();
      final Map<String, dynamic> payload = {
        'apodo': nuevoApodo,
        if (_fotoPerfilUrl != null && _fotoPerfilUrl!.trim().isNotEmpty)
          'photoUrl': _fotoPerfilUrl!.trim(),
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
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error al actualizar: $e')));
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil de Usuario')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            construirAvatarUsuario(
              photoUrl: _fotoPerfilUrl,
              radius: 50,
              iconSize: 60,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Función para subir foto desde galería simulada',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.camera_alt),
              label: const Text('Cambiar foto de perfil'),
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
// PÁGINA ANIDADA: NOTIFICACIONES
// -----------------------------------------------------------------------------
class PaginaNotificaciones extends StatefulWidget {
  const PaginaNotificaciones({super.key});

  @override
  State<PaginaNotificaciones> createState() => _PaginaNotificacionesState();
}

class _PaginaNotificacionesState extends State<PaginaNotificaciones> {
  bool _activas = true;
  final _limiteKwhController = TextEditingController(text: '200');
  final _limiteDineroController = TextEditingController(text: '1500');

  @override
  void dispose() {
    _limiteKwhController.dispose();
    _limiteDineroController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notificaciones y Alertas')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            SwitchListTile(
              title: const Text(
                'Activar Notificaciones de Alerta',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text(
                'Recibe notificaciones en la barra de tareas al superar límites',
              ),
              value: _activas,
              onChanged: (val) {
                setState(() => _activas = val);
              },
            ),
            const Divider(height: 30),
            TextField(
              controller: _limiteKwhController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Límite de Consumo (kWh)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.bolt),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _limiteDineroController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Límite de Costo Estimado',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.attach_money),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      '¡Alerta LUMINA! Límites actualizados con éxito.',
                    ),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Guardar Límites'),
            ),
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
            content: Text('Error: Reautentícate para cambiar contraseña'),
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
            content: Text(
              'Error al conectar con Google: ${e.description ?? e}',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al conectar con Google: $e')),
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
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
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
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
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
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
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
// PÁGINA ANIDADA: AJUSTES GENERALES
// -----------------------------------------------------------------------------
class PaginaAjustesGeneral extends StatefulWidget {
  const PaginaAjustesGeneral({super.key});

  @override
  State<PaginaAjustesGeneral> createState() => _PaginaAjustesGeneralState();
}

class _PaginaAjustesGeneralState extends State<PaginaAjustesGeneral> {
  String _monedaSeleccionada = 'MXN - Peso Mexicano';
  bool _guardandoMoneda = false;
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
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al guardar moneda: $e')));
      }
    } finally {
      if (mounted) setState(() => _guardandoMoneda = false);
    }
  }

  Future<void> _borrarHistorialConsumos() async {
    if (user != null) {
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
            content: Text('Historial de consumos borrado con éxito'),
          ),
        );
      }
    }
  }

  Future<void> _borrarHistorialGeneral() async {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Historial general simplificado restablecido'),
        ),
      );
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
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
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
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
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
    return Scaffold(
      appBar: AppBar(title: const Text('Acerca de esta app')),
      body: ListView(
        padding: const EdgeInsets.all(20.0),
        children: const [
          Text(
            'Acerca de esta app',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: AppTheme.smalt,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'LUMINA es una solución avanzada de software desarrollada para el control, cálculo y visualización del consumo eléctrico y optimización de dispositivos.',
          ),
          Divider(height: 30),
          Text(
            'Licencias de código',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: AppTheme.smalt,
            ),
          ),
          SizedBox(height: 6),
          Text(
            '• firebase_core\n• cloud_firestore\n• firebase_auth\n• fl_chart\n• intl\n• google_sign_in',
          ),
          Divider(height: 30),
          Text(
            'Versión de LUMINA',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: AppTheme.smalt,
            ),
          ),
          SizedBox(height: 6),
          Text('1.0.0 (Release 2026)'),
          Divider(height: 30),
          Text(
            'Certificación',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: AppTheme.smalt,
            ),
          ),
          SizedBox(height: 6),
          Text('[ En proceso de validación de seguridad / Play Protect ]'),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// TAB 1: INICIO (Con conversión de moneda dinámica)
// -----------------------------------------------------------------------------
class TabInicio extends StatelessWidget {
  const TabInicio({super.key});

  @override
  Widget build(BuildContext context) {
    final User? usuario = FirebaseAuth.instance.currentUser;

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
        String simbolo = CalculadoraConsumo.obtenerSimboloMoneda(monedaStr);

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

            final docs = snapshot.data?.docs ?? [];
            double totalKWh = 0;
            double totalCostoMXN = 0;

            for (var doc in docs) {
              final data = doc.data() as Map<String, dynamic>;
              totalKWh += (data['kwh'] ?? 0.0).toDouble();
              totalCostoMXN += (data['costoEstimado'] ?? 0.0).toDouble();
            }

            double totalCostoConvertido = CalculadoraConsumo.convertirMoneda(
              totalCostoMXN,
              monedaStr,
            );

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                            size: 50,
                            color: AppTheme.pearGreen,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Resumen General del Mes',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  '${totalKWh.toStringAsFixed(2)} kWh',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Est. $simbolo${totalCostoConvertido.toStringAsFixed(2)} (${monedaStr.split(' ')[0]})',
                                  style: const TextStyle(
                                    color: AppTheme.pearGreen,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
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
                  const Text(
                    'Consumo General Simplificado',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.smalt,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 250,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.celestialBlue),
                    ),
                    child: docs.isEmpty
                        ? const Center(
                            child: Text(
                              'No hay consumos registrados para mostrar gráficos.',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : BarChart(
                            BarChartData(
                              borderData: FlBorderData(show: false),
                              titlesData: FlTitlesData(
                                topTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                rightTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 40,
                                  ),
                                ),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, meta) {
                                      int index = value.toInt();
                                      if (index >= 0 && index < docs.length) {
                                        final data =
                                            docs[index].data()
                                                as Map<String, dynamic>;
                                        String disp =
                                            data['dispositivo'] ?? 'Aparato';
                                        if (disp.length > 5) {
                                          disp = '${disp.substring(0, 4)}.';
                                        }
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            top: 8.0,
                                          ),
                                          child: Text(
                                            disp,
                                            style: const TextStyle(
                                              fontSize: 10,
                                            ),
                                          ),
                                        );
                                      }
                                      return const Text('');
                                    },
                                  ),
                                ),
                              ),
                              barGroups: docs.asMap().entries.map((entry) {
                                int index = entry.key;
                                var data =
                                    entry.value.data() as Map<String, dynamic>;
                                double kwh = (data['kwh'] ?? 0.0).toDouble();
                                return BarChartGroupData(
                                  x: index,
                                  barRods: [
                                    BarChartRodData(
                                      toY: kwh,
                                      color: AppTheme.havelsock,
                                      width: 14,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),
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
// TAB 2: CONSUMOS (Sin Scaffold interno y con desbordamiento corregido)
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

  @override
  Widget build(BuildContext context) {
    final bool esOscuro = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            elevation: 3,
            color: esOscuro ? const Color(0xFF1E1E1E) : AppTheme.morningDew,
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
                      fontWeight: FontWeight.bold,
                      color: esOscuro ? AppTheme.celestialBlue : AppTheme.smalt,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _dispositivoController,
                    style: TextStyle(
                      color: esOscuro ? Colors.white : Colors.black,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Nombre del Dispositivo',
                      labelStyle: TextStyle(
                        color: esOscuro ? Colors.white70 : Colors.black54,
                      ),
                      fillColor: esOscuro
                          ? const Color(0xFF2C2C2C)
                          : Colors.white,
                      filled: true,
                      border: const OutlineInputBorder(),
                      prefixIcon: Icon(
                        Icons.devices,
                        color: esOscuro
                            ? AppTheme.celestialBlue
                            : AppTheme.smalt,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _wattsController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(
                            color: esOscuro ? Colors.white : Colors.black,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Watts (W)',
                            labelStyle: TextStyle(
                              color: esOscuro ? Colors.white70 : Colors.black54,
                            ),
                            fillColor: esOscuro
                                ? const Color(0xFF2C2C2C)
                                : Colors.white,
                            filled: true,
                            border: const OutlineInputBorder(),
                            prefixIcon: Icon(
                              Icons.flash_on,
                              color: esOscuro
                                  ? AppTheme.celestialBlue
                                  : AppTheme.smalt,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _horasController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: TextStyle(
                            color: esOscuro ? Colors.white : Colors.black,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Horas/Día',
                            labelStyle: TextStyle(
                              color: esOscuro ? Colors.white70 : Colors.black54,
                            ),
                            fillColor: esOscuro
                                ? const Color(0xFF2C2C2C)
                                : Colors.white,
                            filled: true,
                            border: const OutlineInputBorder(),
                            prefixIcon: Icon(
                              Icons.access_time,
                              color: esOscuro
                                  ? AppTheme.celestialBlue
                                  : AppTheme.smalt,
                            ),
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
                      color: esOscuro ? Colors.white : Colors.black,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Días al mes',
                      labelStyle: TextStyle(
                        color: esOscuro ? Colors.white70 : Colors.black54,
                      ),
                      fillColor: esOscuro
                          ? const Color(0xFF2C2C2C)
                          : Colors.white,
                      filled: true,
                      border: const OutlineInputBorder(),
                      prefixIcon: Icon(
                        Icons.calendar_today,
                        color: esOscuro
                            ? AppTheme.celestialBlue
                            : AppTheme.smalt,
                      ),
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
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Detalle Gráfico',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: esOscuro ? Colors.white : AppTheme.smalt,
                  ),
                ),
              ),
              SizedBox(
                width: 145,
                child: DropdownButtonFormField<String>(
                  initialValue: _tipoGrafica,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'general',
                      child: Text(
                        'Uso General',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'dispositivo',
                      child: Text('Por Disp.', style: TextStyle(fontSize: 13)),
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
          StreamBuilder<QuerySnapshot>(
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

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 220,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.celestialBlue),
                    ),
                    child: docs.isEmpty
                        ? const Center(child: Text('Sin datos para graficar.'))
                        : BarChart(
                            BarChartData(
                              borderData: FlBorderData(show: false),
                              titlesData: FlTitlesData(
                                topTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                rightTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 35,
                                  ),
                                ),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, meta) {
                                      int index = value.toInt();
                                      if (index >= 0 && index < docs.length) {
                                        final data =
                                            docs[index].data()
                                                as Map<String, dynamic>;
                                        String name = data['dispositivo'] ?? '';
                                        if (name.length > 5) {
                                          name = '${name.substring(0, 4)}.';
                                        }
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            top: 8.0,
                                          ),
                                          child: Text(
                                            name,
                                            style: const TextStyle(
                                              fontSize: 10,
                                            ),
                                          ),
                                        );
                                      }
                                      return const Text('');
                                    },
                                  ),
                                ),
                              ),
                              barGroups: docs.asMap().entries.map((entry) {
                                int idx = entry.key;
                                var data =
                                    entry.value.data() as Map<String, dynamic>;
                                double val = _tipoGrafica == 'general'
                                    ? (data['kwh'] ?? 0.0).toDouble()
                                    : (data['costoEstimado'] ?? 0.0).toDouble();
                                return BarChartGroupData(
                                  x: idx,
                                  barRods: [
                                    BarChartRodData(
                                      toY: val,
                                      color: _tipoGrafica == 'general'
                                          ? AppTheme.havelsock
                                          : AppTheme.pearGreen,
                                      width: 14,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Historial de Registros',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: esOscuro ? Colors.white : AppTheme.smalt,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 145,
                        child: DropdownButtonFormField<String>(
                          initialValue: _filtroOrden,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'reciente',
                              child: Text(
                                'Más reciente',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'consumo',
                              child: Text(
                                'Mayor consumo',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _filtroOrden = val);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 260,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: docs.isEmpty
                        ? const Center(
                            child: Text(
                              'Aún no hay aparatos registrados.',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            itemCount: docs.length,
                            itemBuilder: (context, index) {
                              final data =
                                  docs[index].data() as Map<String, dynamic>;
                              final String dispositivo =
                                  data['dispositivo'] ?? 'Dispositivo';
                              final double kwh = (data['kwh'] ?? 0.0)
                                  .toDouble();
                              final double costo =
                                  (data['costoEstimado'] ?? 0.0).toDouble();
                              final double watts = (data['watts'] ?? 0.0)
                                  .toDouble();
                              final double horas = (data['horasDia'] ?? 0.0)
                                  .toDouble();

                              return ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: AppTheme.morningDew,
                                  child: Icon(
                                    Icons.bolt,
                                    color: AppTheme.smalt,
                                    size: 18,
                                  ),
                                ),
                                title: Text(
                                  dispositivo,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                subtitle: Text(
                                  '$watts W • $horas hrs/día',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '$kwh kWh',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: AppTheme.smalt,
                                      ),
                                    ),
                                    Text(
                                      '\$$costo MXN',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.green,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// TAB 3: DISPOSITIVOS (Sin Scaffold interno)
// -----------------------------------------------------------------------------
class TabDispositivos extends StatelessWidget {
  const TabDispositivos({super.key});

  @override
  Widget build(BuildContext context) {
    final User? usuario = FirebaseAuth.instance.currentUser;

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
        String simbolo = CalculadoraConsumo.obtenerSimboloMoneda(monedaStr);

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

            final docs = snapshot.data?.docs ?? [];

            if (docs.isEmpty) {
              return const Center(
                child: Text(
                  'No hay dispositivos registrados en tu cuenta.',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final data = docs[index].data() as Map<String, dynamic>;
                final String dispositivo = data['dispositivo'] ?? 'Dispositivo';
                final double watts = (data['watts'] ?? 0.0).toDouble();
                final double horas = (data['horasDia'] ?? 0.0).toDouble();
                final int dias = (data['diasMes'] ?? 30).toInt();
                final double kwh = (data['kwh'] ?? 0.0).toDouble();
                final double costoMXN = (data['costoEstimado'] ?? 0.0)
                    .toDouble();
                final double costoConvertido =
                    CalculadoraConsumo.convertirMoneda(costoMXN, monedaStr);

                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.devices, color: AppTheme.smalt),
                            const SizedBox(width: 8),
                            Text(
                              dispositivo,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.smalt,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 20),
                        Text('• Potencia: $watts Watts'),
                        Text('• Uso diario: $horas horas'),
                        Text('• Días al mes: $dias días'),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Consumo: $kwh kWh',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.havelsock,
                              ),
                            ),
                            Text(
                              'Gasto: $simbolo${costoConvertido.toStringAsFixed(2)} ${monedaStr.split(' ')[0]}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
