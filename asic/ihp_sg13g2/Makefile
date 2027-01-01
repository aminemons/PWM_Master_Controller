PROJECT_DIR := $(abspath .)
PROJECT_ROOT := $(abspath ../..)

# Reuse Ciel's per-user PDK cache by default.
PDK_ROOT ?= $(HOME)/.ciel
PDK ?= ihp-sg13g2
PDK_COMMIT ?= e73adb4045731ddec21634146d536380057f6a26
PDK_DIR := $(PDK_ROOT)/$(PDK)

.PHONY: help clone-pdk check-pdk versions sim librelane openroad klayout clean-runs
.DEFAULT_GOAL := help

help: ## List available targets
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-16s %s\n", $$1, $$2}'

clone-pdk: ## Fetch and activate the pinned IHP SG13G2 PDK revision with Ciel
	ciel enable $(PDK_COMMIT) --pdk-root $(PDK_ROOT) --pdk-family ihp-sg13g2

check-pdk: ## Check the active PDK revision and bondpad assets
	@test -d "$(PDK_DIR)" || (echo "Missing PDK: $(PDK_DIR). Run make clone-pdk."; exit 1)
	@test "$$(cat "$(PDK_ROOT)/ciel/$(PDK)/current" 2>/dev/null)" = "$(PDK_COMMIT)" || (echo "Wrong or unknown active PDK revision. Run make clone-pdk."; exit 1)
	@test -f "ip/sg13g2_bondpad_70x70_novias/gds/bondpad_70x70_novias.gds" || (echo "Missing bondpad GDS. Follow ip/README.md."; exit 1)
	@test -f "ip/sg13g2_bondpad_70x70_novias/lef/bondpad_70x70_novias.lef" || (echo "Missing bondpad LEF. Follow ip/README.md."; exit 1)
	@echo "Pinned PDK revision and bondpad assets are present."

versions: ## Print installed EDA tool versions
	@echo "LibreLane:"; (librelane --version || true)
	@echo "Yosys:"; (yosys -V || true)
	@echo "OpenROAD:"; (openroad -version || true)
	@echo "OpenSTA:"; (sta -version || true)
	@echo "Netgen:"; (netgen -batch || true)
	@echo "KLayout:"; (klayout -v || true)
	@echo "Ciel:"; (ciel --version || true)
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
