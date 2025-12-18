//Extracts questionnaire data on birth country and physical activity (sens2024569)
//n=11287
cd "/home/ulfha881/Desktop/Luka/MyData"

clear
clear matrix
clear mata
set maxvar 6500

import delimited "/cygnus/proj/SCAPIS/Other/Alcohol/data/raw/SCAPIS-DATA-PETITION-583-20240607.csv",clear varnames(1)
keep subject site cqli011 cqli013 cqli014 cqpa*
save "phyiscal_activity_questionnaire.dta",replace
