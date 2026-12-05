# ~/dotfiles/Makefile -- Omarchy entry points. Run from inside ~/dotfiles:
#
#     make              # full setup: links, packages, Docker, Java, Node, zsh, ... (= ./install)
#     make sync         # DAILY: git pull + restow + install newly listed packages
#     make dry-run      # preview `make sync` without changing anything
#     make force-sync   # like sync, but DELETES divergent local files (no backup)
#     make doctor       # check tools and zsh helpers (run_java, mvn_new, ...)
#     make restow       # refresh config links only
#     make unstow       # remove the config links
#     make status       # git status + links pointing into the repo

SHELL := /bin/bash
DOTFILES := $(abspath $(CURDIR))
SCRIPTS  := $(DOTFILES)/scripts/.local/bin
PROFILE  := DOTFILES=$(DOTFILES) $(SCRIPTS)/stow-profile --profile omarchy

.DEFAULT_GOAL := install
.PHONY: install sync dry-run force-sync doctor restow unstow status help

help:
	@sed -n '2,10p' $(firstword $(MAKEFILE_LIST)) | sed 's/^# \{0,1\}//'

install:
	@$(DOTFILES)/install

sync:
	@DOTFILES=$(DOTFILES) $(SCRIPTS)/dotfiles-sync

dry-run:
	@DOTFILES=$(DOTFILES) $(SCRIPTS)/dotfiles-sync --dry-run

force-sync:
	@DOTFILES=$(DOTFILES) $(SCRIPTS)/dotfiles-sync --force

doctor:
	@$(SCRIPTS)/doctor-dev-env

restow:
	@$(PROFILE) --restow

unstow:
	@$(PROFILE) --delete

status:
	@echo "=== git status ==="
	@git -C $(DOTFILES) --no-pager status -sb
	@echo
	@echo "=== current symlinks into the repo ==="
	@find $$HOME -maxdepth 4 -type l -lname "*dotfiles*" 2>/dev/null \
	    | sed "s#^$$HOME/#~/#" | sort
