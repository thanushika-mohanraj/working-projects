*Converting warning days into income lost per boat, by zone,
* boat type (non-motorised / motorised) and scenario (low / mid / high)
* Loss is split into OWNER loss, CREW loss and HOUSEHOLD (owner + crew) loss

clear all
set more off
cd "C:\Users\mohan\Documents\Fishing_policybrief"
capture log close
log using "output\04_loss.log", replace text

use "Data\imd_clean.dta", clear

*----------------------------Assumptions---------------
*Source: CMFRI Puducherry study, 2026 (Table 2, per trip, 2024 prices)

*Owner's net operating income per trip (this is AFTER crew wages are paid)
local inc_nonmotor = 866    // non-motorised (kattumaram, vallam)
local inc_motor    = 3172   // motorised (outboard engine)

*NEW - crew earnings per trip, whole crew (same study, Table 2)
local crew_nonmotor = 1876  // crew wages 1776 + bata 100
local crew_motor    = 4300  // crew wages 4000 + bata 300
local n_nonmotor    = 2     // crew size
local n_motor       = 3     // crew size (study text says 4 -> sensitivity)
local fishshare    = 0.8    // share of days a boat would normally fish
local modshare     = 0.5    // share of moderate-warning days actually lost (middle scenario)
local relief       = 7000   // lean-season assistance, traditional fishers (TN budget 2026)
                            // note: ban-period relief (mechanised-boat families) is Rs 8,000

* Seasonal value of a lost day - SENSITIVITY ONLY (assumptions)
local ban_mult     = 1.2    // ban period: less competition, higher prices
local peak_mult    = 1.1    // Jul-Sep: strong fishing season
local lean_mult    = 0.7    // Oct-Dec: lean season, low catches

*FINDING IF WARNING DAYS FALL INSIDE EXISTING SUPPORT SYSTEM PERIODS?
gen ban = inrange(Date, td(15apr2025), td(14jun2025))

gen str20 support_period = "none"
replace support_period = "lean (Oct-Dec)"      if inlist(Month, 10, 11, 12)
replace support_period = "ban (15 Apr-14 Jun)" if ban == 1

* Expect ttk: none 114 (64%), lean 51, ban 12 | nag: none 39, lean 23, ban 7
tab support_period if ttk == 1     // Gulf of Mannar
tab support_period if nag == 1     // North coast

*FINDING WARNING DAYS BY SEVERITY, FOR EACH ZONE
* Seasonal weight of each day (used only in the sensitivity check)
gen w = 1
replace w = `ban_mult'  if ban == 1
replace w = `peak_mult' if inlist(Month, 7, 8, 9)
replace w = `lean_mult' if inlist(Month, 10, 11, 12)

foreach z in nag ttk {
    count if `z' == 1 & inlist(severity, "cyclone", "strong")
    scalar `z'_severe = r(N)
    count if `z' == 1 & severity == "moderate"
    scalar `z'_mod = r(N)

* Seasonally weighted counts (sensitivity)
    summarize w if `z' == 1 & inlist(severity, "cyclone", "strong")
    scalar `z'_severe_w = r(sum)
    summarize w if `z' == 1 & severity == "moderate"
    scalar `z'_mod_w = r(sum)}

*Results table (one row per zone)
clear
set obs 2
gen str50 zone = ""
replace zone = "North coast (Nagapattinam)" in 1
replace zone = "Gulf of Mannar (Ramanathapuram & Thoothukudi)" in 2

gen severe_days = scalar(nag_severe) in 1
replace severe_days = scalar(ttk_severe) in 2
gen moderate_days = scalar(nag_mod) in 1
replace moderate_days = scalar(ttk_mod) in 2
* Expect North: 18 severe, 51 moderate | GoM: 38 severe, 139 moderate

* Days lost under each scenario
gen days_low  = severe_days
gen days_mid  = severe_days + `modshare' * moderate_days
gen days_high = severe_days + moderate_days

* Income lost per boat per year, by boat type and scenario
foreach b in nonmotor motor {
    foreach s in low mid high {
        gen loss_`b'_`s'     = days_`s' * `fishshare' * `inc_`b''    // owner
        gen crewloss_`b'_`s' = days_`s' * `fishshare' * `crew_`b''   // NEW: whole crew
        gen hhloss_`b'_`s'   = loss_`b'_`s' + crewloss_`b'_`s'       // NEW: owner + crew
    }
    *NEW - one crew member's loss, middle scenario
    gen crew_each_`b' = crewloss_`b'_mid / `n_`b''

    * How many times the existing relief is the LOW estimate?
    gen times_relief_`b' = loss_`b'_low / `relief'
}

*Sensitivity - seasonally weighted middle estimate (motorised)
gen severe_w = scalar(nag_severe_w) in 1
replace severe_w = scalar(ttk_severe_w) in 2
gen mod_w = scalar(nag_mod_w) in 1
replace mod_w = scalar(ttk_mod_w) in 2

gen loss_motor_mid_w = (severe_w + `modshare' * mod_w) * `fishshare' * `inc_motor'
gen pct_change = (loss_motor_mid_w - loss_motor_mid) / loss_motor_mid * 100
* Expect North -4.3%, GoM -2.8%

*Formats
format loss_* %12.0fc
format crewloss_* hhloss_* crew_each_* %12.0fc     // NEW
format times_relief_* %4.1f
format pct_change %5.1f

*Results
list zone severe_days moderate_days days_low days_mid days_high, noobs

* Owner loss
list zone loss_nonmotor_low loss_nonmotor_mid loss_nonmotor_high times_relief_nonmotor, noobs
list zone loss_motor_low loss_motor_mid loss_motor_high times_relief_motor, noobs

*NEW - crew and household loss (middle scenario)
list zone crewloss_nonmotor_mid crew_each_nonmotor hhloss_nonmotor_mid, noobs
list zone crewloss_motor_mid crew_each_motor hhloss_motor_mid, noobs

* Seasonal sensitivity
list zone loss_motor_mid loss_motor_mid_w pct_change, noobs

*Save results
export excel using "output\loss_per_boat.xlsx", firstrow(variables) replace

log close