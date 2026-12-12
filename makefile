ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:14.0
include $(THEOS)/makefiles/common.mk

TWEAK_NAME = UniversalCracker
UniversalCracker_FILES = Tweak.xm
UniversalCracker_FRAMEWORKS = UIKit Foundation StoreKit

include $(THEOS)/makefiles/tweak.mk
