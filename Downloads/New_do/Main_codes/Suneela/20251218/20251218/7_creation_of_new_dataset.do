clear
clear mata
clear matrix
set maxvar 7000

use "/proj/sens2024569/lung_function_data/MyData/MainData.dta",clear
*UH 20251015
rename Region birth_country

* Generate new variables *

tab smokestatus 
replace smokestatus=. if smokestatus==9

tab q008
gen education=q008
replace education=. if education==4
codebook education

tab q030qx q030r
tab q030qx q030r1
gen asthma=.
replace asthma=0 if q030qx==0 
replace asthma=1 if q030qx==1 | q030r==1 | q030r1==1

*maybe use the one below as it contains both asthma ever and current + medication
*gen asthma_3cat=. 
*replace asthma_3cat=0 if q030qx==0
*replace asthma_3cat=1 if q030qx==1
*replace asthma_3cat=2 if q030r==1 & q030r1==1
*codebook asthma_3cat

gen asthma_3cat=.
replace asthma_3cat=0 if q030qx==0 
replace asthma_3cat=1 if q030qx==1 | q030r==1
replace asthma_3cat=2 if q030r1==1 & (q030qx==1 | q030r==1)
codebook asthma_3cat

gen asthma_curr=.
replace asthma_curr=0 if asthma<.
replace asthma_curr=1 if q030r==1
codebook asthma_curr

gen asthma_curr_med=.
replace asthma_curr_med=0 if asthma_curr==1
replace asthma_curr_med=1 if q030r1==1 & asthma_curr==1
codebook asthma_curr_med

tab q030px
tab q030p4
tab q030px q030p4
gen copd_chrobro_emph=.
replace copd_chrobro_emph=0 if q030px==0
replace copd_chrobro_emph=1 if q030px==1 | q030p4==1
codebook copd_chrobro_emph

tab q030xx
tab q030y
tab q030xx q030y
gen reumatic=.
replace reumatic=0 if q030xx==0
replace reumatic=1 if q030xx==1 | q030y==1
codebook reumatic

tab q030dx
tab q030d
tab q030dx q030d
gen heart_failure=.
replace heart_failure=0 if q030dx==0
replace heart_failure=1 if q030dx==1 | q030d==1
codebook heart_failure

tab q030jx
tab q030j
tab q030jx q030j
gen hypertension=.
replace hypertension=0 if q030jx==0
replace hypertension=1 if q030jx==1 | q030j==1
codebook hypertension

tab q030kx
tab q030k
tab q030kx q030k
gen hyperlipidemia=.
replace hyperlipidemia=0 if q030kx==0
replace hyperlipidemia=1 if q030kx==1 | q030k==1
codebook hyperlipidemia

tab q030zx
tab q030z3
tab q030zx q030z3
gen cancer=.
replace cancer=0 if q030zx==0
replace cancer=1 if q030zx==1 | q030z3==1
codebook cancer

tab q030wx
tab q030w2
tab q030wx q030w2
gen chrons_ulcercholit=.
replace chrons_ulcercholit=0 if q030wx==0
replace chrons_ulcercholit=1 if q030wx==1 | q030w2==1
codebook chrons_ulcercholit

tab diabd
gen diabetes=diabd
tab diabetes
codebook diabetes
replace diabetes=1 if diabetes==0 | diabetes==1 | diabetes==2 | diabetes==3
replace diabetes=0 if diabetes==4
codebook diabetes

gen diabetes_3cat=diabetes
replace diabetes_3cat=2 if diabetes==1 & q030l==1
tab diabetes_3cat
codebook diabetes_3cat

sum Fibrer
gen fiber=Fibrer
sum fiber

drop if birth_country==""
rename birth_country birth_country_str
encode birth_country_str,gen(birth_country)

tab cqpa012
gen physical_activity=.
replace physical_activity=0 if cqpa012==3
replace physical_activity=1 if cqpa012==2
replace physical_activity=2 if cqpa012==1
replace physical_activity=3 if cqpa012==0
tab physical_activity cqpa012

rename cqme001 paracet_2w

rename cqme002 ibuprof_2w

rename cqme003 diclofen_2w

rename cqme004 acetylsal_2w

rename Gender sex

rename agev1 age

rename PPI ppi_6m

rename antibiotics antibiotics_6m

rename H02 sys_steroids_6m

rename R03 copd_asthma_meds_6m

rename PPI_metabolites_included ppi_metabolites_6m

gen any_resp_dis=.
replace any_resp_dis=1 if asthma==1 | copd_chrobro_emph==1
replace any_resp_dis=0 if asthma==0 & copd_chrobro_emph==0
codebook any_resp_dis
tab any_resp_dis

//FRÅGA: HUR GÖRA MED MISSING?
gen any_cvd_dis = (q030ax==1 | q030bx==1 | q030cx==1 | q030dx==1 | q030ex==1 | q030fx==1 | q030gx==1)
*gen any_cvd_dis=.
*replace any_cvd_dis=1 if reumatic==1 | heart_failure==1 | hyperlipidemia==1 | hypertension==1 | diabetes==1
*replace any_cvd_dis=0 if reumatic==0 & heart_failure==0 & hyperlipidemia==0 & hypertension==0 & diabetes==0
*codebook any_cvd_dis
*tab any_cvd_dis

gen any_chronic_dis=.
replace any_chronic_dis=1 if asthma==1 | copd_chrobro_emph==1 | reumatic==1 | heart_failure==1 | hyperlipidemia==1 | hypertension==1 | diabetes==1
replace any_chronic_dis=0 if asthma==0 & copd_chrobro_emph==0 & reumatic==0 & heart_failure==0 & hyperlipidemia==0 & hypertension==0 & diabetes==0
codebook any_chronic_dis
tab any_chronic_dis

*UH*********
gen any_meds=1 if ppi_6m==1 | ppi_metabolites_6m==1 | antibiotics_6m==1 | sys_steroids==1
replace any_meds=0 if ppi_6m==0 & ppi_metabolites_6m==0 & antibiotics_6m==0 & sys_steroids==0
*******************************************

* generate abnormal IOS - REMEMBER TO DO STEP 1 FIRST!!!*
gen iosdata=1 if R5<. & R20<. & ResFreq<. & X5<. & AX<.
tab iosdata
keep if iosdata==1

rename R5_SCAPIS_95 R5Post_SCAPIS_95
rename R20_SCAPIS_95 R20Post_SCAPIS_95
rename X5_SCAPIS_05 X5Post_SCAPIS_05
rename AX_SCAPIS_95 AXPost_SCAPIS_95
rename ResFreq_SCAPIS_95 ResFreqPost_SCAPIS_95

gen highr5post=1 if R5>R5Post_SCAPIS_95 & R5<.
recode highr5post(.=0) if R5<.
tab highr5post

gen highr20post=1 if R20>R20Post_SCAPIS_95 & R20<.
recode highr20post(.=0) if R20<.
tab highr20post

gen lowx5post=1 if X5<X5Post_SCAPIS_05 & X5<.
recode lowx5post(.=0) if X5<.
tab lowx5post

gen highaxpost=1 if AX>AXPost_SCAPIS_95 & AX<.
recode highaxpost(.=0) if AX<.
tab highaxpost

gen highresfreqpost=1 if ResFreq>ResFreqPost_SCAPIS_95 & ResFreq<.
recode highresfreqpost (.=0) if ResFreq<.
tab highresfreqpost

gen postavvios=1 if highr5post==1 | highaxpost==1 | highr20post==1 | lowx5post==1 | highresfreqpost==1
recode postavvios (.=0) if highr5post==0 & highaxpost==0 & highr20post==0 & lowx5post==0 & highresfreqpost==0
tab postavvios

gen abn_ios_0to5= highr5post + highr20post + lowx5post + highaxpost + highresfreqpost
tab abn_ios_0to5

gen r5_50perc= 0.9650 - (0.0006*age) - (0.0048*Height) + (0.0022*Weight) if sex==1
replace r5_50perc= 0.9458 - (0.0004*age) - (0.0045*Height) + (0.0020*Weight) if sex==2

gen r20_50perc= 0.7111 - (0.0007*age) - (0.0030*Height) + (0.0011*Weight) if sex==1
replace r20_50perc=	0.6467 - (0.0007*age) - (0.0023*Height) + (0.0008*Weight) if sex==2

gen x5_50perc=	-0.2836 - (0.0000*age) + (0.0014*Height) - (0.0004*Weight) if sex==1
replace x5_50perc=	-0.4124 - (0.0001*age) + (0.0023*Height) - (0.0008*Weight) if sex==2

gen ax_50perc= 0.8988 + (0.0001*age) - (0.0054*Height) + (0.0022*Weight) if sex==1
replace ax_50perc= 	1.6015 + (0.0004*age) - (0.0104*Height) + (0.0046*Weight) if sex==2

gen fres_50perc=	27.6349 + (0.0100*age) - (0.1393*Height) + (0.0692*Weight) if sex==1
replace fres_50perc=	32.0529 + (0.0070*age) - (0.1674*Height) + (0.0798*Weight) if sex==2

* 95th and 5th percentile *

gen r5_95perc= 1.3695 - (0.0015*age) - (0.0063*Height) + (0.0027*Weight) if sex==1
replace r5_95perc= 1.4759 - (0.0004*age) - (0.0068*Height) + (0.0022*Weight) if sex==2

gen r20_95perc= 1.0533 - (0.0019*age) - (0.0038*Height) + (0.0009*Weight) if sex==1
replace r20_95perc= 1.0058 - (0.0010*age) - (0.0035*Height) + (0.0008*Weight) if sex==2

gen x5_5perc= -0.5014 - (0.0004*age) + (0.0027*Height) - (0.0008*Weight) if sex==1
replace x5_5perc= -0.6617 + (0.0001*age) + (0.0035*Height) - (0.0011*Weight) if sex==2

gen ax_95perc= 3.1632 + (0.0023*age) - (0.0200*Height) + (0.0083*Weight) if sex==1
replace ax_95perc= 3.8048 + (0.0036*age) - (0.0244*Height) + (0.0090*Weight) if sex==2

gen fres_95perc= 47.8272 + (0.0568*age) - (0.2584*Height) + (0.1162*Weight) if sex==1
replace fres_95perc= 47.1556 + (0.0261*age) - (0.2364*Height) + (0.0872*Weight) if sex==2

* SD *
gen r5_sd= (r5_95perc-r5_50perc)/1.645
gen r20_sd= (r20_95perc-r20_50perc)/1.645
gen x5_sd= (x5_50perc-x5_5perc)/1.645
gen ax_sd= (ax_95perc-ax_50perc)/1.645
gen fres_sd= (fres_95perc-fres_50perc)/1.645

* zscore *
gen r5_zscore=(R5-r5_50perc)/r5_sd
gen r20_zscore=(R20-r20_50perc)/r20_sd
gen x5_zscore=(X5-x5_50perc)/x5_sd
gen ax_zscore=(AX-ax_50perc)/ax_sd
gen fres_zscore=(ResFreq-fres_50perc)/fres_sd

*any abnormal spiro*
gen abn_fev1=1 if PostFEV1L<PostFEV1_SCAPIS_LLN & PostFEV1L<.
recode abn_fev1 (.=0) if PostFEV1L<.
gen abn_fvc=1 if PostFVC<PostFVC_SCAPIS_LLN & PostFVC<.
recode abn_fvc (.=0) if PostFVC<.
gen abn_fev1fvc=1 if Postfev1_fvc<PostFEV1FVC_SCAPIS_LLN & Postfev1_fvc<.
recode abn_fev1fvc (.=0) if Postfev1_fvc<.
tab abn_fev1fvc
gen any_abn_spiro=1 if abn_fev1==1 | abn_fvc==1 | abn_fev1fvc==1
recode any_abn_spiro (.=0) if abn_fev1==0 & abn_fvc==0 & abn_fev1fvc==0
************************

gen studypop=.
replace studypop=1 if abn_ios_0to5<. & sex<. & age<. & birth_country<. & bmi<. & smokestatus<. & education<. & physical_activity<. & ppi_metabolites_6m<. & antibiotics_6m<. & sys_steroids_6m<. & fiber<. & diabetes_3cat<. & asthma_3cat<. & any_chronic_dis<. 
keep if studypop==1
assert q030ax!=. & q030bx!=. & q030cx!=. & q030dx!=. & q030ex!=. & q030fx!=.

foreach var in q030ax q030bx q030cx q030dx q030ex q030fx q030gx{
	assert `var'!=.
}

save "/proj/sens2024569/lung_function_data/MyData/Dataset_Martin_20251015.dta",replace

*,nogenerate
