import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDark = false;

  void _toggleTheme() => setState(() => _isDark = !_isDark);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calculadora',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      darkTheme: ThemeData.dark(),
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      home: TelaPrincipal(onToggleTheme: _toggleTheme, isDark: _isDark),
    );
  }
}

class TelaPrincipal extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDark;

  const TelaPrincipal({super.key, required this.onToggleTheme, required this.isDark});

  @override
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  String _display = '0';
  String _operator = '';
  double _firstOperand = 0;
  bool _isOperatorPressed = false;
  final List<String> _history = [];
  final FocusNode _focusNode = FocusNode();

  void _onButtonPressed(String value) {
    HapticFeedback.selectionClick();
    setState(() {
      if (value == 'C') {
        _display = '0';
        _operator = '';
        _firstOperand = 0;
        _isOperatorPressed = false;
      } else if (value == '⌫') {
        if (_display.length > 1) {
          _display = _display.substring(0, _display.length - 1);
        } else {
          _display = '0';
        }
      } else if (value == '+/-') {
        double currentValue = double.tryParse(_display) ?? 0;
        currentValue = -currentValue;
        _display = currentValue.toString();
      } else if (value == '%') {
        double currentValue = double.tryParse(_display) ?? 0;
        currentValue = currentValue / 100;
        _display = currentValue.toString();
      } else if (value == '+' || value == '-' || value == '*' || value == '/') {
        if (_isOperatorPressed) {
          _operator = value;
        } else {
          _firstOperand = double.tryParse(_display) ?? 0;
          _operator = value;
          _isOperatorPressed = true;
        }
      } else if (value == '=') {
        if (_operator.isNotEmpty) {
          double secondOperand = double.tryParse(_display) ?? 0;
          double result = 0;
          switch (_operator) {
            case '+':
              result = _firstOperand + secondOperand;
              break;
            case '-':
              result = _firstOperand - secondOperand;
              break;
            case '*':
              result = _firstOperand * secondOperand;
              break;
            case '/':
              if (secondOperand != 0) {
                result = _firstOperand / secondOperand;
              } else {
                _display = 'Erro';
                return;
              }
              break;
          }
          // save history
          _history.insert(0, '${_firstOperand.toString()} $_operator ${secondOperand.toString()} = ${result.toString()}');
          _display = result.toString();
          _operator = '';
          _isOperatorPressed = false;
        }
      } else if (value == '.') {
        if (!_display.contains('.')) {
          _display += '.';
        }
      } else if (value == ',') {
        // allow comma as decimal separator (map to dot)
        if (!_display.contains('.')) {
          _display += '.';
        }
      } else {
        if (_isOperatorPressed) {
          _display = value;
          _isOperatorPressed = false;
        } else {
          if (_display == '0' && value != '0') {
            _display = value;
          } else if (_display != '0') {
            _display += value;
          }
        }
      }
    });
  }

  Widget _buildButton(String text) {
    return Expanded(
      child: ElevatedButton(
        onPressed: () => _onButtonPressed(text),
        child: Text(text, style: const TextStyle(fontSize: 40)),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _showHistory() {
    showModalBottomSheet(
      context: context,
      builder: (_) => Container(
        padding: const EdgeInsets.all(12),
        height: 300,
        child: _history.isEmpty
            ? const Center(child: Text('Sem histórico'))
            : ListView.builder(
                itemCount: _history.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(_history[index]),
                  );
                },
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var keyboardListener = KeyboardListener(
      focusNode: _focusNode,
      onKeyEvent: (KeyEvent event){
        final String? char = event.character;
        if (event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.numpadEnter) {
          _onButtonPressed('=');
        } else if (event.logicalKey == LogicalKeyboardKey.backspace) {
          _onButtonPressed('⌫');
        } else if (char != null && char.isNotEmpty) {
          final c = char;
          if (RegExp(r'^[0-9]$').hasMatch(c)) {
            _onButtonPressed(c);
          } else if (c == '.' || c == ',') {
            _onButtonPressed('.');
          } else if (c == '+' || c == '-' || c == '*' || c == '/') {
            _onButtonPressed(c);
          } else if (c == '%') {
            _onButtonPressed('%');
          } else if (c.toLowerCase() == 'c') {
            _onButtonPressed('C');
          } else if (c.toLowerCase() == 'n') {
            _onButtonPressed('+/-');
          }
        }
            },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Calculadora'),
          leading: const Icon(Icons.calculate),
          backgroundColor: const Color.fromARGB(255, 245, 244, 244),
          actions: [
            IconButton(
              icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
              onPressed: widget.onToggleTheme,
              tooltip: 'Alternar tema',
            ),
            IconButton(
              icon: const Icon(Icons.history),
              onPressed: _showHistory,
              tooltip: 'Histórico',
            ),
          ],
        ),
        body: Column(
          children: [
            Container(
              color: Colors.white,
              height: 100,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                reverse: true,
                child: Text(
                  _display,
                  style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            Expanded(
              child: Container(
                color: Colors.transparent,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        _buildButton('C'),
                        _buildButton('⌫'),
                        _buildButton('%'),
                        _buildButton('/'),
                      ],
                    ),
                    Row(
                      children: [
                        _buildButton('7'),
                        _buildButton('8'),
                        _buildButton('9'),
                        _buildButton('*'),
                      ],
                    ),
                    Row(
                      children: [
                        _buildButton('4'),
                        _buildButton('5'),
                        _buildButton('6'),
                        _buildButton('-'),
                      ],
                    ),
                    Row(
                      children: [
                        _buildButton('1'),
                        _buildButton('2'),
                        _buildButton('3'),
                        _buildButton('+'),
                      ],
                    ),
                    Row(
                      children: [
                        _buildButton('0'),
                        _buildButton(','),
                        _buildButton('+/-'),
                        _buildButton('='),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return keyboardListener;
  }
}
