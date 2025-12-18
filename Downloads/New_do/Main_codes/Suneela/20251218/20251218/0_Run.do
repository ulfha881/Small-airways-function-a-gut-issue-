do "/proj/sens2024569/lung_function_data/Codes/3_Birth_country.do"
do "/proj/sens2024569/lung_function_data/Codes/4b_diversity_indices.do"
do "/proj/sens2024569/lung_function_data/Codes/5_merge_all_files.do"
do "/proj/sens2024569/lung_function_data/Codes/6_reshape_code.do"
do "/proj/sens2024569/lung_function_data/Codes/7_creation_of_new_dataset.do"
do "/proj/sens2024569/lung_function_data/Codes/8_Template_Martin_log10_loop.do"

shell dos2unix "/proj/sens2024569/lung_function_data/Codes/10_heatmap_Martin2.sh"

*This is for running the 2x2 combinations of cluster/resistans_reaktans and main/sensivity for the heatmaps
*The first four shell sed may or may not be needed - they are there as a safeguard
shell sed -i 's/sort_type \"resistans_reaktans\"/sort_type \"cluster\"/' "/proj/sens2024569/lung_function_data/Codes/9_Heatmap_Martin_ny.do"
shell sed -i 's/analysis \"betabeta\"/analysis \"main\"/' "/proj/sens2024569/lung_function_data/Codes/9_Heatmap_Martin_ny.do"
shell sed -i 's/analysis \"sensitivity\"/analysis \"main\"/' "/proj/sens2024569/lung_function_data/Codes/9_Heatmap_Martin_ny.do"
do "/proj/sens2024569/lung_function_data/Codes/9_Heatmap_Martin_ny.do"
shell sed -i 's/sort_type=\"resistans_reaktans\"/sort_type=\"cluster\"/' "/proj/sens2024569/lung_function_data/Codes/10_heatmap_Martin2.R"
shell sed -i 's/analysis=\"sensitivity\"/analysis=\"main\"/' "/proj/sens2024569/lung_function_data/Codes/10_heatmap_Martin2.R"
shell bash "/proj/sens2024569/lung_function_data/Codes/10_heatmap_Martin2.sh"

shell sed -i 's/sort_type \"cluster\"/sort_type \"resistans_reaktans\"/' "/proj/sens2024569/lung_function_data/Codes/9_Heatmap_Martin_ny.do"
do "/proj/sens2024569/lung_function_data/Codes/9_Heatmap_Martin_ny.do"
shell sed -i 's/sort_type=\"cluster\"/sort_type=\"resistans_reaktans\"/' "/proj/sens2024569/lung_function_data/Codes/10_heatmap_Martin2.R"
shell bash "/proj/sens2024569/lung_function_data/Codes/10_heatmap_Martin2.sh"

shell sed -i 's/analysis \"main\"/analysis \"sensitivity\"/' "/proj/sens2024569/lung_function_data/Codes/9_Heatmap_Martin_ny.do"
do "/proj/sens2024569/lung_function_data/Codes/9_Heatmap_Martin_ny.do"
shell sed -i 's/analysis=\"main\"/analysis=\"sensitivity\"/' "/proj/sens2024569/lung_function_data/Codes/10_heatmap_Martin2.R"
shell bash "/proj/sens2024569/lung_function_data/Codes/10_heatmap_Martin2.sh"

shell sed -i 's/sort_type \"resistans_reaktans\"/sort_type \"cluster\"/' "/proj/sens2024569/lung_function_data/Codes/9_Heatmap_Martin_ny.do"
do "/proj/sens2024569/lung_function_data/Codes/9_Heatmap_Martin_ny.do"
shell sed -i 's/sort_type=\"resistans_reaktans\"/sort_type=\"cluster\"/' "/proj/sens2024569/lung_function_data/Codes/10_heatmap_Martin2.R"
shell bash "/proj/sens2024569/lung_function_data/Codes/10_heatmap_Martin2.sh"

shell sed -i 's/sort_type \"cluster\"/sort_type \"resistans_reaktans\"/' "/proj/sens2024569/lung_function_data/Codes/9_Heatmap_Martin_ny.do"
shell sed -i 's/analysis \"sensitivity\"/analysis \"betabeta\"/' "/proj/sens2024569/lung_function_data/Codes/9_Heatmap_Martin_ny.do"
do "/proj/sens2024569/lung_function_data/Codes/9_Heatmap_Martin_ny.do"

do "/proj/sens2024569/lung_function_data/Codes/11_GMM.do"
