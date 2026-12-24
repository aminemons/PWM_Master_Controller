# Build the report section: make   |   clean: make clean
all:
	latexmk -pdf -interaction=nonstopmode main.tex
	cp main.pdf PWM_Project_Management.pdf
clean:
	latexmk -C
