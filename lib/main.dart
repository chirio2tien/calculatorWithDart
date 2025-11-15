import 'package:flutter/material.dart';
import 'src/controller.dart';

void main() {
  runApp(const RootApp());
}

// App ở mức root là Stateful để đổi ThemeMode
class RootApp extends StatefulWidget {
  const RootApp({super.key});

  @override
  State<RootApp> createState() => _RootAppState();
}

class _RootAppState extends State<RootApp> {
  ThemeMode _mode = ThemeMode.dark;

  void _toggleTheme() {
    setState(() {
      _mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorPrimary = const Color(0xFF00D1FF);
    final colorAccent = const Color(0xFFFF8A00);

    final dark = ThemeData(
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colorPrimary,
        brightness: Brightness.dark,
        primary: colorPrimary,
        secondary: colorAccent,
        surface: const Color(0xFF0F1016),
      ),
      scaffoldBackgroundColor: const Color(0xFF0F1016),
      useMaterial3: true,
    );

    final light = ThemeData(
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colorPrimary,
        brightness: Brightness.light,
        primary: colorPrimary,
        secondary: colorAccent,
        surface: const Color(0xFFF6F7FB),
      ),
      scaffoldBackgroundColor: const Color(0xFFF6F7FB),
      useMaterial3: true,
    );

    return MaterialApp(
      title: 'Calculator VIPPRO',
      debugShowCheckedModeBanner: false,
      themeMode: _mode,
      theme: light,
      darkTheme: dark,
      home: CalculatorPage(onToggleTheme: _toggleTheme),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key, required this.onToggleTheme});
  final VoidCallback onToggleTheme;

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  final controller = CalculatorController(locale: 'vi_VN');

  final TextEditingController _exprController = TextEditingController();
  bool _advancedMode = false;

  @override
  void initState() {
    super.initState();
    _syncFromController();
  }

  void _syncFromController() {
    _exprController.text = controller.displayExpression;
    _exprController.selection =
        TextSelection.collapsed(offset: _exprController.text.length);
  }

  int get _cursorIndex =>
      _exprController.selection.baseOffset.clamp(0, _exprController.text.length);

  void _syncUserInputToController() {
    // ghi lại biểu thức user sửa trực tiếp
    final text = _exprController.text;

    controller.clearEntry();
    controller
      ..clearEntry()
      ..clearAll(); // clear hết rồi set expression mới
    //  dùng insertAtCursor cả chuỗi
    for (int i = 0; i < text.length; i++) {
      controller.insertAtCursor(text[i], i);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        bottom: true,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                cs.secondary.withValues(alpha: isDark ? 0.05 : 0.12),
                cs.primary.withValues(alpha: isDark ? 0.05 : 0.12),
                Colors.transparent,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              children: [
                const SizedBox(height: 8),
                _Header(onToggleTheme: widget.onToggleTheme),
                const SizedBox(height: 12),
                _Display(
                  controller: _exprController,
                  preview: controller.displayPreview,
                  onChanged: (_) {
                    // mỗi lần user gõ, chỉ update preview khi cần
                    _syncUserInputToController();
                    setState(() {
                      controller.updatePreview();
                    });
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      _advancedMode ? 'Chế độ nâng cao' : 'Cơ bản',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: isDark ? Colors.white70 : Colors.black54,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Bật/tắt phím nâng cao',
                      onPressed: () {
                        setState(() {
                          _advancedMode = !_advancedMode;
                        });
                      },
                      icon: Icon(
                        _advancedMode
                            ? Icons.fullscreen_exit
                            : Icons.fullscreen,
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: Column(
                    children: [
                      if (_advancedMode)
                        _AdvancedRow(onTap: _handleKey),
                      Expanded(
                        child: _Keypad(
                          onTap: _handleKey,
                          compact: _advancedMode,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleKey(String key) {
    setState(() {
      _syncUserInputToController();
      final cursor = _cursorIndex;

      switch (key) {
        case 'C':
          controller.clearAll();
          break;
        case 'CE':
          controller.clearEntry();
          break;
        case '⌫':
          controller.backspaceAtCursor(cursor);
          break;
        case '+/−':
          controller.toggleSignAtCursor(cursor);
          break;
        case '%':
          controller.percentAtCursor();
          break;
        case '.':
          controller.inputDotAtCursor(cursor);
          break;
        case '+':
        case '−':
        case '×':
        case '÷':
          controller.insertAtCursor(
            key == '×'
                ? '*'
                : key == '÷'
                    ? '/'
                    : key == '−'
                        ? '-'
                        : key,
            cursor,
          );
          break;
        case '=':
          controller.evaluate();
          break;

        // phím nâng cao
        case 'sin':
          controller.insertAtCursor('sin(', cursor);
          break;
        case 'cos':
          controller.insertAtCursor('cos(', cursor);
          break;
        case 'tan':
          controller.insertAtCursor('tan(', cursor);
          break;
        case 'x²':
          controller.insertAtCursor('^2', cursor);
          break;
        case 'x^y':
          controller.insertAtCursor('^', cursor);
          break;
        case '√x':
          controller.insertAtCursor('√(', cursor);
          break;
        case 'π':
          controller.insertAtCursor('π', cursor);
          break;
        case 'e':
          controller.insertAtCursor('e', cursor);
          break;
        case '(':
        case ')':
          controller.insertAtCursor(key, cursor);
          break;

        default:
          if (RegExp(r'^\d$').hasMatch(key)) {
            controller.inputDigitAtCursor(key, cursor);
          }
      }

      controller.updatePreview();
      _syncFromController();
    });
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onToggleTheme});
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: cs.surface.withValues(alpha: isDark ? 0.4 : 0.8),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: cs.primary.withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              const SizedBox(width: 8),
              Text(
                'Calculator VIP của Neti đẹp trai',
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        Container(
          decoration: BoxDecoration(
            color: isDark ? Colors.white : Colors.black,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: cs.primary.withValues(alpha: 0.25),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: IconButton(
            tooltip: 'Đổi nền sáng/tối',
            onPressed: onToggleTheme,
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: isDark ? Colors.black : Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _Display extends StatelessWidget {
  const _Display({
    required this.controller,
    required this.preview,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String preview;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            cs.surface.withValues(alpha: isDark ? 0.18 : 0.6),
            cs.surface.withValues(alpha: isDark ? 0.45 : 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: cs.primary.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(
            color: cs.primary.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 52,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: SizedBox(
                width: MediaQuery.of(context).size.width - 64,
                child: TextField(
                  controller: controller,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style:
                      Theme.of(context).textTheme.displayLarge?.copyWith(
                            color:
                                isDark ? Colors.white : Colors.black,
                          ),
                  onChanged: onChanged,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (preview.isNotEmpty)
            Opacity(
              opacity: 0.85,
              child: Text(
                preview,
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color:
                          isDark ? Colors.white70 : Colors.black54,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AdvancedRow extends StatelessWidget {
  const _AdvancedRow({required this.onTap});
  final void Function(String) onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final style = ElevatedButton.styleFrom(
      elevation: 0,
      backgroundColor:
          isDark ? cs.surface.withValues(alpha: 0.7) : cs.primary.withValues(alpha: 0.06),
      foregroundColor: isDark ? Colors.white : Colors.black87,
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      side: BorderSide(
        color: isDark ? Colors.white.withOpacity(0.27) : cs.primary.withOpacity(0.3), width: 1,
      ),
    );

    final labels = [
      'sin',
      'cos',
      'tan',
      'x²',
      'x^y',
      '√x',
      '(',
      ')',
      'π',
      'e',
    ];

    return SizedBox(
      height: 46,
      child: Row(
        children: [
          for (final label in labels)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: ElevatedButton(
                  style: style,
                  onPressed: () => onTap(label),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({required this.onTap, required this.compact});
  final void Function(String) onTap;
  final bool compact;

  bool _isDigit(String label) => RegExp(r'^\d$').hasMatch(label);

  ButtonStyle _keyStyle(BuildContext context,
      {required bool isDigit, bool emphasis = false}) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color bg = isDigit
        ? (isDark ? Colors.white : Colors.black.withValues(alpha: 0.06))
        : (isDark ? cs.primary.withValues(alpha: 0.28) : cs.primary.withValues(alpha: 0.12));
    Color fg =
        isDigit ? Colors.black : (isDark ? Colors.white : Colors.black);

    return ElevatedButton.styleFrom(
      elevation: emphasis ? 2 : 0,
      backgroundColor: bg,
      foregroundColor: fg,
      padding: EdgeInsets.zero,
      visualDensity: compact ? VisualDensity.compact : VisualDensity.standard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: bg.withValues(alpha: 0.3), width: 1),
      ),
    );
  }

  Widget _key(BuildContext context, String label,
      {bool wide = false, bool emphasis = false}) {
    final cs = Theme.of(context).colorScheme;
    final isDigit = _isDigit(label) || label == '0';

    ButtonStyle style;
    if (label == '=') {
      style = ElevatedButton.styleFrom(
        elevation: 2,
        backgroundColor: cs.secondary,
        foregroundColor: Colors.black,
        padding: EdgeInsets.zero,
        visualDensity: compact ? VisualDensity.compact : VisualDensity.standard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: cs.secondary.withValues(alpha: 0.3), width: 1),
        ),
      );
    } else {
      style = _keyStyle(context, isDigit: isDigit, emphasis: emphasis);
    }

    final child = ElevatedButton(
      style: style,
      onPressed: () => onTap(label),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          style: TextStyle(
            fontSize: compact ? 18 : 22,
            fontWeight: emphasis ? FontWeight.w800 : FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );

    return Expanded(
      flex: wide ? 2 : 1,
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: SizedBox.expand(child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              _key(context, 'C'),
              _key(context, 'CE'),
              _key(context, '⌫'),
              _key(context, '÷'),
            ],
          ),
        ),
        Expanded(
          child: Row(
            children: [
              _key(context, '7'),
              _key(context, '8'),
              _key(context, '9'),
              _key(context, '×'),
            ],
          ),
        ),
        Expanded(
          child: Row(
            children: [
              _key(context, '4'),
              _key(context, '5'),
              _key(context, '6'),
              _key(context, '−'),
            ],
          ),
        ),
        Expanded(
          child: Row(
            children: [
              _key(context, '1'),
              _key(context, '2'),
              _key(context, '3'),
              _key(context, '+'),
            ],
          ),
        ),
        Expanded(
          child: Row(
            children: [
              _key(context, '+/−'),
              _key(context, '0', wide: true),
              _key(context, '.'),
              _key(context, '=', emphasis: true),
            ],
          ),
        ),
      ],
    );
  }
}