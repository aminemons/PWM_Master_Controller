PROJECT_DIR := $(abspath .)
PROJECT_ROOT := $(abspath ../..)

PDK_ROOT ?= $(PROJECT_DIR)/IHP-Open-PDK
PDK ?= ihp-sg13g2
PDK_COMMIT ?= e73adb4045731ddec21634146d536380057f6a26
PDK_DIR := $(PDK_ROOT)/$(PDK)

.PHONY: help clone-pdk check-pdk versions sim librelane openroad klayout clean-runs
.DEFAULT_GOAL := help

help: ## List available targets
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-16s %s\n", $$1, $$2}'

$(PDK_DIR):
	ciel enable $(PDK_COMMIT) --pdk-root $(PDK_ROOT) --pdk-family ihp-sg13

clone-pdk: $(PDK_DIR) ## Fetch the pinned IHP SG13G2 PDK revision

check-pdk: ## Check that the PDK checkout and bondpad assets exist
	@test -d "$(PDK_DIR)" || (echo "Missing PDK: $(PDK_DIR). Run make clone-pdk."; exit 1)
	@test -f "ip/sg13g2_bondpad_70x70_novias/gds/bondpad_70x70_novias.gds" || (echo "Missing bondpad GDS. Follow ip/README.md."; exit 1)
	@test -f "ip/sg13g2_bondpad_70x70_novias/lef/bondpad_70x70_novias.lef" || (echo "Missing bondpad LEF. Follow ip/README.md."; exit 1)
	@echo "PDK and bondpad assets are present. Verify the resolved revisions before implementation."

versions: ## Print installed EDA tool versions
	@echo "LibreLane:"; (librelane --version || true)
	@echo "Yosys:"; (yosys -V || true)
	@echo "OpenROAD:"; (openroad -version || true)
	@echo "KLayout:"; (klayout -v || true)
	@echo "Icarus Verilog:"; (iverilog -V 2>&1 | head -n 1 || true)
	@echo "Git:"; git --version

sim: ## Run the existing team RTL regression
	bash "$(PROJECT_ROOT)/run_sim.sh"

librelane: check-pdk ## Run the SG13G2 full-chip LibreLane flow
	librelane librelane/config.yaml --pdk $(PDK) --pdk-root $(PDK_ROOT) --manual-pdk --save-views-to final/

openroad: check-pdk ## Open the latest LibreLane run in OpenROAD GUI
	librelane librelane/config.yaml --pdk $(PDK) --pdk-root $(PDK_ROOT) --manual-pdk --last-run --flow OpenInOpenROAD

klayout: check-pdk ## Open the latest LibreLane run in KLayout
	librelane librelane/config.yaml --pdk $(PDK) --pdk-root $(PDK_ROOT) --manual-pdk --last-run --flow OpenInKLayout

clean-runs: ## Remove generated run and final-view directories (not the PDK)
	rm -rf runs final build
