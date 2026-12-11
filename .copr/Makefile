# SPDX-FileCopyrightText: 2026 Nathan A Chadwick
# SPDX-License-Identifier: MIT
#
# Fedora COPR "make_srpm" entry point. COPR runs:
#   make -f .copr/Makefile srpm outdir=<dir> spec=<spec>

outdir ?= $(CURDIR)/dist/srpm

srpm:
	dnf -y install git cargo rpm-build tar xz gzip
	git config --global --add safe.directory "$(CURDIR)"
	./packaging/rpm/make-srpm.sh --outdir "$(outdir)"

.PHONY: srpm
