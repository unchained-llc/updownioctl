PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin

.PHONY: install uninstall test lint

install:
	install -d "$(DESTDIR)$(BINDIR)"
	install -m 0755 bin/updownioctl "$(DESTDIR)$(BINDIR)/updownioctl"

uninstall:
	rm -f "$(DESTDIR)$(BINDIR)/updownioctl"

test:
	sh tests/test.sh

lint:
	sh -n bin/updownioctl tests/test.sh
