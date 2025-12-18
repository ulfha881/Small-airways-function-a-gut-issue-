*Code generating wide datasets for PPI and antibiotics, so that they can be merged 1:1 with the main data.
*I generate two separate datasets - one for PPI and one for antibiotics. 
*Each dataset contains hundreds of variables (a few indivduals has more several hundred prescriptions during the time period)


*cd "/home/ulfha881/Desktop/Andrei/MyData/" - change this to the folder of your choice
cd "/proj/sens2024569/lung_function_data/MyData/"
*note to self: R03 = COPD medication
foreach var in PPI antibiotics R03 H02{
	if "`var'"=="PPI" | "`var'"=="antibiotics" import delimited "/proj/sens2024569/lung_function_data/OriginalData/SCAPIS-REGISTERSU-1715-LMED-20220511-T_R_LMED_27947_2021.txt",clear //16128 individuals
	if "`var'"=="R03" | "`var'"=="H02" import delimited "/proj/sens2024569/lung_function_data/OriginalData/SCAPIS-REGISTERPETITION-284-20211210-UT_LMED__9771_2018.txt",clear //16128 individuals
	keep id edatum atc
	rename id scapis_id
	if "`var'"=="PPI" gen `var'=regexm(atc,"^A02BC")
	if "`var'"=="antibiotics" gen `var'=regexm(atc,"^J01")
	if "`var'"=="H02" gen `var'=regexm(atc,"^H02")
	if "`var'"=="R03" gen `var'=regexm(atc,"^R03")
	keep if `var'==1
	gen `var'_date=date(edatum,"YMD")
	format `var'_date %td
	drop edatum
	drop atc `var'
	*makes sure the new variables are ordered in time for each individual ("PPI_date1"=earliest PPI date in the dataset, etc.)
	bysort scapis_id (`var'_date): gen time=_n 
	reshape wide `var'_date,i(scapis_id) j(time)
	save "`var'_data.dta",replace
}

*a code for creating "PPI_within_last_year" and "antibiotics_within_last_year" variables
*I use the "last year before day of visit 1", which may not be best. You can substitute "Day1VisitD" in the code for a better choice if so.
*(and of course, change 365.24 days in the "inrange" function to half a year, or a month, or two years instead)
clear
clear matrix
clear mata
set maxvar 6500
use "merged_data.dta",clear

foreach var in PPI antibiotics H02 R03{
	merge 1:1 scapis_id using "`var'_data.dta",nogenerate keep(master match) 
	*since there is over 16,000 SCAPIS individuals in the drug register,
	*and some individuals are not taking either PPI or antibiotics during the time period, we expect there to be non-matching individuals in both datasets.
	gen `var'=0
	*loops over all PPI expedition dates, and checks whether this date occurs during the year immediately prior to day 1. If this happens at least once for an individual, the variable PPI is assigned to "1"
	*(similar for antibiotics).

	*Quote from QC-report: "Technical variable "sample_storage_time" was created as the number of days between SCAPIS visit 2 and when CM received the delivery."
	foreach v2 of varlist `var'_date*{ 
		replace `var'=1 if inrange(`v2',Day2VisitD-365.24/2,Day2VisitD)
	}

	assert `var'==0 if `var'_date1==.
	replace `var'=. if Day2VisitD==.
	*now these hundreds of variables are superfluous
	drop `var'_date* 
	replace `var'=. if NoConsentDrugReg==1
}

*rename q005a q005a_composite
*rename q005_old q005a
drop NoConsentDrugReg
egen PPI_metabolites_included=rowmax(PPI met_100002725_non_minimum met_100002808_non_minimum)
*i.e. not linkage from drug reg. could be discussed, but...
replace PPI_metabolites_included=. if PPI==. 
save "MainData.dta",replace
