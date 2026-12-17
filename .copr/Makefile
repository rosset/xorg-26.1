.PHONY: srpm

outdir ?= .
spec   ?=

srpm:
	@if [ -z "$(spec)" ]; then \
		echo "Error: spec path is required"; \
		exit 1; \
	fi
	dnf -y install rpmdevtools
	spectool -g -C "$$(dirname "$(spec)")" "$(spec)"
	rpmbuild -bs "$(spec)" \
		--define "_sourcedir $$(dirname "$(spec)")" \
		--define "_specdir $$(dirname "$(spec)")" \
		--define "_srcrpmdir $(outdir)"
