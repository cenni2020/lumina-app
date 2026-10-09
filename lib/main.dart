import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MiAppConsumo());
}

// -----------------------------------------------------------------------------
// TEMA DE COLORES OFICIAL DE LUMINA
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
}

class MiAppConsumo extends StatelessWidget {
  const MiAppConsumo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LUMINA - Control de Consumo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthWrapper(),
    );
  }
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
          return const PantallaConsumo();
        }
        return const PantallaLogin();
      },
    );
  }
}

// -----------------------------------------------------------------------------
// PANTALLA DE INICIO DE SESIÓN (LOGIN)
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

  void _mostrarSnackBar(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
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
                color: Colors.white,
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
                                onPressed: _iniciarSesion,
                                child: const Text(
                                  'Iniciar Sesión',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 15),
              TextButton(
                onPressed: () {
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
// PANTALLA DE REGISTRO DE USUARIO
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

      // Crear documento del usuario en Firestore
      if (userCred.user != null) {
        await FirebaseFirestore.instance
            .collection('usuarios')
            .doc(userCred.user!.uid)
            .set({
              'nombre': nombre,
              'email': email,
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
      if (e.code == 'invalid-email') {
        mensaje = 'El correo electrónico no es válido';
      }
      if (e.code == 'operation-not-allowed') {
        mensaje = 'El registro con correo y contraseña no está habilitado';
      }
      if (e.code == 'network-request-failed') {
        mensaje = 'No se pudo conectar. Revisa tu conexión a internet';
      }
      if (e.code == 'too-many-requests') {
        mensaje = 'Demasiados intentos. Inténtalo de nuevo más tarde';
      }
      if (mensaje == 'Error al registrar usuario') {
        mensaje = 'Error al registrar usuario (${e.code})';
      }
      _mostrarSnackBar(mensaje);
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _mostrarSnackBar(String texto) {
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
// PANTALLA PRINCIPAL DE CONSUMO (AISLADA POR USUARIO)
// -----------------------------------------------------------------------------
class PantallaConsumo extends StatefulWidget {
  const PantallaConsumo({super.key});

  @override
  State<PantallaConsumo> createState() => _PantallaConsumoState();
}

class _PantallaConsumoState extends State<PantallaConsumo> {
  final TextEditingController _montoController = TextEditingController();
  final TextEditingController _conceptoController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final User? _usuarioActual = FirebaseAuth.instance.currentUser;

  Future<void> _guardarConsumo() async {
    final String montoText = _montoController.text.trim();
    final String conceptoText = _conceptoController.text.trim();

    if (montoText.isEmpty || double.tryParse(montoText) == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Ingresa un monto válido')));
      return;
    }

    if (_usuarioActual == null) return;

    final double monto = double.parse(montoText);

    // Guardar consumos dentro de la colección individual del usuario
    await _firestore
        .collection('usuarios')
        .doc(_usuarioActual.uid)
        .collection('consumos')
        .add({
          'monto': monto,
          'concepto': conceptoText.isEmpty ? 'General' : conceptoText,
          'fecha': Timestamp.now(),
        });

    _montoController.clear();
    _conceptoController.clear();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Consumo registrado correctamente')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LUMINA - Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar Sesión',
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              elevation: 3,
              color: AppTheme.morningDew,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text(
                      'Nuevo Consumo',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.smalt,
                      ),
                    ),
                    SizedBox(height: 10),
                    TextField(
                      controller: _montoController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Monto (\$)',
                        fillColor: Colors.white,
                        filled: true,
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _conceptoController,
                      decoration: const InputDecoration(
                        labelText: 'Concepto / Dispositivo',
                        fillColor: Colors.white,
                        filled: true,
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.devices),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _guardarConsumo,
                      icon: const Icon(Icons.add),
                      label: const Text('Registrar'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(45),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _usuarioActual == null
                    ? null
                    : _firestore
                          .collection('usuarios')
                          .doc(_usuarioActual.uid)
                          .collection('consumos')
                          .orderBy('fecha', descending: true)
                          .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data?.docs ?? [];

                  if (docs.isEmpty) {
                    return const Center(
                      child: Text('No hay consumos registrados aún.'),
                    );
                  }

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index].data() as Map<String, dynamic>;
                      return Card(
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: AppTheme.celestialBlue,
                            child: Icon(Icons.bolt, color: AppTheme.smalt),
                          ),
                          title: Text(data['concepto'] ?? 'General'),
                          subtitle: Text(
                            (data['fecha'] as Timestamp)
                                .toDate()
                                .toString()
                                .split('.')[0],
                          ),
                          trailing: Text(
                            '\$${data['monto']}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AppTheme.smalt,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
