import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';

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
// LÓGICA DE CÁLCULO DE CONSUMO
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
// PANTALLA PRINCIPAL CON NAVEGACIÓN INFERIOR Y DRAWER LATERAL IZQUIERDO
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

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: AppTheme.smalt),
              accountName: Text(user?.displayName ?? 'Usuario LUMINA'),
              accountEmail: Text(user?.email ?? 'correo@lumina.com'),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: AppTheme.morningDew,
                child: Icon(Icons.person, size: 40, color: AppTheme.smalt),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person_outline, color: AppTheme.smalt),
              title: const Text('Perfil'),
              subtitle: const Text('Nombre, foto y correo'),
              onTap: () {
                Navigator.pop(context);
                _mostrarModalPerfil(context);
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
                _mostrarModalNotificaciones(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.security, color: AppTheme.smalt),
              title: const Text('Seguridad'),
              subtitle: const Text('Contraseña, Google Auth y protección'),
              onTap: () {
                Navigator.pop(context);
                _mostrarModalSeguridad(context);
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
                    _mostrarModalAjustesGeneral(context);
                  },
                ),
                ListTile(
                  title: const Text('Tema'),
                  subtitle: const Text('Blanco, Oscuro, Sistema'),
                  onTap: () {
                    Navigator.pop(context);
                    _mostrarModalTema(context);
                  },
                ),
                ListTile(
                  title: const Text('Preferencia de red'),
                  subtitle: const Text('Wi-Fi o Datos móviles'),
                  onTap: () {
                    Navigator.pop(context);
                    _mostrarModalRed(context);
                  },
                ),
                ListTile(
                  title: const Text('Acerca de esta app'),
                  subtitle: const Text('Versión, licencias y certificación'),
                  onTap: () {
                    Navigator.pop(context);
                    _mostrarModalAcercaDe(context);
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
  }

  // ---------------- MODALES DE LA BARRA LATERAL ----------------
  void _mostrarModalPerfil(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Perfil de Usuario'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('• Aquí puedes cambiar tu nombre o apodo.'),
            Text('• Actualizar tu foto de perfil.'),
            Text('• Ver el correo electrónico registrado.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _mostrarModalNotificaciones(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Notificaciones de Consumo'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Establece límites máximos en dinero (\$) o en kWh.'),
            Text('Recibirás una alerta cuando superes el límite configurado.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _mostrarModalSeguridad(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Seguridad y Autenticación'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('• Cambiar contraseña de acceso.'),
            Text('• Configurar Autenticación por Google.'),
            Text('• Métodos de protección y bloqueo de app.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _mostrarModalAjustesGeneral(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajustes Generales'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('• Moneda y País de uso.'),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                final user = FirebaseAuth.instance.currentUser;
                if (user != null) {
                  var batch = FirebaseFirestore.instance.batch();
                  var snapshots = await FirebaseFirestore.instance
                      .collection('usuarios')
                      .doc(user.uid)
                      .collection('consumos')
                      .get();
                  for (var doc in snapshots.docs) {
                    batch.delete(doc.reference);
                  }
                  await batch.commit();
                }
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Historial borrado con éxito'),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.delete, color: Colors.white),
              label: const Text(
                'Borrar Historial',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _mostrarModalTema(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Seleccionar Tema'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            ListTile(title: Text('Blanco (Claro)')),
            ListTile(title: Text('Oscuro')),
            ListTile(title: Text('Igual que el sistema')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }

  void _mostrarModalRed(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Preferencia de Red'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            ListTile(title: Text('Solo Wi-Fi')),
            ListTile(title: Text('Datos móviles y Wi-Fi')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }

  void _mostrarModalAcercaDe(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Acerca de esta app'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Acerca de esta app:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                'LUMINA es una aplicación de gestión eficiente de consumo eléctrico doméstico y de dispositivos.\n',
              ),
              Text(
                'Licencias de código:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                '• firebase_core, cloud_firestore, firebase_auth\n• fl_chart, intl\n',
              ),
              Text(
                'Versión de LUMINA:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('1.0.0 (Release 2026)\n'),
              Text(
                'Certificación:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('[ En proceso de validación de seguridad / Play Protect ]'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// TAB 1: INICIO
// -----------------------------------------------------------------------------
class TabInicio extends StatelessWidget {
  const TabInicio({super.key});

  @override
  Widget build(BuildContext context) {
    final User? usuario = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('LUMINA - Inicio'),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const CircleAvatar(
              backgroundColor: AppTheme.morningDew,
              child: Icon(Icons.person, color: AppTheme.smalt),
            ),
            onPressed: () => Scaffold.of(context).openDrawer(),
            tooltip: 'Menú de Usuario',
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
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
          double totalCosto = 0;

          for (var doc in docs) {
            final data = doc.data() as Map<String, dynamic>;
            totalKWh += (data['kwh'] ?? 0.0).toDouble();
            totalCosto += (data['costoEstimado'] ?? 0.0).toDouble();
          }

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
                                'Est. \$${totalCosto.toStringAsFixed(2)} MXN',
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
                    color: Colors.white,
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
                                          style: const TextStyle(fontSize: 10),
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
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// TAB 2: CONSUMOS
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('LUMINA - Registro y Consumos'),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const CircleAvatar(
              backgroundColor: AppTheme.morningDew,
              child: Icon(Icons.person, color: AppTheme.smalt),
            ),
            onPressed: () => Scaffold.of(context).openDrawer(),
            tooltip: 'Menú de Usuario',
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 3,
              color: AppTheme.morningDew,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Registrar Aparato',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.smalt,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _dispositivoController,
                      decoration: const InputDecoration(
                        labelText: 'Nombre del Dispositivo',
                        fillColor: Colors.white,
                        filled: true,
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.devices, color: AppTheme.smalt),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _wattsController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Watts (W)',
                              fillColor: Colors.white,
                              filled: true,
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(
                                Icons.flash_on,
                                color: AppTheme.smalt,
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
                            decoration: const InputDecoration(
                              labelText: 'Horas/Día',
                              fillColor: Colors.white,
                              filled: true,
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(
                                Icons.access_time,
                                color: AppTheme.smalt,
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
                      decoration: const InputDecoration(
                        labelText: 'Días al mes',
                        fillColor: Colors.white,
                        filled: true,
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(
                          Icons.calendar_today,
                          color: AppTheme.smalt,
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
                const Text(
                  'Detalle Gráfico',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.smalt,
                  ),
                ),
                DropdownButton<String>(
                  value: _tipoGrafica,
                  items: const [
                    DropdownMenuItem(
                      value: 'general',
                      child: Text('Uso General'),
                    ),
                    DropdownMenuItem(
                      value: 'dispositivo',
                      child: Text('Por Dispositivo'),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _tipoGrafica = val);
                  },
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
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.celestialBlue),
                      ),
                      child: docs.isEmpty
                          ? const Center(
                              child: Text('Sin datos para graficar.'),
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
                                          String name =
                                              data['dispositivo'] ?? '';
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
                                      entry.value.data()
                                          as Map<String, dynamic>;
                                  double val = _tipoGrafica == 'general'
                                      ? (data['kwh'] ?? 0.0).toDouble()
                                      : (data['costoEstimado'] ?? 0.0)
                                            .toDouble();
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
                        const Text(
                          'Historial de Registros',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.smalt,
                          ),
                        ),
                        DropdownButton<String>(
                          value: _filtroOrden,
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
                            if (val != null) setState(() => _filtroOrden = val);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 260,
                      decoration: BoxDecoration(
                        color: Colors.white,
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
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// TAB 3: DISPOSITIVOS (Solo Texto, Sin Gráficas)
// -----------------------------------------------------------------------------
class TabDispositivos extends StatelessWidget {
  const TabDispositivos({super.key});

  @override
  Widget build(BuildContext context) {
    final User? usuario = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('LUMINA - Listado de Dispositivos'),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const CircleAvatar(
              backgroundColor: AppTheme.morningDew,
              child: Icon(Icons.person, color: AppTheme.smalt),
            ),
            onPressed: () => Scaffold.of(context).openDrawer(),
            tooltip: 'Menú de Usuario',
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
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
              final double costo = (data['costoEstimado'] ?? 0.0).toDouble();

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
                            'Gasto: \$$costo MXN',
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
      ),
    );
  }
}
