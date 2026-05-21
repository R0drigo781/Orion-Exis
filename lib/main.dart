import 'dart:convert';
import 'dart:math' show pi, Random;
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:shared_preferences/shared_preferences.dart';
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
  final _controladorCorreo = TextEditingController();
  final _controladorContrasena = TextEditingController();
  final _controladorEdad = TextEditingController();
  final _controladorPais = TextEditingController();
  final _controladorEstado = TextEditingController();
  final _controladorMunicipio = TextEditingController();

  // NUEVAS VARIABLES PARA EL GÉNERO
  String? _generoSeleccionado;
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
                      ? () {
                    // Navega a la app real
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
class PantallaPrincipal extends StatelessWidget {
  const PantallaPrincipal({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Dos pestañas: CAA y Emociones
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Orion Exis - Apoyo TEA'),
          backgroundColor: Colors.teal,
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.grid_view), text: 'Comunicación'),
              Tab(icon: Icon(Icons.self_improvement), text: 'Calma'),
            ],
          ),
        ),

        // ==========================================
        // NUEVO MENÚ LATERAL (DRAWER) COMPLETO
        // ==========================================
        drawer: Drawer(
          backgroundColor: AppColors.background,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              // Encabezado del menú
              const DrawerHeader(
                decoration: BoxDecoration(
                  color: AppColors.primary,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Icon(Icons.menu_book, size: 40, color: AppColors.textPrimary),
                    SizedBox(height: 10),
                    Text(
                      'Menú de Orion Exis',
                      style: TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),

              // 1. Test el nivel del autismo
              ListTile(
                leading: const Icon(Icons.assignment, color: AppColors.primary),
                title: const Text('Test de nivel de autismo', style: TextStyle(color: AppColors.textPrimary)),
                onTap: () {
                  Navigator.pop(context); // Cierra el menú
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const PantallaTestAutismo()), // Abre el test
                  );
                },
              ),

              // 2. Agentes visuales e IA
              ListTile(
                leading: const Icon(Icons.smart_toy, color: AppColors.primary),
                title: const Text('Agentes visuales e IA', style: TextStyle(color: AppColors.textPrimary)),
                onTap: () => Navigator.pop(context),
              ),

              // 3. Opción de Juegos Interactivos
              ListTile(
                leading: const Icon(Icons.extension, color: AppColors.primary),
                title: const Text('Juegos y Dinámicas', style: TextStyle(color: AppColors.textPrimary)),
                onTap: () {
                  Navigator.pop(context); // Esto cierra el menú lateral deslizante
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const PantallaJuegos()), // ¡Esto abre la pantalla!
                  );
                },
              ),

              // 4. Agendas de seguimiento
              ListTile(
                leading: const Icon(Icons.calendar_month, color: AppColors.primary),
                title: const Text('Agendas de seguimiento', style: TextStyle(color: AppColors.textPrimary)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const PantallaAgenda()));
                },
              ),

              // 5. Información y recursos sobre TEA
              ListTile(
                leading: const Icon(Icons.library_books, color: AppColors.primary),
                title: const Text('Información y recursos TEA', style: TextStyle(color: AppColors.textPrimary)),
                onTap: () {
                  Navigator.pop(context); // Cierra el menú lateral primero
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const PantallaRecursosTEA()), // Abre tu nueva pantalla
                  );
                },
              ),
              // 6. Chat bot
              ListTile(
                leading: const Icon(Icons.chat, color: AppColors.primary),
                title: const Text('Chat bot', style: TextStyle(color: AppColors.textPrimary)),
                onTap: () => Navigator.pop(context),
              ),

              // Nueva opción de Música
              ListTile(
                leading: const Icon(Icons.headphones, color: AppColors.secondary),
                title: const Text('Música de Regulación', style: TextStyle(color: AppColors.textPrimary)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const PantallaMusica()),
                  );
                },
              ),

              // 7. Red de apoyo entre pares
              ListTile(
                leading: const Icon(Icons.forum, color: AppColors.primary),
                title: const Text('Red de apoyo entre pares', style: TextStyle(color: AppColors.textPrimary)),
                onTap: () {
                  Navigator.pop(context); // Cierra el menú
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const PantallaRedApoyo()), // Abre tu nueva red social
                  );
                },
              ),

              // 8. Tratamientos
              ListTile(
                leading: const Icon(Icons.medical_services, color: AppColors.primary),
                title: const Text('Tratamientos', style: TextStyle(color: AppColors.textPrimary)),
                onTap: () => Navigator.pop(context),
              ),

              const Divider(color: AppColors.surface),

              // Botón extra para cerrar sesión o salir
              ListTile(
                leading: const Icon(Icons.exit_to_app, color: Colors.redAccent),
                title: const Text('Cerrar sesión', style: TextStyle(color: Colors.redAccent)),
                onTap: () {
                  // Al darle clic, te regresa a la pantalla del formulario inicial
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const PantallaFormulario()),
                  );
                },
              ),
            ],
          ),
        ),
        // ==========================================

        body: const TabBarView(
          children: [
            SeccionComunicacion(),
            SeccionEmociones(),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// PESTAÑA 1: COMUNICACIÓN AUMENTATIVA (CAA)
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

          // 4. Síntomas y Señales de Alerta
          Card(
            color: colorTarjeta,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: const ExpansionTile(
              iconColor: Colors.teal,
              collapsedIconColor: Colors.teal,
              leading: Icon(Icons.warning_amber_rounded, color: Colors.teal),
              title: Text('Síntomas y Señales de Alerta', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
              children: [
                Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'La intensidad y combinación de los síntomas varía en cada persona, pero se agrupan en dos dominios nucleares:\n\n'
                        '• Deficiencias persistentes en la comunicación y en la interacción social.\n'
                        '• Patrones de comportamiento, intereses o actividades restrictivos y repetitivos.\n\n'
                        'En la infancia temprana, las señales de alerta incluyen falta de respuesta a su nombre, ausencia de sonrisa social, dificultad para fijar la mirada e hiper o hiporeactividad a estímulos sensoriales (como luces o ruidos).',
                    style: TextStyle(color: AppColors.textSecondary, height: 1.5, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 5. Mitos y Realidades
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
          const SizedBox(height: 10),

          // 8. Tecnología y Autismo
          Card(
            color: colorTarjeta,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: const ExpansionTile(
              iconColor: Colors.teal,
              collapsedIconColor: Colors.teal,
              leading: Icon(Icons.devices, color: Colors.teal),
              title: Text('Tecnología y Autismo', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
              children: [
                Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'El entorno digital ofrece predictibilidad y control, factores altamente compatibles con el perfil cognitivo del TEA:\n\n'
                        '• Aplicaciones móviles: Funcionan como SAAC, agendas visuales y soportes para reducir la carga asistencial de la familia.\n'
                        '• Inteligencia Artificial: Permite personalizar los planes de aprendizaje y optimizar los sistemas de detección temprana.\n'
                        '• Realidad Virtual y Aumentada: Laboratorios seguros para practicar interacciones sociales y rutinas cotidianas sin consecuencias negativas reales.',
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

// ==========================================
// PANTALLA DE SELECCIÓN DE CHATBOT (SOLO IA)
// ==========================================
class PantallaChatBot extends StatelessWidget {
  const PantallaChatBot({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Asistentes de Orion Exis'),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '¿Con quién te gustaría platicar hoy?',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              const Text(
                'Elige a uno de nuestros personajes para comenzar a practicar interacciones sociales o resolver tus dudas de forma segura.',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),

              // Lista de Asistentes puros
              Expanded(
                child: ListView(
                  children: [
                    _crearTarjetaAsistente('Chiri', 'Amigable y paciente. Ideal para practicar rutinas básicas.', Icons.sentiment_satisfied_alt, Colors.teal),
                    const SizedBox(height: 12),
                    _crearTarjetaAsistente('Lenin Pax', 'Lógico y estructurado. Perfecto para resolver dudas.', Icons.psychology_alt, Colors.purpleAccent),
                    const SizedBox(height: 12),
                    _crearTarjetaAsistente('Exis', 'Creativo y divertido. Excelente para juegos de emociones.', Icons.smart_toy, Colors.orangeAccent),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _crearTarjetaAsistente(String nombre, String descripcion, IconData icono, Color color) {
    return Card(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.2),
          radius: 25,
          child: Icon(icono, color: color, size: 30),
        ),
        title: Text(nombre, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(descripcion, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, color: AppColors.textSecondary, size: 16),
        onTap: () {},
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

  Publicacion({
    required this.id, required this.autor, required this.avatarUrl,
    required this.tiempo, required this.contenido, this.postImageUrl,
    this.likes = 0, this.comentarios = 0, this.meGusta = false,
  });
}

class ServicioRedSocial {
  static const String nombreUsuarioActual = 'Javier';
  static const String avatarUsuarioActual = 'https://i.pravatar.cc/150?img=68';

  static List<Historia> obtenerHistorias() {
    return [
      Historia(id: 'h1', autor: 'Laura', avatarUrl: 'https://i.pravatar.cc/150?img=44', imageUrl: 'https://picsum.photos/seed/autismo1/400/700'),
      Historia(id: 'h2', autor: 'Carlos', avatarUrl: 'https://i.pravatar.cc/150?img=33', imageUrl: 'https://picsum.photos/seed/terapia/400/700'),
      Historia(id: 'h3', autor: 'Andrea', avatarUrl: 'https://i.pravatar.cc/150?img=45', imageUrl: 'https://picsum.photos/seed/parque/400/700'),
    ];
  }

  static List<Publicacion> obtenerPublicaciones() {
    return [
      Publicacion(
        id: 'p1', autor: 'María López', avatarUrl: 'https://i.pravatar.cc/150?img=47', tiempo: 'Hace 15 min',
        contenido: '¡Hoy mi hijo Mateo logró completar su rutina matutina sin necesidad de pictogramas! 🎉 Llevamos meses trabajando con su terapeuta y verlo tan independiente me llena el corazón. 💜',
        likes: 142, comentarios: 28,
      ),
      Publicacion(
        id: 'p2', autor: 'Carlos Ramírez', avatarUrl: 'https://i.pravatar.cc/150?img=33', tiempo: 'Hace 1 h',
        contenido: 'Compartiendo el rincón sensorial que armamos para nuestra niña este fin de semana. Le ha ayudado muchísimo a autorregularse. ¿Alguien más tiene un espacio así?',
        postImageUrl: 'https://picsum.photos/seed/rincon/600/400',
        likes: 287, comentarios: 54,
      ),
      Publicacion(
        id: 'p3', autor: 'Ana y Diego', avatarUrl: 'https://i.pravatar.cc/150?img=32', tiempo: 'Hace 5 h',
        contenido: 'Día de parque. Hoy hubo crisis sensorial por el ruido, pero logramos regularnos respirando juntos bajo un árbol. El bienestar de ellos siempre es primero. ❤️',
        postImageUrl: 'https://picsum.photos/seed/naturaleza/600/450',
        likes: 198, comentarios: 41,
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

  @override
  void initState() {
    super.initState();
    _historias = ServicioRedSocial.obtenerHistorias();
    _publicaciones = ServicioRedSocial.obtenerPublicaciones();
  }

  void _toggleMeGusta(Publicacion publicacion) {
    setState(() {
      publicacion.meGusta = !publicacion.meGusta;
      publicacion.likes += publicacion.meGusta ? 1 : -1;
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
          IconButton(icon: const Icon(Icons.photo_library_rounded, color: Colors.teal), onPressed: () {}),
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
      margin: const EdgeInsets.only(bottom: 8), color: AppColors.surface,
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
            padding: const EdgeInsets.all(12),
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
          const Divider(color: AppColors.surface, height: 1),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _toggleMeGusta(pub),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(pub.meGusta ? Icons.favorite : Icons.favorite_border, color: pub.meGusta ? Colors.red : AppColors.textPrimary, size: 20),
                        const SizedBox(width: 6),
                        Text('Me gusta', style: TextStyle(color: pub.meGusta ? Colors.red : AppColors.textPrimary)),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () {},
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [Icon(Icons.comment_outlined, color: AppColors.textPrimary, size: 20), SizedBox(width: 6), Text('Comentar', style: TextStyle(color: AppColors.textPrimary))],
                    ),
                  ),
                ),
              ),
            ],
          ),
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
    id: 'secuencias_chiri',
    titulo: 'Secuencias con Chiri',
    descripcionCorta: 'Ordena las rutinas diarias paso a paso',
    habilidadDesarrollada: 'Estructura y rutinas',
    icono: Icons.view_timeline_rounded,
    colorPrincipal: Colors.teal,
  ),
  JuegoClinico(
    id: 'constelaciones_logicas',
    titulo: 'Constelaciones Lógicas',
    descripcionCorta: 'Une nodos estelares guiado por Lenin Pax',
    habilidadDesarrollada: 'Patrones y lógica',
    icono: Icons.auto_awesome_rounded,
    colorPrincipal: Color(0xFF673AB7),
  ),
  JuegoClinico(
    id: 'termometro_exis',
    titulo: 'El Termómetro de Exis',
    descripcionCorta: 'Empareja expresiones faciales con emociones',
    habilidadDesarrollada: 'Reconocimiento emocional',
    icono: Icons.sentiment_satisfied_rounded,
    colorPrincipal: Color(0xFFFFB74D),
  ),
  JuegoClinico(
    id: 'burbujas_calma',
    titulo: 'Burbujas de Calma',
    descripcionCorta: 'Toca la pantalla y crea burbujas con sonido de agua',
    habilidadDesarrollada: 'Regulación sensorial',
    icono: Icons.bubble_chart_rounded,
    colorPrincipal: Color(0xFF4DD0E1),
  ),
  JuegoClinico(
    id: 'clasificador_espacial',
    titulo: 'Clasificador Espacial',
    descripcionCorta: 'Arrastra objetos por forma o color a su planeta',
    habilidadDesarrollada: 'Motricidad fina',
    icono: Icons.public_rounded,
    colorPrincipal: Color(0xFF9575CD),
  ),
  JuegoClinico(
    id: 'respiracion_estelar',
    titulo: 'Respiración Estelar',
    descripcionCorta: 'Respira al ritmo de una estrella que crece y decrece',
    habilidadDesarrollada: 'Control de ansiedad',
    icono: Icons.star_rounded,
    colorPrincipal: Color(0xFFFFD54F),
  ),
  JuegoClinico(
    id: 'memorama_casa',
    titulo: 'Memorama del Hogar',
    descripcionCorta: 'Encuentra los pares de objetos de casa y escucha su nombre',
    habilidadDesarrollada: 'Memoria y vocabulario',
    icono: Icons.grid_view_rounded,
    colorPrincipal: AppColors.secondary,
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

    // Verificamos si es el juego de las burbujas
    if (juego.id == 'burbujas_calma') {
      Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, _, _) => const JuegoBurbujasCalma(),
          transitionsBuilder: (_, animation, _, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    } else if (juego.id == 'memorama_casa') {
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

  // Lista oficial de las 20 preguntas del M-CHAT-R
  final List<PreguntaTest> _preguntas = [
    PreguntaTest(texto: '1. Si usted señala algo al otro lado de la habitación, ¿su hijo/a lo mira?', respuestaRiesgo: false),
    PreguntaTest(texto: '2. ¿Alguna vez se ha preguntado si su hijo/a es sordo/a?', respuestaRiesgo: true),
    PreguntaTest(texto: '3. ¿Su hijo/a juega a juegos de fantasía o imaginación?', respuestaRiesgo: false),
    PreguntaTest(texto: '4. ¿A su hijo/a le gusta subirse a cosas?', respuestaRiesgo: false),
    PreguntaTest(texto: '5. ¿Su hijo/a hace movimientos inusuales con los dedos cerca de sus ojos?', respuestaRiesgo: true),
    PreguntaTest(texto: '6. ¿Su hijo/a señala con un dedo para pedir algo o buscar ayuda?', respuestaRiesgo: false),
    PreguntaTest(texto: '7. ¿Su hijo/a señala con un dedo para mostrarle algo interesante?', respuestaRiesgo: false),
    PreguntaTest(texto: '8. ¿Su hijo/a se interesa por otros niños/as?', respuestaRiesgo: false),
    PreguntaTest(texto: '9. ¿Su hijo/a le muestra cosas acercándolas para que las vea, sin buscar ayuda?', respuestaRiesgo: false),
    PreguntaTest(texto: '10. ¿Su hijo/a responde cuando lo llama por su nombre?', respuestaRiesgo: false),
    PreguntaTest(texto: '11. ¿Cuándo usted le sonríe a su hijo/a, él/ella le devuelve la sonrisa?', respuestaRiesgo: false),
    PreguntaTest(texto: '12. ¿A su hijo/a le molestan los ruidos cotidianos?', respuestaRiesgo: true),
    PreguntaTest(texto: '13. ¿Su hijo/a camina?', respuestaRiesgo: false),
    PreguntaTest(texto: '14. ¿Su hijo/a lo mira a los ojos cuando le habla, juega con él o lo viste?', respuestaRiesgo: false),
    PreguntaTest(texto: '15. ¿Su hijo/a intenta imitar lo que usted hace?', respuestaRiesgo: false),
    PreguntaTest(texto: '16. Si usted voltea a ver algo, ¿su hijo/a voltea a ver lo mismo?', respuestaRiesgo: false),
    PreguntaTest(texto: '17. ¿Su hijo/a intenta que usted lo mire?', respuestaRiesgo: false),
    PreguntaTest(texto: '18. ¿Su hijo/a entiende cuando usted le dice que haga algo?', respuestaRiesgo: false),
    PreguntaTest(texto: '19. Si algo nuevo pasa, ¿su hijo/a lo mira a la cara para ver cómo reacciona?', respuestaRiesgo: false),
    PreguntaTest(texto: '20. ¿A su hijo/a le gustan las actividades de movimiento?', respuestaRiesgo: false),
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

    if (_puntajeRiesgo <= 2) {
      nivelRiesgo = 'Bajo Riesgo\n(Puntaje: $_puntajeRiesgo)';
      recomendacion = 'El perfil actual no muestra señales de alerta significativas. Continúe observando el desarrollo de su hijo/a y acuda a sus revisiones pediátricas regulares.';
      colorRiesgo = AppColors.primary;
      iconoRiesgo = Icons.verified_rounded;
    } else if (_puntajeRiesgo <= 7) {
      nivelRiesgo = 'Riesgo Moderado\n(Puntaje: $_puntajeRiesgo)';
      recomendacion = 'Se han detectado algunas señales de alerta. Es altamente recomendable programar una cita con su pediatra o un especialista en neurodesarrollo para una evaluación más profunda.';
      colorRiesgo = Colors.orangeAccent;
      iconoRiesgo = Icons.info_outline_rounded;
    } else {
      nivelRiesgo = 'Alto Riesgo\n(Puntaje: $_puntajeRiesgo)';
      recomendacion = 'El cuestionario indica varias señales compatibles con neurodivergencia. Es muy importante que consulte a un especialista pronto para evaluar el inicio de una intervención temprana adecuada.';
      colorRiesgo = AppColors.error;
      iconoRiesgo = Icons.warning_rounded;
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
      body: SafeArea(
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
                  'Lo lograste!',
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
    );
  }
}
