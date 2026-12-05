.PHONY: all clean

all: DopamineSim.ipa

DopamineSim.ipa: main.m Info.plist
	rm -rf Payload $@
	mkdir -p Payload/DopamineSim.app
	xcrun -sdk iphoneos clang -arch arm64 -miphoneos-version-min=15.0 -fobjc-arc -Wall -framework UIKit -framework Foundation main.m -o Payload/DopamineSim.app/DopamineSim
	cp Info.plist Resources/* ../LICENSE.md Payload/DopamineSim.app/
	codesign -s - Payload/DopamineSim.app
	zip -qr $@ Payload
	rm -rf Payload

clean:
	rm -rf Payload DopamineSim.ipa
