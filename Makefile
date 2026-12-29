APP := dist/tamtoumato.app
CONTENTS := $(APP)/Contents

.PHONY: app test install package verify check

app:
	swift build -c release -Xswiftc -warnings-as-errors
	plutil -lint Info.plist
	rm -rf dist/tamtoumato.app
	mkdir -p "$(CONTENTS)/MacOS" "$(CONTENTS)/Resources"
	cp "$$(swift build -c release --show-bin-path)/tamtoumato" "$(CONTENTS)/MacOS/"
	cp Info.plist "$(CONTENTS)/"
	cp Resources/Tomato.pdf Resources/AppIcon.icns LICENSE "$(CONTENTS)/Resources/"
	cp -R Resources/Breaks "$(CONTENTS)/Resources/"
	codesign --force --options runtime --sign - "$(APP)"
	codesign --verify --strict "$(APP)"

test:
	swift test -Xswiftc -warnings-as-errors

install: app
	bash scripts/install.sh

package: app
	bash scripts/package.sh

verify:
	bash scripts/verify.sh dist/release

check: test package
	$(MAKE) verify
