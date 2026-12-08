# CV and cover letter. Run "make help" for the commands.
#
# Three kinds of words, in data/:
#   data/sample/              the public example (the painter Martiros Saryan)
#   data/base/                your own CV. Git ignores it
#   data/applications/NAME/   one job: only the files that differ from data/base. Git ignores it
#
# Personal settings go in local.mk, which Git also ignores. For example:
#   PREFIX := firstname.lastname
#   .DEFAULT_GOAL := base

PREFIX ?= my
OPTIONS ?=
-include local.mk
ifeq ($(.DEFAULT_GOAL),)
.DEFAULT_GOAL := sample
endif

.PHONY: help install tools sample base app apps all clean


# Settings ---------------------------------------------------------------

OUT    := build
SRC    := $(OUT)/.src
LATEX  := tectonic -X compile --outdir $(OUT) -Z search-path=.

KINDS  := cv cv-dark letter
DESIGN := hasmikcv.cls $(wildcard style/*.tex templates/*.tex)
APPS   := $(notdir $(wildcard data/applications/*))
texfiles = $(wildcard $(1)/*.tex $(1)/*/*.tex)

SAMPLE_PDFS := $(KINDS:%=$(OUT)/sample.%.pdf)
BASE_PDFS   := $(KINDS:%=$(OUT)/$(PREFIX).%.pdf)
app_pdfs     = $(KINDS:%=$(OUT)/$(PREFIX).%.$(1).pdf)


# Commands ---------------------------------------------------------------

help: ## Show this list
	@awk -F ':.*## ' '/^[a-z]+:.*## / { printf "  make %-8s %s\n", $$1, $$2 }' $(MAKEFILE_LIST)
	@echo
	@echo "  Files: $(OUT)/sample.KIND.pdf, $(OUT)/$(PREFIX).KIND.pdf and $(OUT)/$(PREFIX).KIND.NAME.pdf"
	@echo "  KIND is cv (white), cv-dark or letter."
	@echo "  More options, for example: make -B sample OPTIONS=short"

install: ## Install Tectonic, if it is missing
	@if command -v tectonic >/dev/null; then \
		echo "Already installed: $$(tectonic --version)"; \
	elif command -v brew >/dev/null; then \
		brew install tectonic; \
	else \
		echo "Homebrew is missing. Install it from https://brew.sh and run: make install"; \
		echo "Without Homebrew: https://tectonic-typesetting.github.io/install.html"; \
		exit 1; \
	fi

sample: $(SAMPLE_PDFS) ## Build the sample: CV, dark CV and letter

base: $(BASE_PDFS) ## Build your own CV from data/base

app: ## Build one application: make app APP=acme
	@test -n "$(APP)" || { echo "Give the name: make app APP=name"; exit 1; }
	@test -d data/applications/$(APP) || { echo "No folder data/applications/$(APP)"; exit 1; }
	@$(MAKE) --no-print-directory $(call app_pdfs,$(APP))

apps: $(foreach a,$(APPS),$(call app_pdfs,$(a))) ## Build every application

all: sample base apps ## Build everything

clean: ## Delete the PDFs
	rm -rf $(OUT)


# How a PDF is made ------------------------------------------------------
# A small file in build/.src says which words to use and how, then loads the template.
# $(1) name of the PDF  $(2) words  $(3) words to fall back to  $(4) kind

define build
	@mkdir -p $(SRC)
	@printf '%s\n' '\def\cvdata{$(2)}\def\cvbase{$(3)}' \
		$(if $(filter cv-dark,$(4)),'\PassOptionsToClass{dark}{hasmikcv}') \
		$(if $(OPTIONS),'\PassOptionsToClass{$(OPTIONS)}{hasmikcv}') \
		'\input{templates/$(if $(filter letter,$(4)),letter,cv)}' > $(SRC)/$(1).tex
	$(LATEX) $(SRC)/$(1).tex
endef

$(SAMPLE_PDFS): $(OUT)/sample.%.pdf: $(DESIGN) $(call texfiles,data/sample) | tools
	$(call build,sample.$*,data/sample,data/sample,$*)

$(BASE_PDFS): $(OUT)/$(PREFIX).%.pdf: $(DESIGN) $(call texfiles,data/base) | tools
	@test -d data/base || { echo "No data/base. Start with: cp -R data/sample data/base"; exit 1; }
	$(call build,$(PREFIX).$*,data/base,data/base,$*)

define app_rule
$(call app_pdfs,$(1)): $(OUT)/$(PREFIX).%.$(1).pdf: $(DESIGN) $(call texfiles,data/base) $(call texfiles,data/applications/$(1)) | tools
	$$(call build,$(PREFIX).$$*.$(1),data/applications/$(1),data/base,$$*)
endef
$(foreach a,$(APPS),$(eval $(call app_rule,$(a))))

# Stops early with a clear message
tools:
	@command -v tectonic >/dev/null || { echo "Tectonic is missing. Run: make install"; exit 1; }
