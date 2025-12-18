1. 1_birth_country_PA acquires birth country and physical activity questionnaire data
2. 2_accelometry acquires accelometry data
3. 3_Birth_country.R creates birth country categories from the raw questionnaire answers
4. Calculates diversity metrics from microbiota data using R functions (4a) and manually (4b). Checks that results are identical
5. 5_merge_all_files merges the datasets (microbiota, spirometry [from Andrei], questionnaire data, accelometry, diversity indices.
6. 6_reshape_code merges with PPI prescriptions and antibiotics prescriptions (created from the drug register)
7. creation_of_new_dataset creates one single dataset from which to run the analyses
8. Template_Martin_log10_loop runs the main and sensitivity analyses
9. Heatmap_Martin_ny reshapes the files from the analyes to be suitable for heatmap generation
10. 10_heatmap_Martin2 generates the heatmap
11. 11_GMM runs the gut metabolic modules analyses. 