# Makefile for FWA Bayesian Anomaly Detection
# Usage:
#   make setup      -> create conda env from environment.yml
#   make notebook   -> open Jupyter notebook interface
#   make clean      -> remove temporary files and outputs

ENV_NAME=fwa-bayes

setup:
	conda env create -f environment.yml || conda env update -f environment.yml
	@echo "Activate with: conda activate $(ENV_NAME)"

notebook:
	@echo "Starting Jupyter Notebook..."
	conda run -n $(ENV_NAME) jupyter notebook

clean:
	rm -rf __pycache__ .ipynb_checkpoints out/*.csv data/*.csv
	@echo "Cleaned temporary files."
