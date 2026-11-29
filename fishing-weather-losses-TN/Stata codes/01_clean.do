*To analyse the patterns, frequency and severity of warnings issued by the India Meteorological Department (IMD) to fishermen along the Tamil Nadu coast. 


cd "C:\Users\mohan\Documents\Fishing_policybrief"
capture log close
log using "output\01_clean.log", replace text


*Importing the per_day_IMD data from the overall set of cleaned data

import excel "Data\IMD_data_cleaned.xlsx", sheet("IMD_data_perday") cellrange(A1:L366) firstrow clear

*Renaming for convinence 
rename ( WarningforTNcoasts Windminkmph Nagapattinam10 Ramanathapuram10 Thoothukudi10) (warning windmin nag rmp ttk)

*Identifying the severity of the warnings 
gen severity = ""
tab severity, missing

*step 1
replace severity = "none" if warning == "No"
tab severity, missing 

*step 2 - cyclone or total fishing suspension (from IMD's wording)
replace severity = "cyclone" if warning == "Yes" & /// 
(strpos(upper( Seaareasnamed),"CYCLONE") > 0 | /// 
strpos(upper( Seaareasnamed), "SUSPENSION") > 0)

*step 3 - strong wind, 45 kmph or more (only days not already classified)
replace severity = "strong" if warning == "Yes" & severity == "" & windmin >=45 & !missing(windmin)

*step 4 - Making other days as "moderate"
replace severity = "moderate" if warning == "Yes" & severity == ""
tab severity, missing

*step 5 - saving the file
save "Data\imd_clean.dta", replace

log close 