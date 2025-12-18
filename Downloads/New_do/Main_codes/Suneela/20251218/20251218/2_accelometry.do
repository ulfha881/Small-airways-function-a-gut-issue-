//Extract accelometry data from sens2024569

cd "/castor/project/proj/SCAPIS/Gutsy/Dog_ownership/Raw/Petition_235_updatedMay2022/PETITION-235/"
import delimited SCAPIS-DATA-PETITION-235-20220510.csv,clear
keep subject lipa-vm3cpm
rename subject scapis_id
cd "/home/ulfha881/Desktop/Andrei/MyData/"
save "accelerometry.dta",replace
