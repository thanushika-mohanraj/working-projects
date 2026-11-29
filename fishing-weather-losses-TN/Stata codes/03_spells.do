
*Seeks to understand the number of warning spells and how long they last on average,
* for each district, particularly spells of 3+ days and 7+ days.
*Also marks which warning days are paid under the Severity-Duration Trigger,
* and saves imd_spells.dta

clear all
set more off
cd "C:\Users\mohan\Documents\Fishing_policybrief"
capture log close
log using "output\03_spells.log", replace text

use "Data\imd_clean.dta", clear

*THOOTHUKUDI (GULF OF MANNAR)
sort Date

*SPELL START DATE
gen ttk_start = (ttk == 1 & ttk[_n-1] != 1)
gen ttk_spell = sum(ttk_start) if ttk == 1
bysort ttk_spell: gen ttk_length = _N if !missing(ttk_spell)
sort Date

preserve
keep if ttk_start == 1
count
summarize ttk_length
count if ttk_length >= 3
count if ttk_length >= 7
* The five longest spells, with their start dates
gsort -ttk_length
list Date ttk_length in 1/5
restore
* Expect: 30 spells, mean 5.9, max 28, 17 of 3+ days, 7 of 7+ days

*NAGAPATTINAM (NORTH COAST)
gen nag_start = (nag == 1 & nag[_n-1] != 1)
gen nag_spell = sum(nag_start) if nag == 1
bysort nag_spell: gen nag_length = _N if !missing(nag_spell)
sort Date

preserve
keep if nag_start == 1
count
summarize nag_length
count if nag_length >= 3
count if nag_length >= 7
gsort -nag_length
list Date nag_length in 1/5
restore
* Expect: 16 spells, mean 4.3, max 10, 7 of 3+ days, 5 of 7+ days

*SEVERITY-DURATION TRIGGER - WHICH WARNING DAYS ARE PAID?
* Severe days (cyclone/strong) paid from day 1;
* moderate days paid from the 3rd consecutive warning day
sort Date

*Thoothukudi (Gulf of Mannar)
gen ttk_dayn = (ttk == 1)
replace ttk_dayn = ttk_dayn[_n-1] + 1 if ttk == 1 & _n > 1
gen ttk_sev  = (ttk == 1 & inlist(severity, "cyclone", "strong"))
gen ttk_paid = (ttk == 1 & (ttk_sev == 1 | ttk_dayn >= 3))

*Nagapattinam (north coast)
gen nag_dayn = (nag == 1)
replace nag_dayn = nag_dayn[_n-1] + 1 if nag == 1 & _n > 1
gen nag_sev  = (nag == 1 & inlist(severity, "cyclone", "strong"))
gen nag_paid = (nag == 1 & (nag_sev == 1 | nag_dayn >= 3))

*Checks - expect ttk: 38 severe, 138 paid | nag: 18 severe, 44 paid
count if ttk_sev == 1
count if ttk_paid == 1
count if nag_sev == 1
count if nag_paid == 1

*Save: files 05 and 06 rely on these variables
save "Data\imd_spells.dta", replace

log close