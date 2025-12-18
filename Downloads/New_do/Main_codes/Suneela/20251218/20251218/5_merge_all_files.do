cd "/proj/sens2024569/lung_function_data/"

clear
clear mata
clear matrix
set maxvar 6000

import delimited "/proj/sens2024569/lung_function_data/OriginalData/scapis_metabolon_measurements_batchnorm_v2.1.tsv",clear
keep scapis_id met_100002725 met_100002808
foreach var in met_100002725 met_100002808{
	assert `var'!=.
	egen tmp=min(`var')
	gen `var'_non_minimum=(`var'!=tmp)
	drop tmp
}
save "MyData/metabolites.dta",replace

import delimited "/proj/sens2024569/microbiota_transfer/scapis_metagenomics_technical_variables_v1.0.tsv",clear
keep extraction_plate scapis_id
save "MyData/plate.dta",replace

import delimited "/proj/sens2024569/microbiota_transfer/scapis_metagenomics_mgs_relative_abundances_v1.0.tsv",clear varnames(1)
*both spirometry and microbiota (n=9816)
merge 1:1 scapis_id using "/proj/sens2024569/lung_function_data/OriginalData/spiro ios uppsala malmö scapis till ulf.dta",keep(match) nogenerate
*accelometry (n=4839)
merge 1:1 scapis_id using "OriginalData/accelerometry.dta",keep(master match) nogenerate
*(n=9816)
merge 1:1 scapis_id using "MyData/plate.dta",keep(master match) nogenerate
*n=8615
merge 1:1 scapis_id using "MyData/metabolites.dta",keep(master match) nogenerate
*n=9816
merge 1:1 scapis_id using "Results/diversity_indices.dta",keep(master match) nogenerate
rename scapis_id subject
*n=9816
merge 1:1 subject using "MyData/birth_country_PA_questionnaire_clean.dta",keep(master match) nogenerate
*n=9791.
drop _merge
merge 1:1 subject using "OriginalData/medications.dta",keep(master match)
*tmp remove - UH
gen NoConsentDrugReg=(_merge==1)
*Note that it's logical to use "medications" (from Gabriel) to create the NoConsent-variable
*and NOT the drug register, since people without any prescriptions at all are - of course - not there
*(but should still be counted as 0:s)
drop _merge
rename subject scapis_id
save "MyData/merged_data.dta",replace
