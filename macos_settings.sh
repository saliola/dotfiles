#!/usr/bin/env bash

# References:
# https://github.com/driesvints/dotfiles/blob/main/.macos
# https://ryanmo.co/2017/01/05/setting-keyboard-shortcuts-from-terminal-in-macos/

# Close any open System Preferences panes,
# to prevent them from overriding settings we’re about to change
osascript -e 'tell application "System Preferences" to quit'

# Dock
defaults write com.apple.dock tilesize -int 48
defaults write com.apple.dock mineffect -string "scale"
defaults write com.apple.dock minimize-to-application -bool true
defaults write com.apple.dock persistent-apps -array
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide -bool true

# Finder
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false

# Avoid creating .DS_Store files on network or USB volumes
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

# Skim.app
defaults write -app skim SKLeftSidePaneWidth '0'
defaults write -app skim SKRightSidePaneWidth '0'
defaults write -app skim SUAutomaticallyUpdate '1'
defaults write -app skim SUEnableAutomaticChecks '1'
defaults write -app Skim SKAutoCheckFileUpdate '1'
defaults write -app Skim SKAutoReloadFileUpdate '1'
defaults write -app Skim SKTeXEditorPreset ''
defaults write -app Skim SKTeXEditorCommand 'nvim'
defaults write -app Skim SKTeXEditorArguments '"--headless -c \"VimtexInverseSearch %line '%file'\""'

# Microsoft Outlook
defaults write com.microsoft.Outlook MarkItemsAsReadPreferencesKey '0';
defaults write com.microsoft.Outlook NumberOfSecondsBeforeMarkingAsRead '99';
defaults write com.microsoft.Outlook NSUserKeyEquivalents -dict-add "Archive" "^e"
defaults write com.microsoft.Outlook NSUserKeyEquivalents -dict-add "Forward" "^f"
defaults write com.microsoft.Outlook NSUserKeyEquivalents -dict-add "Reply All" "^a"
defaults write com.microsoft.Outlook NSUserKeyEquivalents -dict-add "Reply" "^r"
defaults write com.microsoft.Outlook NSUserKeyEquivalents -dict-add "Toggle Unread" "^t"
defaults write com.microsoft.Outlook NSUserKeyEquivalents -dict-add "Pin" "^p"
defaults write com.microsoft.Outlook NSUserKeyEquivalents -dict-add "Unpin" "^\$p"
defaults write com.microsoft.Outlook NSUserKeyEquivalents -dict-add "Send" "^~\$@s"

# Keynote
defaults write com.apple.iWork.Keynote NSUserKeyEquivalents -dict-add "Paste and Match Style" "@\$v"

# Fantastical
defaults write com.flexibits.fantastical2.docktile AdaptToTheme -int "1";
defaults write com.flexibits.fantastical2.docktile AlternativeIcon -int "10";
defaults write com.flexibits.fantastical2.docktile IconHidesDate -int "0";

# Google Chrome
# cmd-l is AeroSpace's "focus right", so move "File > Open Location…" (address bar) to cmd-;
defaults write com.google.Chrome NSUserKeyEquivalents -dict-add "Open Location…" "@;"

# Hammerspoon
defaults write org.hammerspoon.Hammerspoon MJConfigFile "~/.config/hammerspoon/init.lua"

# Desktop
defaults write com.apple.WindowManager EnableStandardClickToShowDesktop -bool false;    # Disable 'Click wallpaper to reveal desktop'
defaults write com.apple.WindowManager GloballyEnabled -bool false;                     # Disable Stage Manager
defaults write com.apple.WindowManager StandardHideDesktopIcons -bool true;             # Do not show desktop icons

# Wallpaper
osascript -e 'tell application "System Events" to set picture of every desktop to "~/.dotfiles/wallpapers/tunic.jpg"'

# Keyboard
defaults write com.apple.HIToolbox AppleFnUsageType -int "0"    # Choose what happens when the Fn/Globe is pressed: nothing

# Disable Mission Control shortcuts (ctrl-arrows)
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 79 "<dict><key>enabled</key><false/></dict>"
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 80 "<dict><key>enabled</key><false/></dict>"
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 81 "<dict><key>enabled</key><false/></dict>"
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 82 "<dict><key>enabled</key><false/></dict>"

# Disable screenshot shortcuts that clash with AeroSpace's cmd-shift-<n>
# (28: shift-cmd-3, 30: shift-cmd-4, 184: shift-cmd-5)
# The copy-to-clipboard variants (ctrl-shift-cmd-3/4) stay enabled.
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 28 "<dict><key>enabled</key><false/></dict>"
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 30 "<dict><key>enabled</key><false/></dict>"
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 184 "<dict><key>enabled</key><false/></dict>"

# Global keyboard shortcuts (All Applications)
defaults write "Apple Global Domain" NSUserKeyEquivalents -dict-add "Move to Built-in Retina Display" "~^\\U2193"
defaults write "Apple Global Domain" NSUserKeyEquivalents -dict-add "Move to DELL U2515H" = "~^\\U2191"

# Trackpad
# - Disable 3 and 4 finger horizontal swipes (Mission Control / App Switching)
# - Disable "Swipe between pages" in browsers (interferes with horizontal gestures)
# - Disable App Exposé and Mission Control vertical swipes (to be safe)
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadThreeFingerHorizSwipeGesture -int 0
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadFourFingerHorizSwipeGesture -int 0
defaults -currentHost write NSGlobalDomain com.apple.trackpad.threeFingerHorizSwipeGesture -int 0
defaults -currentHost write NSGlobalDomain com.apple.trackpad.fourFingerHorizSwipeGesture -int 0
defaults write NSGlobalDomain AppleEnableSwipeNavigateWithScrolls -bool false
defaults write com.apple.dock showMissionControlGestureEnabled -bool false
defaults write com.apple.dock showAppExposeGestureEnabled -bool false

# Apply keyboard shortcut changes (com.apple.symbolichotkeys) without logging out
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u

# Kill affected applications so that changes can take effect
for app in "Dock" \
    "Finder" \
    "Skim"; do
    killall "${app}"
done
