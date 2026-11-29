*Cost of the payment rule, per fisher and per boat
* Every-day rule              = pay every warning day (benchmark)
* Severity-Duration Trigger   = severe days (cyclone/strong) paid from day 1,
*                               moderate days paid from the 3rd consecutive warning day
* Pay level = MGNREGA daily wage, Tamil Nadu 2025-26

clear all
set more off
cd "C:\Users\mohan\Documents\Fishing_policybrief"
capture log close
log using "output\05_design.log", replace text

use "Data\imd_spells.dta", clear      // needs ttk_paid / nag_paid from 03

*----------------------------Assumptions---------------
local pay           = 336   // Rs per fisher per paid day (sensitivity: 345 from Jul 2026)
local crew_nonmotor = 2     // CMFRI Puducherry 2026
local crew_motor    = 3     // Table 2 value; study text says 4 -> sensitivity

*COUNTING DAYS FOR EACH ZONE
foreach z in nag ttk {
    count if `z' == 1                 // every-day rule: all warning days
    scalar `z'_all = r(N)
    count if `z'_paid == 1            // trigger rule: paid days only
    scalar `z'_trigger = r(N)
}

*Results table (one row per zone)
clear
set obs 2
gen str50 zone = ""
replace zone = "North coast (Nagapattinam)" in 1
replace zone = "Gulf of Mannar (Ramanathapuram & Thoothukudi)" in 2

gen days_all = scalar(nag_all) in 1
replace days_all = scalar(ttk_all) in 2
gen days_trigger = scalar(nag_trigger) in 1
replace days_trigger = scalar(ttk_trigger) in 2

*Cost per fisher per year
gen fisher_all     = days_all     * `pay'
gen fisher_trigger = days_trigger * `pay'

*Cost per boat per year under the trigger rule = paid days x pay x crew size
gen boat_nonmotor = days_trigger * `pay' * `crew_nonmotor'
gen boat_motor3   = days_trigger * `pay' * `crew_motor'
gen boat_motor4   = days_trigger * `pay' * 4          // sensitivity

*How much cheaper is the trigger rule than paying every day?
gen saving_pct = (1 - days_trigger / days_all) * 100

format fisher_* boat_* %12.0fc
format saving_pct %4.1f

list zone days_all days_trigger fisher_all fisher_trigger saving_pct, noobs
list zone boat_nonmotor boat_motor3 boat_motor4, noobs

* Expect North: 69 / 44 days, 23,184 / 14,784 per fisher, saving 36.2%
*        boats 29,568 / 44,352 / 59,136
* Expect GoM:  177 / 138 days, 59,472 / 46,368 per fisher, saving 22.0%
*        boats 92,736 / 1,39,104 / 1,85,472

export excel using "output\payment_design.xlsx", firstrow(variables) replace

log close