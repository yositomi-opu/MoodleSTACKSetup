.NOTPARALLEL:
ifeq ($(OS),Windows_NT)
PYTHON ?= py -3
RUN_MANAGER = $(PYTHON) scripts/manage.py
else
UNAME_S := $(shell uname -s)
ifeq ($(UNAME_S),Linux)
PYTHON ?= python3
RUN_MANAGER = $(PYTHON) scripts/manage.py
else ifeq ($(UNAME_S),Darwin)
RUN_MANAGER = bash scripts/manage.sh
else
$(error Unsupported operating system: $(UNAME_S))
endif
endif

.PHONY: setup start stop restart check logs status open credentials backup admin-reset doctor
setup start stop restart check logs status open credentials backup admin-reset doctor:
	@$(RUN_MANAGER) $@

# Separate Moodle 5.3 site; legacy targets and data remain unchanged.
ifeq ($(OS),Windows_NT)
PYTHON53 ?= py -3
else
PYTHON53 ?= python3
endif
.PHONY: setup53 start53 stop53 restart53 check53 logs53 status53 open53 credentials53 backup53 doctor53 admin-reset53
setup53 start53 stop53 restart53 check53 logs53 status53 open53 credentials53 backup53 doctor53 admin-reset53:
	@$(PYTHON53) scripts/manage.py $@
