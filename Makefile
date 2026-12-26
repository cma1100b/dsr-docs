# Base Makefile

# Docker config

DOCKER    ?= docker
IMAGE      = dsr-docs

# Determines if compilation is perfrormed inside the container
CCINDOCK  ?= 1

# Compilers

TXCC      ?= latexmk
TXCCFLAGS ?= -lualatex -interaction=nonstopmode -file-line-error

PUCC      ?= plantuml
PUCCFLAGS ?= -tpdf -pipe

# Directories

CFGD       = config
SRCD       = docs
OBJD       = build

# Base Rules

.PHONY: all clean image
.DELETE_ON_ERROR:

all:

image:
	$(DOCKER) build -t $(IMAGE) .

clean:
	rm -rf $(OBJD)

# Core Rules

ifneq ($(CCINDOCK),0)

# All of this runs inside the container

GOALS     := $(filter-out clean image,$(or $(MAKECMDGOALS),all))

.PHONY: run $(GOALS)

$(GOALS): run
	@:

run: image
	$(DOCKER) run --rm -v "$(CURDIR)":/work -u "$$(id -u):$$(id -g)" \
	  -e HOME=/tmp \
	  -e TEXMFVAR=/work/$(OBJD)/.texmf-var \
	  $(IMAGE) \
	  make CCINDOCK=0 $(filter -j%,$(MAKEFLAGS)) $(GOALS)

else

# This can run inside the container or not

# Configs

export TEXINPUTS := $(CFGD)//:
export BIBINPUTS := $(CFGD)//:

# Files

SRCS      := $(wildcard $(SRCD)/*/main.tex)
PDFS      := $(SRCS:$(SRCD)/%.tex=$(OBJD)/%.pdf)
DOCS      := $(SRCS:$(SRCD)/%/main.tex=%)

.PHONY: $(DOCS)

all: $(DOCS)

$(DOCS): %: $(OBJD)/%/main.pdf

$(CFGD):
	git submodule update

$(OBJD)/%.pdf: $(SRCD)/%.tex
	mkdir -p $(dir $@)
	$(TXCC) $(TXCCFLAGS) -output-directory=$(dir $@) -deps-out=$(@:.pdf=.d) -MP $<
	touch $@

-include $(wildcard $(SRCD)/*/doc.mk)
-include $(PDFS:.pdf=.d)

endif
