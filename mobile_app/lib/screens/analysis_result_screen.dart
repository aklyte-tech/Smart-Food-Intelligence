import 'package:material_ui/material_ui.dart';

class AnalysisResultScreen extends StatelessWidget {
  const AnalysisResultScreen({super.key, required this.analysis});
  final Map<String, dynamic> analysis;

  static const Color green = Color(0xFF126B4A);
  static const Color paleGreen = Color(0xFFEAF5EE);

  @override
  Widget build(BuildContext context) {
    final score = analysis['visual_quality_score'];
    final scoreValue = score is num ? score.toInt() : null;
    final grade = analysis['quality_grade']?.toString() ?? 'Unable to assess';

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF8),
      appBar: AppBar(
        title: const Text('Analysis report'),
        backgroundColor: const Color(0xFFF7FAF8),
        foregroundColor: const Color(0xFF173D2D),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F6848), Color(0xFF21865C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('FREZO  /  SMART FOOD INTELLIGENCE',
                style: TextStyle(color: Colors.white70, fontSize: 11,
                  letterSpacing: 1.1, fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              Text(_value('food_identified', 'Food not identified'),
                style: const TextStyle(color: Colors.white, fontSize: 25,
                  fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              Text(_value('food_category', 'Category unavailable'),
                style: const TextStyle(color: Colors.white70, fontSize: 14)),
              const SizedBox(height: 20),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(scoreValue == null ? 'N/A' : '$scoreValue',
                  style: const TextStyle(color: Colors.white, fontSize: 42,
                    fontWeight: FontWeight.w800, height: 1)),
                const Padding(
                  padding: EdgeInsets.only(bottom: 5, left: 5),
                  child: Text('/ 100 visual score',
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white38),
                  ),
                  child: Text(grade, style: const TextStyle(color: Colors.white,
                    fontWeight: FontWeight.w700)),
                ),
              ]),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: scoreValue == null ? 0 : scoreValue / 100,
                  minHeight: 7,
                  backgroundColor: Colors.white24,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              const SizedBox(height: 8),
              const Text('Appearance-based estimate, not a food-safety score.',
                style: TextStyle(color: Colors.white70, fontSize: 11)),
            ]),
          ),
          const SizedBox(height: 18),
          _SectionCard(title: 'Quality overview', icon: Icons.insights_outlined, children: [
            _InfoLine(label: 'Freshness', value: _value('freshness_assessment')),
            _InfoLine(label: 'Ripeness stage', value: _value('ripeness_stage')),
            _InfoLine(label: 'Ripeness details', value: _value('ripeness_assessment')),
            _InfoLine(label: 'Confidence', value: _value('confidence', 'Not provided')),
            const SizedBox(height: 8),
            Text(_value('quality_summary'),
              style: const TextStyle(height: 1.45, color: Color(0xFF42564A))),
          ]),
          _SectionCard(title: 'Visible observations', icon: Icons.visibility_outlined,
            children: [_BulletList(values: analysis['visible_observations'])]),
          _SectionCard(title: 'Visible defects', icon: Icons.search_off_outlined,
            children: [_DefectList(values: analysis['defect_details'])]),
          _SectionCard(title: 'Storage guidance', icon: Icons.kitchen_outlined,
            children: [_BulletList(values: analysis['storage_guidance'])]),
          _SectionCard(title: 'Suggested use', icon: Icons.restaurant_outlined,
            children: [Text(_value('suggested_use'), style: const TextStyle(height: 1.45))]),
          _SectionCard(title: 'Recommendations', icon: Icons.lightbulb_outline,
            children: [_BulletList(values: analysis['recommendations'])]),
          _SectionCard(title: 'Analysis limitations', icon: Icons.info_outline,
            children: [_BulletList(values: analysis['limitations'])]),
          Container(
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF5E5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF0D9AC)),
            ),
            child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.health_and_safety_outlined, color: Color(0xFF95631C)),
              SizedBox(width: 10),
              Expanded(child: Text(
                'Food safety notice: This is a visual AI estimate only. A photograph cannot '
                'confirm food safety, detect all contamination or internal spoilage, or '
                'determine exact shelf life. Do not rely on this report alone to decide '
                'whether food is safe to consume.',
                style: TextStyle(fontSize: 12, height: 1.45, color: Color(0xFF684B20)),
              )),
            ]),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Analyze another image'),
            style: OutlinedButton.styleFrom(
              foregroundColor: green,
              side: const BorderSide(color: green),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  String _value(String key, [String fallback = 'Not available']) {
    final value = analysis[key];
    if (value == null || value.toString().trim().isEmpty) return fallback;
    return value.toString();
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.icon, required this.children});
  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFE5EEE8)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(icon, color: AnalysisResultScreen.green, size: 20),
        const SizedBox(width: 9),
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800,
          color: Color(0xFF173D2D))),
      ]),
      const SizedBox(height: 13),
      ...children,
    ]),
  );
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 112, child: Text(label,
        style: const TextStyle(color: Colors.black54, fontSize: 12))),
      Expanded(child: Text(value,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
    ]),
  );
}

class _BulletList extends StatelessWidget {
  const _BulletList({required this.values});
  final dynamic values;

  @override
  Widget build(BuildContext context) {
    final items = values is List ? values : const [];
    if (items.isEmpty) {
      return const Text('No information available.',
        style: TextStyle(color: Colors.black54));
    }
    return Column(children: items.map<Widget>((item) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(padding: EdgeInsets.only(top: 6),
          child: Icon(Icons.circle, size: 6, color: AnalysisResultScreen.green)),
        const SizedBox(width: 9),
        Expanded(child: Text(item.toString(), style: const TextStyle(height: 1.4))),
      ]),
    )).toList());
  }
}

class _DefectList extends StatelessWidget {
  const _DefectList({required this.values});
  final dynamic values;

  @override
  Widget build(BuildContext context) {
    final items = values is List ? values : const [];
    if (items.isEmpty) return const Text('No clear visible defects reported.');
    return Column(children: items.map<Widget>((item) {
      final data = item is Map ? item : {'defect': item};
      final severity = data['severity']?.toString() ?? 'Unclear';
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF7FAF8),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(data['defect']?.toString() ?? 'Visible issue',
            style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 5),
          Text('Severity: $severity  |  ${data['location'] ?? 'Location unclear'}',
            style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ]),
      );
    }).toList());
  }
}
