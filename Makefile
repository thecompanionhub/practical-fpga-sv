# Makefile - run every chapter's tests from the repository's top level.
#   make              all chapters, stopping at the first failure
#   make ch09         one chapter (the same as: make -C ch09)
#   make versions     compare your tools with versions.txt
CHAPTERS := $(sort $(dir $(wildcard ch*/Makefile)))

all:
	@for d in $(CHAPTERS); do \
	  echo "=== $$d"; $(MAKE) -C $$d || exit 1; \
	done
	@echo "ALL CHAPTERS PASSED"

ch%:
	$(MAKE) -C $@

versions:
	bash scripts/check_versions.sh

.PHONY: all versions
