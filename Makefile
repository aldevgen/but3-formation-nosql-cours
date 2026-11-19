# Nom du dossier de sortie
OUTPUT_DIR = build

# Nom du fichier principal (sans extension)
MAIN = main

LATEX = pdflatex -interaction=batchmode -shell-escape -output-directory=$(OUTPUT_DIR)
#LATEX = pdflatex -shell-escape -output-directory=$(OUTPUT_DIR)

.PHONY: slides notes handout full-slides full-notes full-handout clean open all

# Compiler main.tex en deux passes sous le nom $(1).pdf, avec \coursmode = $(2)
define compile
	@rm -f $(OUTPUT_DIR)/$(1).pdf 2> /dev/null || true
	@echo '----------------------------------------------------------------------------'
	@echo '------------------------- PDF LaTeX running pass 1 -------------------------'
	@echo '----------------------------------------------------------------------------'
	$(LATEX) -jobname=$(1) "\def\coursmode{$(2)}\input{$(MAIN)}" 2>&1 | tee errors.err
	@echo '----------------------------------------------------------------------------'
	@echo '------------------------- PDF LaTeX running pass 2 -------------------------'
	@echo '----------------------------------------------------------------------------'
	$(LATEX) -jobname=$(1) "\def\coursmode{$(2)}\input{$(MAIN)}" 2>&1 | tee errors.err
	@echo '----------------------------------------------------------------------------'
	@echo '------------------------- PDF LaTeX run finished --------------------------'
	@echo '----------------------------------------------------------------------------'
endef

# Valeur de \coursmode pour chaque PDF
MODE_slides = 0#   slides de présentation : build/slides.pdf
MODE_notes = 1#    slides avec les notes (3 slides par page A4) : build/notes.pdf
MODE_handout = 2#  support pour les étudiant·es (sans animations ni notes) : build/handout.pdf

# make slides, make notes, make handout : compiler le PDF
slides notes handout: | $(OUTPUT_DIR)
	$(call compile,$@,$(MODE_$@))

# make full-slides, full-notes, full-handout : compiler, nettoyer, puis ouvrir le PDF
full-slides full-notes full-handout: full-%: %
	@$(MAKE) --no-print-directory clean
	@$(MAKE) --no-print-directory open PDF=$*

# Créer le dossier de sortie s'il n'existe pas
$(OUTPUT_DIR):
	mkdir -p $(OUTPUT_DIR)

# Nettoyer les fichiers auxiliaires
clean:
	rm -f $(OUTPUT_DIR)/*.aux $(OUTPUT_DIR)/*.log $(OUTPUT_DIR)/*.toc $(OUTPUT_DIR)/*.blg $(OUTPUT_DIR)/*.out $(OUTPUT_DIR)/*.bbl $(OUTPUT_DIR)/*.nav $(OUTPUT_DIR)/*.snm $(OUTPUT_DIR)/*.vrb
	rm -rf $(OUTPUT_DIR)/_minted/ $(OUTPUT_DIR)/*.minted
	rm -f $(OUTPUT_DIR)/*.synctex.gz

# PDF ouvert par make open (make open PDF=handout pour un autre)
PDF ?= slides

open:
	#open -a "Adobe Acrobat" $(OUTPUT_DIR)/$(PDF).pdf
	open -a "Preview" $(OUTPUT_DIR)/$(PDF).pdf

all:
	make slides
	make notes
	make handout
	make clean
	make open
