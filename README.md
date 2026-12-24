# dotfiles

## Installation

1. Generate a new ssh key and upload it to github; the process is automated by the
   `github-ssh-keygen.sh` script:
```
curl https://raw.githubusercontent.com/saliola/dotfiles/HEAD/github-ssh-keygen.sh | sh -s "saliola@gmail.com"
```

2. [Add the new ssh key to github](https://github.com/settings/keys)

3. Install Xcode Command Line tools:
```
xcode-select --install
```

4. Clone this repo:
```
git clone git@github.com:saliola/dotfiles.git ~/.dotfiles
```

5. Run the installation script:
```
cd ~/.dotfiles
sh install.sh
```

6. Log in / Download various other services / apps.

## Manual configuration

- Remove Todoist shortcut for quick-add (it is set to Option-Space):
    - go to the preferences in the Todoist app
    - search for "Keyboard Shortcuts"
    - click on the X under Quick Add Task to clear the shortcut

- Use Cmd-Space for Raycast instead of Spotlight:
    - go to System Settings > Keyboard > Keyboard Shortcuts > Spotlight
    - uncheck "Show Spotlight search"
    - open Raycast's settings and set the Raycast hotkey to Cmd-Space

- Install the Microsoft apps (OneDrive, Outlook, Word, etc.) from UQAM's Microsoft 365,
  not via brew: sign in at https://o365.uqam.ca with the UQAM account

- Set up OneDrive with two accounts (Settings > Account > Add an account):
    - UdeM: syncs to `~/Library/CloudStorage/OneDrive-UniversitedeMontreal`, linked as `~/od`
    - UQAM: syncs to `~/Library/CloudStorage/OneDrive-UQAM`, linked as `~/odu`
    - `install.sh` creates both links; they work once the accounts are signed in

- Install Cisco Secure Client (for UQAM and UdeM VPN); get it from UQAM, it is not in the brewfile

- Grant permissions in System Settings > Privacy & Security > Accessibility
  (macOS 27.3+: "System & App Protection Override") to: AeroSpace, BetterTouchTool,
  Hammerspoon, Raycast and SwipeAeroSpace. Also approve Karabiner-Elements when
  it asks.

## 'Reset' to configuration in the brewfile

The following sequence of commands will install/uninstall packages to make the
system match the brewfile exactly.

```
brew update
brew bundle --file=brewfile                     # install everything in the brewfile
brew bundle cleanup --file=brewfile --force     # remove what's not in the brewfile
brew autoremove                                 # clean up any leftover dependencies
brew cleanup
```

If you want to see a list of everything that would be uninstalled to make the
system match the brewfile exactly, use the following command:

```
brew bundle cleanup --file=brewfile
```

## References

- [Getting Started with Dotfiles](https://driesvints.com/blog/getting-started-with-dotfiles)
