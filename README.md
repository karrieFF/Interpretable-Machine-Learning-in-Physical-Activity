# Interpretable Machine Learning in Physical Activity

Research code for analyzing physical activity and sports participation using
tree-based machine learning models. The notebooks cover missing-value
imputation, model comparison, feature importance, feature selection, and partial
dependence plots. An R script provides survey-weighted descriptive statistics
and correlations.

## Repository contents

| File | Purpose |
| --- | --- |
| [01 download different versions of sklearn.ipynb](01%20download%20different%20versions%20of%20sklearn.ipynb) | Install scikit-learn 1.1.2 and 1.3.2 in separate target directories. |
| [02 data preprocessing.ipynb](02%20data%20preprocessing.ipynb) | Select variables, replace missing-value codes, impute with MissForest, and export `data_impute.csv`. |
| [03 Main analysis_PA.ipynb](03%20Main%20analysis_PA.ipynb) | Analyze physical activity using SMOTETomek resampling, model comparison, feature importance, and partial dependence plots. |
| [03 Main analysis_Sports participation.ipynb](03%20Main%20analysis_Sports%20participation.ipynb) | Recode sports participation, compare classifiers, rank predictors, and generate partial dependence plots. |
| [04 Appendix_Hyperparameters tuning.ipynb](04%20Appendix_Hyperparameters%20tuning.ipynb) | Tune a random forest with five-fold grid search using a supplied feature matrix `X` and target `y`. |
| [Survey analysis.R](Survey%20analysis.R) | Impute survey data and calculate weighted and unweighted frequencies, weighted means, standard deviations, and correlations. |

## Requirements

The notebook comments identify **Python 3.8.9**, with **scikit-learn 1.1.2** for
imputation and **scikit-learn 1.3.2** for the main analyses. Other imported Python
packages are:

- `numpy`
- `pandas`
- `matplotlib`
- `missingpy`
- `imbalanced-learn`
- `xgboost`

Use Jupyter Notebook or JupyterLab to open the `.ipynb` files. Versions of the
other dependencies are not pinned in this repository, so a fully reproducible
environment is not supplied. The preprocessing notebook includes a compatibility
alias for `missingpy`'s use of scikit-learn internals.

The R script requires `survey`, `plyr`, `missForest`, and `jtools`. Install them
in an R session before running the script:

```r
install.packages(c("survey", "plyr", "missForest", "jtools"))
```

## Data availability

The data are not included in this repository. Please contact the author to
request access to the data.

## Data preparation

The scripts reference local Windows paths that must be replaced with paths to
the data on your computer.

The Python preprocessing notebook defines the required columns in `Vars`,
including the outcomes `PhysAct_21` and `sports_21` and demographic, household,
school, neighborhood, and health variables. It treats `90`, `95`, `96`, `98`,
and `99` as missing before imputation.

The main analysis notebooks select predictors using the inclusive column slice
`SC_AGE_YEARS` through `VideoCOVID_21`, so column order matters. They also load
separate recoded intermediate CSV files. Prepare those files and verify their
outcome coding before model fitting; the notebooks do not automatically export
every intermediate dataset they later read.

The R analysis additionally requires survey design columns `HHID`, `FIPSST`,
`STRATUM`, and `FWC`. Its missing-value replacement currently handles code `99`.

## Running the analyses

1. Set up the Python dependencies and open the notebooks in Jupyter.
2. If using the version-specific installation notebook, replace `somepath/`
   with your chosen base directory. Update the corresponding `sys.path.insert`
   paths in preprocessing and both main analysis notebooks. Restart the kernel
   when switching scikit-learn versions.
3. Update input and output paths, then run `02 data preprocessing.ipynb` to
   generate the imputed data.
4. Prepare the recoded intermediate CSV files expected by each main analysis
   notebook, and update their read paths to match your files.
5. Run the physical activity and sports participation notebooks separately.
   Each compares random forest, gradient boosting, AdaBoost, and XGBoost
   classifiers using a 75% training / 25% test split with `random_state=0`.
6. For optional hyperparameter tuning, define `X` and `y` in the appendix
   notebook before running its grid search.
7. For survey statistics, update the paths in `Survey analysis.R` and run it
   in an R session after installing its dependencies.

## Outputs and execution notes

Outputs include imputed CSV data, model comparison tables, ranked feature
importance, performance as predictors are added, and partial dependence plots.
Some CSV export statements are commented out. Both main notebooks write
`select_k_result.csv`; use distinct output paths if you want to retain both
results.

These research scripts need a few adjustments before a clean end-to-end run:

- Both main analysis notebooks use `np` without importing NumPy. Add
  `import numpy as np` to their import cells.
- Preprocessing drops `Unnamed: 0`, although that column is not selected by
  `Vars`. Remove that drop or use `errors="ignore"` if the column is absent.
- The physical activity notebook recodes labels from `1`–`4` to `0`–`3`, but
  requests `target=4` for partial dependence. Align the plot target with the
  fitted model's classes.
- Check sports participation labels against the intended binary encoding and
  classifier requirements; the recoding cell and its comment differ.
- The tuning grid includes `min_samples_split=1`, which is invalid for a
  random forest classifier. Remove it before running the search.

For new evaluations, split the raw data before fitting imputation and
resampling steps to avoid information leaking into the test set. The existing
physical activity workflow resamples before the train/test split.
