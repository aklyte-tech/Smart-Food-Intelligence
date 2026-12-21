
import 'package:material_ui/material_ui.dart';
import '../services/auth_service.dart';
import 'auth_screen.dart';
import 'profile_screen.dart';
import 'scanner_screen.dart';
import 'history_screen.dart';
import 'feature_screens.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _username = 'AKFOOD user';
  String _email = '';
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final user = await AuthService.getProfile();
      if (!mounted) return;

      setState(() {
        _username = user['username'] ?? 'AKFOOD user';
        _email = user['email'] ?? '';
      });
    } catch (_) {
      // Keep the home screen available if profile loading fails.
      // Handle expired authentication separately.
    }
  }

  Future<void> _signOut() async {
    await AuthService.logout();
    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthScreen()),
      (_) => false,
    );
  }

  final List<Widget> _screens = const [
    _HomeContent(),
    ScannerScreen(),
    HistoryScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF16845B);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'AKFOOD',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Explore features',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const FeatureHubScreen(),
              ),
            ),
            icon: const Icon(Icons.grid_view_rounded),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),

      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildHomeContent(),
          const ScannerScreen(),
          const HistoryScreen(),
          const ProfileScreen(),
        ],
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        indicatorColor: const Color(0xFFE6F4EC),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: green),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.document_scanner_outlined),
            selectedIcon: Icon(Icons.document_scanner, color: green),
            label: 'Scanner',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history, color: green),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: green),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeContent() {
    const green = Color(0xFF16845B);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFFE6F4EC),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Smart Food Intelligence',
                style: TextStyle(
                  color: Color(0xFF126B4A),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Welcome to AKFOOD',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Hello, $_username',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (_email.isNotEmpty)
                Text(
                  _email,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              const SizedBox(height: 12),
              const Text(
                'Discover food quality, freshness and nutrition '
                'with AI-powered insights.',
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    setState(() => _selectedIndex = 1);
                  },
                  icon: const Icon(Icons.document_scanner_outlined),
                  label: const Text('Start food analysis'),
                  style: FilledButton.styleFrom(
                    backgroundColor: green,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        const Text(
          'Explore AKFOOD',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),

        _featureTile(
          Icons.restaurant,
          'Nutrition',
          'Explore food nutrition estimates',
          const NutritionScreen(),
        ),
        _featureTile(
          Icons.kitchen,
          'Smart Fridge',
          'Track food and best-before dates',
          const SmartFridgeScreen(),
        ),
        _featureTile(
          Icons.menu_book,
          'Recipes',
          'Get ideas from available ingredients',
          const RecipesScreen(),
        ),
        _featureTile(
          Icons.analytics_outlined,
          'Analytics',
          'View your scan statistics',
          const AnalyticsScreen(),
        ),
        _featureTile(
          Icons.picture_as_pdf,
          'PDF Reports',
          'Generate reports from saved scans',
          const PdfReportsScreen(),
        ),
      ],
    );
  }

  Widget _featureTile(
    IconData icon,
    String title,
    String subtitle,
    Widget page,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF16845B)),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        ),
      ),
    );
  }
}

// Retained as a small placeholder widget if needed elsewhere.
class _HomeContent extends StatelessWidget {
  const _HomeContent();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}