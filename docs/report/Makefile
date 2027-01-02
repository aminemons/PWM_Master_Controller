# make         -> PWM_Report.pdf (two columns, team template)
# make single  -> PWM_Report_single_column.pdf
all:
	latexmk -pdf -interaction=nonstopmode main.tex
	cp main.pdf PWM_Report.pdf
single:
	latexmk -pdf -interaction=nonstopmode single.tex
	cp single.pdf PWM_Report_single_column.pdf
fpga:
	latexmk -pdf -interaction=nonstopmode fpga_results.tex
	cp fpga_results.pdf FPGA_Implementation.pdf
waves:
	python figures/src/make_waves.py
clean:
	latexmk -C main.tex
	latexmk -C single.tex
