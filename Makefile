PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin

.PHONY: install uninstall test lint

install:
	install -d "$(DESTDIR)$(BINDIR)"
	install -m 0755 bin/updownio "$(DESTDIR)$(BINDIR)/updownio"

uninstall:
	rm -f "$(DESTDIR)$(BINDIR)/updownio"

test:
	sh tests/test.sh

lint:
	sh -n bin/updownio tests/test.sh
