import 'package:material_ui/material_ui.dart';
import '../services/auth_service.dart';
import 'analysis_result_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<Map<String, dynamic>>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _historyFuture = AuthService.getFoodImageHistory();
  }

  void _reload() {
    setState(() => _historyFuture = AuthService.getFoodImageHistory());
  }

  Future<void> _delete(Map<String, dynamic> item) async {
    final id = item['id'];
    if (id is! int) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete scan?'),
        content: const Text('This removes the uploaded image and its saved report.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await AuthService.deleteFoodImage(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Scan deleted.')));
      _reload();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  String _date(dynamic value) {
    if (value == null) return 'Date unavailable';
    final parsed = DateTime.tryParse(value.toString())?.toLocal();
    if (parsed == null) return 'Date unavailable';
    final d = parsed.day.toString().padLeft(2, '0');
    final m = parsed.month.toString().padLeft(2, '0');
    return '$d/$m/${parsed.year}  ${parsed.hour.toString().padLeft(2, '0')}:${parsed.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF7FAF8),
    appBar: AppBar(
      title: const Text('Analysis history'),
      backgroundColor: const Color(0xFFF7FAF8),
      foregroundColor: const Color(0xFF173D2D),
      actions: [IconButton(onPressed: _reload, tooltip: 'Refresh', icon: const Icon(Icons.refresh))],
    ),
    body: FutureBuilder<List<Map<String, dynamic>>>(
      future: _historyFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('Could not load your history.'),
              const SizedBox(height: 12),
              FilledButton(onPressed: _reload, child: const Text('Try again')),
            ]),
          ));
        }
        final items = snapshot.data ?? [];
        if (items.isEmpty) {
          return const Center(child: Padding(
            padding: EdgeInsets.all(28),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.photo_library_outlined, size: 52, color: Color(0xFF16845B)),
              SizedBox(height: 14),
              Text('No scans yet', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
              SizedBox(height: 6),
              Text('Your uploaded images and saved AI reports will appear here.', textAlign: TextAlign.center),
            ]),
          ));
        }
        return RefreshIndicator(
          onRefresh: () async => _reload(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = items[index];
              final analysis = item['analysis_result'];
              final hasReport = analysis is Map<String, dynamic> && analysis.isNotEmpty;
              final name = hasReport
                  ? (analysis['food_identified']?.toString() ?? 'Food scan')
                  : (item['original_name']?.toString() ?? 'Food scan');
              final score = hasReport ? analysis['visual_quality_score'] : null;
              final subtitle = hasReport
                  ? 'Score: ${score is num ? score.toInt() : 'N/A'} / 100  •  ${analysis['quality_grade'] ?? 'Report saved'}'
                  : (item['analysis_status'] == 'failed' ? 'Analysis failed' : 'Uploaded • Not analyzed');
              return Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFFE5EEE8))),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE6F4EC),
                    child: Icon(Icons.restaurant_outlined, color: Color(0xFF16845B)),
                  ),
                  title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text('${_date(item['uploaded_at'])}\n$subtitle'),
                  ),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) { if (value == 'delete') _delete(item); },
                    itemBuilder: (_) => const [PopupMenuItem(value: 'delete', child: Text('Delete'))],
                  ),
                  onTap: hasReport
                      ? () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => AnalysisResultScreen(analysis: Map<String, dynamic>.from(analysis))))
                      : null,
                ),
              );
            },
          ),
        );
      },
    ),
  );
}
