# Copyright (c) 2025 Salvo Giangreco
# SPDX-License-Identifier: GPL-3.0-or-later

# SEC Floating Feature configuration file for Qualcomm Snapdragon 865 devices (sm8250)

# Enable AOD live clock
SEC_FLOATING_FEATURE_FRAMEWORK_CONFIG_AOD_ITEM=activeclock=7,aodversion=7,clocktransition,coverboldfont

# Enable native/live blur support
SEC_FLOATING_FEATURE_FRAMEWORK_CONFIG_WALLPAPER_EFFECT_SUPPORTED_TYPES=live,image,video
SEC_FLOATING_FEATURE_WALLPAPER_SERVICE_SUPPORT_BLUR_BACKGROUND=TRUE

# Enable extra brightness feature
SEC_FLOATING_FEATURE_LCD_SUPPORT_EXTRA_BRIGHTNESS=TRUE