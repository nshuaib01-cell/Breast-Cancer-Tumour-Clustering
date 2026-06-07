# ============================================================
# Breast Cancer Tumour Clustering
# Module: Data Exploration, Visualisation and Unsupervised Learning (MATH42515)
# ============================================================

# --- Libraries ----------------------------------------------
# Install packages if not already installed:
# install.packages(c("mice", "VIM", "psych", "factoextra", "cluster", "mclust", "ggplot2"))

library(psych)
library(mice)
library(VIM)
library(factoextra)
library(cluster)
library(mclust)
library(ggplot2)
library(caret)


# ============================================================
# DATA PREPARATION
# ============================================================

# Drop index column and check for duplicates
breastcancer <- breastcancer[, -which(names(breastcancer) == '...1')]

bc_dup <- breastcancer[duplicated(breastcancer), ]
nrow(bc_dup)

nearZeroVar(breastcancer)
sum(is.na(breastcancer))

# Rename columns
colnames(breastcancer) <- c("Radius", "Texture", "Perimeter", "Area",
                            "Smoothness", "Compactness", "Concavity",
                            "Concave Points", "Symmetry", "Fractal")


# ============================================================
# EXPLORATORY DATA ANALYSIS
# ============================================================

# Pair plot: distributions, correlations, and scatter plots
pairs.panels(breastcancer,
             method   = "pearson",
             hist.col = "#00AFBB",
             density  = TRUE,
             ellipses = TRUE,
             main     = "Summary of Variables")

# Boxplots for each variable
par(mfrow = c(2, 5), mar = c(4, 4, 2, 1))
for (i in 1:ncol(breastcancer)) {
  boxplot(breastcancer[, i],
          main = colnames(breastcancer)[i],
          col  = "lightblue",
          pch  = 16)
}
par(mfrow = c(1, 1))


# ============================================================
# MISSING DATA ANALYSIS
# ============================================================

# Missingness pattern matrix
md.pattern(breastcancer, rotate.names = TRUE)

# Proportion of missingness bar plot and pattern matrix
par(mar = c(10, 4, 4, 2))
aggr(breastcancer,
     col      = mdc(1:2),
     numbers  = TRUE,
     sortVars = TRUE,
     labels   = names(breastcancer),
     cex.axis = 0.7,
     gap      = 3,
     main     = "Analysis of Missing Values",
     ylab     = c("Proportion of missingness", "Missingness Pattern"))
par(mfrow = c(1, 1))

# Margin plot of Texture vs Smoothness
marginplot(breastcancer[, c("Texture", "Smoothness")],
           col        = mdc(1:2),
           cex.numbers = 1.2,
           pch        = 19)


# ============================================================
# MULTIPLE IMPUTATION (MICE — Predictive Mean Matching)
# ============================================================

bc_mice    <- mice(breastcancer, method = 'pmm', m = 5)
densityplot(bc_mice)
bc_complete <- complete(bc_mice, 1)


# ============================================================
# PRE-PROCESSING — Normalisation
# ============================================================

bc_clean <- scale(bc_complete)
summary(bc_clean)


# ============================================================
# DIMENSION REDUCTION — PCA
# ============================================================

bc.pca <- prcomp(bc_clean, scale = TRUE)

# Scree plot
fviz_screeplot(bc.pca,
               addlabels = TRUE,
               main      = 'Scree Plot of Breast Cancer Principal Components')

# Variable contributions to each dimension
fviz_contrib(bc.pca, choice = "var", axes = 1, top = 4)
fviz_contrib(bc.pca, choice = "var", axes = 2, top = 4)

# Biplot of PC1 and PC2
fviz_pca_biplot(bc.pca,
                axes      = c(1, 2),
                palette   = c("#00AFBB", "#E7B800", "#FC4E07"),
                addEllipses = TRUE,
                label     = "var",
                col.var   = "blue",
                repel     = TRUE,
                legend.title = "Breast Cancer")


# ============================================================
# CLUSTER ANALYSIS — K-Medoids (CLARA)
# ============================================================

# Optimal number of clusters via silhouette width
set.seed(123)
fviz_nbclust(bc.pca$x[, 1:2], clara, method = "silhouette") +
  labs(title = "K-medoids for Breast Cancer")

# Fit k-medoid model with 2 clusters
set.seed(123)
bc.med <- clara(bc.pca$x[, 1:2], k = 2)

# Cluster plot with confidence ellipses
fviz_cluster(bc.med, bc.pca$x[, 1:2], ellipse.type = "norm") +
  labs(title = "Breast Cancer Cluster Plot")

# Medoid visualisation
plotbc          <- as.data.frame(bc.pca$x[, 1:2])
plotbc$Cluster  <- as.factor(bc.med$clustering)
medoidsbc       <- plotbc[bc.med$i.med, ]

ggplot(plotbc, aes(x = PC1, y = PC2, color = Cluster)) +
  geom_point(alpha = 0.4, size = 1.5) +
  geom_point(data = medoidsbc, aes(x = PC1, y = PC2), color = "black") +
  theme_minimal() +
  labs(title = "Representative Observations for Each Cluster",
       x     = "Dim 1",
       y     = "Dim 2")


# ============================================================
# CLUSTER ANALYSIS — Gaussian Mixture Model (GMM)
# ============================================================

set.seed(123)
ex.mc <- Mclust(bc.pca$x[, 1:2], G = 2)

# Density contour plot
plot(ex.mc, what = "density")
title(main = "Gaussian Cluster Density Plot")

# Classification plot
plot(ex.mc, what = "classification")
title(main = "Classification Plot of Gaussian Clusters")

# Uncertainty plot
plot(ex.mc, what = "uncertainty")
title(main = "Gaussian Cluster Uncertainty Plot")

# BIC plot
plot(ex.mc, what = "BIC")
title(main = "Gaussian Cluster Optimal BIC")
