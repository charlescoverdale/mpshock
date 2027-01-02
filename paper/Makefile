# Build the mpshock paper, rj_submit/mpshock.Rmd. The draft in paper.md is superseded.
#
# Usage:
#   make         # regenerate figures/tables and render PDF
#   make pdf     # render PDF only (assumes figures are fresh)
#   make clean   # remove generated files

PANDOC ?= /Applications/quarto/bin/tools
RSCRIPT ?= Rscript

PAPER := rj_submit/mpshock.Rmd
REFS  := rj_submit/RJreferences.bib
OUT   := rj_submit/mpshock.pdf

FIGURES := figures/coverage_timeline.pdf \
           figures/us_correlations.pdf \
           figures/cumulative_us.pdf \
           figures/cross_country.pdf \
           figures/distribution.pdf

TABLES := tables/us_correlations.tex \
          tables/series_summary.tex

.PHONY: all pdf figures clean

all: figures pdf

figures: $(FIGURES) $(TABLES)

$(FIGURES) $(TABLES): make_figures.R
	cd .. && RSTUDIO_PANDOC=/Applications/quarto/bin/tools $(RSCRIPT) paper/make_figures.R

pdf: $(OUT)

$(OUT): $(PAPER) $(REFS) $(FIGURES) $(TABLES)
	cp figures/*.pdf rj_submit/figures/
	cd rj_submit && RSTUDIO_PANDOC=$(PANDOC) $(RSCRIPT) -e 'rmarkdown::render("mpshock.Rmd", quiet = TRUE)'
	cp $(OUT) rj_submit/RJwrapper.pdf

clean:
	rm -f $(OUT) $(FIGURES) $(TABLES)
