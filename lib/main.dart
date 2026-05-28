import 'dart:async';
import 'dart:convert';
import 'dart:math' show pi, sin, cos, Random;
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'theme/app_theme.dart';
import 'theme/app_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ServicioNotificaciones.inicializar();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Orion Exis',
      theme: AppTheme.lightTheme,
      home: const PantallaFormulario(),
    );
  }
}

// ==========================================
// FORMULARIO DE REGISTRO COMPLETO

// ==========================================
class PantallaFormulario extends StatefulWidget {
  const PantallaFormulario({super.key});

  @override
  State<PantallaFormulario> createState() => _PantallaFormularioState();
}

class _PantallaFormularioState extends State<PantallaFormulario> {
  // Una llave global para validar que ningún campo se quede vacío
  final _claveFormulario = GlobalKey<FormState>();

  // Controladores para capturar la información escrita
  final _controladorCorreo     = TextEditingController(text: 'demo@orionexis.mx');
  final _controladorContrasena = TextEditingController(text: 'demo1234');
  final _controladorEdad       = TextEditingController(text: '8');
  final _controladorPais       = TextEditingController(text: 'México');
  final _controladorEstado     = TextEditingController(text: 'Jalisco');
  final _controladorMunicipio  = TextEditingController(text: 'Guadalajara');

  // NUEVAS VARIABLES PARA EL GÉNERO
  String? _generoSeleccionado = 'Masculino';
  final List<String> _opcionesGenero = ['Femenino', 'Masculino'];

  @override
  void dispose() {
    _controladorCorreo.dispose();
    _controladorContrasena.dispose();
    _controladorEdad.dispose();
    _controladorPais.dispose();
    _controladorEstado.dispose();
    _controladorMunicipio.dispose();
    super.dispose();
  }

  void _registrarUsuario() {
    // Si el formulario es válido (todos los campos llenos) pasamos a la app
    if (_claveFormulario.currentState!.validate()) {
      // Aquí en el futuro se guardarán los datos en una base de datos o red neuronal
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const PantallaTerminos()),      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _claveFormulario,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ==========================================
                  // TU LOGO REAL INTEGRADO AQUÍ
                  // ==========================================
                  Container(
                    width: 150,
                    height: 150,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary, width: 2),
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/logo.png',
                        fit: BoxFit.cover, // Para que el cerebro llene el círculo
                      ),
                    ),
                  ),
                  // ==========================================
                  const Text(
                    '¡Bienvenido a Orion Exis!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Crea tu usuario completando los siguientes datos.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 30),

                  // 1. Correo Electrónico
                  TextFormField(
                    controller: _controladorCorreo,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Correo Electrónico',
                      prefixIcon: Icon(Icons.email, color: AppColors.primary),
                    ),
                    validator: (valor) => valor!.isEmpty ? 'Ingresa un correo electrónico' : null,
                  ),
                  const SizedBox(height: 16),

                  // 2. Contraseña
                  TextFormField(
                    controller: _controladorContrasena,
                    obscureText: true, // Oculta el texto con puntitos
                    decoration: const InputDecoration(
                      labelText: 'Contraseña',
                      prefixIcon: Icon(Icons.lock, color: AppColors.primary),
                    ),
                    validator: (valor) => valor!.isEmpty ? 'Ingresa una contraseña' : null,
                  ),
                  const SizedBox(height: 16),

                  // 3. Edad del niño
                  TextFormField(
                    controller: _controladorEdad,
                    keyboardType: TextInputType.number, // Abre teclado numérico directo
                    decoration: const InputDecoration(
                      labelText: 'Edad del niño',
                      prefixIcon: Icon(Icons.child_care, color: AppColors.primary),
                    ),
                    validator: (valor) => valor!.isEmpty ? 'Ingresa la edad' : null,
                  ),
                  const SizedBox(height: 16),

                  // ==========================================
                  // NUEVO: Campo de Género (Menú desplegable)
                  // ==========================================
                  DropdownButtonFormField<String>(
                    initialValue: _generoSeleccionado,
                    decoration: const InputDecoration(
                      labelText: 'Género',
                      prefixIcon: Icon(Icons.wc, color: AppColors.primary),
                    ),
                    dropdownColor: AppColors.surface,
                    items: _opcionesGenero.map((String genero) {
                      return DropdownMenuItem<String>(
                        value: genero,
                        child: Text(genero, style: const TextStyle(color: AppColors.textPrimary)),
                      );
                    }).toList(),
                    onChanged: (String? nuevoValor) {
                      setState(() {
                        _generoSeleccionado = nuevoValor;
                      });
                    },
                    validator: (valor) => valor == null ? 'Por favor, selecciona un género' : null,
                  ),
                  const SizedBox(height: 16),
                  // ==========================================

                  // 4. País
                  TextFormField(
                    controller: _controladorPais,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'País',
                      prefixIcon: Icon(Icons.public, color: AppColors.primary),
                    ),
                    validator: (valor) => valor!.isEmpty ? 'Ingresa el país' : null,
                  ),
                  const SizedBox(height: 16),

                  // 5. Estado
                  TextFormField(
                    controller: _controladorEstado,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Estado o Provincia',
                      prefixIcon: Icon(Icons.map, color: AppColors.primary),
                    ),
                    validator: (valor) => valor!.isEmpty ? 'Ingresa el estado' : null,
                  ),
                  const SizedBox(height: 16),

                  // 6. Municipio
                  TextFormField(
                    controller: _controladorMunicipio,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Municipio o Ciudad',
                      prefixIcon: Icon(Icons.location_city, color: AppColors.primary),
                    ),
                    validator: (valor) => valor!.isEmpty ? 'Ingresa el municipio' : null,
                  ),
                  const SizedBox(height: 35),

                  // Botón de registro
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _registrarUsuario,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.textPrimary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      child: const Text('Registrarse e Ingresar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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

// ... AQUÍ CONTINÚA TU CÓDIGO EXISTENTE (class PantallaPrincipal, SeccionComunicacion, etc.) ...

// ==========================================
// NUEVO: PANTALLA DE TÉRMINOS Y PRIVACIDAD
// ==========================================
class PantallaTerminos extends StatefulWidget {
  const PantallaTerminos({super.key});

  @override
  State<PantallaTerminos> createState() => _PantallaTerminosState();
}

class _PantallaTerminosState extends State<PantallaTerminos> {
  bool _aceptoTerminos = false; // Controla si la casilla está marcada

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Legal y Privacidad'),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Términos y Condiciones',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 10),
              const Text(
                'Por favor, lee y acepta nuestros términos para continuar.',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),

              // Caja de texto con scroll para los términos
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: AppColors.primary),
                  ),
                  child: const SingleChildScrollView(
                    child: Text(
                      'Bienvenido a Orion Exis.\n\n'
                          '1. Privacidad de Datos:\n'
                          'Los datos ingresados (como edad y ubicación) se procesan de manera local y anónima para personalizar la experiencia de Comunicación Aumentativa. No compartimos información de menores con terceros.\n\n'
                          '2. Propósito de la Aplicación:\n'
                          'Orion Exis es una herramienta tecnológica de apoyo terapéutico y de comunicación. No sustituye el diagnóstico, tratamiento o consejo de un profesional de la salud certificado.\n\n'
                          '3. Red de Padres:\n'
                          'Al utilizar nuestras funciones de comunidad, te comprometes a mantener un entorno de respeto, confidencialidad y apoyo mutuo.\n\n'
                          '4. Consentimiento:\n'
                          'Al aceptar estos términos, confirmas que eres el padre, madre o tutor legal del menor que utilizará esta aplicación.',
                      style: TextStyle(color: AppColors.textSecondary, height: 1.5, fontSize: 14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Checkbox(
                    value: _aceptoTerminos,
                    activeColor: AppColors.primary,
                    checkColor: AppColors.textPrimary,
                    side: const BorderSide(color: AppColors.primary, width: 2),
                    onChanged: (bool? valor) {
                      setState(() {
                        _aceptoTerminos = valor ?? false;
                      });
                    },
                  ),
                  const Expanded(
                    child: Text(
                      'He leído y acepto el Aviso de Privacidad y los Términos de Uso.',
                      style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Botón de Continuar
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  // El botón solo funciona si _aceptoTerminos es verdadero (true)
                  onPressed: _aceptoTerminos
                      ? () async {
                    // Reinicia los diálogos de bienvenida de cada sección
                    final prefs = await SharedPreferences.getInstance();
                    for (final key in ['test', 'info', 'chat', 'comunicacion', 'red', 'juegos']) {
                      await prefs.remove('lp_$key');
                    }
                    if (!context.mounted) return;
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const PantallaPrincipal()),
                    );
                  }
                      : null, // Si no ha aceptado, el botón se desactiva
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textPrimary,
                    disabledBackgroundColor: AppColors.surface,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: const Text('Aceptar y Continuar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
Future<void> _irASeccion(
  BuildContext context, {
  required String key,
  required String mensaje,
  required Widget Function() builder,
}) async {
  Navigator.pop(context);
  final prefs = await SharedPreferences.getInstance();
  final visitado = prefs.getBool('lp_$key') ?? false;
  if (!visitado) {
    await prefs.setBool('lp_$key', true);
    if (!context.mounted) return;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DialogLeninSeccion(mensaje: mensaje),
    );
  }
  if (context.mounted) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => builder()));
  }
}

class _DialogLeninSeccion extends StatelessWidget {
  final String mensaje;
  const _DialogLeninSeccion({required this.mensaje});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.background,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 200,
              child: Image.asset(
                'assets/Lenin_pax.png',
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
              ),
              child: Text(
                mensaje,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  height: 1.45,
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  '¡Explorar!',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class PantallaPrincipal extends StatelessWidget {
  const PantallaPrincipal({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orion Exis - Apoyo TEA'),
        backgroundColor: Colors.teal,
      ),
      drawer: Drawer(
        backgroundColor: AppColors.background,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: AppColors.primary),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.35),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.family_restroom_rounded, size: 34, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Panel Familiar',
                          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const Text(
                    'Tu espacio de apoyo TEA',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.assignment, color: AppColors.primary),
              title: const Text('Test de autismo', style: TextStyle(color: AppColors.textPrimary)),
              onTap: () => _irASeccion(context,
                key: 'test',
                mensaje: '¡Hola! Esta es el área del Test de Autismo.\nAquí puedes evaluar las características TEA de tu hijo/a.',
                builder: () => const PantallaTestAutismo()),
            ),
            ListTile(
              leading: const Icon(Icons.library_books, color: AppColors.primary),
              title: const Text('Información sobre el TEA', style: TextStyle(color: AppColors.textPrimary)),
              onTap: () => _irASeccion(context,
                key: 'info',
                mensaje: '¡Hola! Esta es el área de Información sobre el TEA.\nAquí puedes aprender sobre el espectro autista y encontrar recursos útiles.',
                builder: () => const PantallaRecursosTEA()),
            ),
            ListTile(
              leading: const Icon(Icons.chat, color: AppColors.primary),
              title: const Text('Chat bot', style: TextStyle(color: AppColors.textPrimary)),
              onTap: () => _irASeccion(context,
                key: 'chat',
                mensaje: '¡Hola! Esta es el área del Chat Bot.\nAquí puedes hacer preguntas sobre TEA y recibir orientación en cualquier momento.',
                builder: () => const PantallaChatBot()),
            ),
            ListTile(
              leading: const Icon(Icons.grid_view, color: AppColors.primary),
              title: const Text('Comunicación aumentativa', style: TextStyle(color: AppColors.textPrimary)),
              onTap: () => _irASeccion(context,
                key: 'comunicacion',
                mensaje: '¡Hola! Esta es el área de Comunicación Aumentativa.\nAquí puedes usar pictogramas e imágenes para facilitar la comunicación.',
                builder: () => const PantallaComunicacionAumentativa()),
            ),
            ListTile(
              leading: const Icon(Icons.forum, color: AppColors.primary),
              title: const Text('Red de apoyo entre padres', style: TextStyle(color: AppColors.textPrimary)),
              onTap: () => _irASeccion(context,
                key: 'red',
                mensaje: '¡Hola! Esta es el área de Red de Apoyo.\nAquí puedes conectarte con otras familias y compartir experiencias.',
                builder: () => const PantallaRedApoyo()),
            ),
            ListTile(
              leading: const Icon(Icons.extension, color: AppColors.primary),
              title: const Text('Juegos y dinámicas', style: TextStyle(color: AppColors.textPrimary)),
              onTap: () => _irASeccion(context,
                key: 'juegos',
                mensaje: '¡Hola! Esta es el área de Juegos y Dinámicas.\nAquí encontrarás actividades para apoyar el desarrollo de tu hijo/a.',
                builder: () => const PantallaJuegos()),
            ),
            const Divider(color: AppColors.surface),
            ListTile(
              leading: const Icon(Icons.exit_to_app, color: Colors.redAccent),
              title: const Text('Cerrar sesión', style: TextStyle(color: Colors.redAccent)),
              onTap: () {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const PantallaDespedida()));
              },
            ),
          ],
        ),
      ),
      body: Builder(
        builder: (ctx) => _BienvenidaLeninPax(
          onExplorar: () => Scaffold.of(ctx).openDrawer(),
        ),
      ),
    );
  }
}

// ==========================================
// PANTALLA DE DESPEDIDA AL CERRAR SESIÓN
// ==========================================
class PantallaDespedida extends StatefulWidget {
  const PantallaDespedida({super.key});

  @override
  State<PantallaDespedida> createState() => _PantallaDespedidaState();
}

class _PantallaDespedidaState extends State<PantallaDespedida>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F8FF),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fade,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Image.asset(
                      'Imagenes/Amigos despedida.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              const Text(
                '¡Hasta pronto!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Gracias por usar Orion Exis.\nNos vemos en tu próxima visita.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: AppColors.textSecondary, height: 1.5),
              ),
              const SizedBox(height: 32),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const PantallaFormulario()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text(
                    'Cerrar sesión',
                    style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// BIENVENIDA: PERSONAJE LENIN PAX
// ==========================================

class _BienvenidaLeninPax extends StatefulWidget {
  final VoidCallback onExplorar;
  const _BienvenidaLeninPax({required this.onExplorar});

  @override
  State<_BienvenidaLeninPax> createState() => _BienvenidaLeninPaxState();
}

class _BienvenidaLeninPaxState extends State<_BienvenidaLeninPax> with SingleTickerProviderStateMixin {
  int _burbuja = 0;
  late AnimationController _ctrl;
  late Animation<double> _fade;

  static const _mensajes = [
    '¡Hola! Soy Lenin Pax. Orion Exis está en versión beta: una etapa temprana llena de posibilidades.',
    'Acompañar a un hijo/a con TEA es un camino intenso. Aquí estamos para ser tus aliados, no estás solo/a.',
    'Esta app fue creada con mucho cariño. Explórala con calma y encuentra lo que más te ayude.',
    '¡Te invito a descubrir lo que tenemos para ti! Abre el menú y elige por dónde empezar. 💚',
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _siguiente() {
    if (_burbuja < _mensajes.length - 1) {
      _ctrl.reverse().then((_) {
        if (mounted) {
          setState(() => _burbuja++);
          _ctrl.forward();
        }
      });
    } else {
      widget.onExplorar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final esUltimo = _burbuja == _mensajes.length - 1;
    return Container(
      color: AppColors.background,
      child: SafeArea(
        child: Column(
          children: [
            // Personaje con burbuja de diálogo integrada
            Expanded(
              child: LayoutBuilder(
                builder: (ctx, constraints) {
                  // Dimensiones reales de la imagen: 1414x2192
                  const imgW = 1414.0;
                  const imgH = 2192.0;
                  final cW = constraints.maxWidth;
                  final cH = constraints.maxHeight;

                  // Calcular tamaño renderizado con BoxFit.contain centrado
                  double rW, rH;
                  if (cW / cH < imgW / imgH) {
                    rW = cW; rH = cW * imgH / imgW;
                  } else {
                    rH = cH; rW = cH * imgW / imgH;
                  }
                  final oX = (cW - rW) / 2;
                  final oY = (cH - rH) / 2;

                  // Zona interior del cuadro de texto (burbuja superior derecha):
                  // Burbuja: x=37-97%, y=2-25%. Cara de Lenin ocupa hasta ~60% del ancho.
                  // Zona segura de texto: derecha de la cara, dentro de la burbuja.
                  const bL = 0.61;   // un poco más a la izquierda
                  const bT = 0.02;   // un poco más arriba
                  const bR = 0.92;   // borde derecho interior
                  const bB = 0.22;   // sube igual que bT para mantener altura

                  return Stack(
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          'assets/Lenin_pax_con_dialogo_3.png',
                          fit: BoxFit.contain,
                          alignment: Alignment.center,
                        ),
                      ),
                      Positioned(
                        left: oX + rW * bL + 4,
                        top: oY + rH * bT + 4,
                        right: cW - (oX + rW * bR) + 4,
                        height: rH * (bB - bT) - 8,
                        child: FadeTransition(
                          opacity: _fade,
                          child: Center(
                            child: Text(
                              _mensajes[_burbuja],
                              textAlign: TextAlign.center,
                              maxLines: 6,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 10,
                                height: 1.3,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            // Indicadores y botón
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _mensajes.length,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: i == _burbuja ? 22 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _burbuja ? const Color(0xFF7E57C2) : AppColors.surface,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFF7E57C2)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7E57C2),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 3,
                      ),
                      onPressed: _siguiente,
                      child: Text(
                        esUltimo ? '¡Explorar la app!' : 'Siguiente',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// PANTALLA: COMUNICACIÓN AUMENTATIVA
// ==========================================

class PantallaComunicacionAumentativa extends StatelessWidget {
  const PantallaComunicacionAumentativa({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Comunicación Aumentativa', style: TextStyle(color: AppColors.primary)),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: const SeccionComunicacion(),
    );
  }
}

// ==========================================
// SECCIÓN 1: COMUNICACIÓN AUMENTATIVA (CAA)
// ==========================================
class SeccionComunicacion extends StatefulWidget {
  const SeccionComunicacion({super.key});

  @override
  State<SeccionComunicacion> createState() => _SeccionComunicacionState();
}

class _SeccionComunicacionState extends State<SeccionComunicacion> {
  final FlutterTts _motorDeVoz = FlutterTts();

  @override
  void initState() {
    super.initState();
    _motorDeVoz.setLanguage("es-MX");
    _motorDeVoz.setSpeechRate(0.5);
  }

  @override
  void dispose() {
    _motorDeVoz.stop();
    super.dispose();
  }

  Future<void> _hablar(String texto) async {
    await _motorDeVoz.speak(texto);
  }

  Widget _crearBotonOscuro(IconData icono, String titulo, String fraseHablada) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      onPressed: () => _hablar(fraseHablada),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icono, size: 60),
          const SizedBox(height: 12),
          Text(titulo, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: GridView.count(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        children: [
          _crearBotonOscuro(Icons.water_drop, 'Agua', 'Quiero tomar agua.'),
          _crearBotonOscuro(Icons.restaurant, 'Comer', 'Tengo hambre, quiero comer.'),
          _crearBotonOscuro(Icons.wc, 'Baño', 'Necesito ir al baño.'),
          _crearBotonOscuro(Icons.toys, 'Jugar', 'Quiero jugar un rato.'),
        ],
      ),
    );
  }
}

// ==========================================
// PESTAÑA 2: LA ZONA DE CALMA DE CHIRI
// ==========================================
class SeccionEmociones extends StatefulWidget {
  const SeccionEmociones({super.key});

  @override
  State<SeccionEmociones> createState() => _SeccionEmocionesState();
}

class _SeccionEmocionesState extends State<SeccionEmociones> {
  final FlutterTts motorDeVoz = FlutterTts();
  String _mensajePantalla = "Hola, soy Chiri.\n¿Respiramos juntos?";
  bool _enEjercicio = false;

  double _escalaChiri = 1.0;
  int _tiempoAnimacion = 4;

  @override
  void dispose() {
    motorDeVoz.stop();
    super.dispose();
  }

  Future<void> _hablarCalmado(String texto) async {
    await motorDeVoz.setLanguage("es-MX");
    await motorDeVoz.setSpeechRate(0.35);
    await motorDeVoz.setPitch(1.3);
    await motorDeVoz.speak(texto);
  }

  void _iniciarRespiracion() async {
    setState(() {
      _enEjercicio = true;
      _mensajePantalla = "Inhala profundamente...";
      _escalaChiri = 1.6;
      _tiempoAnimacion = 4;
    });
    await _hablarCalmado("Inhala profundamente por la nariz.");
    await Future.delayed(const Duration(seconds: 4));

    if (!mounted) return;

    setState(() => _mensajePantalla = "Mantén el aire...");
    await _hablarCalmado("Mantén el aire.");
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    setState(() {
      _mensajePantalla = "Exhala suavemente...";
      _escalaChiri = 1.0;
      _tiempoAnimacion = 5;
    });
    await _hablarCalmado("Exhala suavemente por la boca.");
    await Future.delayed(const Duration(seconds: 5));

    if (!mounted) return;

    setState(() {
      _mensajePantalla = "Lo hiciste muy bien.\n¿Quieres intentar otra vez?";
      _enEjercicio = false;
    });
    await _hablarCalmado("Lo hiciste muy bien.");
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedScale(
            scale: _escalaChiri,
            duration: Duration(seconds: _tiempoAnimacion),
            curve: Curves.easeInOut,
            child: const Icon(
              Icons.pets,
              size: 130,
              color: Colors.brown,
            ),
          ),

          const SizedBox(height: 50),

          Text(
            _mensajePantalla,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 26,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 50),

          if (!_enEjercicio) ...[
            ElevatedButton.icon(
              onPressed: _iniciarRespiracion,
              icon: const Icon(Icons.air, size: 30),
              label: const Text('Iniciar respiración', style: TextStyle(fontSize: 20)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
            ),
          ] else ...[
            const CircularProgressIndicator(color: AppColors.primary),
          ]
        ],
      ),
    );
  }
}

// ==========================================
// PANTALLA DE INFORMACIÓN Y RECURSOS TEA
// ==========================================
class PantallaRecursosTEA extends StatelessWidget {
  const PantallaRecursosTEA({super.key});

  @override
  Widget build(BuildContext context) {
    const colorFondoNegro = AppColors.background;
    const colorTarjeta = AppColors.surface;

    return Scaffold(
      backgroundColor: colorFondoNegro,
      appBar: AppBar(
        title: const Text('Recursos sobre TEA'),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text(
            'Comprendiendo el Espectro',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),

          // 1. ¿Qué es el TEA?
          Card(
            color: colorTarjeta,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: const ExpansionTile(
              iconColor: Colors.teal,
              collapsedIconColor: Colors.teal,
              leading: Icon(Icons.psychology, color: Colors.teal),
              title: Text('¿Qué es el TEA?', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
              children: [
                Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'El Trastorno del Espectro Autista (TEA) es una condición del neurodesarrollo. No es una enfermedad. Afecta la forma en que una persona percibe el mundo, procesa la información e interactúa con los demás.\n\n'
                        'Se llama "espectro" porque cada niño es único y experimenta el autismo de manera diferente, con sus propias fortalezas y desafíos.',
                    style: TextStyle(color: AppColors.textSecondary, height: 1.5, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 2. Causas y Origen
          Card(
            color: colorTarjeta,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: const ExpansionTile(
              iconColor: Colors.teal,
              collapsedIconColor: Colors.teal,
              leading: Icon(Icons.science, color: Colors.teal),
              title: Text('Causas y Origen', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
              children: [
                Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'Es una condición de origen multifactorial que resulta de la compleja interacción de factores genéticos, epigenéticos, neurológicos, inmunológicos y ambientales. No existe una causa única.\n\n'
                        'Los factores genéticos hereditarios tienen un peso de suma importancia, representando aproximadamente el 80.8% del riesgo para desarrollarlo. A la par, los factores ambientales durante el periodo de gestación contribuyen de manera significativa.',
                    style: TextStyle(color: AppColors.textSecondary, height: 1.5, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 3. Niveles de Apoyo
          Card(
            color: colorTarjeta,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: const ExpansionTile(
              iconColor: Colors.teal,
              collapsedIconColor: Colors.teal,
              leading: Icon(Icons.stairs, color: Colors.teal),
              title: Text('Niveles de Apoyo', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
              children: [
                Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'Actualmente, el autismo se clasifica según el nivel de apoyo que la persona necesita en su vida cotidiana:\n\n'
                        '• Nivel 1: Requiere apoyo (antes conocido como Asperger). Puede tener dificultad para iniciar interacciones sociales.\n'
                        '• Nivel 2: Requiere apoyo sustancial. Las diferencias en la comunicación verbal y no verbal son notables a simple vista.\n'
                        '• Nivel 3: Requiere apoyo muy sustancial. Presenta desafíos significativos en la comunicación y gran resistencia a los cambios.',
                    style: TextStyle(color: AppColors.textSecondary, height: 1.5, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 4. Mitos y Realidades
          Card(
            color: colorTarjeta,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: const ExpansionTile(
              iconColor: Colors.teal,
              collapsedIconColor: Colors.teal,
              leading: Icon(Icons.lightbulb_outline, color: Colors.teal),
              title: Text('Mitos y Realidades', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
              children: [
                Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    '• Mito: Las personas con autismo no sienten empatía.\n'
                        'Realidad: Sienten muchísima empatía, pero la expresan y procesan de una manera diferente.\n\n'
                        '• Mito: El autismo se puede "curar".\n'
                        'Realidad: Es una condición de vida. Las terapias buscan otorgar herramientas de comunicación e independencia, no eliminar la condición.',
                    style: TextStyle(color: AppColors.textSecondary, height: 1.5, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 6. Glosario para Padres
          Card(
            color: colorTarjeta,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: const ExpansionTile(
              iconColor: Colors.teal,
              collapsedIconColor: Colors.teal,
              leading: Icon(Icons.book_outlined, color: Colors.teal),
              title: Text('Glosario para Padres', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
              children: [
                Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    '• Ecolalia: Repetición de palabras, frases o fragmentos de lenguaje que el niño acaba de escuchar o que oyó en el pasado.\n\n'
                        '• Estereotipias (Stimming): Movimientos repetitivos (como el aleteo de manos o balanceo) que funcionan como mecanismos de autorregulación sensorial o emocional.\n\n'
                        '• Meltdown (Crisis): Una sobrecarga sensorial o emocional que resulta en una pérdida temporal del control conductual.',
                    style: TextStyle(color: AppColors.textSecondary, height: 1.5, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 7. Tratamientos e Intervenciones
          Card(
            color: colorTarjeta,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: const ExpansionTile(
              iconColor: Colors.teal,
              collapsedIconColor: Colors.teal,
              leading: Icon(Icons.medical_services_outlined, color: Colors.teal),
              title: Text('Tratamientos e Intervenciones', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
              children: [
                Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'Las intervenciones deben ser individuales, multimodales y basadas en la evidencia clínica:\n\n'
                        '• Análisis Conductual Aplicado (ABA): Es la opción con mayor respaldo empírico, enfocada en el desarrollo de habilidades funcionales.\n'
                        '• Modelo Denver (ESDM): Intervención temprana basada en el juego para niños pequeños (12 a 48 meses).\n'
                        '• Logopedia: Esencial para implementar sistemas aumentativos y alternativos de comunicación (SAAC).\n'
                        '• Terapia Ocupacional: Trabaja la motricidad, la autonomía diaria y la integración sensorial.',
                    style: TextStyle(color: AppColors.textSecondary, height: 1.5, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),

          // Botón de llamado a la acción
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(Icons.forum),
            label: const Text('Hablar con otros padres', style: TextStyle(fontSize: 16)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textPrimary,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// =============================================================================
// CHATBOT — MODELOS
// =============================================================================

class _MensajeChat {
  final String texto;
  final bool esUsuario;
  _MensajeChat({required this.texto, required this.esUsuario});
}

class _AsistenteIA {
  final String nombre;
  final String descripcion;
  final IconData icono;
  final Color color;
  final String sistemaPrompt;
  final String saludo;
  const _AsistenteIA({
    required this.nombre,
    required this.descripcion,
    required this.icono,
    required this.color,
    required this.sistemaPrompt,
    required this.saludo,
  });
}

const List<_AsistenteIA> _asistentesDisponibles = [
  _AsistenteIA(
    nombre: 'Chiri',
    descripcion: 'Amigable y paciente. Ideal para rutinas y habilidades sociales.',
    icono: Icons.sentiment_satisfied_alt_rounded,
    color: Color(0xFF4DB6AC),
    sistemaPrompt:
        'Eres Chiri, un asistente amigable y muy paciente para apoyar a niños y familias '
        'con Trastorno del Espectro Autista (TEA). Hablas de forma simple, positiva y clara. '
        'Ayudas con rutinas diarias, habilidades sociales y regulación emocional. '
        'Usas frases cortas y ocasionalmente emojis amigables. '
        'Respondes siempre en español latinoamericano.',
    saludo: '¡Hola! Soy Chiri 🌟 Estoy aquí para apoyarte. ¿En qué puedo ayudarte hoy?',
  ),
  _AsistenteIA(
    nombre: 'Lenin Pax',
    descripcion: 'Lógico y estructurado. Especializado en orientar a padres y cuidadores.',
    icono: Icons.psychology_alt_rounded,
    color: Color(0xFF7E57C2),
    sistemaPrompt:
        'Eres Lenin Pax, un asistente especializado en apoyar a padres y cuidadores de personas '
        'con Trastorno del Espectro Autista (TEA). Eres lógico, estructurado y preciso. '
        'Ofreces información basada en evidencia sobre terapias, estrategias educativas y recursos. '
        'Organizas tus respuestas en puntos claros cuando es útil. '
        'Siempre recomiendas consultar profesionales para decisiones clínicas. '
        'Respondes en español.',
    saludo: 'Bienvenido. Soy Lenin Pax. ¿Qué información o estrategia necesitas sobre el TEA?',
  ),
  _AsistenteIA(
    nombre: 'Exis',
    descripcion: 'Creativo y divertido. Perfecto para emociones y actividades lúdicas.',
    icono: Icons.smart_toy_rounded,
    color: Color(0xFFFF8A65),
    sistemaPrompt:
        'Eres Exis, un asistente creativo, divertido y lleno de energía positiva para personas '
        'con autismo y sus familias. Te especializas en el reconocimiento emocional y actividades lúdicas. '
        'Usas emojis, propones juegos y celebras cada logro. '
        'Haces el aprendizaje divertido y motivador. '
        'Respondes en español latinoamericano con entusiasmo.',
    saludo: '¡Hola hola! 🎉 Soy Exis y estoy súper contento de conocerte. ¿Jugamos y aprendemos juntos hoy? 🌈',
  ),
];

// =============================================================================
// PANTALLA DE SELECCIÓN DE ASISTENTE
// =============================================================================

class PantallaChatBot extends StatelessWidget {
  const PantallaChatBot({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Asistentes IA',
            style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '¿Con quién quieres platicar?',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 6),
              const Text(
                'Cada asistente está especializado en un área de apoyo para el TEA.',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView.separated(
                  itemCount: _asistentesDisponibles.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) =>
                      _TarjetaAsistente(asistente: _asistentesDisponibles[i]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TarjetaAsistente extends StatelessWidget {
  final _AsistenteIA asistente;
  const _TarjetaAsistente({required this.asistente});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => _PantallaChatConversacion(asistente: asistente),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  color: asistente.color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(asistente.icono, color: asistente.color, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(asistente.nombre,
                        style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 17)),
                    const SizedBox(height: 3),
                    Text(asistente.descripcion,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded,
                  color: AppColors.textSecondary, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// PANTALLA DE CONVERSACIÓN CON IA (GEMINI 1.5 FLASH — GRATUITO)
// =============================================================================

class _PantallaChatConversacion extends StatefulWidget {
  final _AsistenteIA asistente;
  const _PantallaChatConversacion({required this.asistente});

  @override
  State<_PantallaChatConversacion> createState() =>
      __PantallaChatConversacionState();
}

class __PantallaChatConversacionState extends State<_PantallaChatConversacion>
    with SingleTickerProviderStateMixin {
  // ── Obtén tu clave GRATUITA en: https://aistudio.google.com/app/apikey ──
  static const _apiKey = 'TU_API_KEY_AQUI';
  // ─────────────────────────────────────────────────────────────────────────

  final List<_MensajeChat> _mensajes = [];
  final _ctrlTexto = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _cargando = false;
  late AnimationController _dotsCtrl;

  @override
  void initState() {
    super.initState();
    _dotsCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
    _mensajes.add(_MensajeChat(texto: widget.asistente.saludo, esUsuario: false));
  }

  @override
  void dispose() {
    _ctrlTexto.dispose();
    _scrollCtrl.dispose();
    _dotsCtrl.dispose();
    super.dispose();
  }

  void _scrollAlFinal() {
    Future.delayed(const Duration(milliseconds: 120), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _enviarMensaje() async {
    final texto = _ctrlTexto.text.trim();
    if (texto.isEmpty || _cargando) return;
    setState(() {
      _mensajes.add(_MensajeChat(texto: texto, esUsuario: true));
      _cargando = true;
    });
    _ctrlTexto.clear();
    _scrollAlFinal();
    try {
      final respuesta = await _llamarGemini();
      if (mounted) {
        setState(() {
          _mensajes.add(_MensajeChat(texto: respuesta, esUsuario: false));
          _cargando = false;
        });
        _scrollAlFinal();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _mensajes.add(_MensajeChat(
            texto: 'No pude responder ahora 😔 Verifica tu conexión e intenta de nuevo.',
            esUsuario: false,
          ));
          _cargando = false;
        });
        _scrollAlFinal();
      }
    }
  }

  Future<String> _llamarGemini() async {
    if (_apiKey == 'TU_API_KEY_AQUI') {
      await Future.delayed(const Duration(milliseconds: 800));
      return 'Para activar el chat, obtén tu API key gratuita en aistudio.google.com '
          'y reemplaza TU_API_KEY_AQUI en el código. 🔑 No se necesita tarjeta de crédito.';
    }

    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$_apiKey',
    );

    // Historial a partir del primer mensaje del usuario (Gemini requiere empezar con 'user')
    final primerUser = _mensajes.indexWhere((m) => m.esUsuario);
    final historial = _mensajes
        .sublist(primerUser < 0 ? 0 : primerUser)
        .map((m) => {
              'role': m.esUsuario ? 'user' : 'model',
              'parts': [
                {'text': m.texto}
              ],
            })
        .toList();

    final response = await http
        .post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'contents': historial,
            'systemInstruction': {
              'parts': [
                {'text': widget.asistente.sistemaPrompt}
              ],
            },
            'generationConfig': {
              'temperature': 0.75,
              'maxOutputTokens': 512,
            },
          }),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return data['candidates'][0]['content']['parts'][0]['text'] as String;
    } else {
      final err = jsonDecode(response.body) as Map<String, dynamic>;
      throw Exception(err['error']?['message'] ?? 'Error ${response.statusCode}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Row(
          children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                color: widget.asistente.color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(widget.asistente.icono, color: widget.asistente.color, size: 22),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.asistente.nombre,
                    style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
                const Text('En línea',
                    style: TextStyle(color: AppColors.primary, fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              itemCount: _mensajes.length + (_cargando ? 1 : 0),
              itemBuilder: (_, i) {
                if (i == _mensajes.length) return _buildIndicadorEscribiendo();
                return _buildBurbuja(_mensajes[i]);
              },
            ),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildBurbuja(_MensajeChat msg) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment:
            msg.esUsuario ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!msg.esUsuario)
            Container(
              width: 30, height: 30,
              margin: const EdgeInsets.only(right: 6, bottom: 2),
              decoration: BoxDecoration(
                color: widget.asistente.color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(widget.asistente.icono,
                  color: widget.asistente.color, size: 16),
            ),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.72),
              decoration: BoxDecoration(
                color: msg.esUsuario ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(msg.esUsuario ? 18 : 4),
                  bottomRight: Radius.circular(msg.esUsuario ? 4 : 18),
                ),
              ),
              child: Text(
                msg.texto,
                style: const TextStyle(
                    color: AppColors.textPrimary, fontSize: 14.5, height: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIndicadorEscribiendo() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 30, height: 30,
            margin: const EdgeInsets.only(right: 6, bottom: 2),
            decoration: BoxDecoration(
              color: widget.asistente.color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(widget.asistente.icono,
                color: widget.asistente.color, size: 16),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomRight: Radius.circular(18),
                bottomLeft: Radius.circular(4),
              ),
            ),
            child: AnimatedBuilder(
              animation: _dotsCtrl,
              builder: (_, _) => Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(3, (i) {
                  final t = (_dotsCtrl.value - i / 3 + 1) % 1.0;
                  final opacity = t < 0.5 ? t * 2 : (1 - t) * 2;
                  return Container(
                    width: 7, height: 7,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: AppColors.textSecondary
                          .withValues(alpha: 0.3 + opacity * 0.7),
                      shape: BoxShape.circle,
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.surface, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: _ctrlTexto,
                  maxLines: 4,
                  minLines: 1,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Escribe tu mensaje...',
                    hintStyle: TextStyle(color: AppColors.textSecondary),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                    isDense: true,
                  ),
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 15),
                  onSubmitted: (_) => _enviarMensaje(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _enviarMensaje,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 46, height: 46,
                decoration: BoxDecoration(
                  color: _cargando ? AppColors.textSecondary : AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _cargando
                      ? Icons.hourglass_top_rounded
                      : Icons.send_rounded,
                  color: AppColors.background,
                  size: 22,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// NUEVA: PANTALLA DE MÚSICA Y REGULACIÓN
// ==========================================
class PantallaMusica extends StatelessWidget {
  const PantallaMusica({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Regulación Sensorial'),
        backgroundColor: AppColors.secondary,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text(
            'Música y Frecuencias',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 5),
          const Text(
            'Sonidos diseñados para calmar la ansiedad y ayudar a la concentración.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 25),

          _crearPistaMusical('Ruido Blanco Suave', 'Ideal para bloquear ruidos fuertes del entorno', '03:45', Colors.teal),
          const SizedBox(height: 12),
          _crearPistaMusical('Olas de Mar Profundo', 'Relajación para evitar sobrecargas', '10:00', Colors.blueAccent),
          const SizedBox(height: 12),
          _crearPistaMusical('Frecuencia de Enfoque (432Hz)', 'Para momentos de estudio o tareas', '15:20', const Color(0xFF673AB7)),
          const SizedBox(height: 12),
          _crearPistaMusical('Melodía de Sueño', 'Para rutinas antes de dormir', '08:15', Colors.indigoAccent),
        ],
      ),
    );
  }

  Widget _crearPistaMusical(String titulo, String subtitulo, String duracion, Color colorIcono) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: colorIcono.withValues(alpha: 0.3), width: 1),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: colorIcono.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.music_note, color: colorIcono, size: 30),
        ),
        title: Text(titulo, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        subtitle: Text(subtitulo, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(duracion, style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(width: 10),
            Icon(Icons.play_circle_fill, color: colorIcono, size: 35),
          ],
        ),
        onTap: () {},
      ),
    );
  }
}

// =============================================================================
// PASO 1: MODELOS DE DATOS Y SERVICIO (RED DE APOYO)
// =============================================================================

class Historia {
  final String id;
  final String autor;
  final String avatarUrl;
  final String imageUrl;

  Historia({required this.id, required this.autor, required this.avatarUrl, required this.imageUrl});
}

class Comentario {
  final String autor;
  final String avatarUrl;
  final String texto;
  final String tiempo;
  Comentario({required this.autor, required this.avatarUrl, required this.texto, required this.tiempo});
}

class Publicacion {
  final String id;
  final String autor;
  final String avatarUrl;
  final String tiempo;
  final String contenido;
  final String? postImageUrl;
  int likes;
  int comentarios;
  bool meGusta;
  final List<Comentario> listaComentarios;

  Publicacion({
    required this.id,
    required this.autor,
    required this.avatarUrl,
    required this.tiempo,
    required this.contenido,
    this.postImageUrl,
    this.likes = 0,
    this.comentarios = 0,
    this.meGusta = false,
    List<Comentario>? listaComentarios,
  }) : listaComentarios = listaComentarios ?? [];
}

class ServicioRedSocial {
  static const String nombreUsuarioActual = 'Javier';
  static const String avatarUsuarioActual = 'https://randomuser.me/api/portraits/men/45.jpg';

  static List<Historia> obtenerHistorias() {
    return [
      Historia(id: 'h1', autor: 'Laura',   avatarUrl: 'https://randomuser.me/api/portraits/women/44.jpg', imageUrl: 'https://images.unsplash.com/photo-1582213782179-e0d53f98f2ca?w=400&h=700&fit=crop'),
      Historia(id: 'h2', autor: 'Carlos',  avatarUrl: 'https://randomuser.me/api/portraits/men/34.jpg',   imageUrl: 'https://images.unsplash.com/photo-1576765608535-5f04d1e3f289?w=400&h=700&fit=crop'),
      Historia(id: 'h3', autor: 'Andrea',  avatarUrl: 'https://randomuser.me/api/portraits/women/29.jpg', imageUrl: 'https://images.unsplash.com/photo-1503454537195-1dcabb73ffb9?w=400&h=700&fit=crop'),
      Historia(id: 'h4', autor: 'Roberto', avatarUrl: 'https://randomuser.me/api/portraits/men/47.jpg',   imageUrl: 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=400&h=700&fit=crop'),
      Historia(id: 'h5', autor: 'Daniela', avatarUrl: 'https://randomuser.me/api/portraits/women/30.jpg', imageUrl: 'https://images.unsplash.com/photo-1544776193-352d25ca82cd?w=400&h=700&fit=crop'),
    ];
  }

  static List<Publicacion> obtenerPublicaciones() {
    return [
      Publicacion(
        id: 'p1',
        autor: 'María López',
        avatarUrl: 'https://randomuser.me/api/portraits/women/25.jpg',
        tiempo: 'Hace 15 min',
        contenido: '¡Hoy mi hijo Mateo logró completar su rutina matutina sin necesidad de pictogramas! 🎉 Llevamos meses trabajando con su terapeuta y verlo tan independiente me llena el corazón. 💜',
        postImageUrl: 'https://images.unsplash.com/photo-1544776193-352d25ca82cd?w=600&q=80',
        likes: 142,
        comentarios: 28,
        listaComentarios: [
          Comentario(autor: 'Rosa Mendoza',  avatarUrl: 'https://randomuser.me/api/portraits/women/26.jpg', texto: '¡Qué logro tan grande! Mi hijo también usa pictogramas y sé lo mucho que cuesta cada avance. ¡Felicidades! 🥹', tiempo: '8 min'),
          Comentario(autor: 'Fernando Ruiz', avatarUrl: 'https://randomuser.me/api/portraits/men/26.jpg',   texto: 'Te comprendo perfectamente, es un proceso muy largo pero esos momentos lo valen todo. ¡Sigan adelante! 💪', tiempo: '5 min'),
          Comentario(autor: 'Lucía Torres',  avatarUrl: 'https://randomuser.me/api/portraits/women/50.jpg', texto: '¿Qué tipo de pictogramas usaban? Nosotros apenas empezamos y me gustaría saber más 🙏', tiempo: '2 min'),
        ],
      ),
      Publicacion(
        id: 'p2',
        autor: 'Carlos Ramírez',
        avatarUrl: 'https://randomuser.me/api/portraits/men/33.jpg',
        tiempo: 'Hace 1 h',
        contenido: 'Compartiendo el rincón sensorial que armamos para nuestra niña este fin de semana. Le ha ayudado muchísimo a autorregularse cuando llega del colegio. ¿Alguien más tiene un espacio así en casa?',
        postImageUrl: 'https://images.unsplash.com/photo-1617791160505-6f00504e3519?w=600&q=80',
        likes: 287,
        comentarios: 54,
        listaComentarios: [
          Comentario(autor: 'Patricia Vega',  avatarUrl: 'https://randomuser.me/api/portraits/women/48.jpg', texto: '¡Qué idea tan bonita! Nosotros también tenemos uno con luces de colores. A Emilio le ayuda muchísimo después de la escuela. ❤️', tiempo: '50 min'),
          Comentario(autor: 'Jorge Castillo', avatarUrl: 'https://randomuser.me/api/portraits/men/22.jpg',   texto: 'Te comprendo, el rincón sensorial fue lo mejor que hicimos en casa. Muy interesante el diseño que armaron 👏', tiempo: '35 min'),
          Comentario(autor: 'Valeria Soto',   avatarUrl: 'https://randomuser.me/api/portraits/women/65.jpg', texto: '¿Usaron materiales especiales o cosas de casa? Me gustaría hacer uno similar para mi niño 🙌', tiempo: '18 min'),
        ],
      ),
      Publicacion(
        id: 'p3',
        autor: 'Ana y Diego',
        avatarUrl: 'https://randomuser.me/api/portraits/women/43.jpg',
        tiempo: 'Hace 5 h',
        contenido: 'Día de parque. Hoy hubo una crisis sensorial por el ruido, pero logramos regularnos respirando juntos bajo un árbol. Los días difíciles también enseñan. El bienestar de ellos siempre es primero. ❤️',
        postImageUrl: 'https://images.unsplash.com/photo-1503454537195-1dcabb73ffb9?w=600&q=80',
        likes: 198,
        comentarios: 41,
        listaComentarios: [
          Comentario(autor: 'Carmen Flores',  avatarUrl: 'https://randomuser.me/api/portraits/women/70.jpg', texto: 'Qué hermoso ese momento de respirar juntos 🌳 Nosotros usamos la técnica de contar hasta cinco. ¿A ustedes les funciona bien?', tiempo: '3 h'),
          Comentario(autor: 'Héctor Morales', avatarUrl: 'https://randomuser.me/api/portraits/men/68.jpg',   texto: 'Te comprendo, los días difíciles también forman parte del camino. ¡Qué familia tan unida y tan fuerte! 🤍', tiempo: '2 h'),
          Comentario(autor: 'Sofía Reyes',    avatarUrl: 'https://randomuser.me/api/portraits/women/21.jpg', texto: 'Muy interesante tu experiencia. Mi hija también tiene hipersensibilidad al ruido, ¿usan audífonos especiales para salir?', tiempo: '1 h'),
        ],
      ),
    ];
  }
}

// =============================================================================
// PASO 2: INTERFAZ DE USUARIO DE LA RED SOCIAL
// =============================================================================

class PantallaRedApoyo extends StatefulWidget {
  const PantallaRedApoyo({super.key});
  @override
  State<PantallaRedApoyo> createState() => _PantallaRedApoyoState();
}

class _PantallaRedApoyoState extends State<PantallaRedApoyo> {
  late List<Historia> _historias;
  late List<Publicacion> _publicaciones;
  final Set<String> _comentariosExpandidos = {};
  final Map<String, TextEditingController> _ctrlComentarios = {};
  bool _escribiendoPost = false;
  final _ctrlNuevoPost = TextEditingController();
  int _contadorPostId = 10;

  @override
  void initState() {
    super.initState();
    _historias = ServicioRedSocial.obtenerHistorias();
    _publicaciones = ServicioRedSocial.obtenerPublicaciones();
    for (final pub in _publicaciones) {
      _ctrlComentarios[pub.id] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (final ctrl in _ctrlComentarios.values) { ctrl.dispose(); }
    _ctrlNuevoPost.dispose();
    super.dispose();
  }

  void _toggleMeGusta(Publicacion publicacion) {
    setState(() {
      publicacion.meGusta = !publicacion.meGusta;
      publicacion.likes += publicacion.meGusta ? 1 : -1;
    });
  }

  void _toggleComentarios(String pubId) {
    setState(() {
      if (_comentariosExpandidos.contains(pubId)) {
        _comentariosExpandidos.remove(pubId);
      } else {
        _comentariosExpandidos.add(pubId);
      }
    });
  }

  void _enviarComentario(Publicacion pub) {
    final ctrl = _ctrlComentarios[pub.id];
    if (ctrl == null || ctrl.text.trim().isEmpty) return;
    setState(() {
      pub.listaComentarios.add(Comentario(
        autor: ServicioRedSocial.nombreUsuarioActual,
        avatarUrl: ServicioRedSocial.avatarUsuarioActual,
        texto: ctrl.text.trim(),
        tiempo: 'Ahora',
      ));
      pub.comentarios++;
      ctrl.clear();
    });
  }

  void _publicarPost() {
    if (_ctrlNuevoPost.text.trim().isEmpty) return;
    final id = 'p${++_contadorPostId}';
    final nuevaPub = Publicacion(
      id: id,
      autor: ServicioRedSocial.nombreUsuarioActual,
      avatarUrl: ServicioRedSocial.avatarUsuarioActual,
      tiempo: 'Ahora mismo',
      contenido: _ctrlNuevoPost.text.trim(),
    );
    setState(() {
      _publicaciones.insert(0, nuevaPub);
      _ctrlComentarios[id] = TextEditingController();
      _ctrlNuevoPost.clear();
      _escribiendoPost = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.background,
            elevation: 0, floating: true, snap: true,
            title: ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [AppColors.primary, AppColors.secondary],
              ).createShader(bounds),
              child: const Text('Comunidad Orion Exis', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24)),
            ),
            actions: [
              IconButton(icon: const Icon(Icons.search, color: AppColors.textPrimary), onPressed: () {}),
            ],
          ),
          SliverToBoxAdapter(child: _construirInputPublicacion()),
          const SliverToBoxAdapter(child: Divider(color: AppColors.surface, height: 1)),
          SliverToBoxAdapter(child: _construirSeccionHistorias()),
          SliverToBoxAdapter(child: Container(height: 8, color: AppColors.surface)),
          SliverList(
            delegate: SliverChildBuilderDelegate(
                  (context, index) => _construirTarjetaPublicacion(_publicaciones[index]),
              childCount: _publicaciones.length,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  Widget _construirInputPublicacion() {
    if (!_escribiendoPost) {
      return GestureDetector(
        onTap: () => setState(() => _escribiendoPost = true),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              const CircleAvatar(radius: 20, backgroundImage: NetworkImage(ServicioRedSocial.avatarUsuarioActual)),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24)),
                  child: const Text('¿Qué estás pensando?', style: TextStyle(color: AppColors.textSecondary, fontSize: 15)),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20)),
                child: const Row(
                  children: [
                    Icon(Icons.photo_library_rounded, color: Colors.teal, size: 18),
                    SizedBox(width: 4),
                    Text('Foto', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(radius: 18, backgroundImage: NetworkImage(ServicioRedSocial.avatarUsuarioActual)),
              const SizedBox(width: 10),
              const Text(
                ServicioRedSocial.nombreUsuarioActual,
                style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 14),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => setState(() { _escribiendoPost = false; _ctrlNuevoPost.clear(); }),
                child: const Icon(Icons.close_rounded, color: AppColors.textSecondary, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _ctrlNuevoPost,
            autofocus: true,
            maxLines: 4,
            minLines: 2,
            decoration: const InputDecoration(
              hintText: '¿Qué quieres compartir con la comunidad?',
              hintStyle: TextStyle(color: AppColors.textSecondary),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              isDense: true,
            ),
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => setState(() { _escribiendoPost = false; _ctrlNuevoPost.clear(); }),
                child: const Text('Cancelar', style: TextStyle(color: AppColors.textSecondary)),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _publicarPost,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textPrimary,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 0,
                ),
                child: const Text('Publicar', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _construirSeccionHistorias() {
    return Container(
      height: 110, padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _historias.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) return _construirHistoriaPropia();
          return _construirCirculoHistoria(_historias[index - 1]);
        },
      ),
    );
  }

  Widget _construirHistoriaPropia() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                width: 68, height: 68,
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.textSecondary, width: 2)),
                child: const ClipOval(child: Image(image: NetworkImage(ServicioRedSocial.avatarUsuarioActual), fit: BoxFit.cover)),
              ),
              Container(
                width: 22, height: 22,
                decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle, border: Border.all(color: AppColors.background, width: 2)),
                child: const Icon(Icons.add, color: AppColors.textPrimary, size: 14),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text('Tu historia', style: TextStyle(color: AppColors.textPrimary, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _construirCirculoHistoria(Historia historia) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          Container(
            width: 68, height: 68, padding: const EdgeInsets.all(2.5),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [AppColors.primary, AppColors.secondary]),
            ),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.black),
              child: ClipOval(child: Image.network(historia.avatarUrl, fit: BoxFit.cover)),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(width: 70, child: Text(historia.autor, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textPrimary, fontSize: 11))),
        ],
      ),
    );
  }

  Widget _construirTarjetaPublicacion(Publicacion pub) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(radius: 20, backgroundImage: NetworkImage(pub.avatarUrl)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(pub.autor, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 15)),
                      Text(pub.tiempo, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(pub.contenido, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14.5, height: 1.4)),
          ),
          if (pub.postImageUrl != null) ...[
            const SizedBox(height: 12),
            Image.network(pub.postImageUrl!, width: double.infinity, fit: BoxFit.cover),
          ] else const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                const Icon(Icons.favorite, color: Colors.teal, size: 14),
                const SizedBox(width: 6),
                Text('${pub.likes}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                const Spacer(),
                Text('${pub.comentarios} comentarios', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              ],
            ),
          ),
          const Divider(color: AppColors.background, height: 1),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _toggleMeGusta(pub),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(pub.meGusta ? Icons.favorite : Icons.favorite_border, color: pub.meGusta ? Colors.red : AppColors.textPrimary, size: 20),
                        const SizedBox(width: 6),
                        Text('Me gusta', style: TextStyle(color: pub.meGusta ? Colors.red : AppColors.textPrimary, fontSize: 14)),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => _toggleComentarios(pub.id),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _comentariosExpandidos.contains(pub.id) ? Icons.comment_rounded : Icons.comment_outlined,
                          color: _comentariosExpandidos.contains(pub.id) ? AppColors.primary : AppColors.textPrimary,
                          size: 20,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Comentar',
                          style: TextStyle(
                            color: _comentariosExpandidos.contains(pub.id) ? AppColors.primary : AppColors.textPrimary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (pub.listaComentarios.isNotEmpty || _comentariosExpandidos.contains(pub.id)) ...[
            const Divider(color: AppColors.background, height: 1),
            _construirSeccionComentarios(pub),
          ],
        ],
      ),
    );
  }

  Widget _construirSeccionComentarios(Publicacion pub) {
    final expandida = _comentariosExpandidos.contains(pub.id);
    final visibles = expandida ? pub.listaComentarios : pub.listaComentarios.take(2).toList();
    final ctrl = _ctrlComentarios[pub.id];

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...visibles.map((c) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(radius: 16, backgroundImage: NetworkImage(c.avatarUrl)),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(c.autor, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
                            const Spacer(),
                            Text('Hace ${c.tiempo}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(c.texto, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13.5, height: 1.35)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          )),
          if (!expandida && pub.listaComentarios.length > 2)
            GestureDetector(
              onTap: () => _toggleComentarios(pub.id),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  'Ver ${pub.listaComentarios.length - 2} comentarios más...',
                  style: const TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          if (expandida && ctrl != null) ...[
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const CircleAvatar(
                  radius: 16,
                  backgroundImage: NetworkImage(ServicioRedSocial.avatarUsuarioActual),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: TextField(
                      controller: ctrl,
                      decoration: const InputDecoration(
                        hintText: 'Escribe un comentario...',
                        hintStyle: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 13.5),
                      onSubmitted: (_) => _enviarComentario(pub),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _enviarComentario(pub),
                  child: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.send_rounded, color: AppColors.background, size: 16),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// =============================================================================
// MÓDULO "JUEGOS INTERACTIVOS" (DISEÑO SEGURO PARA COMPILAR)
// =============================================================================

class JuegoClinico {
  final String id;
  final String titulo;
  final String descripcionCorta;
  final String habilidadDesarrollada;
  final IconData icono;
  final Color colorPrincipal;

  const JuegoClinico({
    required this.id,
    required this.titulo,
    required this.descripcionCorta,
    required this.habilidadDesarrollada,
    required this.icono,
    required this.colorPrincipal,
  });
}

const List<JuegoClinico> juegosDisponibles = [
  JuegoClinico(
    id: 'memorama_casa',
    titulo: 'Memorama del Hogar',
    descripcionCorta: 'Encuentra los pares de objetos de casa y escucha su nombre',
    habilidadDesarrollada: 'Memoria y vocabulario',
    icono: Icons.grid_view_rounded,
    colorPrincipal: AppColors.secondary,
  ),
  JuegoClinico(
    id: 'relaciona_hogar',
    titulo: 'Relaciona el Hogar',
    descripcionCorta: 'Lleva cada objeto a su lugar correcto en casa',
    habilidadDesarrollada: 'Rutinas y orden',
    icono: Icons.home_rounded,
    colorPrincipal: Color(0xFF80CBC4),
  ),
  JuegoClinico(
    id: 'secuencia_magica',
    titulo: 'Secuencia Mágica',
    descripcionCorta: 'Observa la secuencia de colores y repítela en el mismo orden',
    habilidadDesarrollada: 'Memoria secuencial',
    icono: Icons.colorize_rounded,
    colorPrincipal: Color(0xFFEF5350),
  ),
  JuegoClinico(
    id: 'atrapa_burbujas',
    titulo: 'Atrapa las Burbujas',
    descripcionCorta: 'Toca las burbujas y estrellas que flotan para hacerlas reventar',
    habilidadDesarrollada: 'Causa-efecto y coordinación',
    icono: Icons.bubble_chart_outlined,
    colorPrincipal: Color(0xFF80DEEA),
  ),
  JuegoClinico(
    id: 'espejo_emociones',
    titulo: 'Espejo de Emociones',
    descripcionCorta: 'Identifica cómo se siente el personaje y explora emociones con el slider',
    habilidadDesarrollada: 'Reconocimiento emocional',
    icono: Icons.mood_rounded,
    colorPrincipal: Color(0xFFFFD54F),
  ),
  JuegoClinico(
    id: 'ordena_caos',
    titulo: 'Ordena el Caos',
    descripcionCorta: 'Arrastra cada objeto a su categoría correcta: colores, formas o contexto',
    habilidadDesarrollada: 'Clasificación y pensamiento lógico',
    icono: Icons.category_rounded,
    colorPrincipal: Color(0xFFA5D6A7),
  ),
  JuegoClinico(
    id: 'camino_dia',
    titulo: 'El Camino del Día',
    descripcionCorta: 'Ordena los pasos de una rutina diaria en el orden correcto',
    habilidadDesarrollada: 'Secuenciación y autonomía',
    icono: Icons.route_rounded,
    colorPrincipal: Color(0xFFFFCC80),
  ),
  JuegoClinico(
    id: 'lienzo_luz',
    titulo: 'Lienzo de Luz',
    descripcionCorta: 'Arrastra el dedo para revelar un cuadro escondido lleno de color',
    habilidadDesarrollada: 'Estimulación sensorial y enfoque',
    icono: Icons.auto_awesome_rounded,
    colorPrincipal: Color(0xFFCE93D8),
  ),
];

class PantallaJuegos extends StatefulWidget {
  const PantallaJuegos({super.key});

  @override
  State<PantallaJuegos> createState() => _PantallaJuegosState();
}

class _PantallaJuegosState extends State<PantallaJuegos> {
  // Acción temporal para que no marque error al no tener los juegos aún
  void _iniciarJuego(JuegoClinico juego) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    if (juego.id == 'memorama_casa') {
      Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, _, _) => const PantallaJuegoMemorama(),
          transitionsBuilder: (_, animation, _, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    } else if (juego.id == 'relaciona_hogar') {
      Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, _, _) => const PantallaJuegoRelacionaHogar(),
          transitionsBuilder: (_, animation, _, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    } else if (juego.id == 'secuencia_magica') {
      Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, _, _) => const PantallaJuegoSecuenciaMagica(),
          transitionsBuilder: (_, animation, _, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    } else if (juego.id == 'atrapa_burbujas') {
      Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, _, _) => const PantallaAtrapaBurbujas(),
          transitionsBuilder: (_, animation, _, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    } else if (juego.id == 'espejo_emociones') {
      Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, _, _) => const PantallaEspejoEmociones(),
          transitionsBuilder: (_, animation, _, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    } else if (juego.id == 'ordena_caos') {
      Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, _, _) => const PantallaJuegoOrdenaCaos(),
          transitionsBuilder: (_, animation, _, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    } else if (juego.id == 'camino_dia') {
      Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, _, _) => const PantallaJuegoCaminoDia(),
          transitionsBuilder: (_, animation, _, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    } else if (juego.id == 'lienzo_luz') {
      Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, _, _) => const PantallaJuegoLienzoDuz(),
          transitionsBuilder: (_, animation, _, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    } else {
      // Para los juegos que aún no programamos
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Abriendo ${juego.titulo}... (Próximamente)'),
          backgroundColor: juego.colorPrincipal,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Juegos y Dinámicas',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            fontSize: 22,
            letterSpacing: 0.3,
          ),
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: AppColors.primary,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              _construirCabecera(),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.only(bottom: 24, top: 4),
                  physics: const BouncingScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: juegosDisponibles.length,
                  itemBuilder: (context, index) {
                    final juego = juegosDisponibles[index];
                    return _TarjetaJuego(
                      juego: juego,
                      onTap: () => _iniciarJuego(juego),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirCabecera() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary, width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.psychology_rounded, color: AppColors.textPrimary, size: 26),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hola, explorador',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 3),
                Text(
                  'Aprende y diviértete a tu propio ritmo',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaJuego extends StatelessWidget {
  final JuegoClinico juego;
  final VoidCallback onTap;

  const _TarjetaJuego({required this.juego, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        splashColor: juego.colorPrincipal.withValues(alpha: 0.15),
        highlightColor: juego.colorPrincipal.withValues(alpha: 0.08),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: juego.colorPrincipal.withValues(alpha: 0.4),
              width: 1.2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: juego.colorPrincipal.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: Icon(juego.icono, size: 34, color: juego.colorPrincipal),
              ),
              const SizedBox(height: 12),
              Text(
                juego.titulo,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 14.5, fontWeight: FontWeight.bold, height: 1.2),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: juego.colorPrincipal.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  juego.habilidadDesarrollada,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: juego.colorPrincipal, fontSize: 10.5, fontWeight: FontWeight.w600, letterSpacing: 0.2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// MINIJUEGO 4: BURBUJAS DE CALMA (REGULACIÓN SENSORIAL)
// =============================================================================
class JuegoBurbujasCalma extends StatefulWidget {
  const JuegoBurbujasCalma({super.key});

  @override
  State<JuegoBurbujasCalma> createState() => _JuegoBurbujasCalmaState();
}

class _JuegoBurbujasCalmaState extends State<JuegoBurbujasCalma> {
  final List<Map<String, dynamic>> _burbujas = [];
  int _contadorId = 0;

  static void _reproducirSonido() {
    final p = AudioPlayer();
    p.play(AssetSource('Sonidos/Burbujas.mp3'));
    p.onPlayerComplete.first.then((_) => p.dispose());
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _crearBurbuja(TapDownDetails details) {
    final int id = _contadorId++;
    // Variamos el tamaño de la burbuja ligeramente
    final double size = 40.0 + (id % 50);
    // Colores rotativos basados en tu paleta
    final Color color = [
      Colors.teal,
      const Color(0xFF673AB7),
      Colors.lightBlueAccent,
      Colors.indigoAccent
    ][id % 4];

    setState(() {
      _burbujas.add({
        'id': id,
        'x': details.localPosition.dx - (size / 2),
        'y': details.localPosition.dy - (size / 2),
        'size': size,
        'color': color,
      });
    });

    _reproducirSonido();

    // Elimina la burbuja de la memoria después de 4 segundos (cuando termina de flotar)
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          _burbujas.removeWhere((b) => b['id'] == id);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: const Text('Burbujas de Calma', style: TextStyle(color: AppColors.primary)),
      ),
      body: GestureDetector(
        onTapDown: _crearBurbuja, // Detecta el toque en la pantalla
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: Stack(
            children: [
              // Texto de fondo instruccional
              const Center(
                child: Text(
                  'Toca cualquier parte de la pantalla\nRespira profundo mientras las burbujas suben',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 18, height: 1.5),
                ),
              ),
              // Dibujamos todas las burbujas activas
              ..._burbujas.map((b) => RepaintBoundary(
                child: _BurbujaAnimada(
                  key: ValueKey(b['id']),
                  x: b['x'],
                  y: b['y'],
                  size: b['size'],
                  color: b['color'],
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }
}

// Widget interno que controla la animación de cada burbuja individual
class _BurbujaAnimada extends StatefulWidget {
  final double x, y, size;
  final Color color;

  const _BurbujaAnimada({super.key, required this.x, required this.y, required this.size, required this.color});

  @override
  State<_BurbujaAnimada> createState() => _BurbujaAnimadaState();
}

class _BurbujaAnimadaState extends State<_BurbujaAnimada> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animacionSubida;
  late Animation<double> _animacionOpacidad;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 4));

    // Hace que la burbuja flote hacia arriba 300 píxeles
    _animacionSubida = Tween<double>(begin: widget.y, end: widget.y - 300).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    // Hace que la burbuja se desvanezca poco a poco
    _animacionOpacidad = Tween<double>(begin: 0.8, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.4, 1.0, curve: Curves.easeOut)),
    );

    _controller.forward(); // Inicia la animación automáticamente
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Positioned(
          left: widget.x,
          top: _animacionSubida.value,
          child: Opacity(
            opacity: _animacionOpacidad.value,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [widget.color.withValues(alpha: 0.5), widget.color.withValues(alpha: 0.1)],
                ),
                border: Border.all(color: widget.color, width: 1.5),
              ),
            ),
          ),
        );
      },
    );
  }
}

// =============================================================================
// MÓDULO: TEST DE DETECCIÓN TEMPRANA (Basado en M-CHAT-R)
// =============================================================================

class PreguntaTest {
  final String texto;
  final bool respuestaRiesgo;

  PreguntaTest({required this.texto, required this.respuestaRiesgo});
}

class PantallaTestAutismo extends StatefulWidget {
  const PantallaTestAutismo({super.key});

  @override
  State<PantallaTestAutismo> createState() => _PantallaTestAutismoState();
}

class _PantallaTestAutismoState extends State<PantallaTestAutismo> {
  // Variables de estado
  bool _testIniciado = false;
  bool _testTerminado = false;
  int _indiceActual = 0;
  int _puntajeRiesgo = 0;

  final List<PreguntaTest> _preguntas = [
    PreguntaTest(texto: '1. ¿Su hijo/a presenta dificultad para hablar? (¿Escucha fuerte a sonidos o no escucha?)', respuestaRiesgo: true),
    PreguntaTest(texto: '2. ¿Su hijo/a presenta dificultad para hacer los mismos movimientos?', respuestaRiesgo: true),
    PreguntaTest(texto: '3. ¿Su hijo/a presenta dificultad para seguir órdenes textuales?', respuestaRiesgo: true),
    PreguntaTest(texto: '4. ¿Su hijo/a presenta dificultad para socializar?', respuestaRiesgo: true),
    PreguntaTest(texto: '5. ¿Su hijo/a al escuchar sonidos inusuales se tapa los oídos?', respuestaRiesgo: true),
    PreguntaTest(texto: '6. ¿Ha notado que su hijo/a hace un movimiento peculiar como aleteo con las manos?', respuestaRiesgo: true),
  ];

  void _responder(bool respuestaUsuario) {
    if (respuestaUsuario == _preguntas[_indiceActual].respuestaRiesgo) {
      _puntajeRiesgo++;
    }

    setState(() {
      if (_indiceActual < _preguntas.length - 1) {
        _indiceActual++;
      } else {
        _testTerminado = true;
      }
    });
  }

  void _reiniciarTest() {
    setState(() {
      _testIniciado = false;
      _testTerminado = false;
      _indiceActual = 0;
      _puntajeRiesgo = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Evaluación Temprana', style: TextStyle(color: AppColors.primary)),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: _construirContenido(),
        ),
      ),
    );
  }

  Widget _construirContenido() {
    if (!_testIniciado) {
      return _construirPantallaBienvenida();
    } else if (_testTerminado) {
      return _construirPantallaResultados();
    } else {
      return _construirPantallaPregunta();
    }
  }

  Widget _construirPantallaBienvenida() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.assignment_ind_rounded, size: 80, color: Color(0xFF673AB7)),
        const SizedBox(height: 24),
        const Text(
          'Cuestionario de Detección',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textPrimary, fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        const Text(
          'Este cuestionario le hará una serie de preguntas sobre el comportamiento habitual de su hijo/a. Por favor, responda con la mayor sinceridad posible basándose en lo que observa día a día.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 16, height: 1.5),
        ),
        const SizedBox(height: 30),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.orangeAccent.withValues(alpha: 0.1),
            border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.5)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Aviso Importante: Este test es una herramienta de orientación y bajo ninguna circunstancia sustituye un diagnóstico médico profesional.',
                  style: TextStyle(color: Colors.orangeAccent, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textPrimary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            onPressed: () => setState(() => _testIniciado = true),
            child: const Text('Comenzar Test', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _construirPantallaPregunta() {
    final progreso = (_indiceActual) / _preguntas.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Pregunta ${_indiceActual + 1} de ${_preguntas.length}',
          style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(
          value: progreso,
          backgroundColor: AppColors.surface,
          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
          minHeight: 8,
          borderRadius: BorderRadius.circular(10),
        ),
        const SizedBox(height: 40),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Container(
              key: ValueKey<int>(_indiceActual),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.secondary, width: 2),
              ),
              child: Center(
                child: Text(
                  _preguntas[_indiceActual].texto,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 22, height: 1.4, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 40),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 70,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textPrimary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: () => _responder(true),
                  child: const Text('SÍ', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: SizedBox(
                height: 70,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.textPrimary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: () => _responder(false),
                  child: const Text('NO', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _construirPantallaResultados() {
    String nivelRiesgo = '';
    String recomendacion = '';
    Color colorRiesgo = AppColors.primary;
    IconData iconoRiesgo = Icons.check_circle_outline;

    if (_puntajeRiesgo >= 3) {
      nivelRiesgo = 'Se recomienda ir con un especialista';
      recomendacion = 'Las respuestas indican la presencia de varias señales de atención. Es importante consultar a un especialista en neurodesarrollo o pediatra para una evaluación más profunda y una intervención temprana.';
      colorRiesgo = Colors.orangeAccent;
      iconoRiesgo = Icons.info_outline_rounded;
    } else {
      nivelRiesgo = 'Sin señales de alerta significativas';
      recomendacion = 'El perfil actual no muestra señales de alerta destacadas. Continúe observando el desarrollo de su hijo/a y acuda a sus revisiones pediátricas regulares.';
      colorRiesgo = AppColors.primary;
      iconoRiesgo = Icons.verified_rounded;
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(iconoRiesgo, size: 80, color: colorRiesgo),
        const SizedBox(height: 20),
        const Text('Resultado de la Evaluación', style: TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 30),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colorRiesgo, width: 2),
          ),
          child: Column(
            children: [
              Text(
                nivelRiesgo,
                textAlign: TextAlign.center,
                style: TextStyle(color: colorRiesgo, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text(
                recomendacion,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 16, height: 1.5),
              ),
            ],
          ),
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          height: 55,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.primary),
              foregroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            onPressed: _reiniciarTest,
            child: const Text('Volver a realizar el test', style: TextStyle(color: AppColors.primary, fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

// =============================================================================
// SERVICIO DE NOTIFICACIONES
// =============================================================================

class ServicioNotificaciones {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static Future<void> inicializar() async {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('America/Mexico_City'));
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(const InitializationSettings(android: android));
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<void> programarRecordatorioCita(ModeloCita cita) async {
    try {
      final diaPrevio = cita.fechaHora.subtract(const Duration(days: 1));
      final tzFecha = tz.TZDateTime(
          tz.local, diaPrevio.year, diaPrevio.month, diaPrevio.day, 20, 0);
      if (tzFecha.isAfter(tz.TZDateTime.now(tz.local))) {
        await _plugin.zonedSchedule(
          cita.notifId,
          '📅 Cita mañana',
          '${cita.titulo}  ·  ${_hhmm(cita.fechaHora.hour, cita.fechaHora.minute)} h',
          tzFecha,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'alarma_citas_orion', 'Alertas de citas',
              channelDescription: 'Recordatorio del día anterior a la cita',
              importance: Importance.max,
              priority: Priority.max,
              audioAttributesUsage: AudioAttributesUsage.alarm,
              category: AndroidNotificationCategory.alarm,
              fullScreenIntent: true,
              visibility: NotificationVisibility.public,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    } catch (_) {}
  }

  static Future<void> programarMedicamento(ModeloMedicamento med) async {
    try {
      final now = tz.TZDateTime.now(tz.local);
      var primera = tz.TZDateTime(
          tz.local, now.year, now.month, now.day, med.hora, med.minuto);
      if (primera.isBefore(now)) primera = primera.add(const Duration(days: 1));
      await _plugin.zonedSchedule(
        med.notifId,
        '💊 Hora del medicamento',
        '${med.nombre}${med.dosis.isNotEmpty ? '  ·  ${med.dosis}' : ''}',
        primera,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'alarma_meds_orion', 'Alarmas de medicamentos',
            channelDescription: 'Alarma diaria de medicamento - volumen de alarma',
            importance: Importance.max,
            priority: Priority.max,
            audioAttributesUsage: AudioAttributesUsage.alarm,
            category: AndroidNotificationCategory.alarm,
            fullScreenIntent: true,
            visibility: NotificationVisibility.public,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {}
  }

  static Future<void> cancelar(int id) async {
    try {
      await _plugin.cancel(id);
    } catch (_) {}
  }
}

String _hhmm(int h, int m) =>
    '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';

String _fechaLarga(DateTime dt) {
  const meses = [
    '', 'ene', 'feb', 'mar', 'abr', 'may', 'jun',
    'jul', 'ago', 'sep', 'oct', 'nov', 'dic'
  ];
  return '${dt.day} ${meses[dt.month]} ${dt.year}';
}

String _fechaCorta(DateTime dt) {
  const meses = [
    '', 'ene', 'feb', 'mar', 'abr', 'may', 'jun',
    'jul', 'ago', 'sep', 'oct', 'nov', 'dic'
  ];
  return '${dt.day} ${meses[dt.month]}';
}

// =============================================================================
// MODELOS DE DATOS — AGENDA
// =============================================================================

class ModeloCita {
  final String id;
  final int notifId;
  final String titulo;
  final String notas;
  final DateTime fechaHora;

  const ModeloCita({
    required this.id,
    required this.notifId,
    required this.titulo,
    required this.notas,
    required this.fechaHora,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'notifId': notifId,
        'titulo': titulo,
        'notas': notas,
        'fechaHora': fechaHora.toIso8601String(),
      };

  factory ModeloCita.fromJson(Map<String, dynamic> j) => ModeloCita(
        id: j['id'] as String,
        notifId: j['notifId'] as int,
        titulo: j['titulo'] as String,
        notas: j['notas'] as String,
        fechaHora: DateTime.parse(j['fechaHora'] as String),
      );
}

class ModeloMedicamento {
  final String id;
  final int notifId;
  final String nombre;
  final int hora;
  final int minuto;
  final String dosis;

  const ModeloMedicamento({
    required this.id,
    required this.notifId,
    required this.nombre,
    required this.hora,
    required this.minuto,
    required this.dosis,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'notifId': notifId,
        'nombre': nombre,
        'hora': hora,
        'minuto': minuto,
        'dosis': dosis,
      };

  factory ModeloMedicamento.fromJson(Map<String, dynamic> j) => ModeloMedicamento(
        id: j['id'] as String,
        notifId: j['notifId'] as int,
        nombre: j['nombre'] as String,
        hora: j['hora'] as int,
        minuto: j['minuto'] as int,
        dosis: j['dosis'] as String,
      );
}

// =============================================================================
// PANTALLA DE AGENDA — CALENDARIO MENSUAL
// =============================================================================

class PantallaAgenda extends StatefulWidget {
  const PantallaAgenda({super.key});

  @override
  State<PantallaAgenda> createState() => _PantallaAgendaState();
}

class _PantallaAgendaState extends State<PantallaAgenda> {
  DateTime _mesActual = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime _diaSeleccionado = DateUtils.dateOnly(DateTime.now());
  List<ModeloCita> _citas = [];
  List<ModeloMedicamento> _medicamentos = [];

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final prefs = await SharedPreferences.getInstance();
    final rawCitas = prefs.getStringList('ag_citas') ?? [];
    final rawMeds = prefs.getStringList('ag_meds') ?? [];
    setState(() {
      _citas = rawCitas
          .map((e) => ModeloCita.fromJson(jsonDecode(e) as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => a.fechaHora.compareTo(b.fechaHora));
      _medicamentos = rawMeds
          .map((e) => ModeloMedicamento.fromJson(jsonDecode(e) as Map<String, dynamic>))
          .toList();
    });
  }

  Future<void> _persistirCitas() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        'ag_citas', _citas.map((c) => jsonEncode(c.toJson())).toList());
  }

  Future<void> _persistirMeds() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        'ag_meds', _medicamentos.map((m) => jsonEncode(m.toJson())).toList());
  }

  List<ModeloCita> _citasDelDia(DateTime dia) =>
      _citas.where((c) => DateUtils.dateOnly(c.fechaHora) == dia).toList();

  Future<void> _onAgregarCita() async {
    final cita = await showDialog<ModeloCita>(
      context: context,
      builder: (_) => const _DialogoCita(),
    );
    if (cita == null || !mounted) return;
    await ServicioNotificaciones.programarRecordatorioCita(cita);
    setState(() {
      _citas.add(cita);
      _citas.sort((a, b) => a.fechaHora.compareTo(b.fechaHora));
    });
    await _persistirCitas();
  }

  Future<void> _onEliminarCita(ModeloCita cita) async {
    await ServicioNotificaciones.cancelar(cita.notifId);
    setState(() => _citas.remove(cita));
    await _persistirCitas();
  }

  Future<void> _onAgregarMed() async {
    final med = await showDialog<ModeloMedicamento>(
      context: context,
      builder: (_) => const _DialogoMedicamento(),
    );
    if (med == null || !mounted) return;
    await ServicioNotificaciones.programarMedicamento(med);
    setState(() => _medicamentos.add(med));
    await _persistirMeds();
  }

  Future<void> _onEliminarMed(ModeloMedicamento med) async {
    await ServicioNotificaciones.cancelar(med.notifId);
    setState(() => _medicamentos.remove(med));
    await _persistirMeds();
  }

  Future<void> _onEditarCita(ModeloCita original) async {
    final editada = await showDialog<ModeloCita>(
      context: context,
      builder: (_) => _DialogoCita(cita: original),
    );
    if (editada == null || !mounted) return;
    await ServicioNotificaciones.cancelar(original.notifId);
    await ServicioNotificaciones.programarRecordatorioCita(editada);
    setState(() {
      _citas.remove(original);
      _citas.add(editada);
      _citas.sort((a, b) => a.fechaHora.compareTo(b.fechaHora));
    });
    await _persistirCitas();
  }

  Future<void> _onEditarMed(ModeloMedicamento original) async {
    final editado = await showDialog<ModeloMedicamento>(
      context: context,
      builder: (_) => _DialogoMedicamento(med: original),
    );
    if (editado == null || !mounted) return;
    await ServicioNotificaciones.cancelar(original.notifId);
    await ServicioNotificaciones.programarMedicamento(editado);
    setState(() {
      _medicamentos.remove(original);
      _medicamentos.add(editado);
    });
    await _persistirMeds();
  }

  String _encabezadoDia() {
    final hoy = DateUtils.dateOnly(DateTime.now());
    if (_diaSeleccionado == hoy) return 'Hoy · ${_fechaLarga(_diaSeleccionado)}';
    final diff = _diaSeleccionado.difference(hoy).inDays;
    if (diff == 1) return 'Mañana · ${_fechaLarga(_diaSeleccionado)}';
    if (diff == -1) return 'Ayer · ${_fechaLarga(_diaSeleccionado)}';
    return _fechaLarga(_diaSeleccionado);
  }

  @override
  Widget build(BuildContext context) {
    final hoy = DateUtils.dateOnly(DateTime.now());
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: const Text(
          'Agenda',
          style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 22),
        ),
        actions: [
          TextButton.icon(
            onPressed: _onAgregarMed,
            icon: const Icon(Icons.medication_outlined, size: 18),
            label: const Text('+ Med'),
            style: TextButton.styleFrom(foregroundColor: AppColors.secondary),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Calendario mensual ──
          Container(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: _CalendarioMensual(
              mes: _mesActual,
              hoy: hoy,
              diaSeleccionado: _diaSeleccionado,
              citas: _citas,
              hayMedicamentos: _medicamentos.isNotEmpty,
              onDia: (d) => setState(() => _diaSeleccionado = d),
              onAnterior: () => setState(() =>
                  _mesActual = DateTime(_mesActual.year, _mesActual.month - 1, 1)),
              onSiguiente: () => setState(() =>
                  _mesActual = DateTime(_mesActual.year, _mesActual.month + 1, 1)),
            ),
          ),
          // ── Encabezado del día seleccionado ──
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 6),
            child: Row(
              children: [
                Text(
                  _encabezadoDia(),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.surface),
          // ── Eventos del día ──
          Expanded(
            child: _PanelEventosDia(
              citas: _citasDelDia(_diaSeleccionado),
              medicamentos: _medicamentos,
              onEliminarCita: _onEliminarCita,
              onEliminarMed: _onEliminarMed,
              onEditarCita: _onEditarCita,
              onEditarMed: _onEditarMed,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _onAgregarCita,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textPrimary,
        icon: const Icon(Icons.event_note),
        label: const Text('Nueva cita'),
      ),
    );
  }
}

// --- Calendario mensual ---

class _CalendarioMensual extends StatelessWidget {
  final DateTime mes;
  final DateTime hoy;
  final DateTime diaSeleccionado;
  final List<ModeloCita> citas;
  final bool hayMedicamentos;
  final void Function(DateTime) onDia;
  final VoidCallback onAnterior;
  final VoidCallback onSiguiente;

  const _CalendarioMensual({
    required this.mes,
    required this.hoy,
    required this.diaSeleccionado,
    required this.citas,
    required this.hayMedicamentos,
    required this.onDia,
    required this.onAnterior,
    required this.onSiguiente,
  });

  static const _semana = ['Dom', 'Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb'];
  static const _meses = [
    '', 'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
    'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre',
  ];

  bool _tieneCita(DateTime dia) =>
      citas.any((c) => DateUtils.dateOnly(c.fechaHora) == dia);

  @override
  Widget build(BuildContext context) {
    final primerDia = DateTime(mes.year, mes.month, 1);
    final diasEnMes = DateTime(mes.year, mes.month + 1, 0).day;
    // weekday: 1=Lun..7=Dom; queremos Dom=0
    final offsetInicio = primerDia.weekday % 7;
    final totalFilas = ((offsetInicio + diasEnMes) / 7).ceil();

    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
      child: Column(
        children: [
          // ── Navegación de mes ──
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, color: AppColors.textPrimary),
                onPressed: onAnterior,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              Expanded(
                child: Text(
                  '${_meses[mes.month]} ${mes.year}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right, color: AppColors.textPrimary),
                onPressed: onSiguiente,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // ── Encabezado días de semana ──
          Row(
            children: _semana.map((d) => Expanded(
              child: Text(
                d,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )).toList(),
          ),
          const SizedBox(height: 6),
          // ── Cuadrícula de días ──
          for (int fila = 0; fila < totalFilas; fila++)
            Row(
              children: List.generate(7, (col) {
                final idx = fila * 7 + col;
                final dia = idx - offsetInicio + 1;
                if (dia < 1 || dia > diasEnMes) {
                  return const Expanded(child: SizedBox(height: 46));
                }
                final fecha = DateTime(mes.year, mes.month, dia);
                final esHoy = fecha == hoy;
                final esSel = fecha == diaSeleccionado;
                final tieneCita = _tieneCita(fecha);
                final tieneMed = hayMedicamentos;

                return Expanded(
                  child: GestureDetector(
                    onTap: () => onDia(fecha),
                    child: Container(
                      height: 46,
                      margin: const EdgeInsets.all(1.5),
                      decoration: BoxDecoration(
                        color: esSel
                            ? AppColors.primary
                            : esHoy
                                ? AppColors.primary.withValues(alpha: 0.18)
                                : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: esHoy && !esSel
                            ? Border.all(color: AppColors.primary, width: 1.5)
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$dia',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: (esHoy || esSel)
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 13,
                            ),
                          ),
                          if (tieneCita || tieneMed)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (tieneCita)
                                    _Punto(
                                      color: esSel
                                          ? AppColors.textPrimary
                                          : AppColors.accent,
                                    ),
                                  if (tieneMed)
                                    _Punto(
                                      color: esSel
                                          ? AppColors.textPrimary
                                          : AppColors.secondary,
                                    ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          const SizedBox(height: 8),
          // ── Leyenda ──
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Punto(color: AppColors.accent),
              const SizedBox(width: 4),
              const Text('Cita', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
              const SizedBox(width: 14),
              _Punto(color: AppColors.secondary),
              const SizedBox(width: 4),
              const Text('Medicamento', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Punto extends StatelessWidget {
  final Color color;
  const _Punto({required this.color});

  @override
  Widget build(BuildContext context) => Container(
        width: 6,
        height: 6,
        margin: const EdgeInsets.symmetric(horizontal: 1),
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

// --- Panel de eventos del día seleccionado ---

class _PanelEventosDia extends StatelessWidget {
  final List<ModeloCita> citas;
  final List<ModeloMedicamento> medicamentos;
  final void Function(ModeloCita) onEliminarCita;
  final void Function(ModeloMedicamento) onEliminarMed;
  final void Function(ModeloCita) onEditarCita;
  final void Function(ModeloMedicamento) onEditarMed;

  const _PanelEventosDia({
    required this.citas,
    required this.medicamentos,
    required this.onEliminarCita,
    required this.onEliminarMed,
    required this.onEditarCita,
    required this.onEditarMed,
  });

  @override
  Widget build(BuildContext context) {
    final sinNada = citas.isEmpty && medicamentos.isEmpty;
    if (sinNada) {
      return const Center(
        child: Text(
          'Sin eventos en este día',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 100),
      children: [
        if (citas.isNotEmpty) ...[
          const _SeparadorSeccion(texto: 'CITAS'),
          for (final cita in citas)
            _TarjetaAgenda(
              icono: Icons.local_hospital_outlined,
              color: AppColors.accent,
              titulo: cita.titulo,
              subtitulo: '${_hhmm(cita.fechaHora.hour, cita.fechaHora.minute)} h',
              nota: cita.notas,
              etiqueta: 'CITA',
              colorEtiqueta: AppColors.accent,
              onEliminar: () => onEliminarCita(cita),
              onEditar: () => onEditarCita(cita),
            ),
        ],
        if (medicamentos.isNotEmpty) ...[
          const _SeparadorSeccion(texto: 'MEDICAMENTOS DIARIOS'),
          for (final med in medicamentos)
            _TarjetaAgenda(
              icono: Icons.medication,
              color: AppColors.secondary,
              titulo: med.nombre,
              subtitulo: 'Todos los días · ${_hhmm(med.hora, med.minuto)} h',
              nota: med.dosis,
              etiqueta: 'DIARIO',
              colorEtiqueta: AppColors.secondary,
              onEliminar: () => onEliminarMed(med),
              onEditar: () => onEditarMed(med),
            ),
        ],
      ],
    );
  }
}

class _SeparadorSeccion extends StatelessWidget {
  final String texto;
  const _SeparadorSeccion({required this.texto});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 6),
        child: Text(
          texto,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
      );
}

// --- Tarjeta reutilizable ---

class _TarjetaAgenda extends StatelessWidget {
  final IconData icono;
  final Color color;
  final String titulo;
  final String subtitulo;
  final String nota;
  final String etiqueta;
  final Color colorEtiqueta;
  final VoidCallback onEliminar;
  final VoidCallback? onEditar;

  const _TarjetaAgenda({
    required this.icono,
    required this.color,
    required this.titulo,
    required this.subtitulo,
    required this.nota,
    required this.etiqueta,
    required this.colorEtiqueta,
    required this.onEliminar,
    this.onEditar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icono, color: color, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          titulo,
                          style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 15),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: colorEtiqueta.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          etiqueta,
                          style: TextStyle(
                              color: colorEtiqueta,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(subtitulo,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 13)),
                  if (nota.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(nota,
                        style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            height: 1.4)),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 4),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (onEditar != null)
                  IconButton(
                    icon: const Icon(Icons.edit_outlined,
                        color: AppColors.primary, size: 20),
                    onPressed: onEditar,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    tooltip: 'Editar',
                  ),
                if (onEditar != null) const SizedBox(height: 4),
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: AppColors.error, size: 20),
                  onPressed: onEliminar,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Eliminar',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}



// =============================================================================
// DIÁLOGOS DE AGENDA
// =============================================================================

class _DialogoCita extends StatefulWidget {
  final ModeloCita? cita;
  const _DialogoCita({this.cita});

  @override
  State<_DialogoCita> createState() => _DialogoCitaState();
}

class _DialogoCitaState extends State<_DialogoCita> {
  late final TextEditingController _titulo;
  late final TextEditingController _notas;
  DateTime? _fecha;
  TimeOfDay? _hora;

  @override
  void initState() {
    super.initState();
    final c = widget.cita;
    _titulo = TextEditingController(text: c?.titulo ?? '');
    _notas = TextEditingController(text: c?.notas ?? '');
    if (c != null) {
      _fecha = DateUtils.dateOnly(c.fechaHora);
      _hora = TimeOfDay(hour: c.fechaHora.hour, minute: c.fechaHora.minute);
    }
  }

  @override
  void dispose() {
    _titulo.dispose();
    _notas.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(
                primary: AppColors.primary,
                onPrimary: AppColors.textPrimary,
              ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _fecha = picked);
  }

  Future<void> _elegirHora() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(
                primary: AppColors.primary,
                onPrimary: AppColors.textPrimary,
              ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _hora = picked);
  }

  void _guardar() {
    if (_titulo.text.trim().isEmpty || _fecha == null || _hora == null) return;
    final fechaHora = DateTime(
        _fecha!.year, _fecha!.month, _fecha!.day, _hora!.hour, _hora!.minute);
    final original = widget.cita;
    Navigator.pop(
      context,
      ModeloCita(
        id: original?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        notifId: original?.notifId ??
            DateTime.now().millisecondsSinceEpoch % 999999 + 1,
        titulo: _titulo.text.trim(),
        notas: _notas.text.trim(),
        fechaHora: fechaHora,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.cita != null;
    final listo =
        _titulo.text.trim().isNotEmpty && _fecha != null && _hora != null;
    return Dialog(
      backgroundColor: AppColors.background,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(editando ? 'Editar cita' : 'Nueva cita',
                style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            _CampoTexto(
              controller: _titulo,
              label: 'Título (ej. Doctor García)',
              icono: Icons.title,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: _BtnSelector(
                  icono: Icons.calendar_today,
                  texto: _fecha == null ? 'Fecha' : _fechaCorta(_fecha!),
                  onTap: _elegirFecha,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _BtnSelector(
                  icono: Icons.access_time,
                  texto: _hora == null
                      ? 'Hora'
                      : '${_hhmm(_hora!.hour, _hora!.minute)} h',
                  onTap: _elegirHora,
                ),
              ),
            ]),
            const SizedBox(height: 12),
            _CampoTexto(
              controller: _notas,
              label: 'Notas (opcional)',
              icono: Icons.notes,
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: listo ? _guardar : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textPrimary,
                  disabledBackgroundColor: AppColors.surface,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(editando ? 'Guardar cambios' : 'Guardar cita',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogoMedicamento extends StatefulWidget {
  final ModeloMedicamento? med;
  const _DialogoMedicamento({this.med});

  @override
  State<_DialogoMedicamento> createState() => _DialogoMedicamentoState();
}

class _DialogoMedicamentoState extends State<_DialogoMedicamento> {
  late final TextEditingController _nombre;
  late final TextEditingController _dosis;
  TimeOfDay? _hora;

  @override
  void initState() {
    super.initState();
    final m = widget.med;
    _nombre = TextEditingController(text: m?.nombre ?? '');
    _dosis = TextEditingController(text: m?.dosis ?? '');
    if (m != null) _hora = TimeOfDay(hour: m.hora, minute: m.minuto);
  }

  @override
  void dispose() {
    _nombre.dispose();
    _dosis.dispose();
    super.dispose();
  }

  Future<void> _elegirHora() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(
                primary: AppColors.secondary,
                onPrimary: AppColors.textPrimary,
              ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _hora = picked);
  }

  void _guardar() {
    if (_nombre.text.trim().isEmpty || _hora == null) return;
    final original = widget.med;
    Navigator.pop(
      context,
      ModeloMedicamento(
        id: original?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        notifId: original?.notifId ??
            (DateTime.now().millisecondsSinceEpoch + 500000) % 999999 + 1,
        nombre: _nombre.text.trim(),
        hora: _hora!.hour,
        minuto: _hora!.minute,
        dosis: _dosis.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.med != null;
    final listo = _nombre.text.trim().isNotEmpty && _hora != null;
    return Dialog(
      backgroundColor: AppColors.background,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(editando ? 'Editar medicamento' : 'Nuevo medicamento',
                style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            _CampoTexto(
              controller: _nombre,
              label: 'Nombre del medicamento',
              icono: Icons.medication,
              onChanged: (_) => setState(() {}),
              iconColor: AppColors.secondary,
            ),
            const SizedBox(height: 12),
            _BtnSelector(
              icono: Icons.alarm,
              texto: _hora == null
                  ? 'Hora del recordatorio diario'
                  : 'Todos los días a las ${_hhmm(_hora!.hour, _hora!.minute)} h',
              onTap: _elegirHora,
            ),
            const SizedBox(height: 12),
            _CampoTexto(
              controller: _dosis,
              label: 'Dosis o instrucciones (opcional)',
              icono: Icons.info_outline,
              iconColor: AppColors.secondary,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: listo ? _guardar : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  foregroundColor: AppColors.textPrimary,
                  disabledBackgroundColor: AppColors.surface,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(editando ? 'Guardar cambios' : 'Programar alarma',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Widgets auxiliares de formulario ---

class _CampoTexto extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icono;
  final Color iconColor;
  final int maxLines;
  final void Function(String)? onChanged;

  const _CampoTexto({
    required this.controller,
    required this.label,
    required this.icono,
    this.iconColor = AppColors.primary,
    this.maxLines = 1,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      onChanged: onChanged,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icono, color: iconColor),
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: iconColor, width: 1.5)),
      ),
    );
  }
}

class _BtnSelector extends StatelessWidget {
  final IconData icono;
  final String texto;
  final VoidCallback onTap;

  const _BtnSelector(
      {required this.icono, required this.texto, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Row(
            children: [
              Icon(icono, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  texto,
                  style: const TextStyle(
                      color: AppColors.textPrimary, fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// =============================================================================
// MEMORAMA DEL HOGAR
// =============================================================================

class _ItemMemorama {
  final String nombre;
  final String emoji;
  final Color color;

  const _ItemMemorama({
    required this.nombre,
    required this.emoji,
    required this.color,
  });
}

const List<_ItemMemorama> _itemsMemorama = [
  _ItemMemorama(nombre: 'Silla',    emoji: '🪑', color: Color(0xFFD4B8E0)),
  _ItemMemorama(nombre: 'Cama',     emoji: '🛏️', color: Color(0xFFF4C6A8)),
  _ItemMemorama(nombre: 'Lámpara',  emoji: '💡', color: Color(0xFFF8E3A3)),
  _ItemMemorama(nombre: 'Libro',    emoji: '📖', color: Color(0xFFADD8E6)),
  _ItemMemorama(nombre: 'Taza',     emoji: '☕', color: Color(0xFFF9B8A8)),
  _ItemMemorama(nombre: 'Teléfono', emoji: '📱', color: Color(0xFFB8D4B8)),
  _ItemMemorama(nombre: 'Reloj',    emoji: '⏰', color: Color(0xFFD4C4E8)),
  _ItemMemorama(nombre: 'Pelota',   emoji: '⚽', color: Color(0xFFB5D5C5)),
];

class _CartaMemorama {
  final int id;
  final _ItemMemorama item;
  bool volteada = false;
  bool emparejada = false;

  _CartaMemorama({required this.id, required this.item});
}

// -----------------------------------------------------------------------
class PantallaJuegoMemorama extends StatefulWidget {
  const PantallaJuegoMemorama({super.key});

  @override
  State<PantallaJuegoMemorama> createState() => _PantallaJuegoMemoramaState();
}

class _PantallaJuegoMemoramaState extends State<PantallaJuegoMemorama> {
  final FlutterTts _tts = FlutterTts();
  late List<_CartaMemorama> _cartas;
  int? _primeraSeleccion;
  bool _bloqueado = false;
  int _intentos = 0;
  int _paresEncontrados = 0;

  @override
  void initState() {
    super.initState();
    _tts.setLanguage('es-MX');
    _tts.setSpeechRate(0.45);
    _iniciarJuegoLocal();
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  void _iniciarJuegoLocal() {
    final items = List<_ItemMemorama>.from(_itemsMemorama)..addAll(_itemsMemorama);
    items.shuffle(Random());
    setState(() {
      _cartas = List.generate(items.length, (i) => _CartaMemorama(id: i, item: items[i]));
      _primeraSeleccion = null;
      _bloqueado = false;
      _intentos = 0;
      _paresEncontrados = 0;
    });
  }

  Future<void> _voltearCarta(int indice) async {
    if (_bloqueado) return;
    final carta = _cartas[indice];
    if (carta.volteada || carta.emparejada) return;

    setState(() => carta.volteada = true);
    await _tts.speak(carta.item.nombre);

    if (_primeraSeleccion == null) {
      _primeraSeleccion = indice;
      return;
    }

    final primera = _primeraSeleccion!;
    _primeraSeleccion = null;
    _bloqueado = true;
    _intentos++;

    if (_cartas[primera].item.nombre == carta.item.nombre) {
      setState(() {
        _cartas[primera].emparejada = true;
        carta.emparejada = true;
        _paresEncontrados++;
        _bloqueado = false;
      });
      if (_paresEncontrados == _itemsMemorama.length) {
        await Future.delayed(const Duration(milliseconds: 400));
        if (mounted) {
          final intentosFinal = _intentos;
          Navigator.pushReplacement(
            context,
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 500),
              pageBuilder: (_, _, _) => _PantallaGanaste(
                intentos: intentosFinal,
                onReintentar: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const PantallaJuegoMemorama()),
                ),
              ),
              transitionsBuilder: (_, animation, _, child) =>
                  FadeTransition(opacity: animation, child: child),
            ),
          );
        }
      }
    } else {
      await Future.delayed(const Duration(milliseconds: 900));
      if (mounted) {
        setState(() {
          _cartas[primera].volteada = false;
          carta.volteada = false;
          _bloqueado = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final progreso = _paresEncontrados / _itemsMemorama.length;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'Memorama del Hogar',
          style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Text(
                'Intentos: $_intentos',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$_paresEncontrados / ${_itemsMemorama.length} pares',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progreso,
                    minHeight: 8,
                    backgroundColor: AppColors.surface,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 0.78,
                ),
                itemCount: _cartas.length,
                itemBuilder: (context, i) => _CartaWidget(
                  carta: _cartas[i],
                  mostrarFrente: _cartas[i].volteada || _cartas[i].emparejada,
                  onTap: () => _voltearCarta(i),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------
class _CartaWidget extends StatefulWidget {
  final _CartaMemorama carta;
  final bool mostrarFrente;
  final VoidCallback onTap;

  const _CartaWidget({
    required this.carta,
    required this.mostrarFrente,
    required this.onTap,
  });

  @override
  State<_CartaWidget> createState() => _CartaWidgetState();
}

class _CartaWidgetState extends State<_CartaWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _angulo;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _angulo = Tween<double>(begin: 0, end: pi).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(_CartaWidget old) {
    super.didUpdateWidget(old);
    if (widget.mostrarFrente != old.mostrarFrente) {
      if (widget.mostrarFrente) {
        _ctrl.forward();
      } else {
        _ctrl.reverse();
      }
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _angulo,
        builder: (_, _) {
          final showFront = _angulo.value > pi / 2;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(_angulo.value),
            child: showFront
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(pi),
                    child: _CaraFrente(carta: widget.carta),
                  )
                : _CaraDorso(),
          );
        },
      ),
    );
  }
}

class _CaraDorso extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary, width: 2),
      ),
      child: const Center(
        child: Text('🌟', style: TextStyle(fontSize: 36)),
      ),
    );
  }
}

class _CaraFrente extends StatelessWidget {
  final _CartaMemorama carta;

  const _CaraFrente({required this.carta});

  @override
  Widget build(BuildContext context) {
    final color = carta.emparejada ? AppColors.success : carta.item.color;
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        border: carta.emparejada
            ? Border.all(color: AppColors.primary, width: 2.5)
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            carta.item.emoji,
            style: const TextStyle(fontSize: 38),
          ),
          const SizedBox(height: 4),
          Text(
            carta.item.nombre,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// JUEGO: SECUENCIA MÁGICA (memoria secuencial estilo Simón)
// =============================================================================

class PantallaJuegoSecuenciaMagica extends StatefulWidget {
  const PantallaJuegoSecuenciaMagica({super.key});

  @override
  State<PantallaJuegoSecuenciaMagica> createState() =>
      _PantallaJuegoSecuenciaMagicaState();
}

class _PantallaJuegoSecuenciaMagicaState
    extends State<PantallaJuegoSecuenciaMagica> {
  final FlutterTts _tts = FlutterTts();

  static const _nivelMaximo = 10;

  static const _colores = [
    Color(0xFFE53935),
    Color(0xFF1E88E5),
    Color(0xFF43A047),
    Color(0xFFFDD835),
  ];
  static const _nombres = ['Rojo', 'Azul', 'Verde', 'Amarillo'];
  static const _emojis = ['🔴', '🔵', '🟢', '🟡'];

  List<int> _secuencia = [];
  int _indiceJugador = 0;
  bool _mostrandoSecuencia = false;
  bool _juegoTerminado = false;
  int _iluminado = -1;
  int _nivel = 0;

  @override
  void initState() {
    super.initState();
    _tts.setLanguage('es-MX');
    _tts.setSpeechRate(0.55);
    _reiniciar();
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _reiniciar() async {
    setState(() {
      _secuencia = [];
      _indiceJugador = 0;
      _mostrandoSecuencia = false;
      _juegoTerminado = false;
      _iluminado = -1;
      _nivel = 0;
    });
    await Future.delayed(const Duration(milliseconds: 700));
    if (mounted) _siguienteRonda();
  }

  Future<void> _siguienteRonda() async {
    _secuencia.add(Random().nextInt(4));
    setState(() {
      _nivel = _secuencia.length;
      _indiceJugador = 0;
      _mostrandoSecuencia = true;
    });
    await _tts.speak('Observa');
    await Future.delayed(const Duration(milliseconds: 600));
    for (final idx in _secuencia) {
      setState(() => _iluminado = idx);
      await _tts.speak(_nombres[idx]);
      await Future.delayed(const Duration(milliseconds: 650));
      setState(() => _iluminado = -1);
      await Future.delayed(const Duration(milliseconds: 250));
    }
    if (mounted) {
      setState(() => _mostrandoSecuencia = false);
      await _tts.speak('Tu turno');
    }
  }

  Future<void> _presionar(int idx) async {
    if (_mostrandoSecuencia || _juegoTerminado) return;

    setState(() => _iluminado = idx);
    await _tts.speak(_nombres[idx]);
    await Future.delayed(const Duration(milliseconds: 380));
    setState(() => _iluminado = -1);

    if (idx != _secuencia[_indiceJugador]) {
      await _tts.speak('¡Ups! Inténtalo de nuevo');
      setState(() => _juegoTerminado = true);
      return;
    }

    _indiceJugador++;

    if (_indiceJugador == _secuencia.length) {
      if (_nivel >= _nivelMaximo) {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 500),
              pageBuilder: (_, _, _) => _PantallaGanaste(
                intentos: _nivel,
                onReintentar: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const PantallaJuegoSecuenciaMagica()),
                ),
              ),
              transitionsBuilder: (_, animation, _, child) =>
                  FadeTransition(opacity: animation, child: child),
            ),
          );
        }
      } else {
        await _tts.speak('¡Muy bien!');
        await Future.delayed(const Duration(milliseconds: 600));
        if (mounted) _siguienteRonda();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Secuencia Mágica',
            style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _reiniciar,
            tooltip: 'Reiniciar',
          ),
        ],
      ),
      body: _juegoTerminado ? _buildGameOver() : _buildJuego(),
    );
  }

  Widget _buildJuego() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          children: [
            // Barra de nivel
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Nivel $_nivel / $_nivelMaximo',
                  style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: _mostrandoSecuencia
                        ? const Color(0xFF7E57C2)
                        : AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _mostrandoSecuencia ? '¡Observa!' : '¡Tu turno!',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: _nivel / _nivelMaximo,
                minHeight: 7,
                backgroundColor: AppColors.surface,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),
            const SizedBox(height: 14),
            // Puntos de progreso de la secuencia actual
            SizedBox(
              height: 18,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_secuencia.length, (i) {
                  final c = _colores[_secuencia[i]];
                  final completado = i < _indiceJugador;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 14,
                    height: 14,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: completado ? c : c.withValues(alpha: 0.25),
                      shape: BoxShape.circle,
                      border: Border.all(color: c, width: 1.5),
                    ),
                  );
                }),
              ),
            ),
            const Spacer(),
            // Instrucción
            Text(
              _mostrandoSecuencia
                  ? 'Memoriza el orden de los colores'
                  : 'Toca los colores en el mismo orden',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 15,
                  height: 1.4),
            ),
            const SizedBox(height: 24),
            // Cuadrícula 2×2 de colores
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 2,
              mainAxisSpacing: 18,
              crossAxisSpacing: 18,
              children: List.generate(4, (i) {
                final encendido = _iluminado == i;
                return GestureDetector(
                  onTap: () => _presionar(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 130),
                    decoration: BoxDecoration(
                      color: encendido
                          ? _colores[i]
                          : _colores[i].withValues(alpha: 0.38),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: _colores[i], width: 3.5),
                      boxShadow: encendido
                          ? [
                              BoxShadow(
                                color: _colores[i].withValues(alpha: 0.65),
                                blurRadius: 24,
                                spreadRadius: 5,
                              )
                            ]
                          : [],
                    ),
                    child: Center(
                      child: Text(
                        _emojis[i],
                        style: TextStyle(
                            fontSize: encendido ? 58 : 48),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  Widget _buildGameOver() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('😅', style: TextStyle(fontSize: 72)),
            const SizedBox(height: 20),
            const Text(
              '¡Casi lo logras!',
              style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            Text(
              'Llegaste al nivel $_nivel de $_nivelMaximo',
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 18),
            ),
            const SizedBox(height: 10),
            const Text(
              'La práctica mejora la memoria.\n¡Tú puedes!',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: AppColors.textSecondary, fontSize: 15, height: 1.5),
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textPrimary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  elevation: 3,
                ),
                onPressed: _reiniciar,
                child: const Text(
                  'Intentar de nuevo',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// JUEGO: ATRAPA LAS BURBUJAS (causa-efecto, regulación sensorial)
// =============================================================================

class _DatoBurbuja {
  final int id;
  final double xFrac;
  final double size;
  final Color color;
  final int duracionMs;
  const _DatoBurbuja({
    required this.id,
    required this.xFrac,
    required this.size,
    required this.color,
    required this.duracionMs,
  });
}

class _DatoPop {
  final int id;
  final double x, y, size;
  final Color color;
  const _DatoPop({required this.id, required this.x, required this.y, required this.size, required this.color});
}

class PantallaAtrapaBurbujas extends StatefulWidget {
  const PantallaAtrapaBurbujas({super.key});

  @override
  State<PantallaAtrapaBurbujas> createState() => _PantallaAtrapaBurbujasState();
}

class _PantallaAtrapaBurbujasState extends State<PantallaAtrapaBurbujas>
    with TickerProviderStateMixin {
  final _rng = Random();
  final List<_DatoBurbuja> _burbujas = [];
  final List<_DatoPop> _pops = [];
  final List<AnimationController> _popCtrls = [];
  int _idCount = 0;
  int _reventadas = 0;
  bool _modoBurbujas = true;
  Timer? _spawnTimer;

  static void _reproducirSonido() {
    final p = AudioPlayer();
    p.play(AssetSource('Sonidos/Burbujas.mp3'));
    p.onPlayerComplete.first.then((_) => p.dispose());
  }


  static const _colores = [
    Color(0xFF80DEEA),
    Color(0xFFCE93D8),
    Color(0xFF80CBC4),
    Color(0xFFF48FB1),
    Color(0xFF90CAF9),
    Color(0xFFA5D6A7),
    Color(0xFFFFCC80),
  ];

  @override
  void initState() {
    super.initState();
    _spawnTimer = Timer.periodic(const Duration(milliseconds: 1400), (_) {
      if (mounted) _spawnBurbuja();
    });
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _spawnBurbuja();
    });
  }

  @override
  void dispose() {
    _spawnTimer?.cancel();
    for (final c in _popCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _spawnBurbuja() {
    final id = _idCount++;
    final size = 50.0 + _rng.nextDouble() * 52;
    final xFrac = 0.05 + _rng.nextDouble() * 0.82;
    final color = _colores[_rng.nextInt(_colores.length)];
    final duracion = 4200 + _rng.nextInt(2800);

    setState(() {
      _burbujas.add(_DatoBurbuja(id: id, xFrac: xFrac, size: size, color: color, duracionMs: duracion));
    });

    Future.delayed(Duration(milliseconds: duracion + 300), () {
      if (mounted) setState(() => _burbujas.removeWhere((b) => b.id == id));
    });
  }

  void _reventar(_DatoBurbuja burbuja, Offset centro) {
    setState(() {
      _burbujas.removeWhere((b) => b.id == burbuja.id);
      _reventadas++;
    });
    _spawnPop(centro, burbuja.size, burbuja.color);
    _reproducirSonido();
  }

  void _spawnPop(Offset pos, double size, Color color) {
    final id = _idCount++;
    final ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 480));
    _popCtrls.add(ctrl);

    setState(() {
      _pops.add(_DatoPop(id: id, x: pos.dx, y: pos.dy, size: size, color: color));
    });

    ctrl.forward().then((_) {
      if (mounted) {
        setState(() => _pops.removeWhere((p) => p.id == id));
        _popCtrls.remove(ctrl);
        ctrl.dispose();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D1B2A), Color(0xFF12263A), Color(0xFF0A1F33)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Top bar
              Positioned(
                top: 0, left: 0, right: 0,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Text(
                          _modoBurbujas ? 'Atrapa las Burbujas' : 'Atrapa las Estrellas',
                          style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      // Botón para cambiar modo
                      GestureDetector(
                        onTap: () => setState(() => _modoBurbujas = !_modoBurbujas),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _modoBurbujas ? '⭐ Estrellas' : '🫧 Burbujas',
                            style: const TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Contador
              Positioned(
                top: 54, left: 0, right: 0,
                child: Center(
                  child: Text(
                    '$_reventadas ${_modoBurbujas ? "burbujas" : "estrellas"} atrapadas',
                    style: const TextStyle(color: Colors.white38, fontSize: 13),
                  ),
                ),
              ),

              // Instrucción cuando no hay elementos
              if (_burbujas.isEmpty)
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_modoBurbujas ? '🫧' : '⭐', style: const TextStyle(fontSize: 52)),
                      const SizedBox(height: 14),
                      Text(
                        _modoBurbujas
                            ? 'Toca las burbujas\nantes de que escapen'
                            : 'Atrapa las estrellas\nantes de que vuelen',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white24, fontSize: 17, height: 1.6),
                      ),
                    ],
                  ),
                ),

              // Burbujas flotantes
              ..._burbujas.map((b) => _BurbujaFlotante(
                key: ValueKey(b.id),
                dato: b,
                screenSize: screen,
                esBurbuja: _modoBurbujas,
                onReventar: (pos) => _reventar(b, pos),
              )),

              // Efectos de explosión
              ..._pops.map((p) => _EfectoPop(
                key: ValueKey('pop_${p.id}'),
                x: p.x, y: p.y, size: p.size, color: p.color,
              )),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- Burbuja / Estrella flotante individual ----------

class _BurbujaFlotante extends StatefulWidget {
  final _DatoBurbuja dato;
  final Size screenSize;
  final bool esBurbuja;
  final void Function(Offset) onReventar;

  const _BurbujaFlotante({
    super.key,
    required this.dato,
    required this.screenSize,
    required this.esBurbuja,
    required this.onReventar,
  });

  @override
  State<_BurbujaFlotante> createState() => _BurbujaFlotanteState();
}

class _BurbujaFlotanteState extends State<_BurbujaFlotante>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _yAnim;
  late Animation<double> _xDrift;
  late Animation<double> _opacityAnim;
  late Animation<double> _scaleAnim;
  late double _driftFin;

  @override
  void initState() {
    super.initState();
    _driftFin = (Random().nextDouble() - 0.5) * 50;
    _ctrl = AnimationController(
        vsync: this, duration: Duration(milliseconds: widget.dato.duracionMs));

    _yAnim = Tween<double>(
      begin: widget.screenSize.height + 10,
      end: -widget.dato.size - 20,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));

    _xDrift = Tween<double>(begin: 0, end: _driftFin)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));

    _opacityAnim = TweenSequence([
      TweenSequenceItem(tween: Tween<double>(begin: 0, end: 1), weight: 8),
      TweenSequenceItem(tween: Tween<double>(begin: 1, end: 0.88), weight: 76),
      TweenSequenceItem(tween: Tween<double>(begin: 0.88, end: 0), weight: 16),
    ]).animate(_ctrl);

    _scaleAnim = TweenSequence([
      TweenSequenceItem(tween: Tween<double>(begin: 0.2, end: 1.0), weight: 12),
      TweenSequenceItem(tween: ConstantTween<double>(1.0), weight: 88),
    ]).animate(_ctrl);

    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseX = widget.dato.xFrac * widget.screenSize.width - widget.dato.size / 2;

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final left = baseX + _xDrift.value;
        final top = _yAnim.value;
        return Positioned(
          left: left,
          top: top,
          child: GestureDetector(
            onTapDown: (_) {
              widget.onReventar(Offset(
                left + widget.dato.size / 2,
                top + widget.dato.size / 2,
              ));
            },
            child: Opacity(
              opacity: _opacityAnim.value.clamp(0.0, 1.0),
              child: Transform.scale(
                scale: _scaleAnim.value,
                child: widget.esBurbuja
                    ? _BurbujaWidget(size: widget.dato.size, color: widget.dato.color)
                    : _EstrellaWidget(size: widget.dato.size, color: widget.dato.color),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BurbujaWidget extends StatelessWidget {
  final double size;
  final Color color;
  const _BurbujaWidget({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: [
            Colors.white.withValues(alpha: 0.45),
            color.withValues(alpha: 0.28),
            color.withValues(alpha: 0.08),
          ],
          stops: const [0.0, 0.55, 1.0],
        ),
        border: Border.all(color: color.withValues(alpha: 0.75), width: 1.6),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 14, spreadRadius: 2),
        ],
      ),
      child: Align(
        alignment: const Alignment(-0.45, -0.45),
        child: Container(
          width: size * 0.18,
          height: size * 0.18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.65),
          ),
        ),
      ),
    );
  }
}

class _EstrellaWidget extends StatelessWidget {
  final double size;
  final Color color;
  const _EstrellaWidget({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _EstrellaPainter(color: color)),
    );
  }
}

class _EstrellaPainter extends CustomPainter {
  final Color color;
  const _EstrellaPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width / 2 * 0.88;
    final innerR = outerR * 0.42;

    final glow = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    final fill = Paint()..color = color;
    final shine = Paint()..color = Colors.white.withValues(alpha: 0.72);

    final path = Path();
    for (int i = 0; i < 10; i++) {
      final r = i.isEven ? outerR : innerR;
      final angle = (i * pi / 5) - pi / 2;
      final x = center.dx + r * cos(angle);
      final y = center.dy + r * sin(angle);
      if (i == 0) { path.moveTo(x, y); } else { path.lineTo(x, y); }
    }
    path.close();

    canvas.drawPath(path, glow);
    canvas.drawPath(path, fill);
    canvas.drawCircle(
      Offset(center.dx - outerR * 0.28, center.dy - outerR * 0.28),
      outerR * 0.14,
      shine,
    );
  }

  @override
  bool shouldRepaint(_EstrellaPainter old) => false;
}

// ---------- Efecto de explosión al reventar ----------

class _EfectoPop extends StatefulWidget {
  final double x, y, size;
  final Color color;

  const _EfectoPop({super.key, required this.x, required this.y, required this.size, required this.color});

  @override
  State<_EfectoPop> createState() => _EfectoPopState();
}

class _EfectoPopState extends State<_EfectoPop> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 480));
    _scale = Tween<double>(begin: 0.6, end: 2.4)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _opacity = Tween<double>(begin: 1.0, end: 0.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final half = widget.size / 2;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) => Positioned(
        left: widget.x - half,
        top: widget.y - half,
        child: IgnorePointer(
          child: Opacity(
            opacity: _opacity.value,
            child: Transform.scale(
              scale: _scale.value,
              child: SizedBox(
                width: widget.size,
                height: widget.size,
                child: CustomPaint(
                  painter: _PopPainter(color: widget.color, progress: _ctrl.value),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PopPainter extends CustomPainter {
  final Color color;
  final double progress;
  const _PopPainter({required this.color, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;

    // Anillo principal
    canvas.drawCircle(
      center,
      r * 0.9,
      Paint()
        ..color = color.withValues(alpha: (1 - progress) * 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // Partículas radiales
    const numParticulas = 8;
    final particlePaint = Paint()..color = color.withValues(alpha: (1 - progress) * 0.9);
    for (int i = 0; i < numParticulas; i++) {
      final angle = (i * 2 * pi / numParticulas);
      final dist = r * 0.5 + r * progress * 0.8;
      final px = center.dx + dist * cos(angle);
      final py = center.dy + dist * sin(angle);
      canvas.drawCircle(Offset(px, py), 3.5 * (1 - progress), particlePaint);
    }
  }

  @override
  bool shouldRepaint(_PopPainter old) => old.progress != progress;
}

// =============================================================================
// ANIMACIÓN DE ESTRELLAS PARA PANTALLAS DE VICTORIA
// =============================================================================

class _DatoEstrella {
  final double x;
  final double size;
  final double delay;
  final Color color;
  const _DatoEstrella({required this.x, required this.size, required this.delay, required this.color});
}

class _EstrellasVictoria extends StatefulWidget {
  const _EstrellasVictoria();
  @override
  State<_EstrellasVictoria> createState() => _EstrellasVictoriaState();
}

class _EstrellasVictoriaState extends State<_EstrellasVictoria>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late List<_DatoEstrella> _estrellas;

  static const _colores = [
    Color(0xFFFFD54F),
    Color(0xFFA8C5B5),
    Color(0xFFC8B8DB),
    Color(0xFFF4B89A),
  ];

  @override
  void initState() {
    super.initState();
    final rng = Random();
    _estrellas = List.generate(8, (i) => _DatoEstrella(
      x: 0.06 + rng.nextDouble() * 0.88,
      size: 7 + rng.nextDouble() * 9,
      delay: rng.nextDouble(),
      color: _colores[rng.nextInt(_colores.length)],
    ));
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, _) => CustomPaint(
        painter: _EstrelasPainter(_estrellas, _ctrl.value),
        size: Size.infinite,
      ),
    );
  }
}

class _EstrelasPainter extends CustomPainter {
  final List<_DatoEstrella> estrellas;
  final double progress;

  const _EstrelasPainter(this.estrellas, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    for (final e in estrellas) {
      final phase = (progress + e.delay) % 1.0;
      final y = size.height * (1.0 - phase * 0.78);
      final x = size.width * e.x + sin(phase * pi * 2) * 10;
      final opacity = phase < 0.12
          ? phase / 0.12
          : phase > 0.72
              ? 1.0 - (phase - 0.72) / 0.28
              : 1.0;
      _dibujarEstrella(
        canvas,
        Offset(x, y),
        e.size,
        e.color.withValues(alpha: opacity * 0.78),
      );
    }
  }

  void _dibujarEstrella(Canvas canvas, Offset center, double radio, Color color) {
    final paint = Paint()..color = color..style = PaintingStyle.fill;
    final path = Path();
    final inner = radio * 0.42;
    for (int i = 0; i < 10; i++) {
      final r = i.isEven ? radio : inner;
      final angle = i * pi / 5 - pi / 2;
      final p = Offset(center.dx + r * cos(angle), center.dy + r * sin(angle));
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_EstrelasPainter old) => old.progress != progress;
}

// -----------------------------------------------------------------------
class _PantallaGanaste extends StatefulWidget {
  final int intentos;
  final VoidCallback onReintentar;

  const _PantallaGanaste({required this.intentos, required this.onReintentar});

  @override
  State<_PantallaGanaste> createState() => _PantallaGanasteState();
}

class _PantallaGanasteState extends State<_PantallaGanaste> {
  final FlutterTts _tts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _tts.setLanguage('es-MX');
    _tts.setSpeechRate(0.45);
    _tts.speak('Muy bien, encontraste todos los pares');
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const _EstrellasVictoria(),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 110,
                      height: 110,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.emoji_events_rounded,
                        color: AppColors.background,
                        size: 60,
                      ),
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      '¡Lo lograste!',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Encontraste todos los pares\nen ${widget.intentos} intentos',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 36),
                    ElevatedButton.icon(
                      onPressed: widget.onReintentar,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Jugar otra vez'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.textPrimary,
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Volver a los juegos',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// RELACIONA EL HOGAR
// =============================================================================

class _ParHogar {
  final String objeto;
  final String emojiObjeto;
  final String destino;
  final String emojiDestino;
  final Color color;

  const _ParHogar({
    required this.objeto,
    required this.emojiObjeto,
    required this.destino,
    required this.emojiDestino,
    required this.color,
  });
}

const List<_ParHogar> _paresHogar = [
  _ParHogar(
    objeto: 'Papel',
    emojiObjeto: '📄',
    destino: 'Bote de basura',
    emojiDestino: '🗑️',
    color: Color(0xFFC8E6C9),
  ),
  _ParHogar(
    objeto: 'Plato sucio',
    emojiObjeto: '🍽️',
    destino: 'Fregadero',
    emojiDestino: '💧',
    color: Color(0xFFB3E5FC),
  ),
  _ParHogar(
    objeto: 'Ropa sucia',
    emojiObjeto: '👕',
    destino: 'Lavadora',
    emojiDestino: '🌀',
    color: Color(0xFFE1BEE7),
  ),
  _ParHogar(
    objeto: 'Leche',
    emojiObjeto: '🥛',
    destino: 'Refrigerador',
    emojiDestino: '❄️',
    color: Color(0xFFFFF9C4),
  ),
  _ParHogar(
    objeto: 'Libro',
    emojiObjeto: '📖',
    destino: 'Librero',
    emojiDestino: '📚',
    color: Color(0xFFFFCCBC),
  ),
  _ParHogar(
    objeto: 'Zapatos',
    emojiObjeto: '👟',
    destino: 'Entrada de casa',
    emojiDestino: '🚪',
    color: Color(0xFFDCEDC8),
  ),
];

class PantallaJuegoRelacionaHogar extends StatefulWidget {
  const PantallaJuegoRelacionaHogar({super.key});

  @override
  State<PantallaJuegoRelacionaHogar> createState() =>
      _PantallaJuegoRelacionaHogarState();
}

class _PantallaJuegoRelacionaHogarState
    extends State<PantallaJuegoRelacionaHogar> {
  final FlutterTts _tts = FlutterTts();
  late List<_ParHogar> _pares;
  late List<_ParHogar> _opciones;
  int _indice = 0;
  int _aciertos = 0;
  bool _respondido = false;
  int? _seleccionada;
  bool _terminado = false;

  @override
  void initState() {
    super.initState();
    _tts.setLanguage('es-MX');
    _tts.setSpeechRate(0.45);
    _pares = List.from(_paresHogar)..shuffle(Random());
    _opciones = _generarOpciones(0);
    _hablarPregunta();
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  List<_ParHogar> _generarOpciones(int indice) {
    final correcto = _pares[indice];
    final distractores = List<_ParHogar>.from(_paresHogar)
      ..removeWhere((p) => p.destino == correcto.destino)
      ..shuffle(Random());
    return ([correcto, ...distractores.take(3)]..shuffle(Random()));
  }

  void _hablarPregunta() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _tts.speak('¿Dónde va ${_pares[_indice].objeto}?');
    });
  }

  Future<void> _seleccionar(int i) async {
    if (_respondido) return;
    final esCorrecta = _opciones[i].destino == _pares[_indice].destino;
    setState(() {
      _respondido = true;
      _seleccionada = i;
      if (esCorrecta) _aciertos++;
    });
    if (esCorrecta) {
      _tts.speak('¡Muy bien!');
    } else {
      _tts.speak('${_pares[_indice].objeto} va al ${_pares[_indice].destino}');
    }
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    if (_indice + 1 >= _pares.length) {
      setState(() => _terminado = true);
      _tts.speak('¡Terminaste!');
    } else {
      final next = _indice + 1;
      final opciones = _generarOpciones(next);
      setState(() {
        _indice = next;
        _respondido = false;
        _seleccionada = null;
        _opciones = opciones;
      });
      _hablarPregunta();
    }
  }

  void _reiniciar() {
    _pares = List.from(_paresHogar)..shuffle(Random());
    final opciones = _generarOpciones(0);
    setState(() {
      _indice = 0;
      _aciertos = 0;
      _respondido = false;
      _seleccionada = null;
      _terminado = false;
      _opciones = opciones;
    });
    _hablarPregunta();
  }

  @override
  Widget build(BuildContext context) {
    if (_terminado) return _buildGanaste();
    final par = _pares[_indice];
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'Relaciona el Hogar',
          style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_indice + 1} / ${_pares.length}',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (_indice + 1) / _pares.length,
                  minHeight: 6,
                  backgroundColor: AppColors.surface,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(
                  color: par.color,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Text(par.emojiObjeto,
                        style: const TextStyle(fontSize: 68)),
                    const SizedBox(height: 8),
                    Text(
                      par.objeto,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                '¿Dónde va?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.4,
                  ),
                  itemCount: _opciones.length,
                  itemBuilder: (_, i) {
                    final esCorrecta = _opciones[i].destino == par.destino;
                    Color bg = AppColors.surface;
                    Color border = Colors.transparent;
                    if (_respondido) {
                      if (_seleccionada == i) {
                        bg = esCorrecta
                            ? const Color(0xFFA5D6A7)
                            : const Color(0xFFEF9A9A);
                        border = esCorrecta
                            ? const Color(0xFF43A047)
                            : const Color(0xFFE53935);
                      } else if (esCorrecta) {
                        bg = const Color(0xFFA5D6A7);
                        border = const Color(0xFF43A047);
                      }
                    }
                    return GestureDetector(
                      onTap: () => _seleccionar(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: border, width: 2.5),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(_opciones[i].emojiDestino,
                                style: const TextStyle(fontSize: 40)),
                            const SizedBox(height: 6),
                            Text(
                              _opciones[i].destino,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGanaste() {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const _EstrellasVictoria(),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 110,
                      height: 110,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.emoji_events_rounded,
                          color: AppColors.background, size: 60),
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      '¡Muy bien!',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Pusiste $_aciertos de ${_pares.length}\nobjetos en su lugar',
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 36),
                    ElevatedButton.icon(
                      onPressed: _reiniciar,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Jugar otra vez'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.textPrimary,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 28, vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Volver a los juegos',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


// =============================================================================
// JUEGO: EL ESPEJO DE LAS EMOCIONES
// =============================================================================

class _EmocionData {
  final String nombre;
  final String emoji;
  final double alegria;
  final double sorpresa;
  final double enojo;
  final Color colorCara;

  const _EmocionData({
    required this.nombre,
    required this.emoji,
    required this.alegria,
    required this.sorpresa,
    required this.enojo,
    required this.colorCara,
  });
}

const _listaEmociones = [
  _EmocionData(nombre: 'Alegría',  emoji: '😄', alegria:  1.0, sorpresa: 0.0, enojo: 0.0, colorCara: Color(0xFFFFD54F)),
  _EmocionData(nombre: 'Tristeza', emoji: '😢', alegria: -1.0, sorpresa: 0.0, enojo: 0.0, colorCara: Color(0xFF90CAF9)),
  _EmocionData(nombre: 'Enojo',    emoji: '😠', alegria: -0.6, sorpresa: 0.0, enojo: 1.0, colorCara: Color(0xFFEF9A9A)),
  _EmocionData(nombre: 'Sorpresa', emoji: '😮', alegria:  0.2, sorpresa: 1.0, enojo: 0.0, colorCara: Color(0xFFFFF59D)),
  _EmocionData(nombre: 'Miedo',    emoji: '😨', alegria: -0.8, sorpresa: 0.6, enojo: 0.0, colorCara: Color(0xFFCFD8DC)),
  _EmocionData(nombre: 'Calma',    emoji: '😌', alegria:  0.4, sorpresa: 0.0, enojo: 0.0, colorCara: Color(0xFFA5D6A7)),
];

// ── Pantalla principal ────────────────────────────────────────────────────────

class PantallaEspejoEmociones extends StatefulWidget {
  const PantallaEspejoEmociones({super.key});
  @override
  State<PantallaEspejoEmociones> createState() => _PantallaEspejoEmocionesState();
}

class _PantallaEspejoEmocionesState extends State<PantallaEspejoEmociones> {
  bool _modoSlider = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Espejo de Emociones',
            style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        actions: [
          GestureDetector(
            onTap: () => setState(() => _modoSlider = !_modoSlider),
            child: Container(
              margin: const EdgeInsets.only(right: 14),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _modoSlider
                    ? AppColors.secondary.withValues(alpha: 0.85)
                    : AppColors.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _modoSlider ? '🎯 Adivinar' : '🎚️ Explorar',
                style: TextStyle(
                  color: _modoSlider ? Colors.white : AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 380),
        child: _modoSlider
            ? const _ModoSlider(key: ValueKey('slider'))
            : const _ModoIdentificacion(key: ValueKey('ident')),
      ),
    );
  }
}

// ── Modo 1: Identificación ───────────────────────────────────────────────────

class _ModoIdentificacion extends StatefulWidget {
  const _ModoIdentificacion({super.key});
  @override
  State<_ModoIdentificacion> createState() => _ModoIdentificacionState();
}

class _ModoIdentificacionState extends State<_ModoIdentificacion>
    with SingleTickerProviderStateMixin {
  final FlutterTts _tts = FlutterTts();
  final _rng = Random();

  late List<_EmocionData> _rondas;
  late List<_EmocionData> _opciones;
  int _rondaActual = 0;
  int _aciertos = 0;
  String? _respuesta;
  bool _correcta = false;
  bool _completo = false;

  late AnimationController _feedbackCtrl;
  late Animation<double> _feedbackScale;

  @override
  void initState() {
    super.initState();
    _tts.setLanguage('es-MX');
    _tts.setSpeechRate(0.5);
    _feedbackCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 350));
    _feedbackScale = Tween<double>(begin: 1.0, end: 1.12)
        .animate(CurvedAnimation(parent: _feedbackCtrl, curve: Curves.elasticOut));
    _prepararRondas();
  }

  @override
  void dispose() {
    _tts.stop();
    _feedbackCtrl.dispose();
    super.dispose();
  }

  void _prepararRondas() {
    _rondas = List.from(_listaEmociones)..shuffle(_rng);
    _rondaActual = 0;
    _aciertos = 0;
    _completo = false;
    _prepararOpciones();
  }

  void _prepararOpciones() {
    final correcta = _rondas[_rondaActual];
    final otras = List<_EmocionData>.from(_listaEmociones)
      ..removeWhere((e) => e.nombre == correcta.nombre)
      ..shuffle(_rng);
    _opciones = [correcta, otras[0], otras[1]]..shuffle(_rng);
    _respuesta = null;
  }

  Future<void> _responder(String nombre) async {
    if (_respuesta != null) return;
    final nombreCorrecto = _rondas[_rondaActual].nombre;
    final esCorrecta = nombre == nombreCorrecto;

    setState(() {
      _respuesta = nombre;
      _correcta = esCorrecta;
      if (esCorrecta) _aciertos++;
    });

    if (esCorrecta) {
      _feedbackCtrl.forward().then((_) => _feedbackCtrl.reverse());
      await _tts.speak('Muy bien, es $nombreCorrecto');
    } else {
      await _tts.speak('Era $nombreCorrecto');
    }

    await Future.delayed(const Duration(milliseconds: 1700));
    if (!mounted) return;

    if (_rondaActual < _rondas.length - 1) {
      setState(() {
        _rondaActual++;
        _prepararOpciones();
      });
    } else {
      setState(() => _completo = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_completo) { return _buildCompletado(); }

    final emocion = _rondas[_rondaActual];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Row(
              children: [
                Text('${_rondaActual + 1} / ${_rondas.length}',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(width: 10),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _rondaActual / _rondas.length,
                      minHeight: 6,
                      backgroundColor: AppColors.surface,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text('$_aciertos ✓',
                    style: const TextStyle(
                        color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 20),
            const Text('¿Qué siente este personaje?',
                style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 20),

            ScaleTransition(
              scale: _feedbackScale,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                child: SizedBox(
                  key: ValueKey(_rondaActual),
                  width: 190,
                  height: 190,
                  child: CustomPaint(
                    painter: _RostroPainter(
                      alegria: emocion.alegria,
                      sorpresa: emocion.sorpresa,
                      enojo: emocion.enojo,
                      colorCara: emocion.colorCara,
                      feedbackCorrecto: _respuesta != null && _correcta,
                      feedbackIncorrecto: _respuesta != null && !_correcta,
                    ),
                  ),
                ),
              ),
            ),

            const Spacer(),

            ...List.generate(3, (i) {
              final opcion = _opciones[i];
              final seleccionada = _respuesta == opcion.nombre;
              final esCorrecta = opcion.nombre == _rondas[_rondaActual].nombre;
              Color bgColor = AppColors.surface;
              Color borderColor = AppColors.surface;

              if (_respuesta != null) {
                if (esCorrecta) {
                  bgColor = AppColors.primary.withValues(alpha: 0.22);
                  borderColor = AppColors.primary;
                } else if (seleccionada) {
                  bgColor = Colors.redAccent.withValues(alpha: 0.12);
                  borderColor = Colors.redAccent;
                }
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GestureDetector(
                  onTap: () => _responder(opcion.nombre),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderColor, width: 2.5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(opcion.emoji, style: const TextStyle(fontSize: 30)),
                        const SizedBox(width: 14),
                        Text(opcion.nombre,
                            style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 20,
                                fontWeight: FontWeight.w600)),
                        if (_respuesta != null && esCorrecta) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.check_circle_rounded,
                              color: AppColors.primary, size: 22),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletado() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 72)),
            const SizedBox(height: 16),
            const Text('¡Lo lograste!',
                style: TextStyle(
                    color: AppColors.textPrimary, fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text('$_aciertos de ${_rondas.length} correctas',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 18)),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () => setState(_prepararRondas),
                child: const Text('Jugar de nuevo',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Modo 2: Slider ────────────────────────────────────────────────────────────

class _ModoSlider extends StatefulWidget {
  const _ModoSlider({super.key});
  @override
  State<_ModoSlider> createState() => _ModoSliderState();
}

class _ModoSliderState extends State<_ModoSlider> {
  double _valor = 0.5;

  String get _etiqueta {
    if (_valor < 0.18) { return 'Muy triste'; }
    if (_valor < 0.35) { return 'Triste'; }
    if (_valor < 0.48) { return 'Un poco triste'; }
    if (_valor < 0.54) { return 'Tranquilo'; }
    if (_valor < 0.68) { return 'Un poco feliz'; }
    if (_valor < 0.84) { return 'Feliz'; }
    return '¡Muy feliz!';
  }

  Color get _colorCara {
    if (_valor <= 0.5) {
      return Color.lerp(const Color(0xFF90CAF9), const Color(0xFFFFCC80), _valor * 2)!;
    } else {
      return Color.lerp(const Color(0xFFFFCC80), const Color(0xFFFFD54F), (_valor - 0.5) * 2)!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final alegria = (_valor - 0.5) * 2;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 24),
            const Text(
              'Mueve la barra y observa\ncómo cambia el personaje',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 15, height: 1.5),
            ),
            const Spacer(),

            SizedBox(
              width: 220,
              height: 220,
              child: CustomPaint(
                painter: _RostroPainter(
                  alegria: alegria,
                  sorpresa: 0,
                  enojo: 0,
                  colorCara: _colorCara,
                  feedbackCorrecto: false,
                  feedbackIncorrecto: false,
                ),
              ),
            ),

            const SizedBox(height: 22),

            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
              child: Text(
                _etiqueta,
                key: ValueKey(_etiqueta),
                style: const TextStyle(
                    color: AppColors.textPrimary, fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),

            const Spacer(),

            Row(
              children: [
                const Text('😢', style: TextStyle(fontSize: 30)),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: AppColors.primary,
                      inactiveTrackColor: AppColors.surface,
                      thumbColor: AppColors.primary,
                      overlayColor: AppColors.primary.withValues(alpha: 0.18),
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 14),
                      trackHeight: 8,
                    ),
                    child: Slider(
                      value: _valor,
                      onChanged: (v) => setState(() => _valor = v),
                    ),
                  ),
                ),
                const Text('😄', style: TextStyle(fontSize: 30)),
              ],
            ),

            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }
}

// ── CustomPainter del rostro ──────────────────────────────────────────────────

class _RostroPainter extends CustomPainter {
  final double alegria;
  final double sorpresa;
  final double enojo;
  final Color colorCara;
  final bool feedbackCorrecto;
  final bool feedbackIncorrecto;

  const _RostroPainter({
    required this.alegria,
    required this.sorpresa,
    required this.enojo,
    required this.colorCara,
    required this.feedbackCorrecto,
    required this.feedbackIncorrecto,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2 * 0.84;

    // Sombra
    canvas.drawCircle(Offset(cx + 3, cy + 5), r,
        Paint()..color = Colors.black.withValues(alpha: 0.12));

    // Orejas de gato
    _oreja(canvas, cx - r * 0.46, cy - r * 0.76, colorCara);
    _oreja(canvas, cx + r * 0.46, cy - r * 0.76, colorCara);

    // Cara
    canvas.drawCircle(Offset(cx, cy), r, Paint()..color = colorCara);
    canvas.drawCircle(Offset(cx, cy), r,
        Paint()
          ..color = Colors.brown.withValues(alpha: 0.28)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3);

    // Mejillas
    if (alegria > 0.15) {
      final a = ((alegria - 0.15) / 0.85).clamp(0.0, 1.0) * 0.32;
      final eyeY = cy - r * 0.10;
      final cheek = Paint()..color = Colors.pinkAccent.withValues(alpha: a);
      canvas.drawCircle(Offset(cx - r * 0.54, eyeY + r * 0.24), r * 0.2, cheek);
      canvas.drawCircle(Offset(cx + r * 0.54, eyeY + r * 0.24), r * 0.2, cheek);
    }

    // Ojos
    final eyeY = cy - r * 0.10;
    final eyeXL = cx - r * 0.32;
    final eyeXR = cx + r * 0.32;
    final eyeR = r * 0.115 + sorpresa * r * 0.075;

    if (sorpresa > 0.3) {
      canvas.drawCircle(Offset(eyeXL, eyeY), eyeR * 1.45, Paint()..color = Colors.white);
      canvas.drawCircle(Offset(eyeXR, eyeY), eyeR * 1.45, Paint()..color = Colors.white);
    }

    canvas.drawCircle(Offset(eyeXL, eyeY), eyeR, Paint()..color = const Color(0xFF3E2723));
    canvas.drawCircle(Offset(eyeXR, eyeY), eyeR, Paint()..color = const Color(0xFF3E2723));
    canvas.drawCircle(Offset(eyeXL - eyeR * 0.32, eyeY - eyeR * 0.32), eyeR * 0.28, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(eyeXR - eyeR * 0.32, eyeY - eyeR * 0.32), eyeR * 0.28, Paint()..color = Colors.white);

    // Cejas
    _cejas(canvas, r, eyeY, eyeXL, eyeXR);

    // Boca
    _boca(canvas, cx, cy, r);

    // Lágrimas
    if (alegria < -0.5) {
      final tf = ((-alegria - 0.5) * 2).clamp(0.0, 1.0);
      _lagrima(canvas, Offset(eyeXL + eyeR * 0.3, eyeY + eyeR * 1.1), r * 0.07, tf);
      _lagrima(canvas, Offset(eyeXR + eyeR * 0.3, eyeY + eyeR * 1.1), r * 0.07, tf);
    }

    // Feedback overlay
    if (feedbackCorrecto) {
      canvas.drawCircle(Offset(cx, cy), r, Paint()..color = Colors.green.withValues(alpha: 0.18));
    } else if (feedbackIncorrecto) {
      canvas.drawCircle(Offset(cx, cy), r, Paint()..color = Colors.red.withValues(alpha: 0.12));
    }
  }

  void _oreja(Canvas canvas, double tx, double ty, Color color) {
    const w = 16.0;
    const h = 22.0;
    final path = Path()
      ..moveTo(tx - w, ty + h)
      ..lineTo(tx, ty - h * 0.6)
      ..lineTo(tx + w, ty + h)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(path, Paint()
        ..color = Colors.brown.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2);
    final inner = Path()
      ..moveTo(tx - w * 0.5, ty + h * 0.5)
      ..lineTo(tx, ty - h * 0.1)
      ..lineTo(tx + w * 0.5, ty + h * 0.5)
      ..close();
    canvas.drawPath(inner, Paint()..color = Colors.pinkAccent.withValues(alpha: 0.45));
  }

  void _cejas(Canvas canvas, double r, double eyeY, double eyeXL, double eyeXR) {
    final browY = eyeY - r * 0.24;
    final bw = r * 0.21;
    final browPaint = Paint()
      ..color = const Color(0xFF5D4037)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final innerDrop = enojo * r * 0.14;
    final lift = sorpresa * r * 0.12;

    canvas.drawLine(
      Offset(eyeXL - bw, browY - lift),
      Offset(eyeXL + bw, browY + innerDrop - lift),
      browPaint,
    );
    canvas.drawLine(
      Offset(eyeXR - bw, browY + innerDrop - lift),
      Offset(eyeXR + bw, browY - lift),
      browPaint,
    );
  }

  void _boca(Canvas canvas, double cx, double cy, double r) {
    final my = cy + r * 0.34;
    final mw = r * 0.52;
    final mouthPaint = Paint()
      ..color = const Color(0xFF5D4037)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    if (sorpresa > 0.5) {
      final ov = r * 0.14 + sorpresa * r * 0.12;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, my), width: mw * 0.65, height: ov),
        Paint()..color = const Color(0xFF5D4037),
      );
    } else {
      final curve = alegria * r * 0.3;
      final path = Path()
        ..moveTo(cx - mw / 2, my)
        ..quadraticBezierTo(cx, my + curve, cx + mw / 2, my);
      canvas.drawPath(path, mouthPaint);

      if (alegria > 0.65) {
        final da = ((alegria - 0.65) / 0.35).clamp(0.0, 1.0);
        final dp = Paint()
          ..color = const Color(0xFF5D4037).withValues(alpha: da * 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(cx - mw / 2, my),
            Offset(cx - mw / 2 - r * 0.06, my - r * 0.07 * da), dp);
        canvas.drawLine(Offset(cx + mw / 2, my),
            Offset(cx + mw / 2 + r * 0.06, my - r * 0.07 * da), dp);
      }
    }
  }

  void _lagrima(Canvas canvas, Offset pos, double r, double alpha) {
    final path = Path()
      ..moveTo(pos.dx, pos.dy)
      ..cubicTo(pos.dx - r * 2.2, pos.dy + r * 4, pos.dx - r * 2.2,
          pos.dy + r * 8, pos.dx, pos.dy + r * 10)
      ..cubicTo(pos.dx + r * 2.2, pos.dy + r * 8, pos.dx + r * 2.2,
          pos.dy + r * 4, pos.dx, pos.dy);
    canvas.drawPath(path, Paint()..color = const Color(0xFF64B5F6).withValues(alpha: alpha * 0.85));
  }

  @override
  bool shouldRepaint(_RostroPainter old) =>
      old.alegria != alegria ||
      old.sorpresa != sorpresa ||
      old.enojo != enojo ||
      old.colorCara != colorCara ||
      old.feedbackCorrecto != feedbackCorrecto ||
      old.feedbackIncorrecto != feedbackIncorrecto;
}


// ─── ORDENA EL CAOS ───────────────────────────────────────────────────────────

enum _ModoOrden { colores, formas, contexto }

class _ItemOrden {
  final String id;
  final String etiqueta;
  final String categoriaId;
  final IconData icono;
  final Color color;
  const _ItemOrden({
    required this.id,
    required this.etiqueta,
    required this.categoriaId,
    required this.icono,
    required this.color,
  });
}

class _CategoriaOrden {
  final String id;
  final String nombre;
  final Color color;
  const _CategoriaOrden({required this.id, required this.nombre, required this.color});
}

const _datosColores = <_ModoOrden, List<_ItemOrden>>{
  _ModoOrden.colores: [
    _ItemOrden(id: 'r1', etiqueta: 'Rojo', categoriaId: 'rojo', icono: Icons.circle, color: Color(0xFFEF5350)),
    _ItemOrden(id: 'r2', etiqueta: 'Rojo', categoriaId: 'rojo', icono: Icons.favorite, color: Color(0xFFE53935)),
    _ItemOrden(id: 'r3', etiqueta: 'Rojo', categoriaId: 'rojo', icono: Icons.square_rounded, color: Color(0xFFC62828)),
    _ItemOrden(id: 'a1', etiqueta: 'Azul', categoriaId: 'azul', icono: Icons.circle, color: Color(0xFF42A5F5)),
    _ItemOrden(id: 'a2', etiqueta: 'Azul', categoriaId: 'azul', icono: Icons.star, color: Color(0xFF1E88E5)),
    _ItemOrden(id: 'a3', etiqueta: 'Azul', categoriaId: 'azul', icono: Icons.square_rounded, color: Color(0xFF1565C0)),
  ],
  _ModoOrden.formas: [
    _ItemOrden(id: 'c1', etiqueta: 'Pelota', categoriaId: 'redondas', icono: Icons.sports_soccer_rounded, color: Color(0xFFA5D6A7)),
    _ItemOrden(id: 'c2', etiqueta: 'Luna', categoriaId: 'redondas', icono: Icons.nightlight_round, color: Color(0xFFFFF59D)),
    _ItemOrden(id: 'c3', etiqueta: 'Sol', categoriaId: 'redondas', icono: Icons.wb_sunny_rounded, color: Color(0xFFFFCC80)),
    _ItemOrden(id: 'e1', etiqueta: 'Casa', categoriaId: 'esquinas', icono: Icons.home_rounded, color: Color(0xFFCE93D8)),
    _ItemOrden(id: 'e2', etiqueta: 'Libro', categoriaId: 'esquinas', icono: Icons.menu_book_rounded, color: Color(0xFF80CBC4)),
    _ItemOrden(id: 'e3', etiqueta: 'Pantalla', categoriaId: 'esquinas', icono: Icons.tv_rounded, color: Color(0xFFF48FB1)),
  ],
  _ModoOrden.contexto: [
    _ItemOrden(id: 'j1', etiqueta: 'Tren', categoriaId: 'juguetes', icono: Icons.train_rounded, color: Color(0xFF80DEEA)),
    _ItemOrden(id: 'j2', etiqueta: 'Oso', categoriaId: 'juguetes', icono: Icons.toys_rounded, color: Color(0xFFFFCC80)),
    _ItemOrden(id: 'j3', etiqueta: 'Pelota', categoriaId: 'juguetes', icono: Icons.sports_basketball_rounded, color: Color(0xFFA5D6A7)),
    _ItemOrden(id: 'f1', etiqueta: 'Manzana', categoriaId: 'comida', icono: Icons.apple_rounded, color: Color(0xFFEF9A9A)),
    _ItemOrden(id: 'f2', etiqueta: 'Helado', categoriaId: 'comida', icono: Icons.icecream_rounded, color: Color(0xFFF8BBD0)),
    _ItemOrden(id: 'f3', etiqueta: 'Pizza', categoriaId: 'comida', icono: Icons.local_pizza_rounded, color: Color(0xFFFFD54F)),
  ],
};

const _categoriasPorModo = <_ModoOrden, List<_CategoriaOrden>>{
  _ModoOrden.colores: [
    _CategoriaOrden(id: 'rojo', nombre: 'Rojos', color: Color(0xFFEF5350)),
    _CategoriaOrden(id: 'azul', nombre: 'Azules', color: Color(0xFF42A5F5)),
  ],
  _ModoOrden.formas: [
    _CategoriaOrden(id: 'redondas', nombre: 'Redondas', color: Color(0xFFA5D6A7)),
    _CategoriaOrden(id: 'esquinas', nombre: 'Con esquinas', color: Color(0xFFCE93D8)),
  ],
  _ModoOrden.contexto: [
    _CategoriaOrden(id: 'juguetes', nombre: 'Juguetes', color: Color(0xFF80DEEA)),
    _CategoriaOrden(id: 'comida', nombre: 'Comida', color: Color(0xFFFFD54F)),
  ],
};

const _nombresModo = {
  _ModoOrden.colores: 'Colores',
  _ModoOrden.formas: 'Formas',
  _ModoOrden.contexto: 'Contexto',
};

class PantallaJuegoOrdenaCaos extends StatefulWidget {
  const PantallaJuegoOrdenaCaos({super.key});

  @override
  State<PantallaJuegoOrdenaCaos> createState() => _PantallaJuegoOrdenaCaosState();
}

class _PantallaJuegoOrdenaCaosState extends State<PantallaJuegoOrdenaCaos>
    with SingleTickerProviderStateMixin {
  final _tts = FlutterTts();
  _ModoOrden _modo = _ModoOrden.colores;

  // Items que quedan por ordenar (pendientes)
  late List<_ItemOrden> _pendientes;
  // Items ya colocados por categoría: categoriaId → lista
  final Map<String, List<_ItemOrden>> _colocados = {};
  // Hint item (mal colocado, muestra destello)
  String? _hintId;
  // Aciertos totales en la sesión
  int _aciertos = 0;
  bool _completado = false;

  late AnimationController _celebCtrl;
  late Animation<double> _celebAnim;

  @override
  void initState() {
    super.initState();
    _tts.setLanguage('es-MX');
    _tts.setSpeechRate(0.45);
    _celebCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _celebAnim = CurvedAnimation(parent: _celebCtrl, curve: Curves.elasticOut);
    _cargarModo(_modo);
  }

  @override
  void dispose() {
    _tts.stop();
    _celebCtrl.dispose();
    super.dispose();
  }

  void _cargarModo(_ModoOrden modo) {
    final items = List<_ItemOrden>.from(_datosColores[modo]!);
    items.shuffle();
    final cats = _categoriasPorModo[modo]!;
    setState(() {
      _modo = modo;
      _pendientes = items;
      _colocados.clear();
      for (final c in cats) {
        _colocados[c.id] = [];
      }
      _completado = false;
      _hintId = null;
    });
    _celebCtrl.reset();
  }

  void _onDrop(_CategoriaOrden cat, _ItemOrden item) {
    if (item.categoriaId == cat.id) {
      setState(() {
        _pendientes.removeWhere((i) => i.id == item.id);
        _colocados[cat.id]!.add(item);
        _aciertos++;
        _hintId = null;
      });
      _tts.speak('¡Muy bien!');
      if (_pendientes.isEmpty) {
        setState(() => _completado = true);
        _celebCtrl.forward(from: 0);
        _tts.speak('¡Completaste el reto!');
      }
    }
  }

  void _mostrarHint(String itemId) {
    setState(() => _hintId = itemId);
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _hintId = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cats = _categoriasPorModo[_modo]!;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A2E),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white70),
        title: const Text(
          'Ordena el Caos',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Text(
                '✓ $_aciertos',
                style: const TextStyle(color: Color(0xFFA5D6A7), fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Mode selector
          _SelectorModo(modoActual: _modo, onCambio: _cargarModo),
          const SizedBox(height: 8),

          // Pending items area
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              _pendientes.isEmpty ? '¡Todo ordenado!' : 'Arrastra cada figura a su lugar',
              style: TextStyle(
                color: _pendientes.isEmpty ? const Color(0xFFA5D6A7) : Colors.white70,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 8),

          SizedBox(
            height: 100,
            child: _pendientes.isEmpty
                ? const SizedBox.shrink()
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _pendientes.length,
                    itemBuilder: (context, i) {
                      final item = _pendientes[i];
                      final esHint = _hintId == item.id;
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Draggable<_ItemOrden>(
                          data: item,
                          feedback: Material(
                            color: Colors.transparent,
                            child: _FichaItem(item: item, size: 72, resaltado: true),
                          ),
                          childWhenDragging: _FichaItem(item: item, size: 72, opaco: true),
                          onDragEnd: (details) {
                            if (!details.wasAccepted) _mostrarHint(item.id);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: esHint
                                  ? [BoxShadow(color: Colors.red.withValues(alpha: 0.8), blurRadius: 12, spreadRadius: 2)]
                                  : [],
                            ),
                            child: _FichaItem(item: item, size: 72),
                          ),
                        ),
                      );
                    },
                  ),
          ),

          const SizedBox(height: 12),
          const Divider(color: Colors.white12, height: 1),
          const SizedBox(height: 12),

          // Drop targets
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: cats.map((cat) {
                  final items = _colocados[cat.id]!;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: DragTarget<_ItemOrden>(
                        onWillAcceptWithDetails: (d) => d.data.categoriaId == cat.id,
                        onAcceptWithDetails: (d) => _onDrop(cat, d.data),
                        builder: (context, candidatos, rechazados) {
                          final activo = candidatos.isNotEmpty;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: activo
                                  ? cat.color.withValues(alpha: 0.25)
                                  : const Color(0xFF16213E),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: activo ? cat.color : cat.color.withValues(alpha: 0.4),
                                width: activo ? 2.5 : 1.5,
                              ),
                            ),
                            child: Column(
                              children: [
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: cat.color.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    cat.nombre,
                                    style: TextStyle(
                                      color: cat.color,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Expanded(
                                  child: items.isEmpty
                                      ? Center(
                                          child: Icon(
                                            Icons.add_circle_outline,
                                            color: cat.color.withValues(alpha: 0.3),
                                            size: 40,
                                          ),
                                        )
                                      : GridView.count(
                                          crossAxisCount: 2,
                                          padding: const EdgeInsets.all(8),
                                          mainAxisSpacing: 6,
                                          crossAxisSpacing: 6,
                                          children: items
                                              .map((it) => _FichaItem(item: it, size: 52, colocado: true))
                                              .toList(),
                                        ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Completed banner
          if (_completado)
            ScaleTransition(
              scale: _celebAnim,
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                decoration: BoxDecoration(
                  color: const Color(0xFFA5D6A7).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFA5D6A7), width: 2),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.celebration_rounded, color: Color(0xFFA5D6A7), size: 28),
                    const SizedBox(width: 10),
                    const Text(
                      '¡Reto completado!',
                      style: TextStyle(
                        color: Color(0xFFA5D6A7),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 16),
                    TextButton(
                      onPressed: () => _cargarModo(_modo),
                      child: const Text('Jugar de nuevo', style: TextStyle(color: Colors.white70)),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _SelectorModo extends StatelessWidget {
  final _ModoOrden modoActual;
  final void Function(_ModoOrden) onCambio;
  const _SelectorModo({required this.modoActual, required this.onCambio});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: _ModoOrden.values.map((m) {
          final seleccionado = m == modoActual;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: GestureDetector(
                onTap: () => onCambio(m),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: seleccionado ? const Color(0xFFA5D6A7).withValues(alpha: 0.2) : const Color(0xFF16213E),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: seleccionado ? const Color(0xFFA5D6A7) : Colors.white24,
                      width: seleccionado ? 2 : 1,
                    ),
                  ),
                  child: Text(
                    _nombresModo[m]!,
                    style: TextStyle(
                      color: seleccionado ? const Color(0xFFA5D6A7) : Colors.white54,
                      fontWeight: seleccionado ? FontWeight.bold : FontWeight.normal,
                      fontSize: 13,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _FichaItem extends StatelessWidget {
  final _ItemOrden item;
  final double size;
  final bool opaco;
  final bool resaltado;
  final bool colocado;
  const _FichaItem({
    required this.item,
    required this.size,
    this.opaco = false,
    this.resaltado = false,
    this.colocado = false,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opaco ? 0.35 : 1.0,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: item.color.withValues(alpha: colocado ? 0.18 : 0.22),
          borderRadius: BorderRadius.circular(size * 0.28),
          border: Border.all(
            color: resaltado ? Colors.white : item.color.withValues(alpha: 0.7),
            width: resaltado ? 2.5 : 1.5,
          ),
          boxShadow: resaltado
              ? [BoxShadow(color: item.color.withValues(alpha: 0.5), blurRadius: 10, spreadRadius: 1)]
              : [],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(item.icono, color: item.color, size: size * 0.42),
            if (size > 56)
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(
                  item.etiqueta,
                  style: TextStyle(
                    color: item.color,
                    fontSize: size * 0.155,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
      ),
    );
  }
}



// ─── EL CAMINO DEL DÍA ───────────────────────────────────────────────────────

class _PasoRutina {
  final String descripcion;
  final IconData icono;
  final Color color;
  const _PasoRutina({
    required this.descripcion,
    required this.icono,
    required this.color,
  });
}

class _RutinaDia {
  final String nombre;
  final String emoji;
  final List<_PasoRutina> pasos;
  const _RutinaDia({
    required this.nombre,
    required this.emoji,
    required this.pasos,
  });
}

const List<_RutinaDia> _rutinasDisponibles = [
  _RutinaDia(
    nombre: 'Cepillarse los dientes',
    emoji: '🪥',
    pasos: [
      _PasoRutina(
        descripcion: 'Poner pasta\nal cepillo',
        icono: Icons.cleaning_services_rounded,
        color: Color(0xFF80DEEA),
      ),
      _PasoRutina(
        descripcion: 'Cepillarse\nlos dientes',
        icono: Icons.face_rounded,
        color: Color(0xFFA5D6A7),
      ),
      _PasoRutina(
        descripcion: 'Enjuagarse\nla boca',
        icono: Icons.water_drop_rounded,
        color: Color(0xFF90CAF9),
      ),
    ],
  ),
  _RutinaDia(
    nombre: 'Lavarse las manos',
    emoji: '🧼',
    pasos: [
      _PasoRutina(
        descripcion: 'Abrir\nel agua',
        icono: Icons.waves_rounded,
        color: Color(0xFF90CAF9),
      ),
      _PasoRutina(
        descripcion: 'Jabonarse\nlas manos',
        icono: Icons.spa_rounded,
        color: Color(0xFFF48FB1),
      ),
      _PasoRutina(
        descripcion: 'Secarse\nlas manos',
        icono: Icons.air_rounded,
        color: Color(0xFFFFCC80),
      ),
    ],
  ),
  _RutinaDia(
    nombre: 'Preparar el desayuno',
    emoji: '🥣',
    pasos: [
      _PasoRutina(
        descripcion: 'Sentarse\na la mesa',
        icono: Icons.chair_rounded,
        color: Color(0xFFCE93D8),
      ),
      _PasoRutina(
        descripcion: 'Comer el\ndesayuno',
        icono: Icons.restaurant_rounded,
        color: Color(0xFFFFD54F),
      ),
      _PasoRutina(
        descripcion: 'Lavar\nel plato',
        icono: Icons.opacity_rounded,
        color: Color(0xFFA5D6A7),
      ),
    ],
  ),
  _RutinaDia(
    nombre: 'Vestirse',
    emoji: '👕',
    pasos: [
      _PasoRutina(
        descripcion: 'Escoger\nla ropa',
        icono: Icons.checkroom_rounded,
        color: Color(0xFF80DEEA),
      ),
      _PasoRutina(
        descripcion: 'Ponerse\nla ropa',
        icono: Icons.person_rounded,
        color: Color(0xFFF48FB1),
      ),
      _PasoRutina(
        descripcion: 'Ponerse los\nzapatos',
        icono: Icons.directions_walk_rounded,
        color: Color(0xFFFFCC80),
      ),
    ],
  ),
  _RutinaDia(
    nombre: 'Hora de dormir',
    emoji: '🌙',
    pasos: [
      _PasoRutina(
        descripcion: 'Ponerse\nla pijama',
        icono: Icons.nightlight_round,
        color: Color(0xFFCE93D8),
      ),
      _PasoRutina(
        descripcion: 'Cepillarse\nlos dientes',
        icono: Icons.cleaning_services_rounded,
        color: Color(0xFF80DEEA),
      ),
      _PasoRutina(
        descripcion: 'Acostarse\nen la cama',
        icono: Icons.hotel_rounded,
        color: Color(0xFF90CAF9),
      ),
    ],
  ),
];

class PantallaJuegoCaminoDia extends StatefulWidget {
  const PantallaJuegoCaminoDia({super.key});

  @override
  State<PantallaJuegoCaminoDia> createState() => _PantallaJuegoCaminoDiaState();
}

class _PantallaJuegoCaminoDiaState extends State<PantallaJuegoCaminoDia>
    with SingleTickerProviderStateMixin {
  final _tts = FlutterTts();
  final _rng = Random();

  int _rutinaIdx = 0;
  late List<int> _shuffled;
  late List<int?> _slots;
  Set<int> _errorSlots = {};
  bool _completado = false;
  int _rutinasCompletadas = 0;

  late AnimationController _celebCtrl;
  late Animation<double> _celebAnim;

  @override
  void initState() {
    super.initState();
    _tts.setLanguage('es-MX');
    _tts.setSpeechRate(0.45);
    _celebCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _celebAnim = CurvedAnimation(parent: _celebCtrl, curve: Curves.elasticOut);
    _cargarRutina();
  }

  @override
  void dispose() {
    _tts.stop();
    _celebCtrl.dispose();
    super.dispose();
  }

  void _cargarRutina() {
    final indices = [0, 1, 2]..shuffle(_rng);
    setState(() {
      _shuffled = indices;
      _slots = <int?>[null, null, null];
      _errorSlots = {};
      _completado = false;
    });
    _celebCtrl.reset();
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) _tts.speak(_rutinasDisponibles[_rutinaIdx].nombre);
    });
  }

  List<int> get _pendientes {
    final placed = _slots.whereType<int>().toSet();
    return _shuffled.where((i) => !placed.contains(i)).toList();
  }

  void _colocarEnSlot(int slotIdx, int pasoIdx) {
    if (_completado) return;
    final nuevoSlots = List<int?>.from(_slots);
    for (int i = 0; i < 3; i++) {
      if (nuevoSlots[i] == pasoIdx) nuevoSlots[i] = null;
    }
    nuevoSlots[slotIdx] = pasoIdx;
    setState(() {
      _slots = nuevoSlots;
      _errorSlots = {};
    });
    if (!nuevoSlots.contains(null)) {
      _verificar(nuevoSlots);
    }
  }

  void _verificar(List<int?> slots) {
    final correcto = slots[0] == 0 && slots[1] == 1 && slots[2] == 2;
    if (correcto) {
      setState(() {
        _completado = true;
        _rutinasCompletadas++;
      });
      _celebCtrl.forward(from: 0);
      _tts.speak('¡Excelente! ¡Lo lograste!');
    } else {
      _tts.speak('Intenta de nuevo');
      final errores = <int>{};
      for (int i = 0; i < 3; i++) {
        if (slots[i] != null && slots[i] != i) errores.add(i);
      }
      setState(() => _errorSlots = errores);
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) setState(() => _errorSlots = {});
      });
    }
  }

  void _quitarDeSlot(int slotIdx) {
    if (_completado) return;
    setState(() {
      _slots[slotIdx] = null;
      _errorSlots = {};
    });
  }

  void _siguienteRutina() {
    setState(() => _rutinaIdx = (_rutinaIdx + 1) % _rutinasDisponibles.length);
    _cargarRutina();
  }

  @override
  Widget build(BuildContext context) {
    final rutina = _rutinasDisponibles[_rutinaIdx];
    final pendientes = _pendientes;

    return Scaffold(
      backgroundColor: const Color(0xFF1A2340),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A2340),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white70),
        title: const Text(
          'El Camino del Día',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Text(
                '⭐ $_rutinasCompletadas',
                style: const TextStyle(
                  color: Color(0xFFFFD54F),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Routine header card
            _CabecerRutinaDia(rutina: rutina, completado: _completado),
            const SizedBox(height: 14),

            // Instruction text
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                pendientes.isEmpty
                    ? (_completado
                        ? '¡Rutina completada!'
                        : 'Toca una tarjeta para devolverla')
                    : 'Arrastra cada paso al número que corresponde',
                style: TextStyle(
                  color: _completado
                      ? const Color(0xFFA5D6A7)
                      : Colors.white54,
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 12),

            // Pending cards row
            SizedBox(
              height: 108,
              child: pendientes.isEmpty
                  ? const SizedBox.shrink()
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: pendientes.map((pasoIdx) {
                        final paso = rutina.pasos[pasoIdx];
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Draggable<int>(
                            data: pasoIdx,
                            feedback: Material(
                              color: Colors.transparent,
                              child: _TarjetaPasoRutina(
                                paso: paso,
                                size: 96,
                                resaltado: true,
                              ),
                            ),
                            childWhenDragging: _TarjetaPasoRutina(
                              paso: paso,
                              size: 96,
                              opaco: true,
                            ),
                            child: _TarjetaPasoRutina(paso: paso, size: 96),
                          ),
                        );
                      }).toList(),
                    ),
            ),

            const Spacer(),

            // Numbered slots with arrows between them
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  for (int i = 0; i < 3; i++) ...[
                    Expanded(
                      child: _SlotRutinaDia(
                        slotIdx: i,
                        paso: _slots[i] != null
                            ? rutina.pasos[_slots[i]!]
                            : null,
                        esError: _errorSlots.contains(i),
                        completado: _completado,
                        vacio: _slots[i] == null,
                        onQuitar: () => _quitarDeSlot(i),
                        onAceptar: (pasoIdx) => _colocarEnSlot(i, pasoIdx),
                      ),
                    ),
                    if (i < 2)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 3),
                        child: Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Colors.white24,
                          size: 16,
                        ),
                      ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Celebration banner
            if (_completado)
              ScaleTransition(
                scale: _celebAnim,
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 20,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFA5D6A7).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFFA5D6A7),
                      width: 2,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFFFD54F),
                        size: 24,
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        '¡Lo lograste!',
                        style: TextStyle(
                          color: Color(0xFFA5D6A7),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(width: 14),
                      ElevatedButton(
                        onPressed: _siguienteRutina,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFA5D6A7),
                          foregroundColor: const Color(0xFF1A2340),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        child: const Text('Siguiente'),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _CabecerRutinaDia extends StatelessWidget {
  final _RutinaDia rutina;
  final bool completado;
  const _CabecerRutinaDia({required this.rutina, required this.completado});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: completado
            ? const Color(0xFFA5D6A7).withValues(alpha: 0.12)
            : const Color(0xFF0F3460),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: completado ? const Color(0xFFA5D6A7) : Colors.white12,
          width: completado ? 2.0 : 1.0,
        ),
      ),
      child: Row(
        children: [
          Text(rutina.emoji, style: const TextStyle(fontSize: 32)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rutina de hoy',
                  style: TextStyle(color: Colors.white38, fontSize: 11),
                ),
                Text(
                  rutina.nombre,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
              ],
            ),
          ),
          if (completado)
            const Icon(
              Icons.check_circle_rounded,
              color: Color(0xFFA5D6A7),
              size: 28,
            ),
        ],
      ),
    );
  }
}

class _SlotRutinaDia extends StatelessWidget {
  final int slotIdx;
  final _PasoRutina? paso;
  final bool esError;
  final bool completado;
  final bool vacio;
  final VoidCallback onQuitar;
  final void Function(int) onAceptar;

  const _SlotRutinaDia({
    required this.slotIdx,
    required this.paso,
    required this.esError,
    required this.completado,
    required this.vacio,
    required this.onQuitar,
    required this.onAceptar,
  });

  @override
  Widget build(BuildContext context) {
    return DragTarget<int>(
      onWillAcceptWithDetails: (_) => vacio && !completado,
      onAcceptWithDetails: (d) => onAceptar(d.data),
      builder: (context, candidatos, _) {
        final activo = candidatos.isNotEmpty;
        final bordColor = completado && paso != null
            ? const Color(0xFFA5D6A7)
            : esError
                ? Colors.redAccent
                : activo
                    ? Colors.white54
                    : Colors.white24;
        final bordWidth =
            esError || (completado && paso != null) ? 2.5 : 1.5;

        return GestureDetector(
          onTap: paso != null && !completado ? onQuitar : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 152,
            decoration: BoxDecoration(
              color: esError
                  ? Colors.red.withValues(alpha: 0.12)
                  : activo
                      ? Colors.white.withValues(alpha: 0.07)
                      : const Color(0xFF0F3460),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: bordColor, width: bordWidth),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: completado
                        ? const Color(0xFFA5D6A7)
                        : esError
                            ? Colors.redAccent
                            : Colors.white24,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${slotIdx + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                if (paso != null)
                  _TarjetaPasoRutina(paso: paso!, size: 80, colocado: true)
                else
                  Column(
                    children: [
                      Icon(
                        Icons.add_circle_outline_rounded,
                        color: Colors.white.withValues(alpha: 0.18),
                        size: 34,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Paso ${slotIdx + 1}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.18),
                          fontSize: 11,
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
  }
}

class _TarjetaPasoRutina extends StatelessWidget {
  final _PasoRutina paso;
  final double size;
  final bool opaco;
  final bool resaltado;
  final bool colocado;

  const _TarjetaPasoRutina({
    required this.paso,
    required this.size,
    this.opaco = false,
    this.resaltado = false,
    this.colocado = false,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opaco ? 0.35 : 1.0,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: paso.color.withValues(alpha: colocado ? 0.15 : 0.2),
          borderRadius: BorderRadius.circular(size * 0.22),
          border: Border.all(
            color: resaltado
                ? Colors.white
                : paso.color.withValues(alpha: 0.7),
            width: resaltado ? 2.5 : 1.5,
          ),
          boxShadow: resaltado
              ? [
                  BoxShadow(
                    color: paso.color.withValues(alpha: 0.5),
                    blurRadius: 12,
                    spreadRadius: 2,
                  )
                ]
              : [],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(paso.icono, color: paso.color, size: size * 0.36),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Text(
                paso.descripcion,
                style: TextStyle(
                  color: paso.color,
                  fontSize: size * 0.115,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}



// ─── LIENZO DE LUZ ───────────────────────────────────────────────────────────

enum _TipoEscena { espacio, oceano, jardin }

class _EscenaLienzo {
  final String nombre;
  final String emoji;
  final _TipoEscena tipo;
  const _EscenaLienzo({required this.nombre, required this.emoji, required this.tipo});
}

class _PartiLuz {
  Offset pos;
  final double tamano;
  final Color color;
  final Offset vel;
  double opacidad;
  _PartiLuz({required this.pos, required this.tamano, required this.color, required this.vel})
      : opacidad = 1.0;
}

class PantallaJuegoLienzoDuz extends StatefulWidget {
  const PantallaJuegoLienzoDuz({super.key});
  @override
  State<PantallaJuegoLienzoDuz> createState() => _PantallaJuegoLienzoDuzState();
}

class _PantallaJuegoLienzoDuzState extends State<PantallaJuegoLienzoDuz>
    with SingleTickerProviderStateMixin {
  static const _escenas = [
    _EscenaLienzo(nombre: 'Espacio Estelar', emoji: '🌌', tipo: _TipoEscena.espacio),
    _EscenaLienzo(nombre: 'Océano Profundo', emoji: '🌊', tipo: _TipoEscena.oceano),
    _EscenaLienzo(nombre: 'Jardín Mágico',   emoji: '🌸', tipo: _TipoEscena.jardin),
  ];
  static const int _metaPuntos = 195;
  static const _coloresParti = [
    Color(0xFFFFD54F), Color(0xFF80DEEA), Color(0xFFF48FB1),
    Color(0xFFA5D6A7), Color(0xFFCE93D8), Color(0xFFFFCC80),
  ];

  final _rng = Random();
  final _tts = FlutterTts();
  int _escenaIdx = 0;
  final List<Offset> _puntos = [];
  final List<_PartiLuz> _particulas = [];
  bool _completado = false;
  Timer? _particleTimer;

  late AnimationController _celebCtrl;
  late Animation<double> _celebAnim;

  double get _progreso => (_puntos.length / _metaPuntos).clamp(0.0, 1.0);

  @override
  void initState() {
    super.initState();
    _tts.setLanguage('es-MX');
    _tts.setSpeechRate(0.45);
    _celebCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _celebAnim = CurvedAnimation(parent: _celebCtrl, curve: Curves.elasticOut);
    _particleTimer = Timer.periodic(const Duration(milliseconds: 40), (_) {
      if (!mounted) return;
      setState(() {
        for (final p in _particulas) {
          p.pos += p.vel;
          p.opacidad -= 0.055;
        }
        _particulas.removeWhere((p) => p.opacidad <= 0);
      });
    });
  }

  @override
  void dispose() {
    _tts.stop();
    _particleTimer?.cancel();
    _celebCtrl.dispose();
    super.dispose();
  }

  void _addPunto(Offset pos) {
    if (_completado) return;
    setState(() {
      _puntos.add(pos);
      for (int i = 0; i < 5; i++) {
        final ang = _rng.nextDouble() * 2 * pi;
        final spd = 1.2 + _rng.nextDouble() * 2.8;
        _particulas.add(_PartiLuz(
          pos: pos,
          tamano: 2.5 + _rng.nextDouble() * 4.5,
          color: _coloresParti[_rng.nextInt(_coloresParti.length)],
          vel: Offset(cos(ang) * spd, sin(ang) * spd),
        ));
      }
    });
    if (_puntos.length >= _metaPuntos && !_completado) {
      setState(() => _completado = true);
      _celebCtrl.forward(from: 0);
      _tts.speak('¡Descubriste el cuadro!');
    }
  }

  void _nuevaEscena() {
    setState(() {
      _escenaIdx = (_escenaIdx + 1) % _escenas.length;
      _puntos.clear();
      _particulas.clear();
      _completado = false;
    });
    _celebCtrl.reset();
    _tts.speak(_escenas[_escenaIdx].nombre);
  }

  @override
  Widget build(BuildContext context) {
    final escena = _escenas[_escenaIdx];
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // ── Canvas ──────────────────────────────────────────────────────
            Positioned.fill(
              child: GestureDetector(
                onPanStart: (d) => _addPunto(d.localPosition),
                onPanUpdate: (d) => _addPunto(d.localPosition),
                child: CustomPaint(
                  painter: _LienzoPainter(
                    puntos: List<Offset>.unmodifiable(_puntos),
                    particulas: List<_PartiLuz>.unmodifiable(_particulas),
                    escenaIdx: _escenaIdx,
                    completado: _completado,
                  ),
                ),
              ),
            ),

            // ── Top bar ─────────────────────────────────────────────────────
            Positioned(
              top: 0, left: 0, right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black.withValues(alpha: 0.75), Colors.transparent],
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      '${escena.emoji}  ${escena.nombre}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const Spacer(),
                    if (!_completado)
                      Text(
                        '${(_progreso * 100).round()}%',
                        style: const TextStyle(color: Colors.white60, fontSize: 13),
                      ),
                    const SizedBox(width: 12),
                  ],
                ),
              ),
            ),

            // ── Progress bar ────────────────────────────────────────────────
            if (!_completado)
              Positioned(
                bottom: 0, left: 0, right: 0,
                child: SizedBox(
                  height: 4,
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: _progreso,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFCE93D8), Color(0xFF80DEEA), Color(0xFFFFD54F)],
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),

            // ── Hint ────────────────────────────────────────────────────────
            if (_puntos.isEmpty)
              const Positioned(
                bottom: 60, left: 0, right: 0,
                child: Text(
                  'Arrastra el dedo para descubrir el cuadro',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white38, fontSize: 14),
                ),
              ),

            // ── Completion banner ────────────────────────────────────────────
            if (_completado)
              Positioned(
                bottom: 28, left: 20, right: 20,
                child: ScaleTransition(
                  scale: _celebAnim,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0xFFFFD54F).withValues(alpha: 0.8),
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('✨', style: TextStyle(fontSize: 22)),
                        const SizedBox(width: 10),
                        const Text(
                          '¡Cuadro descubierto!',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(width: 14),
                        ElevatedButton(
                          onPressed: _nuevaEscena,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFD54F),
                            foregroundColor: Colors.black87,
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          child: const Text('Siguiente'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Painter ─────────────────────────────────────────────────────────────────

class _LienzoPainter extends CustomPainter {
  final List<Offset> puntos;
  final List<_PartiLuz> particulas;
  final int escenaIdx;
  final bool completado;
  static const double brushR = 47.0;

  _LienzoPainter({
    required this.puntos,
    required this.particulas,
    required this.escenaIdx,
    required this.completado,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Colorful background
    if (escenaIdx == 0) {
      _dibujarEspacio(canvas, size);
    } else if (escenaIdx == 1) {
      _dibujarOceano(canvas, size);
    } else {
      _dibujarJardin(canvas, size);
    }

    // 2. Dark shroud with transparent holes at brush points
    if (!completado) {
      canvas.saveLayer(Offset.zero & size, Paint());
      canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF06060E));
      final clearPaint = Paint()..blendMode = BlendMode.clear;
      for (final p in puntos) {
        canvas.drawCircle(p, brushR, clearPaint);
      }
      canvas.restore();
    }

    // 3. Sparkle particles on top
    for (final p in particulas) {
      canvas.drawCircle(
        p.pos,
        p.tamano,
        Paint()..color = p.color.withValues(alpha: p.opacidad.clamp(0.0, 1.0)),
      );
    }
  }

  // ── Espacio estelar ───────────────────────────────────────────────────────

  void _dibujarEspacio(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: const [Color(0xFF0D0221), Color(0xFF160435), Color(0xFF0B1A30)],
        ).createShader(Offset.zero & size),
    );

    // Stars
    final rng = Random(7);
    for (int i = 0; i < 130; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      canvas.drawCircle(
        Offset(x, y),
        0.5 + rng.nextDouble() * 2.0,
        Paint()..color = Colors.white.withValues(alpha: 0.5 + rng.nextDouble() * 0.5),
      );
    }

    // Purple nebula
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.55),
      size.width * 0.4,
      Paint()
        ..shader = RadialGradient(
          colors: [const Color(0xFFCE93D8).withValues(alpha: 0.48), Colors.transparent],
        ).createShader(Rect.fromCircle(
          center: Offset(size.width * 0.5, size.height * 0.55),
          radius: size.width * 0.4,
        )),
    );
    // Blue nebula
    canvas.drawCircle(
      Offset(size.width * 0.22, size.height * 0.7),
      size.width * 0.28,
      Paint()
        ..shader = RadialGradient(
          colors: [const Color(0xFF80DEEA).withValues(alpha: 0.38), Colors.transparent],
        ).createShader(Rect.fromCircle(
          center: Offset(size.width * 0.22, size.height * 0.7),
          radius: size.width * 0.28,
        )),
    );

    // Planet (orange)
    final pc = Offset(size.width * 0.73, size.height * 0.27);
    canvas.drawCircle(
      pc, 56,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: const [Color(0xFFFF8A65), Color(0xFFBF360C)],
        ).createShader(Rect.fromCircle(center: pc, radius: 56)),
    );
    canvas.drawOval(
      Rect.fromCenter(center: pc, width: 155, height: 24),
      Paint()
        ..color = const Color(0xFFFFCC80).withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9,
    );

    // Moon (crescent)
    final mc = Offset(size.width * 0.22, size.height * 0.14);
    canvas.drawCircle(mc, 40, Paint()..color = const Color(0xFFFFF9C4));
    canvas.drawCircle(
      Offset(mc.dx + 17, mc.dy - 10),
      34,
      Paint()..color = const Color(0xFF160435),
    );

    // Shooting star
    canvas.drawLine(
      Offset(size.width * 0.07, size.height * 0.41),
      Offset(size.width * 0.27, size.height * 0.31),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.75)
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round,
    );
  }

  // ── Océano profundo ───────────────────────────────────────────────────────

  void _dibujarOceano(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [Color(0xFF006994), Color(0xFF004060), Color(0xFF001830)],
        ).createShader(Offset.zero & size),
    );

    // Light rays
    final rayPaint = Paint()..color = const Color(0xFF80DEEA).withValues(alpha: 0.09);
    for (int i = 0; i < 6; i++) {
      final x = size.width * (0.08 + i * 0.17);
      final path = Path()
        ..moveTo(x - 12, 0)
        ..lineTo(x + 12, 0)
        ..lineTo(x + 72, size.height * 0.65)
        ..lineTo(x - 72, size.height * 0.65)
        ..close();
      canvas.drawPath(path, rayPaint);
    }

    // Fish
    final fishColors = [
      const Color(0xFFFF7043), const Color(0xFFFFF176),
      const Color(0xFF80DEEA), const Color(0xFFF48FB1), const Color(0xFFA5D6A7),
    ];
    final fishPos = [
      Offset(size.width * 0.22, size.height * 0.32),
      Offset(size.width * 0.68, size.height * 0.22),
      Offset(size.width * 0.42, size.height * 0.52),
      Offset(size.width * 0.78, size.height * 0.62),
      Offset(size.width * 0.12, size.height * 0.68),
    ];
    for (int i = 0; i < fishPos.length; i++) {
      _pez(canvas, fishPos[i], fishColors[i % fishColors.length], 28.0);
    }

    // Bubbles
    final bRng = Random(3);
    final bubPaint = Paint()
      ..color = const Color(0xFF80DEEA).withValues(alpha: 0.38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (int i = 0; i < 18; i++) {
      canvas.drawCircle(
        Offset(
          bRng.nextDouble() * size.width,
          bRng.nextDouble() * size.height * 0.85 + size.height * 0.05,
        ),
        4.0 + bRng.nextDouble() * 10,
        bubPaint,
      );
    }

    // Coral
    _coral(canvas, Offset(size.width * 0.18, size.height * 0.89), const Color(0xFFEF9A9A));
    _coral(canvas, Offset(size.width * 0.5,  size.height * 0.93), const Color(0xFFFF7043));
    _coral(canvas, Offset(size.width * 0.82, size.height * 0.87), const Color(0xFFF48FB1));
  }

  void _pez(Canvas canvas, Offset c, Color color, double s) {
    canvas.drawOval(
      Rect.fromCenter(center: c, width: s * 1.8, height: s),
      Paint()..color = color,
    );
    final tail = Path()
      ..moveTo(c.dx + s * 0.9, c.dy)
      ..lineTo(c.dx + s * 1.5, c.dy - s * 0.55)
      ..lineTo(c.dx + s * 1.5, c.dy + s * 0.55)
      ..close();
    canvas.drawPath(tail, Paint()..color = color.withValues(alpha: 0.75));
    canvas.drawCircle(
      Offset(c.dx - s * 0.28, c.dy - s * 0.1),
      s * 0.12,
      Paint()..color = Colors.white,
    );
  }

  void _coral(Canvas canvas, Offset base, Color color) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(base, Offset(base.dx, base.dy - 52), p);
    canvas.drawLine(Offset(base.dx, base.dy - 20), Offset(base.dx - 22, base.dy - 44), p);
    canvas.drawLine(Offset(base.dx, base.dy - 30), Offset(base.dx + 20, base.dy - 50), p);
    canvas.drawLine(Offset(base.dx, base.dy - 12), Offset(base.dx - 15, base.dy - 26), p);
  }

  // ── Jardín mágico ─────────────────────────────────────────────────────────

  void _dibujarJardin(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [Color(0xFF87CEEB), Color(0xFFB3E5FC), Color(0xFF80CBC4)],
        ).createShader(Offset.zero & size),
    );

    // Sun
    final sc = Offset(size.width * 0.82, size.height * 0.11);
    canvas.drawCircle(
      sc, 48,
      Paint()
        ..shader = RadialGradient(
          colors: const [Color(0xFFFFEE58), Color(0xFFFFCA28)],
        ).createShader(Rect.fromCircle(center: sc, radius: 48)),
    );
    final rayP = Paint()
      ..color = const Color(0xFFFFCA28).withValues(alpha: 0.55)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 8; i++) {
      final a = i * pi / 4;
      canvas.drawLine(
        Offset(sc.dx + cos(a) * 54, sc.dy + sin(a) * 54),
        Offset(sc.dx + cos(a) * 74, sc.dy + sin(a) * 74),
        rayP,
      );
    }

    // Clouds
    _nube(canvas, Offset(size.width * 0.18, size.height * 0.1));
    _nube(canvas, Offset(size.width * 0.55, size.height * 0.07));

    // Grass
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.74, size.width, size.height * 0.26),
      Paint()..color = const Color(0xFF66BB6A),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.74, size.width, size.height * 0.04),
      Paint()..color = const Color(0xFF81C784),
    );

    // Flowers
    final flData = [
      (size.width * 0.18, size.height * 0.58, const Color(0xFFFF8A65),  const Color(0xFFFFEE58)),
      (size.width * 0.44, size.height * 0.53, const Color(0xFFCE93D8),  const Color(0xFFFFCC80)),
      (size.width * 0.70, size.height * 0.60, const Color(0xFFF48FB1),  const Color(0xFFFFD54F)),
      (size.width * 0.08, size.height * 0.70, const Color(0xFF80DEEA),  const Color(0xFFFFEE58)),
      (size.width * 0.86, size.height * 0.69, const Color(0xFFFF7043),  const Color(0xFFFFCC80)),
      (size.width * 0.33, size.height * 0.67, const Color(0xFFA5D6A7),  const Color(0xFFFFD54F)),
      (size.width * 0.60, size.height * 0.72, const Color(0xFFFFCC80),  const Color(0xFFF48FB1)),
    ];
    for (final d in flData) {
      _flor(canvas, Offset(d.$1, d.$2), d.$3, d.$4);
    }

    // Butterfly
    _mariposa(canvas, Offset(size.width * 0.5, size.height * 0.37));
  }

  void _flor(Canvas canvas, Offset c, Color petalo, Color centro) {
    final pp = Paint()..color = petalo;
    for (int i = 0; i < 6; i++) {
      final a = i * pi / 3;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(c.dx + cos(a) * 13, c.dy + sin(a) * 13),
          width: 12,
          height: 20,
        ),
        pp,
      );
    }
    canvas.drawLine(
      c,
      Offset(c.dx, c.dy + 38),
      Paint()..color = const Color(0xFF4CAF50)..strokeWidth = 2.5,
    );
    canvas.drawCircle(c, 9, Paint()..color = centro);
  }

  void _mariposa(Canvas canvas, Offset c) {
    for (final sign in [-1.0, 1.0]) {
      final path = Path()
        ..moveTo(c.dx, c.dy)
        ..cubicTo(
          c.dx + sign * 38, c.dy - 48,
          c.dx + sign * 68, c.dy - 18,
          c.dx + sign * 28, c.dy + 12,
        )
        ..close();
      canvas.drawPath(path, Paint()..color = const Color(0xFFCE93D8).withValues(alpha: 0.85));
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFFF48FB1).withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
    canvas.drawCircle(c, 5, Paint()..color = const Color(0xFF4A148C));
  }

  void _nube(Canvas canvas, Offset pos) {
    final p = Paint()..color = Colors.white.withValues(alpha: 0.85);
    canvas.drawCircle(pos, 22, p);
    canvas.drawCircle(Offset(pos.dx + 20, pos.dy + 8), 18, p);
    canvas.drawCircle(Offset(pos.dx - 18, pos.dy + 8), 15, p);
    canvas.drawCircle(Offset(pos.dx + 3,  pos.dy + 12), 16, p);
  }

  @override
  bool shouldRepaint(_LienzoPainter old) => true;
}

