import 'package:material_ui/material_ui.dart';
import 'package:frezo/services/auth_service.dart';
import 'package:frezo/screens/auth_screen.dart';
import 'package:frezo/screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FrezoApp());
}

class FrezoApp extends StatelessWidget {
  const FrezoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FREZO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF16845B)),
        scaffoldBackgroundColor: const Color(0xFFF7FAF8),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7FAF8),
          foregroundColor: Color(0xFF173D2D),
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFDCE8E0)),
          ),
        ),
      ),
      home: const AppGate(),
    );
  }
}

class AppGate extends StatefulWidget {
  const AppGate({super.key});
  @override
  State<AppGate> createState() => _AppGateState();
}

class _AppGateState extends State<AppGate> {
  late Future<bool> _signedIn;

  @override
  void initState() {
    super.initState();
    _signedIn = AuthService.isSignedIn();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _signedIn,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return snapshot.data == true
            ? const HomeScreen()
            : const AuthScreen();
      },
    );
  }
}
