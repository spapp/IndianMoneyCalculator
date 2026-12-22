import 'package:flutter/material.dart';

import '../../../core/theme/note_colors.dart';
import '../domain/entities/calculator.dart';

extension CalculatorStyle on Calculator {
  NotePair colorsOf(BuildContext context) {
    final notes = Theme.of(context).extension<NoteColors>()!;
    return switch (category) {
      CalculatorCategory.loans => notes.lavender,
      CalculatorCategory.investments => notes.blue,
      CalculatorCategory.savings => notes.green,
      CalculatorCategory.tax => notes.amber,
      CalculatorCategory.everyday => notes.brown,
    };
  }

  IconData get icon => switch (id) {
    CalculatorId.emi => Icons.home_work_outlined,
    CalculatorId.sip => Icons.trending_up_rounded,
    CalculatorId.fixedDeposit => Icons.lock_clock_outlined,
    CalculatorId.ppf => Icons.savings_outlined,
    CalculatorId.gst => Icons.receipt_long_outlined,
    CalculatorId.incomeTax => Icons.account_balance_outlined,
    CalculatorId.prepayment => Icons.fast_forward_outlined,
    CalculatorId.stepUpSip => Icons.stairs_outlined,
    CalculatorId.lumpsum => Icons.payments_outlined,
    CalculatorId.cagr => Icons.show_chart_rounded,
    CalculatorId.xirr => Icons.event_repeat_outlined,
    CalculatorId.inflation => Icons.shopping_basket_outlined,
    CalculatorId.goal => Icons.flag_outlined,
    CalculatorId.recurringDeposit => Icons.calendar_month_outlined,
    CalculatorId.sukanya => Icons.face_3_outlined,
    CalculatorId.nsc => Icons.workspace_premium_outlined,
    CalculatorId.scss => Icons.elderly_outlined,
    CalculatorId.hra => Icons.key_outlined,
    CalculatorId.inHand => Icons.account_balance_wallet_outlined,
    CalculatorId.section80c => Icons.shield_outlined,
    CalculatorId.discount => Icons.sell_outlined,
    CalculatorId.percentage => Icons.percent_rounded,
    CalculatorId.simpleInterest => Icons.add_chart_outlined,
    CalculatorId.compoundInterest => Icons.auto_graph_rounded,
  };

  int get petals => 5 + id.index % 9;
}
