# Breast Cancer Tumour Clustering

An unsupervised machine learning project identifying benign and malignant breast tumours using K-Medoid and Gaussian Mixture Model clustering, built in R.

**Module:** Data Explorationg, Visualisation and Unsupervised Learning(MATH42515)

---

## Overview

This project applies two clustering techniques to distinguish between unlabelled benign and malignant breast tumours based on 10 physicochemical features describing the shape and texture of cell nuclei. The data was collected from fine needle aspirate (FNA) samples of breast masses (Street, Wolberg and Mangasarian, 1993).

As the dataset is unlabelled, the goal was to identify natural groupings in the data rather than predict a known outcome. Two distinct clusters were identified — one uniformly defined (likely benign) and one with high variation (likely malignant).

---

## Dataset

| Variable | Description |
|---|---|
| Radius | Mean distance from centre to perimeter |
| Texture | Standard deviation of grey-scale values |
| Perimeter | Perimeter of the nucleus |
| Area | Area of the nucleus |
| Smoothness | Local variation in radius lengths |
| Compactness | Perimeter² / Area − 1 |
| Concavity | Severity of concave portions of the contour |
| Concave Points | Number of concave portions of the contour |
| Symmetry | Symmetry of the nucleus |
| Fractal | Fractal dimension of the contour |

- **Total observations:** 569
- **Missing data:** 373 observations contained missing entries (Texture: 51%, Smoothness: 13%)
- All variables are continuous

---

## Methods

### Pre-processing
- Index column dropped; no duplicate observations found
- Missing data handled using **Multiple Imputation by Chained Equations (MICE)** with Predictive Mean Matching (PMM) — chosen over single imputation to preserve variance and retain outliers
- Missingness assessed as Missing At Random (MAR) based on margin plots and low inter-variable correlation (−0.13)
- Data normalised prior to PCA as variables are on different scales

### Dimension Reduction — PCA
- Principal Component Analysis applied to reduce the 10 correlated features
- First two components retained, explaining **80.1% of total variance** (PC1: 54.4%, PC2: 25.7%)
- PC1 driven by concave points, concavity, perimeter and radius — reflecting tumour size and indentation
- PC2 driven by fractal dimension, smoothness and symmetry — capturing secondary shape characteristics

### Clustering

**K-Medoid (CLARA)**
- Chosen over K-Means due to robustness against outliers
- Optimal cluster count of 2 determined by silhouette width (≈ 0.39)
- Cluster 1 (190 samples): high variability, likely malignant
- Cluster 2 (379 samples): tightly defined, likely benign

**Gaussian Mixture Model (GMM)**
- VVI model (diagonal, variable volume and shape) selected with 2 components
- Probability-based classification accommodates cluster overlap better than hard boundaries
- Cluster 1 (239 samples): high spread in PC1 direction
- Cluster 2 (330 samples): dense, well-defined cluster
- BIC: −4510.545 | ICL: −4640.589

---

## Results

| Model | Cluster 1 (Malignant) | Cluster 2 (Benign) | Silhouette Width |
|---|---|---|---|
| K-Medoid | 190 samples | 379 samples | 0.39 |
| GMM | 239 samples | 330 samples | — |

- Both models agree that Cluster 2 is more uniformly defined while Cluster 1 shows high variability
- GMM assigned more samples to the malignant cluster due to its probabilistic boundaries vs K-Medoid's hard Euclidean distance cutoff
- **Concave points and perimeter** — the dominant contributors to PC1 — were the strongest signals separating the two clusters
- Low isolation scores (2.068 and 1.604) indicate the clusters are distinct but not fully separable, reflecting shared traits between benign and malignant tumours

---

## Requirements

```r
install.packages(c("mice", "VIM", "psych", "factoextra", "cluster", "mclust", "ggplot2", "caret"))
```

---

## File Structure

```
├── Breast_Cancer_Clustering.R                    # Full analysis script
├── Breast_Cancer_Tumour_Clustering_Report.pdf    # Written report
└── README.md
```

---

## Reference

Street, W.N., Wolberg, W.H. and Mangasarian, O.L. (1993). Nuclear feature extraction for breast tumor diagnosis. *Biomedical Image Processing and Biomedical Visualization*. doi: https://doi.org/10.1117/12.148698.
