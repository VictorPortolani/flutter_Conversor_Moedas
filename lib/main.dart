import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Conversor Awesome API',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: const ColorScheme.dark(
          primary: Colors.greenAccent,
          secondary: Colors.tealAccent,
        ),
      ),
      home: const CurrencyConverterPage(),
    );
  }
}

class CurrencyConverterPage extends StatefulWidget {
  const CurrencyConverterPage({super.key});

  @override
  State<CurrencyConverterPage> createState() => _CurrencyConverterPageState();
}

class _CurrencyConverterPageState extends State<CurrencyConverterPage> {
  Map<String, dynamic> _currencies = {};
  bool _isLoading = true;
  String? _selectedPair;
  final TextEditingController _amountController = TextEditingController();
  double _result = 0.0;

  @override
  void initState() {
    super.initState();
    _fetchCurrencies();
  }

  Future<void> _fetchCurrencies() async {
    try {
      final response = await http.get(
        Uri.parse('https://economia.awesomeapi.com.br/json/all'),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        setState(() {
          _currencies = data;
          if (_currencies.isNotEmpty) {
            _selectedPair = _currencies.keys.first;
          }
          _isLoading = false;
        });
      } else {
        throw Exception('Falha ao conectar com o servidor.');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao carregar dados: $e')),
      );
    }
  }

  void _convert() {
    if (_selectedPair == null || _amountController.text.isEmpty) {
      setState(() {
        _result = 0.0;
      });
      return;
    }

    final double amount = double.tryParse(_amountController.text) ?? 0.0;
    final double bidValue = double.tryParse(_currencies[_selectedPair]['bid'] ?? '0') ?? 0.0;

    setState(() {
      _result = amount * bidValue;
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Conversor de Moedas Global'),
        centerTitle: true,
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.greenAccent))
          : Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    value: _selectedPair,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Selecione a conversão',
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Color(0xFF1E1E1E),
                    ),
                    items: _currencies.keys.map((String key) {
                      return DropdownMenuItem<String>(
                        value: key,
                        child: Text(
                          '${_currencies[key]['name']}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedPair = newValue;
                        _convert();
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  
                  TextField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: _selectedPair != null 
                          ? 'Quantidade em ${_currencies[_selectedPair]['code']}' 
                          : 'Valor',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.calculate_outlined),
                      filled: true,
                      fillColor: const Color(0xFF1E1E1E),
                    ),
                    onChanged: (value) => _convert(),
                  ),
                  const SizedBox(height: 30),
                  
                  if (_selectedPair != null) ...[
                    Card(
                      color: const Color(0xFF1E1E1E),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          children: [
                            Text(
                              'Taxa de Câmbio Atual: 1 ${_currencies[_selectedPair]['code']} = ${_currencies[_selectedPair]['bid']} ${_currencies[_selectedPair]['codein']}',
                              style: TextStyle(fontSize: 14, color: Colors.grey[400]),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Total Convertido',
                              style: TextStyle(fontSize: 14, color: Colors.grey),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${_result.toStringAsFixed(2)} ${_currencies[_selectedPair]['codein']}',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.greenAccent,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}