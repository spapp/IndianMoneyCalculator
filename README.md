# Indian Money Calculator

24 loan, investment, savings, tax and GST calculators for India. Flutter, Android and iOS.
Every calculator works offline. No account and no server.

## Status

Version 1.0.0. Tests, release builds and the iPhone simulator pass. On the Android emulator the test app closed while starting; the cause isn't known yet.

## Run

The `android` and `ios` folders aren't in the repo yet. `verify.command` recreates them on a Mac with Flutter 3.47.9.

```sh
flutter pub get
flutter run
```

Double-click `verify.command` to format, analyze, test, build the store versions, and run the app in an iPhone simulator and any open Android emulator.
`./verify.command check` stops after the tests. The log is `.backup/verify.log`; pictures of the real screens go to `.backup/shots`.

## Calculators

| Group | Calculators |
|---|---|
| Loans | EMI with payment schedule, loan prepayment |
| Investments | SIP, step-up SIP, lumpsum, goal, CAGR, XIRR, inflation |
| Savings | Fixed deposit, recurring deposit, PPF, Sukanya Samriddhi, NSC, SCSS |
| Tax and salary | Income tax (old and new regime), in-hand salary, HRA, 80C |
| GST and daily | GST, discount, percentage, simple interest, compound interest |

Each has instant results, a breakdown, its assumptions, save, share, PDF and print. Most have a chart.

## Keeping the rules current

Rates and slabs are dated. When one changes, edit only these files, then run the tests:

| When | What | File |
|---|---|---|
| Every quarter (next: 1 January 2027) | PPF, Sukanya, NSC and SCSS rates | `lib/features/savings/data/bundled_scheme_rules.dart` |
| After each Budget, for 1 April | Slabs, rebate, surcharge, limits | `lib/features/tax/data/bundled_tax_rules.dart` |
| When notified | PF wage limit | `lib/features/tax/data/bundled_tax_rules.dart` |
| When notified | GST rates | `lib/features/everyday/data/bundled_gst_rates.dart` |

The app itself warns people once a savings rate is past its quarter.

## More

- [Architecture](docs/ARCHITECTURE.md)
- [Release steps](docs/RELEASE.md)
- [Store listing](docs/STORE_LISTING.md)
- [Privacy policy](docs/PRIVACY_POLICY.md)
