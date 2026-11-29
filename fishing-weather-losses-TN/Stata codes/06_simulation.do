*Comparing three ways to deliver the Severity-Duration Trigger payment
* A = state compensation after verification (like Kerala 2022)
* B = parametric insurance for all paid days
* C = layered: moderate days from a budget fund (automatic trigger),
*               severe days insured
* VALUE = rupees reaching the right fishers, in today's money,
*         per Rs 100 of public spending
* Costs are uncertain, so we draw them at random 10,000 times (Monte Carlo)

clear all
set more off
cd "C:\Users\mohan\Documents\Fishing_policybrief"
capture log close
log using "output\06_simulation.log", replace text

set seed 2025          // same random numbers every run = reproducible
set obs 10000          // 10,000 simulated "worlds"

*----------------------------Fixed values---------------
local sev_share = 38/138   // share of trigger-paid days that are severe (GoM, from 03)
local delay_T   = 0.5      // automatic trigger pays in about 2 weeks (in months)

*----------------------------Uncertain values: runiform(min, max)---------------
gen r       = runiform(0.02, 0.05)  // monthly cost of waiting (informal credit 2-5%/month)
gen admin_A = runiform(0.10, 0.30)  // admin cost of verifying claims (A)
gen leak_A  = runiform(0.05, 0.20)  // leakage / wrong beneficiaries (A)
gen delay_A = runiform(2, 6)        // months until A pays
gen load_B  = runiform(0.20, 0.50)  // insurer's premium loading (B, and severe part of C)
gen admin_T = runiform(0.03, 0.08)  // admin cost of automatic trigger (B, C)
gen acc_sev = runiform(0.80, 0.98)  // trigger accuracy on severe days
gen acc_mod = runiform(0.50, 0.90)  // trigger accuracy on moderate days

*VALUE OF EACH OPTION
* Dividing by (1+r)^delay: money that arrives later is worth less today

* A: pays the right days, but loses admin + leakage and comes late
gen vA = 100 * (1 - admin_A) * (1 - leak_A) / (1 + r)^delay_A

* B: fast, but insurer's loading on ALL days, and trigger errors
gen acc_all = `sev_share' * acc_sev + (1 - `sev_share') * acc_mod
gen vB = 100 * (1 - admin_T) * acc_all / (1 + load_B) / (1 + r)^`delay_T'

* C: fast; loading only on the severe share, moderate days from the budget
gen vC = 100 * (1 - admin_T) * ///
    (`sev_share' * acc_sev / (1 + load_B) + (1 - `sev_share') * acc_mod) ///
    / (1 + r)^`delay_T'

*WHICH OPTION WINS IN EACH WORLD?
gen str1 best = "A"
replace best = "B" if vB > vA & vB >= vC
replace best = "C" if vC > vA & vC > vB

summarize vA vB vC          // expect means about A 61, B 52, C 64
tab best                    // expect C about 60%, A about 40%, B 0%

*WHAT DRIVES THE RESULT?
* diff_CA > 0 means layered (C) beats compensation (A)
gen diff_CA = vC - vA

regress diff_CA r admin_A leak_A delay_A load_B admin_T acc_sev acc_mod, beta
* expect acc_mod with by far the largest beta (about 0.8)

* Who wins at each level of moderate-day accuracy?
gen accmod_band = floor(acc_mod * 10) / 10
tab accmod_band best, row nofreq

histogram diff_CA, xline(0) ///
    title("Layered (C) minus compensation (A), Rs per Rs 100") ///
    xtitle("Positive = layered delivers more")
graph export "output\simulation_diff.png", replace

*Save averages
preserve
collapse (mean) vA vB vC diff_CA
export excel using "output\simulation_results.xlsx", firstrow(variables) replace
restore

log close