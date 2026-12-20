ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:15.0

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = TribloFiles
TribloFiles_FILES = $(wildcard Sources/*.swift)
TribloFiles_SWIFT_VERSION = 5.0
TribloFiles_FRAMEWORKS = UIKit SwiftUI
TribloFiles_CODESIGN_FLAGS = -Sentitlements.plist -IInfo.plist

include $(THEOS_MAKE_PATH)/application.mk
