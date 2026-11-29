*This file analysis the data per month and per district basis 

cd "C:\Users\mohan\Documents\Fishing_policybrief"
capture log close
log using "output\02_describe.log", replace text
use "Data\imd_clean.dta", clear

*checking 
describe
tab severity, missing

preserve

*collapsing daily data into montly totals of warning days 
collapse (sum) nag rmp ttk , by (Month) 
list
graph bar (sum) nag rmp ttk, over(Month)
export excel "output\monthly_warnings.xlsx", firstrow(variables) replace
graph bar (sum) nag rmp ttk, over(Month) ///
title("The distibution of warning days by months 2025") ///
ytitle("Warning days") ///
b1title("Month") ///
legend(label(1 "North coast - Nagapattinam") ///
label(2 "Gulf of Mannar - Ramanathapuram & Thoothukudi"))
graph export "output\monthly_warnings.png", replace


restore

log close 
