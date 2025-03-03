#!/usr/bin/env Rscript

library(anndata)
library(Seurat)
library(reticulate)
library(stringr)
library(SeuratExtend)
py_require("anndata")

args <- commandArgs(trailingOnly = TRUE)

basename = substr(args[1], 1, nchar(args[1])-4)

obj <- readRDS(args[1])
data <- Matrix::t(GenesymbolToEnsembl(obj@assays$RNA$counts, spe="mouse"))
ad <- AnnData(data, obs=data.frame(group=rownames(data),row.names=rownames(data)),var=data.frame(type=colnames(data),row.names=colnames(data)))
write_h5ad(ad,paste0(basename, '.h5ad'),compression="gzip")