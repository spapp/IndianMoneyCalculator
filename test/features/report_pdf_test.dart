import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indian_money_calculator/features/calculators/domain/entities/calculator.dart';
import 'package:indian_money_calculator/features/calculators/domain/entities/input_field.dart';
import 'package:indian_money_calculator/features/calculators/domain/entities/report.dart';
import 'package:indian_money_calculator/features/calculators/presentation/calculator_forms.dart';
import 'package:indian_money_calculator/features/sharing/data/report_pdf.dart';
import 'package:indian_money_calculator/features/sharing/domain/report_sharer.dart';

void main() {
  test('every calculator makes a PDF', () async {
    ByteData font(String name) => ByteData.sublistView(
      File('assets/fonts/AnekLatin-$name.ttf').readAsBytesSync(),
    );
    final pdf = ReportPdf(regular: font('Regular'), bold: font('Bold'));
    final today = DateTime(2026, 12, 22);
    // A copy of each is kept to look at. .backup is not part of the project.
    final folder = Directory('.backup/pdf')..createSync(recursive: true);
    for (final MapEntry(key: id, value: form) in allCalculatorForms().entries) {
      final values = {for (final f in form.fields(today)) f.key: f.initial};
      final bytes = await pdf.build(
        SharedReport(
          title: '${id.name} calculation',
          inputs: const [Figure('Loan amount', '₹50,00,000')],
          report: form.calculate(FormValues(values), today),
          createdOn: '22 Dec 2026',
        ),
        appName: 'Indian Money Calculator',
      );
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-', reason: id.slug);
      if (id == CalculatorId.emi || id == CalculatorId.incomeTax) {
        File('${folder.path}/${id.slug}.pdf').writeAsBytesSync(bytes);
      }
    }
  });
}
