# Automated Molecular Analytics Pipeline

A data engineering workflow applied to computational science,
combining Bash-based process automation with Python data 
analysis and visualization.

## Project Components

### 1. Process Orchestration (Bash)

The script `scripts/pipeline_iones.sh` automates the preparation
and execution of molecular dynamics simulations in GROMACS.

- **Automation:** Manages 8 critical pipeline stages, from 
  simulation box creation to production runs.
- **Error handling:** Implements validation checks at each step 
  to ensure data integrity and reproducibility.

### 2. Analysis & Visualization (Python)

The script `analysis/plotter2.py` processes the simulation output.

- **ETL:** Cleans raw data by filtering metadata and normalizing
  time units for consistent analysis.
- **Reporting:** Generates publication-quality plots using Seaborn
  with custom color palettes for improved readability.

## Impact

This pipeline reduces manual intervention time by ~70%, enabling
reproducible and scalable analysis in High-Performance Computing
(HPC) environments.

## Tech Stack

- Python · Bash · Seaborn · Pandas · GROMACS
- Environment: HPC cluster (Linux)

## Author

Etna López — [LinkedIn](https://www.linkedin.com/in/etna-lopez-garcia)
