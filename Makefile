
ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:14.0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = VS40Layers

VS40Layers_FILES = VS40Layers.m
VS40Layers_FRAMEWORKS = UIKit Foundation
VS40Layers_LIBRARIES = substrate
VS40Layers_CFLAGS = -fobjc-arc
VS40Layers_LDFLAGS = -Wl,-undefined,dynamic_lookup

include $(THEOS_MAKE_PATH)/tweak.mk
