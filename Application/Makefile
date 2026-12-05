APP = build/Payload/Dopamine.app
SDK = $(shell xcrun -sdk iphoneos --show-sdk-path)
SOURCES = $(shell find Dopamine -name '*.m')
INCLUDES = $(addprefix -I,$(shell find Dopamine -type d -not -path '*.xcassets*' -not -path '*.lproj'))

.PHONY: all clean

all: clean
	mkdir -p $(APP)
	xcrun -sdk iphoneos clang -arch arm64 -miphoneos-version-min=15.0 -fobjc-arc -fmodules $(INCLUDES) -FFrameworks -framework Preferences -framework UIKit -framework Foundation -framework CoreGraphics -framework CoreImage -framework ImageIO -framework QuartzCore -framework Photos -framework LocalAuthentication -framework MobileCoreServices $(SOURCES) -o $(APP)/Dopamine
	xcrun actool Dopamine/Assets.xcassets --compile $(APP) --platform iphoneos --minimum-deployment-target 15.0 --target-device iphone --target-device ipad --app-icon AppIcon --include-all-app-icons --output-partial-info-plist build/icons.plist
	xcrun ibtool Dopamine/Base.lproj/LaunchScreen.storyboard --compile $(APP)/LaunchScreen.storyboardc --minimum-deployment-target 15.0
	cp Dopamine/Info.plist $(APP)/Info.plist
	/usr/libexec/PlistBuddy -c "Merge build/icons.plist" $(APP)/Info.plist
	cp -R Dopamine/*.lproj $(APP)/
	rm -rf $(APP)/Base.lproj
	find Dopamine/UI Dopamine/Resources -type f \( -name '*.plist' -o -name '*.md' -o -name '*.png' -o -name '*.jpg' \) -exec cp {} $(APP)/ \;
	codesign -s - $(APP)
	cd build && zip -qr ../Dopamine.ipa Payload

clean:
	rm -rf build Dopamine.ipa
