*This code calculates Shannon, inverse Simpson and richness. 
cd "/proj/sens2024569/lung_function_data/Results/"
clear
clear matrix
clear mata
set maxvar 10000
*Downsampled dataset of relative abundances
import delimited "/proj/sens2024569/microbiota_transfer/scapis_metagenomics_mgs_ds_relative_abundances_v1.0.tsv",clear varnames(1)
unab loc: hmgs*

foreach var of varlist hmgs*{
	assert `var'!=.
	assert `var'<=100
	replace `var'=`var'/100
	replace `var'=. if `var'==0
	gen `var'L=log(`var')
}
egen richness=rownonmiss(hmgs*)

foreach var of local loc{
	replace `var'L=`var'*`var'L
}
egen shannon=rowtotal(*L)
replace shannon=-shannon
drop *L
foreach var of varlist hmgs*{
	replace `var'=`var'^2
}
egen simpson=rowtotal(hmgs*)
gen inv_simpson=1/simpson
keep scapis_id richness shannon inv_simpson
save "diversity_indices.dta",replace
*merge 1:1 scapis_id using "diversity2.dta",nogenerate 
*gen isimp2=1/(1-simp)
