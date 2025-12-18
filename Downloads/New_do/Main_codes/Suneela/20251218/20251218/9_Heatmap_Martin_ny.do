cd "/proj/sens2024569/lung_function_data/Results/"
*sensitivity main beta-beta. Beta-beta must be combined with resistans_reaktans
local analysis "betabeta" 
*cluster x5 resistans_reaktans
local sort_type "resistans_reaktans" 

clear
save "heatmap_data.dta",replace emptyok

import excel "Results_log10.xlsx",describe
forv i=1/`=r(N_worksheet)'{
	import excel "Results_log10.xlsx",describe
	import excel "Results_log10.xlsx",firstrow clear sheet("`=r(worksheet_`i')'")
	replace maintax=Variable if maintax==""
	gen Type="`=r(worksheet_`i')'"
	drop estimate

	if ("`analysis'")!="betabeta"{
		rename estimate_5_95 estimate
		split estimate,p(" ")
		replace estimate2=subinstr(estimate2,",","",.)
		replace estimate2=subinstr(estimate2,"(","",.)
		replace estimate3=subinstr(estimate3,")","",.)
		destring estimate?,replace
		keep maintax estimate1 estimate2 estimate3 Type qv pv prev
		rename (estimate1 estimate2 estimate3) (est_5_95 lci hci)
	}
	if ("`analysis'")=="betabeta"{
		keep maintax est lci hci Type qv pv prev
		*not true, but convenient
		rename est est_5_95 
	}

	rename Type Variable
	append using "heatmap_data.dta"
	save "heatmap_data.dta",replace
}
drop if maintax==""

*NUMBER OF SIGNIFICANT SPECIES
cap postclose myfile
postfile myfile double N str20 Model_type str20 Significance_type str20 Outcome_type using "heatmap_sig.dta",replace
foreach var3 in IOS CRP{
	foreach var2 in all positive negative{
		foreach var1 in basic full1 full2 any_meds any_abn_spiro any_resp_dis any_cvd_dis{
			preserve
			replace est_5_95=-est_5_95 if strpos(Variable,"x5")
			if "`var3'"=="IOS" keep if strpos(Variable,"fres") | strpos(Variable,"x5") | strpos(Variable,"r5") | strpos(Variable,"r20") | strpos(Variable,"ax")
			if "`var3'"=="CRP" keep if strpos(Variable,"hscrp")
			if "`var2'"=="all" keep if strpos(Variable,"`var1'") & qvalue<0.05
			if "`var2'"=="positive" keep if strpos(Variable,"`var1'") & qvalue<0.05 & est_5_95>0
			if "`var2'"=="negative" keep if strpos(Variable,"`var1'") & qvalue<0.05 & est_5_95<0
			keep maintax
			duplicates drop
			count
			post myfile (`=r(N)') ("`var1'") ("`var2'") ("`var3'")
			restore
		}
	}
}
postclose myfile

preserve
use "heatmap_sig.dta"
export excel "/proj/nobackup/sens2024569/wharf/ulfha881/ulfha881-sens2024569/number_of_significant_results.xlsx",firstrow(variables) replace
restore
*****************************************

preserve
rename est_5_95 estimate
export excel "excel_file_for_heatmap.xlsx",firstrow(variables) replace
restore
gen type="basic" if strpos(Variable,"basic")
replace type="full1" if strpos(Variable,"full1")
replace type="full2" if regexm(Variable,"full2$")
replace type="meds" if regexm(Variable,"any_meds")
replace type="cvd" if regexm(Variable,"any_cvd")
replace type="resp" if regexm(Variabl,"any_resp")
replace type="abnspiro" if regexm(Variabl,"any_abn_spiro")
assert type!=""

tab type
tab Variable
*replace Type="sens_med" if strpos(Variable,"meds_6m")
replace Variable=subinstr(Variable,"_full1","",.)
replace Variable=subinstr(Variable,"_full2","",.)
replace Variable=subinstr(Variable,"_basic1","",.)
replace Variable=subinstr(Variable,"_zscore","",.)
replace Variable=subinstr(Variable,"_any_cvd_dis","",.)
replace Variable=subinstr(Variable,"_any_meds","",.)
replace Variable=subinstr(Variable,"_any_resp_dis","",.)
replace Variable=subinstr(Variable,"_res","",.)
replace Variable=subinstr(Variable,"_any_abn_spiro","",.)

tab Variable
*reverse for plot
replace est_5_95=-est_5_95 if Variable=="x5" 

codebook maintax if type=="full2" & qvalue<0.05 & est>0 & !(strpos(Variable,"neut") | strpos(Variable,"hscrp"))

*keep species with either >=1 sig. with worse lung function or >=2 sig. overall
gen sig=1 if qvalue<0.05 & type=="full2" & !(strpos(Variable,"neut") | strpos(Variable,"hscrp"))
gen sig2=(qvalue<0.05 & type=="full2" & !(strpos(Variable,"neut") | strpos(Variable,"hscrp")) & est>0)
egen sig_sum=sum(sig),by(maintax)
egen sig2_max=max(sig2),by(maintax)
if "`analysis'"!="betabeta" keep if inrange(sig_sum,2,5) | inlist(maintax,"shannon","richness","inv_simpson") | sig2_max==1
drop sig sig2

if ("`sort_type'"=="resistans_reaktans"){
	gen resistans_tmp=(qvalue<0.05 & type=="full2" & (Variable=="r5" | Variable=="r20"))
	gen reaktans_tmp=(qvalue<0.05 & type=="full2" & (Variable=="x5" | Variable=="ax" | Variable=="fres"))
	egen resistans=max(resistans_tmp),by(maintax)
	egen reaktans=max(reaktans_tmp),by(maintax)
	if "`analysis'"!="betabeta" assert resistans==1 | reaktans==1 | inlist(maintax,"shannon","richness","inv_simpson")
	gen both=(resistans==1 & reaktans==1)
	drop resistans_tmp reaktans_tmp
	replace maintax="Species richness" if maintax=="richness"
	replace maintax="Inverse Simpson" if maintax=="inv_simpson"
	replace maintax="Shannon-Weaver" if maintax=="shannon"
}

gen prev_sort=_n
gen abs_est=abs(est_5_95)
*not relevant for sorting order
replace abs_est=0 if type!="full2" | strpos(Variable,"neut") | strpos(Variable,"hscrp") 
gsort -abs_est
*gen tokeep_tmp=1 if _n<60
sort prev_sort
drop abs_est prev_sort
*egen tokeep=max(tokeep_tmp),by(maintax)
*keep if tokeep==1 | inlist(maintax,"shannon","richness","inv_simpson")

*replace Variable=subinstr(Variable,"meds_6m","",.)
*replace Variable=subinstr(Variable,"_1","",.)
rename prev prevalence
*if "`analysis'"!="betabeta" drop if type=="abnspiro"
save "heatmap_data_Martin.dta",replace
use "heatmap_data_Martin.dta",clear
*drop tokee*

*gen sort_order=.
drop if maintax==""

gen Variable_type=Variable+"__"+type
drop Variable type

if ("`sort_type'"=="resistans_reaktans"){
	gsort +sig2_max +sig_sum +both +resistans -maintax
	gen test=0
	replace test=test[_n-1]+1 if maintax[_n-1]!=maintax[_n]
	gen sort_order=sum(test)
	drop test sig2_max sig_sum both resistans reaktans
	replace sort_order=sort_order-3 
	*for consistency with the other alternatives
}

if ("`sort_type'"!="resistans_reaktans"){
		reshape wide prev pv qv est_5_95 lci hci,i(maintax) j(Variable_type) string

	if ("`sort_type'"=="cluster"){	

		rename *crp* A*crp* 
		cluster wardslinkage est*full2 if !inlist(maintax,"shannon","richness","inv_simpson"),name(test)

		gen sort_order=.
		*obs - detta bygger på att dessa tre variabler är sist i datasetet - vilket f.n. är fallet.
		count if !inlist(maintax,"shannon","richness","inv_simpson") 
		forv i=1/`=r(N)'{
			local tmp=test_ord[`i']
			replace sort_order=`i' in `tmp'
		}
		sort sort_order
		drop test_*
		rename A*crp* *crp*
		*46,47,48
		replace sort_order=-1 if maintax=="richness" 
		replace sort_order=-2 if maintax=="inv_simpson"
		replace sort_order=-3 if maintax=="shannon"
		sort sort_order
	}

	if ("`sort_type'"=="x5"){
		gen alpha=(maintax=="richness" | maintax=="inv_simpson" | maintax=="shannon")
		gsort -alpha +est_5_95x5__full2
		gen sort_order=_n
		replace sort_order=sort_order-4 
		*se italic i slutet av koden
	}
replace maintax="Species richness" if maintax=="richness"
replace maintax="Inverse Simpson" if maintax=="inv_simpson"
replace maintax="Shannon-Weaver" if maintax=="shannon"
reshape long prevalence pvalue qvalue est_5_95 lci hci,i(sort_order) j(Variable_type) string
}

split Variable_type,p("__")
rename (Variable_type1 Variable_type2) (Variable type)
drop Variable_type

replace type="extended" if type=="full1"
replace type="full" if type=="full2"

if "`analysis'"=="main"{
	gen sig="*" if qv<0.10
	replace sig="**" if qv<0.05
	replace sig="*" if pv<0.05 & inlist(maintax,"Inverse Simpson","Shannon-Weaver","Species richness")
	replace sig="**" if (pv<(0.05/3) & inlist(maintax,"Inverse Simpson","Shannon-Weaver","Species richness"))
}

if "`analysis'"=="sensitivity"{
	gen sig="*" if qv<0.10
	replace sig="**" if qv<0.05
	replace sig="*" if pv<0.05 & inlist(maintax,"Inverse Simpson","Shannon-Weaver","Species richness")
	replace sig="**" if (pv<(0.05/3) & inlist(maintax,"Inverse Simpson","Shannon-Weaver","Species richness"))
}

split(maintax),p(" ")
replace maintax2=maintax2+" "+maintax3 if maintax3!=""
drop maintax3
replace maintax="italic("+maintax+")" if !regexm(maintax2,"sp[0-9]") & !regexm(maintax1,"[0-9]") & sort_order>-1
replace maintax="italic("+maintax1+") "+maintax2 if regexm(maintax2,"sp[0-9]") & !regexm(maintax1,"[0-9]") & sort_order>-1
replace maintax=subinstr(maintax," ","~",.)

preserve
if "`analysis'"=="main" drop if type=="cvd" | type=="resp" | type=="meds"
if "`analysis'"=="sensitivity" keep if type=="cvd" | type=="resp" | type=="meds" | type=="abnspiro"
replace Variable="CRP" if Variable=="hscrp" 
save "heatmap_data_Martin.dta",replace
restore

if ("`analysis'"=="betabeta"){
	foreach var2 in x5 fres ax r5 r20{
		noi tab Variable
		foreach var in cvd resp meds abnspiro{
			if "`var'"=="cvd" local lab "Cardiovascular disease"
			if "`var'"=="resp" local lab "Respiratory disease"
			if "`var'"=="meds" local lab "Medication use"
			if "`var'"=="abnspiro" local lab "Abnormal spirometry"
			
			preserve
			keep if Variable=="`var2'"
			noi tab Variable
			gen e_tmp=est_5_95 if type=="full"
			egen est_full=max(e_tmp),by(maintax)

			gen labl=maintax if est_full<(-0.05) & est_5_95<(-0.05) & "`var2'"=="x5" & "`var'"=="resp"
			replace labl=subinstr(labl,"italic(","",.)
			replace labl=subinstr(labl,")","",.)

			regress est_5_95 est_full if type=="`var'"
			matrix A=r(table)
			local b : display %9.2f = round(A[1,1], 0.01)
			local r2 : display %9.2f = round(e(r2), 0.01)
			local b : subinstr local b " " "", all
			local r2 : subinstr local r2 " " "", all

			di "`b'"
			di "`r2'"
				
			twoway (scatter est_5_95 est_full if type=="`var'",mlab(labl) mlabcol(black)) (lfit est_5_95 est_full if type=="`var'"), name("`var'_`var2'",replace) graphregion(color(white)) xtitle("Coefficient" "(main analysis)") ytitle("Coefficient" "(`lab')") legend(off) text(0.09 -0.1 "B=`b'",color(black) size(*0.7) justification(right)) text(0.05 -0.1 "R{sub:2}=`r2'",color(black)  size(*0.7) justification(right)) xlabel(-0.15 -0.10 -0.05 0 0.05 0.10) ylabel(-0.15 -0.10 -0.05 0 0.05 0.10)
			restore
		}
	}
	graph combine resp_x5 cvd_x5 meds_x5 abnspiro_x5,xcommon ycommon title("             {it:X}{sub:5}",justification(center)) row(4) name("x5",replace) 
	graph combine resp_fres cvd_fres meds_fres abnspiro_fres,xcommon ycommon title("             {it:f}{sub:res}",justification(center)) row(4) name("fres",replace)
	graph combine resp_ax cvd_ax meds_ax abnspiro_ax,xcommon ycommon title("             A{it:X}",justification(center)) row(4) name("ax",replace)
	graph combine resp_r5 cvd_r5 meds_r5 abnspiro_r5,xcommon ycommon title("             {it:R}{sub:5}",justification(center)) row(4) name("r5",replace)
	graph combine resp_r20 cvd_r20 meds_r20 abnspiro_r20,xcommon ycommon title("             {it:R}{sub:20}",justification(center)) row(4) name("r20",replace)

	graph combine x5 fres ax r5 r20, xcommon ycommon col(5)
	graph save "beta-beta.gph", replace
	graph export "beta-beta.eps", replace
	graph save "/proj/nobackup/sens2024569/wharf/ulfha881/ulfha881-sens2024569/beta-beta.gph",replace
	graph export "/proj/nobackup/sens2024569/wharf/ulfha881/ulfha881-sens2024569/beta-beta.eps",replace
	*zipfile "beta-beta.tif" "heatmap_cluster_20250704.tiff" "heatmap_reaktans_20250704.tiff", saving("Beta_beta_heatmap_20250704",replace)
}


