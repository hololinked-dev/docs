.PHONY: serve

ifeq ($(OS),Windows_NT)
SHELL := cmd.exe
ACTIVATE := .venv\Scripts\activate.bat &&
else
SHELL := /bin/sh
ACTIVATE := . .venv/bin/activate &&
endif

serve:
	$(ACTIVATE) zensical serve
