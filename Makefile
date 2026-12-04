# cvw-sbst: builds the self-test program for one configuration of CVW and drives
# the CVW flow (synthesis, simulation, fault simulation). See README.md.
#
#   make [CONFIG=base] [TESTS="alu/adder alu/shifter"] [target]
#
#   all        build build/<CONFIG>/sbst.hex with the selected tests (default)
#   list       every test, what it requires, and whether it runs on CONFIG
#   install-gate  install the reference netlist of CONFIG: REF=<zip>
#   synth      synthesize CONFIG locally instead (only to change the core)
#   rtl        build, simulate on the RTL, report
#   gate       build, simulate on the netlist of CONFIG, report (also writes the
#              eVCD for Z01X)
#   rtl-gui, gate-gui  the same in the Questa GUI, with the waveforms of the lab
#   (rtl, gate and their -gui forms take DO=<Questa do-file>, run before the
#   simulation: for example a force that injects a fault; Z01X never uses such a run)
#   fault      Z01X on the last gate-level run, with FAULTS=faults/<task>.sff
#              (default: the task of the selected tests, when they share one)
#   report     signature, status and cycles of each test in the last RUN=rtl|gate
#   coverage   coverage of the last Z01X run
#   golden     rewrite golden_<CONFIG>.inc of the selected tests from an RTL run
#   isolation  run each selected test alone on the RTL: it must pass alone too
#   clean      remove build/
#
# The selected tests are TESTS, or else every test whose REQUIRES (test.mk) is
# contained in the extensions the configuration provides. configs/<CONFIG>.mk
# names the CVW configuration; -march, -mabi, the extensions it provides and the
# header cvw_config.h (CVW_<PARAMETER>) are generated from it by the CVW flow.
# Other variables: CVW (the CVW checkout, default: the parent folder),
# CROSS_COMPILE (default: the toolchain the CVW flow finds), SYNTH_FLAGS (for
# example --cores 4), SIM (questa, default, or vcs).

CONFIG ?= base
CVW ?= $(abspath ..)
RUN ?= rtl
SIM ?= questa
export SIM

ifeq ($(wildcard configs/$(CONFIG).mk),)
$(error Unknown configuration $(CONFIG); configurations: $(patsubst configs/%.mk,%,$(wildcard configs/*.mk)))
endif
include configs/$(CONFIG).mk

# What the configuration is, from its config.vh in CVW: build/<CONFIG>/config/
# cvw_config.mk (CVW_MARCH, CVW_MABI, CVW_PROVIDES) and cvw_config.h.
CONFIG_DIR := build/$(CONFIG)/config
ifneq ($(MAKECMDGOALS),clean)
ifeq ($(wildcard $(CVW)/bin/run_cvw.py),)
$(error CVW not found in $(CVW): clone this suite inside a CVW checkout, or set CVW=<the CVW checkout>)
endif
SWCONFIG := $(shell python3 $(CVW)/bin/run_cvw.py swconfig --config $(CVW_CONFIG) --out $(CONFIG_DIR) && echo ok)
ifneq ($(SWCONFIG),ok)
$(error The CVW flow cannot describe configuration $(CVW_CONFIG) (see the message above))
endif
include $(CONFIG_DIR)/cvw_config.mk
endif
MARCH    := $(CVW_MARCH)
MABI     := $(CVW_MABI)
# Privileged features have no -march name: tests require them as s (supervisor
# mode), sv32 (virtual memory) and pmp (at least one PMP entry), from cvw_config.h.
PRIV_PROVIDES := $(if $(wildcard $(CONFIG_DIR)/cvw_config.h),$(shell sed -n \
	-e 's/.*define CVW_S_SUPPORTED 1$$/s/p' -e 's/.*define CVW_SV32_SUPPORTED 1$$/sv32/p' \
	-e 's/.*define CVW_PMP_ENTRIES [1-9][0-9]*$$/pmp/p' $(CONFIG_DIR)/cvw_config.h))
PROVIDES := $(CVW_PROVIDES) $(PRIV_PROVIDES)

ifndef CROSS_COMPILE
CROSS_COMPILE := $(shell python3 $(CVW)/bin/run_cvw.py toolchain 2>/dev/null || echo riscv64-unknown-elf-)
endif
CC      := $(CROSS_COMPILE)gcc
OBJCOPY := $(CROSS_COMPILE)objcopy
OBJDUMP := $(CROSS_COMPILE)objdump
NM      := $(CROSS_COMPILE)nm

# --- Tests -------------------------------------------------------------------
# A test is a folder tests/<task>/<test>/ with test.mk and <test>.S. Its name in
# the program is <task>_<test>; tasks have no underscore, so names are unique.
ALL_TESTS := $(sort $(patsubst tests/%/test.mk,%,$(wildcard tests/*/*/test.mk)))
BAD_NAMES := $(shell printf '%s\n' $(ALL_TESTS) | grep -Ev '^[a-z0-9]+/[a-z0-9_]+$$')
ifneq ($(BAD_NAMES),)
$(error Test folders must be tests/<task>/<test> with task [a-z0-9]+ and test [a-z0-9_]+: $(BAD_NAMES))
endif

define load_test
REQUIRES :=
MAX_CYCLES :=
include tests/$(1)/test.mk
REQUIRES.$(1) := $$(strip $$(REQUIRES))
MAX_CYCLES.$(1) := $$(strip $$(MAX_CYCLES))
endef
$(foreach t,$(ALL_TESTS),$(eval $(call load_test,$(t))))

BAD_TESTS := $(strip $(foreach t,$(ALL_TESTS),$(if $(and $(wildcard tests/$(t)/$(notdir $(t)).S),$(shell echo '$(MAX_CYCLES.$(t))' | grep -Ex '[1-9][0-9]*')),,$(t))))
ifneq ($(BAD_TESTS),)
$(error Each test needs tests/<task>/<test>/<test>.S and a positive MAX_CYCLES in test.mk: $(BAD_TESTS))
endif

runs_on_config = $(if $(filter-out $(PROVIDES),$(REQUIRES.$(1))),,$(1))
COMPATIBLE := $(strip $(foreach t,$(ALL_TESTS),$(call runs_on_config,$(t))))
ifneq ($(strip $(TESTS)),)
ifneq ($(filter-out $(ALL_TESTS),$(TESTS)),)
$(error Unknown tests: $(filter-out $(ALL_TESTS),$(TESTS)); see make list)
endif
ifneq ($(filter-out $(COMPATIBLE),$(TESTS)),)
$(error Not runnable on configuration $(CONFIG) (PROVIDES = $(PROVIDES)): $(filter-out $(COMPATIBLE),$(TESTS)))
endif
SELECTED := $(sort $(TESTS))
else
SELECTED := $(COMPATIBLE)
endif

name_of    = $(subst /,_,$(1))
task_of    = $(firstword $(subst /, ,$(1)))
golden_of  = tests/$(1)/golden_$(CONFIG).inc
TASKS     := $(sort $(foreach t,$(SELECTED),$(call task_of,$(t))))

# --- Build -------------------------------------------------------------------
# RECORD=1 (used by make golden) builds without expected signatures, in its own folder.
BUILD := build/$(CONFIG)$(if $(RECORD),-record)
ARCH    := -march=$(MARCH) -mabi=$(MABI) -mcmodel=medany
CFLAGS  := $(ARCH) -msmall-data-limit=0 -O1 -g -ffreestanding -fno-builtin -fno-pic \
           -fno-stack-protector -Wall -Wextra -Icommon -I$(CONFIG_DIR) $(if $(RECORD),-DSBST_RECORD)
ASFLAGS := $(ARCH) -g -Icommon -I$(CONFIG_DIR)
LDFLAGS := -nostdlib -nostartfiles -static -Wl,--build-id=none -Wl,--no-relax -T common/link.ld
DEPS    := Makefile configs/$(CONFIG).mk common/sbst.inc common/sbst.h $(CONFIG_DIR)/cvw_config.h

COMMON_OBJ := $(BUILD)/obj/common/crt0.o $(BUILD)/obj/common/trap.o \
              $(BUILD)/obj/common/sbst_call.o $(BUILD)/obj/common/main.o
TEST_OBJ   := $(foreach t,$(SELECTED),$(BUILD)/obj/tests/$(call name_of,$(t)).o)

.PHONY: all list install-gate synth rtl gate rtl-gui gate-gui fault report coverage golden isolation clean check-selection FORCE

all: $(BUILD)/sbst.hex $(BUILD)/sbst.objdump $(BUILD)/sbst.symbols
	@echo "Built $(BUILD)/sbst.hex for configuration $(CONFIG): $(SELECTED)"

check-selection:
	@test -n "$(SELECTED)" || { echo "No test runs on configuration $(CONFIG)" >&2; exit 1; }

$(BUILD)/obj/common/%.o: common/%.S $(DEPS) | check-selection
	@mkdir -p $(@D)
	$(CC) $(ASFLAGS) -c $< -o $@

$(BUILD)/obj/common/main.o: main.c $(DEPS) | check-selection
	@mkdir -p $(@D)
	$(CC) $(CFLAGS) -c $< -o $@

# Each test is assembled with its name, its declared duration and its expected
# signature (golden_<CONFIG>.inc, forced in with -include; 0 while recording).
define test_rules
$(BUILD)/obj/tests/$(call name_of,$(1)).o: $(wildcard tests/$(1)/*.S tests/$(1)/*.inc) tests/$(1)/test.mk $(if $(RECORD),,$(call golden_of,$(1))) $(DEPS) | check-selection
	@mkdir -p $$(@D)
	$$(CC) $$(ASFLAGS) -Itests/$(1) -DSBST_NAME=$(call name_of,$(1)) -DSBST_MAX_CYCLES=$(MAX_CYCLES.$(1)) \
		$(if $(RECORD),-DSBST_GOLDEN=0,-include $(call golden_of,$(1))) -c tests/$(1)/$(notdir $(1)).S -o $$@
endef
$(foreach t,$(SELECTED),$(eval $(call test_rules,$(t))))

tests/%/golden_$(CONFIG).inc:
	@echo "No expected signature of $* on configuration $(CONFIG): run make golden CONFIG=$(CONFIG) TESTS=$*" >&2; exit 1

# Always relinked: the selected tests may differ from the last build.
$(BUILD)/sbst.elf: $(COMMON_OBJ) $(TEST_OBJ) common/link.ld FORCE
	$(CC) $(ARCH) $(LDFLAGS) -Wl,-Map=$(BUILD)/sbst.map $(COMMON_OBJ) $(TEST_OBJ) -o $@
	@printf '%s\n' $(SELECTED) > $(BUILD)/tests.txt

# The testbench loads a byte array from address 0: only the image is rebased.
$(BUILD)/sbst.hex: $(BUILD)/sbst.elf
	$(OBJCOPY) -O verilog --verilog-data-width=1 --change-addresses=-0x80000000 $< $@

$(BUILD)/sbst.objdump: $(BUILD)/sbst.elf
	$(OBJDUMP) -d -S $< > $@

$(BUILD)/sbst.symbols: $(BUILD)/sbst.elf
	$(NM) -n $< > $@

list:
	@echo "Configuration $(CONFIG) ($(CVW_CONFIG)): -march=$(MARCH), provides $(PROVIDES)"
	@printf '%-28s %-16s %-11s %s\n' TEST REQUIRES MAX_CYCLES "RUNS ON $(CONFIG)"
	@$(foreach t,$(ALL_TESTS),printf '%-28s %-16s %-11s %s\n' $(t) '$(or $(REQUIRES.$(t)),-)' $(MAX_CYCLES.$(t)) $(if $(call runs_on_config,$(t)),yes,no);)

# --- CVW flow ------------------------------------------------------------------
LAUNCH  := python3 $(CVW)/bin/run_cvw.py
REPORT  := python3 scripts/sbst.py --config $(CONFIG) --cvw $(CVW) --cvw-config $(CVW_CONFIG)
FIRMWARE = $(abspath $(BUILD)/sbst.hex)
DO_FILE  = $(if $(DO),--do-file $(abspath $(DO)))
# Simulation limit: the declared durations plus a margin for boot and scheduler.
SIM_CYCLES = $(shell echo $$(( 2000 + $(foreach t,$(SELECTED),$(MAX_CYCLES.$(t)) + 200 +) 0 )))
FAULTS ?= $(if $(filter 1,$(words $(TASKS))),faults/$(TASKS).sff)

install-gate:
	@test -n "$(REF)" || { echo "Usage: make install-gate CONFIG=$(CONFIG) REF=<zip of the reference netlist>" >&2; exit 1; }
	$(LAUNCH) install-gate --config $(CVW_CONFIG) $(abspath $(REF))

synth:
	bash $(CVW)/run_synthesis.sh --config $(CVW_CONFIG) $(SYNTH_FLAGS)

# The report runs after a failed simulation too: it says which test failed and why.
rtl gate: all
	bash $(CVW)/run_$@_nogui.sh --config $(CVW_CONFIG) --firmware $(FIRMWARE) --max-cycles $(SIM_CYCLES) $(DO_FILE); \
	status=$$?; $(REPORT) report --build $(BUILD) --run $@ $(if $(RECORD),--record) || status=1; exit $$status

rtl-gui gate-gui: all
	bash $(CVW)/run_$(@:-gui=)_gui.sh --config $(CVW_CONFIG) --firmware $(FIRMWARE) --max-cycles $(SIM_CYCLES) $(DO_FILE)

report:
	$(REPORT) report --build $(BUILD) --run $(RUN) $(if $(RECORD),--record)

fault: all
	@test -n "$(FAULTS)" || { echo "The selected tests belong to several tasks ($(TASKS)): choose FAULTS=faults/<task>.sff" >&2; exit 1; }
	bash $(CVW)/run_zoix_fsim.sh --config $(CVW_CONFIG) --faults $(abspath $(FAULTS))
	$(REPORT) coverage --build $(BUILD)

coverage:
	$(REPORT) coverage --build $(BUILD)

golden:
	$(MAKE) --no-print-directory RECORD=1 rtl
	$(REPORT) golden --build build/$(CONFIG)-record
	$(MAKE) --no-print-directory rtl

isolation:
	@for t in $(SELECTED); do \
	  echo "== $$t alone"; \
	  $(MAKE) --no-print-directory TESTS=$$t rtl || exit 1; \
	done
	@$(MAKE) --no-print-directory all

clean:
	rm -rf build

FORCE:
