import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  runApp(const TipCalculatorApp());
}

class TipCalculatorApp extends StatelessWidget {
  const TipCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tareyton Tip Calc',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const TipCalculatorPage(),
    );
  }
}

class TipCalculatorPage extends StatefulWidget {
  const TipCalculatorPage({super.key});

  @override
  State<TipCalculatorPage> createState() => _TipCalculatorPageState();
}

class _TipCalculatorPageState extends State<TipCalculatorPage> {
  final TextEditingController _netController = TextEditingController();
  final TextEditingController _taxController = TextEditingController();

  String _appVersion = '';
  double _tipAmount = 0.0;
  double _totalAmount = 0.0;
  double _netTaxAmount = 0.0;
  double _selectedPercentage = 0.0;

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      _appVersion = info.version;
    });
  }

  void _calculateTip(double percentage) {
    final double net = double.tryParse(_netController.text) ?? 0.0;
    final double tax = double.tryParse(_taxController.text) ?? 0.0;

    setState(() {
      _selectedPercentage = percentage;
      _tipAmount = net * (percentage / 100);
      _netTaxAmount = net + tax;
      _totalAmount = _netTaxAmount + _tipAmount;
    });
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copied to clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tareyton Tip Calculator'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _netController,
                      decoration: const InputDecoration(
                        labelText: 'Net Amount (Pre-tax)',
                        prefixText: '\$ ',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => _calculateTip(_selectedPercentage),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _taxController,
                      decoration: const InputDecoration(
                        labelText: 'Tax Amount',
                        prefixText: '\$ ',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => _calculateTip(_selectedPercentage),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildTipButton(10),
                        _buildTipButton(15),
                        _buildTipButton(20),
                      ],
                    ),
                    const SizedBox(height: 32),
                    if (_selectedPercentage > 0) ...[
                      _buildResultCard(
                        'Tip ($_selectedPercentage%)',
                        _tipAmount,
                        Colors.teal.shade50,
                      ),
                      const SizedBox(height: 16),
                      _buildResultCard(
                        'Total (Net + Tax + Tip)',
                        _totalAmount,
                        Colors.teal.shade100,
                        isTotal: true,
                      ),
                      const SizedBox(height: 8),
                      _buildResultCard(
                        'Checksum (Net + Tax)',
                        _netTaxAmount,
                        Colors.grey.shade50,
                        isTotal: false,
                        lowContrast: true,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                _netController.clear();
                _taxController.clear();
                setState(() {
                  _tipAmount = 0.0;
                  _totalAmount = 0.0;
                  _netTaxAmount = 0.0;
                  _selectedPercentage = 0.0;
                });
              },
              icon: const Icon(Icons.clear_all),
              label: const Text('Clear All'),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.red,
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                _appVersion.isNotEmpty ? 'v$_appVersion' : '',
                style: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTipButton(double percentage) {
    final bool isSelected = _selectedPercentage == percentage;
    return ElevatedButton(
      onPressed: () => _calculateTip(percentage),
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? Colors.teal : null,
        foregroundColor: isSelected ? Colors.white : null,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text('${percentage.toInt()}%'),
    );
  }

  Widget _buildResultCard(String title, double amount, Color bgColor, {bool isTotal = false, bool lowContrast = false}) {
    final String formattedAmount = amount.toStringAsFixed(2);
    return Card(
      color: bgColor,
      elevation: lowContrast ? 0 : (isTotal ? 4 : 1),
      child: ListTile(
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: lowContrast ? Colors.grey.shade600 : null,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '\$$formattedAmount',
              style: TextStyle(
                fontSize: isTotal ? 24 : 20,
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
                color: lowContrast ? Colors.grey.shade500 : Colors.teal.shade900,
              ),
            ),
            IconButton(
              icon: Icon(Icons.copy, size: 20, color: lowContrast ? Colors.grey.shade400 : null),
              onPressed: () => _copyToClipboard(formattedAmount, title),
              tooltip: 'Copy amount',
            ),
          ],
        ),
      ),
    );
  }
}
