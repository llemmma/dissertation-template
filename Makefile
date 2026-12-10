# Build everything: all standalone articles, all chapter beamer decks, and the
# full dissertation.
#
# LaTeX editors ignore this file entirely; they follow % !TEX root directives
# instead. This is only used when you explicitly run `make`.
#
# Usage:
#   make                Build all standalone articles, beamer decks, and the dissertation
#   make articles       Build all standalone articles only
#   make beamer         Build all chapter beamer decks only
#   make dissertation   Build the full dissertation only
#   make chapter1       Build just chapter 1's article
#   make introduction   Build just the introduction's article (likewise conclusion)
#   make chapter1-beamer Build just chapter 1's beamer deck
#   make clean          Remove build artifacts

# The chapters that have both a standalone article and a beamer deck.  A new
# chapter goes here.
CHAPTERS := chapter1 chapter2 chapter3

# Everything that has a standalone article: the chapters, plus the introduction
# and the conclusion, which have no deck.
ARTICLES := introduction $(CHAPTERS) conclusion

# Triple-pass build: pdflatex -> biber -> pdflatex -> pdflatex.
# TEXINPUTS is prepended with the project root ($(CURDIR)) so the bundled
# philogic.sty is found even when building from a subdirectory two levels down.
# (Editor builds don't use this Makefile; see the README for the texmf option.)
define build
	cd $(1) && export TEXINPUTS="$(CURDIR):$$TEXINPUTS" && pdflatex $(2) && biber $(basename $(2)) && pdflatex $(2) && pdflatex $(2)
endef

# The file types a build leaves behind; editor builds add the last three.
AUX := aux bbl bcf blg log out run.xml toc lof lot nav snm vrb \
       fls fdb_latexmk synctex.gz

.PHONY: all articles beamer dissertation $(ARTICLES) $(CHAPTERS:=-beamer) clean

all: articles beamer dissertation

articles: $(ARTICLES)

beamer: $(CHAPTERS:=-beamer)

$(ARTICLES):
	$(call build,$@/article,$@-article.tex)

$(CHAPTERS:=-beamer): %-beamer:
	$(call build,$*/beamer,$*-beamer.tex)

dissertation:
	$(call build,.,dissertation.tex)

clean:
	@for dir in . $(ARTICLES:=/article) $(CHAPTERS:=/beamer); do \
		for ext in $(AUX); do rm -f $$dir/*.$$ext; done; \
	done
