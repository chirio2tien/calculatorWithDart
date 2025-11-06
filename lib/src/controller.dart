import 'package:intl/intl.dart';

enum Operator { add, subtract, multiply, divide }

class CalculatorController {
  final String locale;
  late final NumberFormat _nf;

  String _left = '0';
  String _right = '';
  Operator? _op;
  bool _hasError = false;

  CalculatorController({String? locale})
      : locale = locale ?? 'vi_VN' {
    _nf = NumberFormat.decimalPattern(this.locale);
  }

  // Nhập liệu
  void inputDigit(String d) {
    if (_hasError) return;
    if (!_isDigit(d)) return;
    if (_op == null) {
      _left = _appendDigit(_left, d);
    } else {
      final base = _right.isEmpty ? '0' : _right;
      _right = _appendDigit(base, d);
    }
  }

  void inputDot() {
    if (_hasError) return;
    if (_op == null) {
      if (!_left.contains('.')) _left = '$_left.';
    } else {
      if (_right.isEmpty) {
        _right = '0.';
      } else if (!_right.contains('.')) {
        _right = '$_right.';
      }
    }
  }

  void setOperator(Operator op) {
    if (_hasError) return;

    if (_op != null && _right.isEmpty) {
      _op = op;
      return;
    }

    final preview = _tryEvaluate();
    if (preview != null) {
      _left = _normalize(preview);
      _right = '';
    }
    _op = op;
  }

  void toggleSign() {
    if (_hasError) return;
    if (_op == null) {
      _left = _negate(_left);
    } else {
      final base = _right.isEmpty ? '0' : _right;
      _right = _negate(base);
      if (_right == '0') _right = '';
    }
  }

  void percent() {
    if (_hasError) return;
    if (_op == null) {
      final v = (_toDouble(_left) ?? 0) / 100.0;
      _left = _normalize(v);
    } else {
      final base = _right.isEmpty ? '0' : _right;
      final v = (_toDouble(base) ?? 0) / 100.0;
      _right = _normalize(v);
      if (_right == '0') _right = '';
    }
  }

  void backspace() {
    if (_hasError) return;
    if (_op == null) {
      _left = _bksp(_left);
    } else {
      final base = _right.isEmpty ? '0' : _right;
      _right = _bksp(base);
      if (_right == '0') _right = '';
    }
  }

  void clearEntry() {
    if (_hasError) return;
    if (_op == null) {
      _left = '0';
    } else {
      _right = '';
    }
  }

  void clearAll() {
    _left = '0';
    _right = '';
    _op = null;
    _hasError = false;
  }

  void evaluate() {
    if (_hasError) return;
    final result = _tryEvaluate();
    if (result == null) return;
    _left = _normalize(result);
    _right = '';
    _op = null;
  }

  // Hiển thị
  String get displayExpression {
    final left = _formatForDisplay(_left);
    final op = _opSymbol(_op);
    if (_op == null) return left;
    if (_right.isEmpty) return '$left$op';
    final right = _formatForDisplay(_right);
    return '$left$op$right';
  }

  String get displayPreview {
    if (_hasError) return '= Error';
    final preview = _tryEvaluate();
    if (preview == null) return '';
    return '= ${_formatNumber(preview)}';
  }

  // Nội bộ
  bool _isDigit(String d) => RegExp(r'^[0-9]$').hasMatch(d);

  String _appendDigit(String current, String d) {
    if (current == '0') return d;
    return current + d;
  }

  String _negate(String n) {
    if (n.isEmpty || n == '0') return '0';
    return n.startsWith('-') ? n.substring(1) : '-$n';
  }

  String _bksp(String n) {
    if (n.isEmpty) return '0';
    if (n.length <= 1) return '0';
    final s = n.substring(0, n.length - 1);
    if (s == '-' || s.isEmpty) return '0';
    return s;
  }

  double? _toDouble(String s) {
    if (s.isEmpty) return 0;
    return double.tryParse(s);
  }

  String _normalize(double v) {
    var s = v.toStringAsPrecision(12);
    if (s.contains('e') || s.contains('E')) {
      s = v.toStringAsFixed(12);
    }
    if (s.contains('.')) {
      s = s.replaceFirst(RegExp(r'\.?0+$'), '');
    }
    if (s == '-0') s = '0';
    return s;
  }

  String _formatNumber(double value) => _nf.format(value);

  String _formatForDisplay(String raw) {
    if (raw.isEmpty) return '0';
    final isNeg = raw.startsWith('-');
    var s = isNeg ? raw.substring(1) : raw;

    String intPart = s;
    String fracPart = '';
    if (s.contains('.')) {
      final parts = s.split('.');
      intPart = parts[0];
      fracPart = parts.length > 1 ? parts[1] : '';
    }

    final intNum = int.tryParse(intPart) ?? 0;
    final intFormatted = _nf.format(intNum);

    if (fracPart.isNotEmpty) {
      final frac = _trimRightZeros(fracPart);
      if (frac.isEmpty) return '${isNeg ? '-' : ''}$intFormatted,';
      return '${isNeg ? '-' : ''}$intFormatted,$frac';
    }

    return '${isNeg ? '-' : ''}$intFormatted';
  }

  String _trimRightZeros(String s) => s.replaceFirst(RegExp(r'0+$'), '');

  double? _tryEvaluate() {
    if (_op == null || _right.isEmpty) return null;
    final a = _toDouble(_left) ?? 0;
    final b = _toDouble(_right) ?? 0;
    switch (_op) {
      case Operator.add:
        return a + b;
      case Operator.subtract:
        return a - b;
      case Operator.multiply:
        return a * b;
      case Operator.divide:
        if (b == 0) {
          _hasError = true;
          return null;
        }
        return a / b;
      default:
        return null;
    }
  }

  String _opSymbol(Operator? op) {
    switch (op) {
      case Operator.add:
        return '+';
      case Operator.subtract:
        return '−';
      case Operator.multiply:
        return '×';
      case Operator.divide:
        return '÷';
      default:
        return '';
    }
  }
}