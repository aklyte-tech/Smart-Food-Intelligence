import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_service.dart';
import 'analysis_result_screen.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});
  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final ImagePicker _picker = ImagePicker();
  XFile? _selectedImage;
  Uint8List? _imageBytes;
  bool _uploading = false;
  bool _analyzing = false;
  int? _uploadedImageId;
  Map<String, dynamic>? _analysis;

  
Future<void> _chooseImage(ImageSource source) async {
  try {
    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 2000,
    );

    if (picked == null) return;

    final bytes = await picked.readAsBytes();

    if (bytes.isEmpty) {
      _showMessage('The selected image is empty.');
      return;
    }

    if (bytes.length > 10 * 1024 * 1024) {
      _showMessage('Image size must be 10 MB or less.');
      return;
    }

    final extension = picked.name.split('.').last.toLowerCase();
    final mimeType = picked.mimeType?.toLowerCase();

    final validExtension = ['jpg', 'jpeg', 'png', 'webp']
        .contains(extension);

    final validMimeType = [
      'image/jpeg',
      'image/png',
      'image/webp',
    ].contains(mimeType);

    if (!validExtension && !validMimeType) {
      _showMessage('Choose a JPEG, JPG, PNG, or WEBP image.');
      return;
    }

    if (!mounted) return;

    setState(() {
      _selectedImage = picked;
      _imageBytes = bytes;
      _uploadedImageId = null;
      _analysis = null;
    });

  } catch (e) {
    if (!mounted) return;
    _showMessage('Could not select image: $e');
  }
}


  Future<void> _upload() async {
    if (_selectedImage == null || _imageBytes == null || _uploading) {
      return;
    }
    setState(() => _uploading = true);
    try {
      final result = await AuthService.uploadFoodImage(bytes: _imageBytes!, filename: _selectedImage!.name);
      if (!mounted) return;
      setState(() => _uploadedImageId = result['id'] as int);
      _showMessage('Image uploaded. You can now analyze it.');
    } catch (e) {
      if (!mounted) return;
      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _analyze() async {
    final id = _uploadedImageId;
    if (id == null || _analyzing) return;
    setState(() => _analyzing = true);
    try {
      final response = await AuthService.analyzeFoodImage(id);
      if (!mounted) return;
      final analysis = Map<String, dynamic>.from(response['analysis'] as Map);
      setState(() => _analysis = analysis);
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AnalysisResultScreen(analysis: analysis),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _analyzing = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Food analysis')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 250,
            decoration: BoxDecoration(
              color: const Color(0xFFE6F4EC),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFD5E9DC)),
            ),
            clipBehavior: Clip.antiAlias,
            child: _selectedImage == null
              ? const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.add_photo_alternate_outlined, size: 62, color: Color(0xFF16845B)),
                  SizedBox(height: 12),
                  Text('Choose a food image', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
                  SizedBox(height: 6),
                  Text('Select from gallery or take a photo'),
                ])
              : Image.memory(_imageBytes!, fit: BoxFit.contain, width: double.infinity),
          ),
          const SizedBox(height: 8),
          const Text('Supported formats: JPEG, JPG, PNG, WEBP • Maximum size: 10 MB',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.black54)),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: OutlinedButton.icon(
              onPressed: (_uploading || _analyzing) ? null : () => _chooseImage(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined), label: const Text('Gallery'),
            )),
            const SizedBox(width: 10),
            Expanded(child: OutlinedButton.icon(
              onPressed: (_uploading || _analyzing) ? null : () => _chooseImage(ImageSource.camera),
              icon: const Icon(Icons.camera_alt_outlined), label: const Text('Camera'),
            )),
          ]),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _selectedImage == null || _uploading || _analyzing ? null : _upload,
            icon: _uploading
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.cloud_upload_outlined),
            label: Text(_uploading ? 'Uploading...' : 'Upload image'),
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF16845B),
              padding: const EdgeInsets.symmetric(vertical: 14)),
          ),
          if (_uploadedImageId != null) ...[
            const SizedBox(height: 10),
            Text('Uploaded image ID: $_uploadedImageId',
              style: const TextStyle(color: Color(0xFF126B4A), fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: _analyzing ? null : _analyze,
              icon: _analyzing
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.auto_awesome),
              label: Text(_analyzing ? 'Analyzing with FREZO AI...' : 'Analyze with FREZO AI'),
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF126B4A),
                padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
          ],
          if (_analysis != null) ...[
            const SizedBox(height: 22),
            const Text('FREZO AI results', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            _QualityScoreCard(
              score: _analysis!['visual_quality_score'],
              grade: _analysis!['quality_grade']?.toString() ?? 'Unable to assess',
            ),
            _ResultCard(title: 'Food identified', value: _analysis!['food_identified']),
            _ResultCard(title: 'Food category', value: _analysis!['food_category']),
            _ResultCard(title: 'Freshness estimate', value: _analysis!['freshness_assessment']),
            _ResultCard(title: 'Ripeness stage', value: _analysis!['ripeness_stage']),
            _ResultCard(title: 'Ripeness details', value: _analysis!['ripeness_assessment']),
            _ResultCard(title: 'Quality summary', value: _analysis!['quality_summary']),
            _ResultCard(title: 'Suggested use', value: _analysis!['suggested_use']),
            _ResultCard(title: 'Confidence', value: _analysis!['confidence']),
            _ResultListCard(title: 'Visible observations', values: _analysis!['visible_observations']),
            _DefectDetailsCard(defects: _analysis!['defect_details']),
            _ResultListCard(title: 'Storage guidance', values: _analysis!['storage_guidance']),
            _ResultListCard(title: 'Recommendations', values: _analysis!['recommendations']),
            _ResultListCard(title: 'Limitations', values: _analysis!['limitations']),
            const SizedBox(height: 12),
            const Text(
              'Important: These are visual AI estimates only. An image cannot confirm food safety, '
              'detect all spoilage or contamination, or determine exact shelf life. Inspect food '
              'carefully and follow appropriate food-safety guidance.',
              style: TextStyle(fontSize: 12, height: 1.45, color: Colors.black54),
            ),
          ],
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _QualityScoreCard extends StatelessWidget {
  const _QualityScoreCard({required this.score, required this.grade});
  final dynamic score;
  final String grade;

  @override
  Widget build(BuildContext context) {
    final numericScore = score is num ? score.toInt() : null;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Visual quality estimate',
              style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF126B4A))),
            const SizedBox(height: 5),
            Text(grade, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text('Appearance-based estimate only',
              style: TextStyle(fontSize: 11, color: Colors.black54)),
          ])),
          if (numericScore != null)
            SizedBox(
              width: 66, height: 66,
              child: Stack(alignment: Alignment.center, children: [
                CircularProgressIndicator(value: numericScore / 100, strokeWidth: 7,
                  backgroundColor: const Color(0xFFE1EDE6),
                  color: const Color(0xFF16845B)),
                Text('$numericScore', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              ]),
            )
          else
            const Text('N/A', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        ]),
      ),
    );
  }
}

class _DefectDetailsCard extends StatelessWidget {
  const _DefectDetailsCard({required this.defects});
  final dynamic defects;

  @override
  Widget build(BuildContext context) {
    final items = defects is List ? defects : const [];
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Defect details',
            style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF126B4A))),
          const SizedBox(height: 7),
          if (items.isEmpty) const Text('No clear visible defects reported')
          else ...items.map<Widget>((item) {
            final defect = item is Map ? item : <String, dynamic>{'defect': item};
            return Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(defect['defect']?.toString() ?? 'Visible issue',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
                Text('Severity: ${defect['severity'] ?? 'Unclear'} · ${defect['location'] ?? 'Location not clear'}',
                  style: const TextStyle(fontSize: 12, color: Colors.black54)),
              ]),
            );
          }),
        ]),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.title, required this.value});
  final String title;
  final dynamic value;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 9),
    child: Padding(
      padding: const EdgeInsets.all(15),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF126B4A))),
        const SizedBox(height: 5),
        Text(value?.toString().isNotEmpty == true ? value.toString() : 'Not available'),
      ]),
    ),
  );
}

class _ResultListCard extends StatelessWidget {
  const _ResultListCard({required this.title, required this.values});
  final String title;
  final dynamic values;

  @override
  Widget build(BuildContext context) {
    final items = values is List ? values : const [];
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF126B4A))),
          const SizedBox(height: 5),
          if (items.isEmpty) const Text('None reported / not available')
          else ...items.map<Widget>((item) => Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('•  '), Expanded(child: Text(item.toString())),
            ]),
          )),
        ]),
      ),
    );
  }
}
