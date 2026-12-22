# BA II Plus — حاسبة مالية / Financial calculator

A working replica of the Texas Instruments BA II Plus for the browser, built for study
(DBA, Corporate Finance). Mobile first, Arabic and English.

## What it does

- The full 44-key layout with the 2ND layer: CPT, ENTER, arrows, ON/OFF, TVM keys,
  cash flows, bonds, depreciation, statistics, dates, interest conversion, percent
  change, profit margin, breakeven, memories, and the format settings.
- Worksheets behave like the calculator: ENTER stores, CPT computes, arrows move,
  2ND SET switches a setting, 2ND CLR WORK clears the worksheet.
- Key guide: press and hold any key for a tip, or open the guide panel to search all
  44 keys and their 2ND functions.
- Practice: 36 exercises across TVM, NPV/IRR, amortization, bonds, depreciation,
  statistics and the other worksheets, with instant checking and worked solutions.
- Arabic (RTL) and English, switchable at any time; every panel is translated.

## Accuracy

The calculation engine is checked against published values from the TI BA II Plus
guidebook and independent references. Run the checks with:

    node test/run.js

## Files

- `src/engine.js` — financial mathematics (TVM, NPV, IRR, bonds, depreciation, statistics)
- `src/calc.js` — key handling, worksheets and display state
- `src/i18n.js`, `src/guide.js`, `src/practice.js` — text data
- `src/app.js` — interface
- `build.js` — inlines everything into `dist/index.html` (the published page)

Built for Karim Mekky.
