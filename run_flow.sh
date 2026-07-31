#!/bin/bash

set -e

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd -- "$script_dir"

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[0;33m'
NC='\033[0;0m'

echo -e "${YELLOW}=====================================================${NC}"
echo -e "${YELLOW}      RISC-V Core Physical Design Flow Runner        ${NC}"
echo -e "${YELLOW}=====================================================${NC}"

declare -a tools=("genus" "lec" "innovus" "tempus")
for tool in "${tools[@]}"; do
    if ! command -v "$tool" &> /dev/null; then
        echo -e "${RED}[ERROR] Required tool '$tool' is not in PATH. Load your Cadence tools and licenses before running the flow.${NC}"
        exit 1
    fi
done

declare -a inputs=("rtl/picorv32.v" "libs/sky130_fd_sc_hd__tt_025C_1v80.lib" "sky130_fd_sc_hd.lef")
for input in "${inputs[@]}"; do
    if [[ ! -r "$input" ]]; then
        echo -e "${RED}[ERROR] Required input '$input' is missing or unreadable. Configure the local RTL and technology inputs.${NC}"
        exit 1
    fi
done

mkdir -p 1.Genus/4.Synthesized_Netlist 1.Genus/5.Output_SDC 1.Genus/2.Reports
mkdir -p 2.LEC
mkdir -p 3.Innovus/1.Layout 3.Innovus/2.Setup_and_Hold_Mode
mkdir -p 5.PVS
mkdir -p 6.Tempus
mkdir -p 7.GDSII_Export
mkdir -p logs

echo -e "\n${YELLOW}[STEP 1/4] Running Logic Synthesis with Cadence Genus...${NC}"
if genus -files scripts/synthesis.tcl -log logs/genus.log; then
    echo -e "${GREEN}[SUCCESS] Synthesis complete. Netlist and SDC constraints generated.${NC}"
else
    echo -e "${RED}[FAILED] Synthesis failed. Check logs/genus.log for details.${NC}"
    exit 1
fi

echo -e "\n${YELLOW}[STEP 2/4] Running Logic Equivalence Check with Cadence Conformal...${NC}"
if lec -dofile scripts/lec.tcl -nogui -log logs/lec.log; then
    echo -e "${GREEN}[SUCCESS] Logic Equivalence Check completed successfully.${NC}"
else
    echo -e "${RED}[FAILED] Logic Equivalence Check failed or mismatches found. Check logs/lec.log.${NC}"
    exit 1
fi

echo -e "\n${YELLOW}[STEP 3/4] Running Placement & Routing with Cadence Innovus...${NC}"
if innovus -files scripts/pnr.tcl -log logs/innovus.log; then
    echo -e "${GREEN}[SUCCESS] Place & Route complete. Layout parasitics and netlists exported.${NC}"
else
    echo -e "${RED}[FAILED] Place & Route failed. Check logs/innovus.log.${NC}"
    exit 1
fi

echo -e "\n${YELLOW}[STEP 4/4] Running Static Timing Analysis with Cadence Tempus...${NC}"
if tempus -files scripts/sta.tcl -log logs/tempus.log; then
    echo -e "${GREEN}[SUCCESS] STA Sign-off completed successfully. Timing reports exported.${NC}"
else
    echo -e "${RED}[FAILED] Timing analysis failed. Check logs/tempus.log.${NC}"
    exit 1
fi

echo -e "\n${GREEN}=====================================================${NC}"
echo -e "${GREEN}  ASIC Flow Completed Successfully (RTL-to-GDSII)    ${NC}"
echo -e "${GREEN}=====================================================${NC}"
