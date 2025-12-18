cd "/proj/sens2024569/lung_function_data/"
import excel "/proj/sens2024569/lung_function_data/OriginalData/country_freqs.xlsx",clear firstrow
duplicates drop
rename birthcountry cqli011
merge 1:n cqli011 using "/proj/sens2024569/lung_function_data/OriginalData/birth_country_PA_questionnaire.dta",keep(match using)
replace cqli011=strtrim(cqli011)
replace obsoletecountry=strtrim(obsoletecountry)
replace Region="Europe" if inlist(obsoletecountry,"CZECHOSLOVAKIA","EAST GERMANY","PRUSSIA","WEST GERMANY","YUGOSLAVIA","STATE OF SLOVENES, CROATS, AND SERBS","INGRIA")
replace Region="Europe" if inlist(cqli011,"EUROPA","SODETHTYSKLAND","SUOMI","KARELIA,FINLAN","SAPMI","SOUMI")
replace cqli011=strupper(cqli011)
replace Region="Asia" if inlist(cqli011,"KURDISTAN", "KURDISTAN (SÖDRE)", "´KURDISTAN", "IRA")
replace Region="Asia" if inlist(cqli011,"KURDISTAN (SöDRE)", "ASIEN", "IRAG", "KOREA", "KURDISTAN (ÖSTRE)")
replace Region="Asia" if inlist(cqli011,"KOREA", "REPUBLIKEN KINA (TAIWAN)")
replace Region="Asia" if inlist(cqli011,"KURDESTAN","KURDISATN","KURDISTAB","KURDITAN")
replace Region="Asia" if inlist(cqli011,"USSR/AZERBAIJAN","TAIWAN","TAIWAN, PROVINCE OF CHINA")
replace Region="Europe" if strpos(cqli011,"SOUMI")
replace Region="Europe" if strpos(cqli011,"KARELIA,FINLAN")
replace Region="Europe" if strpos(cqli011,"KARELEN")
replace Region="Europe" if strpos(cqli011,"SAPMI")
replace Region="Europe" if strpos(cqli011,"EUROPA")
replace Region="Europe" if strpos(cqli011,"SODETHTYSKLAND")
*"Asia",
replace Region="Others" if inlist(cqli011,"KONGO","AFRIKA","NORDAMERIKA")
replace Region="Others" if inlist(Region,"Africa","Americas","Oceania")
replace Region="Sweden" if corrected=="SWEDEN"
replace Region="Scandinavia" if inlist(corrected,"SWEDEN","DENMARK","NORWAY","FINLAND")
save "/proj/sens2024569/lung_function_data/MyData/birth_country_PA_questionnaire_clean.dta",replace
