#!/bin/bash
#SBATCH -A sens2024569
#SBATCH -t 15:00
module load R_packages/4.1.1
Rscript --vanilla "/proj/sens2024569/lung_function_data/Codes/10_heatmap_Martin2.R"
