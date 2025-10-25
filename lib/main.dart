import 'package:flutter/material.dart';

void main() {
  runApp(const BMICalculatorApp());
}

class BMICalculatorApp extends StatelessWidget {
  const BMICalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BMI Calculator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const BMIScreen(),
    );
  }
}

enum WeightUnit { kg, lb }
enum HeightUnit { cm, m, ftIn }

class BMIScreen extends StatefulWidget {
  const BMIScreen({super.key});

  @override
  State<BMIScreen> createState() => _BMIScreenState();
}

class _BMIScreenState extends State<BMIScreen> {
  // Controllers
  final TextEditingController _weightCtrl = TextEditingController();
  final TextEditingController _heightCtrl = TextEditingController(); // for cm OR m
  final TextEditingController _feetCtrl = TextEditingController();
  final TextEditingController _inchCtrl = TextEditingController();

  WeightUnit _weightUnit = WeightUnit.kg;
  HeightUnit _heightUnit = HeightUnit.cm;

  double? _bmi;
  String? _category;

  @override
  void dispose() {
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _feetCtrl.dispose();
    _inchCtrl.dispose();
    super.dispose();
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Optional UX: auto-carry inches to feet if >= 12
  void _autoCarryInches(String value) {
    final v = double.tryParse(value);
    if (v == null) return;
    if (v >= 12) {
      final addedFeet = v ~/ 12; // integer division
      final remainderInches = v - (addedFeet * 12);
      final feet = int.tryParse(_feetCtrl.text) ?? 0;
      _feetCtrl.text = (feet + addedFeet).toString();
      // keep up to 2 decimal places for inches remainder
      _inchCtrl.text = remainderInches.toStringAsFixed(
        remainderInches % 1 == 0 ? 0 : 2,
      );
      _inchCtrl.selection = TextSelection.fromPosition(
        TextPosition(offset: _inchCtrl.text.length),
      );
      _showSnack('Inches carried to feet automatically.');
    }
  }

  void _calculateBMI() {
    // reset
    setState(() {
      _bmi = null;
      _category = null;
    });

    // Parse weight
    final weightRaw = double.tryParse(_weightCtrl.text.trim());
    if (weightRaw == null || weightRaw <= 0) {
      _showSnack('Please enter a valid weight (> 0).');
      return;
    }

    // Convert weight to kg if needed
    final weightKg = _weightUnit == WeightUnit.kg
        ? weightRaw
        : weightRaw * 0.45359237; // lb → kg

    // Parse height
    double? meters;
    switch (_heightUnit) {
      case HeightUnit.cm:
        final hCm = double.tryParse(_heightCtrl.text.trim());
        if (hCm == null || hCm <= 0) {
          _showSnack('Please enter a valid height in centimeters (> 0).');
          return;
        }
        meters = hCm / 100.0;
        break;
      case HeightUnit.m:
        final hM = double.tryParse(_heightCtrl.text.trim());
        if (hM == null || hM <= 0) {
          _showSnack('Please enter a valid height in meters (> 0).');
          return;
        }
        meters = hM;
        break;
      case HeightUnit.ftIn:
        final feet = double.tryParse(_feetCtrl.text.trim()) ?? 0.0;
        final inches = double.tryParse(_inchCtrl.text.trim()) ?? 0.0;
        if (feet <= 0 && inches <= 0) {
          _showSnack('Please enter a valid height in feet and inches.');
          return;
        }
        final totalInches = feet * 12 + inches;
        meters = totalInches * 0.0254; // inch → meter
        break;
    }

    if (meters == null || meters <= 0) {
      _showSnack('Height must be greater than 0.');
      return;
    }

    final bmi = weightKg / (meters * meters);
    final category = _bmiCategory(bmi);

    setState(() {
      _bmi = bmi;
      _category = category;
    });
  }

  String _bmiCategory(double bmi) {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25.0) return 'Normal';
    if (bmi < 30.0) return 'Overweight';
    return 'Obese';
  }

  Color _categoryColor(String? category) {
    switch (category) {
      case 'Underweight':
        return Colors.blue; // Blue
      case 'Normal':
        return Colors.green; // Green
      case 'Overweight':
        return Colors.orange; // Orange
      case 'Obese':
        return Colors.red; // Red
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('BMI Calculator'),
        backgroundColor: cs.primaryContainer,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                side: BorderSide(color: cs.outlineVariant),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Input',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    // Weight
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _weightCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Weight',
                              hintText: 'e.g., 70.5',
                              suffixText: '',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        SegmentedButton<WeightUnit>(
                          segments: const [
                            ButtonSegment(value: WeightUnit.kg, label: Text('kg')),
                            ButtonSegment(value: WeightUnit.lb, label: Text('lb')),
                          ],
                          selected: {_weightUnit},
                          onSelectionChanged: (s) => setState(() => _weightUnit = s.first),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Height
                    Row(
                      children: [
                        const Text('Height:'),
                        const SizedBox(width: 12),
                        SegmentedButton<HeightUnit>(
                          segments: const [
                            ButtonSegment(value: HeightUnit.cm, label: Text('cm')),
                            ButtonSegment(value: HeightUnit.m, label: Text('m')),
                            ButtonSegment(value: HeightUnit.ftIn, label: Text('ft + in')),
                          ],
                          selected: {_heightUnit},
                          onSelectionChanged: (s) => setState(() {
                            _heightUnit = s.first;
                            _heightCtrl.clear();
                            _feetCtrl.clear();
                            _inchCtrl.clear();
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_heightUnit == HeightUnit.cm || _heightUnit == HeightUnit.m)
                      TextField(
                        controller: _heightCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: _heightUnit == HeightUnit.cm ? 'Height (cm)' : 'Height (m)',
                          hintText: _heightUnit == HeightUnit.cm ? 'e.g., 170' : 'e.g., 1.72',
                        ),
                      ),
                    if (_heightUnit == HeightUnit.ftIn)
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _feetCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Feet (ft)',
                                hintText: 'e.g., 5',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _inchCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Inches (in)',
                                hintText: 'e.g., 7.5',
                              ),
                              onChanged: _autoCarryInches,
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      icon: const Icon(Icons.calculate),
                      label: const Text('Calculate BMI'),
                      onPressed: _calculateBMI,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Result Card
            if (_bmi != null && _category != null)
              _ResultCard(bmi: _bmi!, category: _category!, color: _categoryColor(_category)),
            if (_bmi == null && _category == null)
              const _HintCard(),
            const SizedBox(height: 16),
            // const _ExamplesCard(),
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final double bmi;
  final String category;
  final Color color;
  const _ResultCard({required this.bmi, required this.category, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: color, width: 1.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Result',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                Chip(
                  label: Text(category,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  backgroundColor: color,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'BMI: ${bmi.toStringAsFixed(1)}',
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              _categoryDescription(category),
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            )
          ],
        ),
      ),
    );
  }

  static String _categoryDescription(String c) {
    switch (c) {
      case 'Underweight':
        return 'BMI < 18.5 — Underweight (Blue)';
      case 'Normal':
        return '18.5 ≤ BMI < 25.0 — Normal (Green)';
      case 'Overweight':
        return '25.0 ≤ BMI < 30.0 — Overweight (Orange)';
      case 'Obese':
        return 'BMI ≥ 30.0 — Obese (Red)';
      default:
        return '';
    }
  }
}

class _HintCard extends StatelessWidget {
  const _HintCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Result', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            SizedBox(height: 8),
            Text('Enter your weight and height, then tap Calculate BMI.'),
          ],
        ),
      ),
    );
  }
}

class _ExamplesCard extends StatelessWidget {
  const _ExamplesCard();

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outlineVariant;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: outline),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Examples (Test against your app)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            SizedBox(height: 8),
            Text('• 70 kg, 170 cm → BMI ≈ 24.2, Normal (Green)'),
            Text('• 155 lb, 5′7″ → BMI ≈ 24.3, Normal (Green)'),
            Text('• 95 kg, 165 cm → BMI ≈ 34.9, Obese (Red)'),
          ],
        ),
      ),
    );
  }
}
