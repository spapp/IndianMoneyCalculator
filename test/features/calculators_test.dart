import 'package:flutter_test/flutter_test.dart';
import 'package:indian_money_calculator/features/calculators/data/bundled_calculator_repository.dart';
import 'package:indian_money_calculator/features/calculators/domain/entities/calculator.dart';
import 'package:indian_money_calculator/features/calculators/domain/usecases/search_calculators.dart';

void main() {
  final all = const BundledCalculatorRepository().getAll();

  test('the six main calculators come first, as cards', () {
    expect(all.where((c) => c.isFeatured).map((c) => c.id), [
      CalculatorId.emi,
      CalculatorId.sip,
      CalculatorId.fixedDeposit,
      CalculatorId.ppf,
      CalculatorId.gst,
      CalculatorId.incomeTax,
    ]);
    expect(all.take(6).every((c) => c.isFeatured), isTrue);
    expect(all, hasLength(24));
  });

  test('slugs never change: they are saved on phones', () {
    expect(CalculatorId.values.map((id) => id.slug), [
      'emi',
      'sip',
      'fd',
      'ppf',
      'gst',
      'income-tax',
      'prepayment',
      'step-up-sip',
      'lumpsum',
      'cagr',
      'xirr',
      'inflation',
      'goal',
      'rd',
      'ssy',
      'nsc',
      'scss',
      'hra',
      'in-hand-salary',
      '80c',
      'discount',
      'percentage',
      'simple-interest',
      'compound-interest',
    ]);
  });

  group('search', () {
    List<CalculatorId> find(String query) =>
        const SearchCalculators()(all, query).map((c) => c.id).toList();

    test('blank finds everything', () {
      expect(find('   '), hasLength(all.length));
    });

    test('matches names, everyday words and section numbers', () {
      expect(find('EMI').first, CalculatorId.emi);
      expect(find('home loan'), [CalculatorId.emi]);
      expect(find('fd'), [CalculatorId.fixedDeposit]);
      expect(find('rd'), [CalculatorId.recurringDeposit]);
      expect(find('invoice'), [CalculatorId.gst]);
      expect(find('80D'), [CalculatorId.incomeTax]);
      expect(find('80c').first, CalculatorId.section80c);
      expect(find('daughter'), [CalculatorId.sukanya]);
      expect(find('take home'), [CalculatorId.inHand]);
    });

    test('puts name matches first', () {
      expect(find('tax').first, CalculatorId.incomeTax);
    });

    test('needs every word to match, and matches from the start of words', () {
      expect(find('home gst'), isEmpty);
      expect(find('nvoice'), isEmpty);
    });
  });
}
