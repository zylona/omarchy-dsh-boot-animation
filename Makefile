.PHONY: check frame install uninstall desktop-media desktop-media-restore

check:
	./scripts/check.sh

frame:
	./scripts/build-first-frame.sh

install:
	sudo ./scripts/install.sh

uninstall:
	sudo ./scripts/uninstall.sh

desktop-media:
	./scripts/desktop-media.sh apply

desktop-media-restore:
	./scripts/desktop-media.sh restore
