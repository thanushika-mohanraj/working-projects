*25 Nov 2026*

- Explored possible policy-brief topics on climate change in India and Tamil Nadu. Considered a fishing diesel-subsidy model, then chose to focus on income lost to weather warnings.
- Checked data availability: IMD bulletins, the CMFRI census and cost studies are public. Household income data is not, so the household regression was dropped.
- Collected IMD fishermen-warning bulletins for 2025, one every 5 days (each bulletin covers 4–5 days).
- Coded every day of 2025 by district: warning yes/no, sea areas, wind speed. Built the warning log spreadsheet.
- First results: Thoothukudi and Ramanathapuram had warnings on 51% of covered days, Nagapattinam on 20%.

*26 Nov 2026*
- Data Cleaning and Organisation
Organised daily IMD fishermen-warning observations into a structured dataset.
Standardised relevant variables, including warning status, forecast minimum and maximum wind speeds, and wind gusts.
Organised observations chronologically by date.

- District-Level Variable Construction
Created binary indicator variables (1/0) to identify whether the following districts were mentioned in daily fishermen-warning bulletins:
Nagapattinam
Ramanathapuram
Thoothukudi

- Monthly Aggregation
Created a numerical month variable (1–12) to facilitate monthly analysis.
Used Google Sheets COUNTIFS formulas to calculate monthly warning frequencies.
Developed a monthly summary to compare warning patterns across the three selected districts.
Calculated monthly counts of observations meeting a minimum forecast wind-speed threshold of 45 kmph.

- Preliminary Research Direction
The processed data will be used to investigate:
Seasonal patterns in fishermen warnings.

- Differences in warning frequency across selected coastal districts.
The potential number of fishing days disrupted by adverse weather.
The possible livelihood and income implications for small-scale fishing communities.

*27 Nov 2026*

- Built 01_clean.do: imported IMD data, renamed variables, classified warning severity (cyclone 7, strong 33, moderate 143).
- Built 02_describe.do: monthly warning days by district; exported table and chart.
- Finding: the Gulf of Mannar zone peaks June–October (29 days in September); Nagapattinam peaks in September (17).

*28 Nov 2026 and 29 Nov 2026*
- Wrote do-files 01–07 (cleaning, monthly patterns, spells, income loss,
  payment design, Monte Carlo simulation, optional logit)
- Named the payment rule: Severity-Duration Trigger
- Added crew size and crew wage loss (CMFRI Puducherry 2026)

*30 Nov 2026*
- Set research question and six hypotheses (H1–H6)
- Fixed 02_describe.do graph (removed duplicate Gulf of Mannar bars; Ramanathapuram and Thoothukudi have identical warnings)
- Formalised the income-loss model: L = (S + m·M) × f × y, split into owner, crew and household loss
- Built the Severity-Duration Trigger model and compared waiting thresholds k = 1–7 (cost vs coverage vs targeting)
- Finding: 88% (GoM) and 78% (north) of warning days fall in spells of 3+ days, so the 3-day wait excludes few days

*1 Dec 2026*
- Ran 06_simulation.do in Stata: layered delivery wins 60.4% of scenarios (A 61.1, B 52.0, C 64.0 per ₹100); stay-ashore rate on moderate days is the main driver (beta 0.76)
- Wrote limitations and added Kanyakumari (Comorin zone, west-coast ban 1 Jun–31 Jul) as a scope note
- drafted the entire policy brief

  *Final Policy draft moved to Policy proposal file in the Research_profile repository*

