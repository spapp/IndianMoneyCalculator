# Architecture

Feature-first Clean Architecture with MVVM. Riverpod notifiers are the view models.

```
lib/
  core/money/        decimal arithmetic, rounding rules, interest
  core/              theme, routes, number formats, saved preferences
  shared/            widgets and helpers used by several features
  features/
    calculators/     the list, the one calculator screen, inputs, charts, tables
    loans/ investments/ savings/ tax/ everyday/    engines and their forms
    history/         SQLite history and saved calculations
    sharing/         text, PDF and print
    ads/             AdMob and consent
    dashboard/ favorites/ usage/ settings/
test/engines/        calculations, checked against separate Python programs
test/features/       screens, history, PDF
integration_test/    the real app on a phone or simulator
tool/                icon, native setup, screen pictures
```

Dependencies point inwards:

- `domain/` and `core/money/`: engines, rules, contracts. Plain Dart; `decimal` is the only package.
- `data/`: dated rule packs, SQLite, PDF, AdMob.
- `presentation/`: forms, providers, screens, widgets.

`test/core/architecture_test.dart` fails if domain code uses another package or layer, if a file passes 250 lines, if anything but the ads feature could go online, or if a calculator screen gets an ad.

## How a calculator works

One screen serves all 24. A calculator is a `CalculatorForm`: a list of `InputField`s, and a `calculate` that calls its engine and returns a `CalculationReport`. The screen, the share text and the PDF all read the same report, so they can't disagree.

`CalculatorFormNotifier` checks the inputs, works out the report after every change, and stores it in the history after a 1.5 second pause or when the user leaves.

To add one:

1. Write the engine in `features/<name>/domain/` and its tests, with expected answers worked out separately.
2. Write its form in `features/<name>/presentation/`.
3. Add an id, a list entry and a line in `calculator_forms.dart`. A test fails if one is missing.

Never change a `CalculatorId` slug or an input key: both are saved on phones.

## Money and rounding

Amounts are `Decimal`, kept to 30 digits while calculating. Rounding happens once, by a named rule: paise, rupee or ₹10. CAGR and XIRR give percentages, not money, and use floating point.

| Calculator | Rule |
|---|---|
| EMI | EMI and monthly interest to the paisa; the last instalment clears the loan |
| SIP | Rate ÷ 12 a month, paid at the start of the month |
| Fixed deposit | Whole periods compound; months left over earn simple interest |
| Recurring deposit | Indian Banks' Association formula, quarterly compounding |
| PPF, Sukanya | Monthly interest on the balance after the 5th, added yearly |
| Income tax | Income and tax to ₹10; rebate and surcharge marginal relief included |
| GST | Tax to the paisa |

Not covered, and said so on screen: capital gains and other special-rate income, tax on returns, fees, floating rates.

## Storage

Favourites, usage and theme are tiny and use SharedPreferences. History and saved calculations are in SQLite (`indian_money.db`): inputs only, so an old one reopens with current rules. The last 100 unnamed ones are kept. If the database fails, the calculators still work.

## Ads

One banner at the end of the dashboard and one native ad at the end of the history. Never on a calculator or its result. An ad slot takes no room until an ad loads, so offline there is nothing to see. Google's consent form appears where the law needs it. Store builds show no ads until real ad units are supplied: see RELEASE.md.

## Differences from the original brief

- **GST:** the brief lists 5, 12, 18 and 28%. The main rates since 22 September 2025 are 5, 18 and 40%. 12% and 28% stay, marked old, for earlier bills.
- **Income tax:** the Income-tax Act, 2025 applies from 1 April 2026. Section 80C is now 123, 80D is 126, 87A is 156. Both names are shown.
- **HRA:** Bengaluru, Hyderabad, Pune and Ahmedabad get the 50% limit from 1 April 2026.
- **Provident fund:** the wage limit is ₹25,000 since 17 September 2026.
- **"Total interest"** is part of the EMI calculator, not a separate one.
