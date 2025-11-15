import 'dart:math' as math;
import 'package:intl/intl.dart';

class CalculatorController {
  final String locale;
  late final NumberFormat _nf;

  String _expression = '';
  String _preview = '';
  bool _hasError = false;

  CalculatorController({String? locale})
      : locale = locale ?? 'vi_VN' {
    _nf = NumberFormat.decimalPattern(this.locale);
  }

  // ================== getters cho UI ==================

  String get displayExpression => _expression.isEmpty ? '0' : _expression;
  String get displayPreview => _preview;
  bool get hasError => _hasError;

  // ================== thao tác theo cursor ==================

  void insertAtCursor(String text, int cursorIndex) {
    if (_hasError) _clearError();
    if (cursorIndex < 0 || cursorIndex > _expression.length) {
      cursorIndex = _expression.length;
    }
    String next = _expression.substring(0, cursorIndex) +
      text +
      _expression.substring(cursorIndex);
      final idx = cursorIndex; 
    
    if (text.length == 1 && RegExp(r'^\d$').hasMatch(text)) {
    int startNum = idx;
    while (startNum > 0 &&
        RegExp(r'[0-9.]').hasMatch(next[startNum - 1])) {
      startNum--;
    }
    int endNum = idx + text.length;
    while (endNum < next.length &&
        RegExp(r'[0-9.]').hasMatch(next[endNum])) {
      endNum++;
    }
    final numberToken = next.substring(startNum, endNum);

    if (RegExp(r'^0\d+$').hasMatch(numberToken)) {
      final cleaned = numberToken.replaceFirst(RegExp(r'^0+'), '');
      next = next.substring(0, startNum) +
          cleaned +
          next.substring(endNum);
    }
  }

  _expression = next;
  }

  void backspaceAtCursor(int cursorIndex) {
    if (_hasError) {
      clearAll();
      return;
    }
    if (_expression.isEmpty) return;

    if (cursorIndex <= 0 || cursorIndex > _expression.length) {
      // xoá cuối
      _expression = _expression.substring(0, _expression.length - 1);
    } else {
      _expression = _expression.substring(0, cursorIndex - 1) +
          _expression.substring(cursorIndex);
    }
  }

  void clearEntry() {
    if (_hasError) {
      clearAll();
      return;
    }
    _expression = '';
    _preview = '';
  }

  void clearAll() {
    _expression = '';
    _preview = '';
    _hasError = false;
  }

  void toggleSignAtCursor(int cursorIndex) {
    if (_hasError) _clearError();
    if (_expression.isEmpty) return;
    // đơn giản: đảo dấu toàn biểu thức
    if (_expression.startsWith('-')) {
      _expression = _expression.substring(1);
    } else {
      _expression = '-$_expression';
    }
  }

  void percentAtCursor() {
    if (_hasError) _clearError();
    if (_expression.isEmpty) return;
    // đơn giản: coi cả biểu thức như số, chia 100
    final v = double.tryParse(_expression.replaceAll(',', '.'));
    if (v == null) {
      _setError('Lỗi %');
      return;
    }
    final r = v / 100.0;
    _expression = _formatNumber(r, normalize: true);
  }

  void inputDigitAtCursor(String d, int cursorIndex) {
    if (!RegExp(r'^\d$').hasMatch(d)) return;
    insertAtCursor(d, cursorIndex);
  }

  void inputDotAtCursor(int cursorIndex) {
    insertAtCursor('.', cursorIndex);
  }

  // ================== evaluate ==================

  void evaluate() {
    if (_hasError) return;
    final raw = _expression.trim();
    if (raw.isEmpty) return;
    try {
      final result = _evalExpression(raw);
      _preview = _expression;
      _expression = _formatNumber(result, normalize: true);
    } catch (e) {
      _setError('Lỗi cú pháp');
    }
  }

  void updatePreview() {
    if (_hasError) return;
    final raw = _expression.trim();
    if (raw.isEmpty) {
      _preview = '';
      return;
    }
    try {
      final v = _evalExpression(raw);
      _preview = '= ${_formatNumber(v)}';
    } catch (_) {
      _preview = '';
    }
  }

  // ================== helpers ==================

  void _setError(String msg) {
    _hasError = true;
    _preview = msg;
  }

  void _clearError() {
    _hasError = false;
    if (_preview.startsWith('Lỗi')) _preview = '';
  }

  String _formatNumber(double value, {bool normalize = false}) {
    if (normalize) {
      // bỏ .0, trailing zeros
      var s = value.toStringAsPrecision(12);
      if (s.contains('e') || s.contains('E')) {
        s = value.toStringAsFixed(12);
      }
      if (s.contains('.')) {
        s = s.replaceFirst(RegExp(r'\.?0+$'), '');
      }
      if (s == '-0') s = '0';
      final v = double.tryParse(s) ?? value;
      return _nf.format(v);
    } else {
      return _nf.format(value);
    }
  }

  // ================== parser & evaluator nâng cao ==================
  // Hỗ trợ: + - * / ^, sin(), cos(), tan(), sqrt()/√(), pi, e, ngoặc ()

  double _evalExpression(String expr) {
    var s = expr
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-')
        .replaceAll('π', 'pi')
        .replaceAll('√', 'sqrt');

    s = s.replaceAll(' ', '');

    final output = <String>[];
    final opStack = <String>[];

    bool isFunc(String t) =>
        t == 'sin' || t == 'cos' || t == 'tan' || t == 'sqrt';

    int prec(String op) {
      switch (op) {
        case '+':
        case '-':
          return 1;
        case '*':
        case '/':
          return 2;
        case '^':
          return 3;
        default:
          return 0;
      }
    }

    bool isRightAssoc(String op) => op == '^';

    int i = 0;
    while (i < s.length) {
      final ch = s[i];

      // số
      if (RegExp(r'[\d.]').hasMatch(ch)) {
        int j = i + 1;
        while (j < s.length && RegExp(r'[\d.]').hasMatch(s[j])) {
          j++;
        }
        output.add(s.substring(i, j));
        i = j;
        continue;
      }

      // hằng số
      if (s.startsWith('pi', i)) {
        output.add(math.pi.toString());
        i += 2;
        continue;
      }
      if (s.startsWith('e', i)) {
        output.add(math.e.toString());
        i += 1;
        continue;
      }

      // hàm
      if (s.startsWith('sin', i) ||
          s.startsWith('cos', i) ||
          s.startsWith('tan', i) ||
          s.startsWith('sqrt', i)) {
        if (s.startsWith('sin', i)) {
          opStack.add('sin');
          i += 3;
        } else if (s.startsWith('cos', i)) {
          opStack.add('cos');
          i += 3;
        } else if (s.startsWith('tan', i)) {
          opStack.add('tan');
          i += 3;
        } else {
          opStack.add('sqrt');
          i += 4;
        }
        continue;
      }

      // ngoặc
      if (ch == '(') {
        opStack.add(ch);
        i++;
        continue;
      }
      if (ch == ')') {
        while (opStack.isNotEmpty && opStack.last != '(') {
          output.add(opStack.removeLast());
        }
        if (opStack.isEmpty) {
          throw Exception('Mismatched ()');
        }
        opStack.removeLast(); // '('
        if (opStack.isNotEmpty && isFunc(opStack.last)) {
          output.add(opStack.removeLast());
        }
        i++;
        continue;
      }

      // toán tử
      if ('+-*/^'.contains(ch)) {
        final o1 = ch;
        while (opStack.isNotEmpty) {
          final o2 = opStack.last;
          if ('+-*/^'.contains(o2) &&
              ((isRightAssoc(o1) && prec(o1) < prec(o2)) ||
                  (!isRightAssoc(o1) && prec(o1) <= prec(o2)))) {
            output.add(opStack.removeLast());
          } else {
            break;
          }
        }
        opStack.add(o1);
        i++;
        continue;
      }

      throw Exception('Unknown token: $ch');
    }

    while (opStack.isNotEmpty) {
      final op = opStack.removeLast();
      if (op == '(' || op == ')') {
        throw Exception('Mismatched ()');
      }
      output.add(op);
    }

    // eval RPN
    final stack = <double>[];
    for (final t in output) {
      final v = double.tryParse(t);
      if (v != null) {
        stack.add(v);
        continue;
      }
      if (isFunc(t)) {
        if (stack.isEmpty) throw Exception('Func args');
        final a = stack.removeLast();
        switch (t) {
          case 'sin':
            stack.add(math.sin(a));
            break;
          case 'cos':
            stack.add(math.cos(a));
            break;
          case 'tan':
            stack.add(math.tan(a));
            break;
          case 'sqrt':
            if (a < 0) throw Exception('sqrt < 0');
            stack.add(math.sqrt(a));
            break;
        }
        continue;
      }
      if ('+-*/^'.contains(t)) {
        if (stack.length < 2) throw Exception('Op args');
        final b = stack.removeLast();
        final a = stack.removeLast();
        switch (t) {
          case '+':
            stack.add(a + b);
            break;
          case '-':
            stack.add(a - b);
            break;
          case '*':
            stack.add(a * b);
            break;
          case '/':
            if (b == 0) throw Exception('Div0');
            stack.add(a / b);
            break;
          case '^':
            stack.add(math.pow(a, b).toDouble());
            break;
        }
        continue;
      }
      throw Exception('Unknown RPN token: $t');
    }

    if (stack.length != 1) throw Exception('Eval error');
    return stack.first;
  }
}