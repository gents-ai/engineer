GENTS ?= gents
SUITES_DIR ?= suites

.PHONY: verify verify-suites

verify: verify-suites

verify-suites:
	$(GENTS) utils eval verify-suites $(SUITES_DIR)
