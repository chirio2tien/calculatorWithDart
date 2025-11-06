import 'package:flutter_test/flutter_test.dart';
import 'package:calculator/src/controller.dart';

void main() {
  group('CalculatorController', () {
    test('addition 2 + 3 = 5', () {
      final c = CalculatorController();
      c.inputDigit('2');
      c.setOperator(Operator.add);
      c.inputDigit('3');
      c.evaluate();
      expect((c as dynamic).display, '5');
    });

    test('subtraction 10 - 4 = 6', () {
      final c = CalculatorController();
      c.inputDigit('1');
      c.inputDigit('0');
      c.setOperator(Operator.subtract);
      c.inputDigit('4');
      c.evaluate();
      expect((c as dynamic).display, '6');
    });

    test('multiplication 3 * 4 = 12', () {
      final c = CalculatorController();
      c.inputDigit('3');
      c.setOperator(Operator.multiply);
      c.inputDigit('4');
      c.evaluate();
      expect((c as dynamic).display, '12');
    });

    test('division 8 / 2 = 4', () {
      final c = CalculatorController();
      c.inputDigit('8');
      c.setOperator(Operator.divide);
      c.inputDigit('2');
      c.evaluate();
      expect((c as dynamic).display, '4');
    });

    test('division by zero -> Error', () {
      final c = CalculatorController();
      c.inputDigit('8');
      c.setOperator(Operator.divide);
      c.inputDigit('0');
      c.evaluate();
      expect((c as dynamic).display, 'Error');
    });

    test('decimal input and formatting', () {
      final c = CalculatorController();
      c.inputDigit('1');
      c.inputDot();
      c.inputDigit('5'); // 1.5
      c.setOperator(Operator.add);
      c.inputDigit('2'); // 2
      c.evaluate();
      expect((c as dynamic).display, '3.5');
    });

    test('percent works (50 -> 0.5)', () {
      final c = CalculatorController();
      c.inputDigit('5');
      c.inputDigit('0');
      c.percent();
      expect((c as dynamic).display, '0.5');
    });

    test('toggle sign', () {
      final c = CalculatorController();
      c.inputDigit('9');
      c.toggleSign();
      expect((c as dynamic).display, '-9');
      c.toggleSign();
      expect((c as dynamic).display, '9');
    });

    test('backspace', () {
      final c = CalculatorController();
      c.inputDigit('1');
      c.inputDigit('2');
      c.inputDigit('3');
      c.backspace();
      expect((c as dynamic).display, '12');
      c.backspace();
      c.backspace();
      expect((c as dynamic).display, '0');
    });
  });
}