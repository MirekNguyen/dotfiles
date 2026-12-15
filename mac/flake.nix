{
  description = "Mira Darwin system flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:LnL7/nix-darwin";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    nix-homebrew.url = "github:zhaofengli-wip/nix-homebrew";
    nix-homebrew.inputs.brew-src.url = "github:Homebrew/brew/7.0.14";
  };

  outputs = inputs@{ self, nix-darwin, nixpkgs, nix-homebrew }:
    let
      # Single source of truth for the account that owns the Homebrew prefix and
      # the user-level macOS defaults. install/steps/00-preflight.sh reads this.
      username = "mireknguyen";

      configuration = { pkgs, ... }: {
        # nix-homebrew runs brew as this user through sudo, without the login environment.
        environment.etc."homebrew-activation.env".text = ''
          HOMEBREW_XDG_CONFIG_HOME=/Users/${username}/.config/nix-homebrew
        '';
        security.sudo.extraConfig = ''
          Defaults>${username} env_file="/etc/homebrew-activation.env"
        '';
        launchd.user.envVariables = {
          XDG_CONFIG_HOME = "/Users/${username}/.config";
          XDG_STATE_HOME = "/Users/${username}/.local/state";
          DOCKER_CONFIG = "/Users/${username}/.config/docker";
          COPILOT_HOME = "/Users/${username}/.local/share/copilot";
          AZURE_CONFIG_DIR = "/Users/${username}/.config/azure";
          CODEX_HOME = "/Users/${username}/.local/share/codex";
          CONTINUE_GLOBAL_DIR = "/Users/${username}/.local/share/continue";
        };
        environment.systemPackages =
          [
            pkgs.bat
            pkgs.bottom
            pkgs.delta
            pkgs.docker
            pkgs.docker-compose
            pkgs.dotenv-linter
            pkgs.duf
            pkgs.dust
            pkgs.eza
            pkgs.fd
            pkgs.fx
            pkgs.fzf
            pkgs.gh
            pkgs.gum
            pkgs.imagemagick
            pkgs.jq
            pkgs.kubectl
            pkgs.lazygit
            pkgs.lua
            pkgs.go
            pkgs.nodejs
            pkgs.pnpm
            pkgs.ripgrep
            pkgs.age
            pkgs.sops
            pkgs.starship
            pkgs.stow
            pkgs.wget
            pkgs.yazi
            pkgs.terraform
            pkgs.bun
          ];
        system.defaults = {
          # Tinycast keeps fallback choices outside its synced settings file.
          CustomUserPreferences."com.abueammar.tinycast".disabledFallbacks = [
            "command:ai-chat"
            "command:search-files"
            "command:run-shell-command"
            "command:define"
          ];
          dock = {
            autohide = true;
            orientation = "left";
            tilesize = 42;
            magnification = false;
            launchanim = false;
            expose-group-apps = true;
            mru-spaces = false;
            show-recents = false;
            persistent-apps = [ ];
            persistent-others = [ ];
            wvous-br-corner = 1; # disabled
          };

          NSGlobalDomain = {
            KeyRepeat = 2;
            InitialKeyRepeat = 15;
            ApplePressAndHoldEnabled = false;
            AppleKeyboardUIMode = 2;
            _HIHideMenuBar = true;
            AppleInterfaceStyleSwitchesAutomatically = true;
            AppleEnableSwipeNavigateWithScrolls = false;
            AppleWindowTabbingMode = "always";
            NSTableViewDefaultSizeMode = 2;
            NSAutomaticWindowAnimationsEnabled = false;
            NSWindowShouldDragOnGesture = true;
            NSAutomaticCapitalizationEnabled = false;
            NSAutomaticDashSubstitutionEnabled = false;
            NSAutomaticInlinePredictionEnabled = false;
            NSAutomaticPeriodSubstitutionEnabled = false;
            NSAutomaticQuoteSubstitutionEnabled = false;
            NSAutomaticSpellingCorrectionEnabled = false;
            "com.apple.mouse.tapBehavior" = 1; # tap to click
            "com.apple.swipescrolldirection" = true; # natural scrolling
            "com.apple.springing.enabled" = true;
            "com.apple.springing.delay" = 0.5;
            "com.apple.sound.beep.feedback" = 0;
          };

          trackpad = {
            Clicking = true;
            Dragging = false;
            TrackpadThreeFingerDrag = false;
            TrackpadRightClick = true;
            FirstClickThreshold = 1;   # medium
            SecondClickThreshold = 1;  # medium
          };

          finder = {
            FXPreferredViewStyle = "clmv"; # column view
            ShowStatusBar = false;
            ShowHardDrivesOnDesktop = false;
            ShowExternalHardDrivesOnDesktop = true;
            ShowMountedServersOnDesktop = true;
            ShowRemovableMediaOnDesktop = true;
          };

          controlcenter = {
            BatteryShowPercentage = true;
            Display = false;
            FocusModes = false;
            NowPlaying = false;
          };

          menuExtraClock = {
            ShowAMPM = true;
            ShowDayOfWeek = true;
            ShowDate = 0; # when space allows
          };

          WindowManager = {
            GloballyEnabled = false; # stage manager
            AutoHide = false;
            EnableTiledWindowMargins = false;
            HideDesktop = true;
            StandardHideWidgets = false;
            StageManagerHideWidgets = false;
            AppWindowGroupingBehavior = true;
          };

          screencapture.type = "file";

          spaces.spans-displays = false;

          loginwindow.GuestEnabled = false;
        };

        # Keyboard remaps are set in System Settings > Keyboard > Modifier Keys;
        # nix-darwin's system.keyboard.* uses hidutil, which does not persist.
        system.primaryUser = username;

        homebrew = {
          enable = true;
          taps = [
            "nikitabobko/tap"
            "felixkratz/formulae"
            "shivammathur/extensions"
            "shivammathur/php"
            "hashicorp/tap"
            "anomalyco/tap"
            "casavargas/tap"
            "gromgit/fuse"
            "igolz/tap"
            "kartax/tap"
            "l0ng-ai/tap"
            "libracoder/kiri"
            "majorfi/tap"
            "nolight132/tap"
            "viceverse-cz/serein"
          ];
          brews = [
            "agent-browser"
            "rclone"
            # "aicommits"
            "composer"
            "fish"
            "fisher"
            "fx"
            "mpv"
            "neovim"
            "shivammathur/php/php@7.4"
            "shivammathur/php/php@5.6"
            "shivammathur/extensions/mcrypt@5.6"
            # "switchaudio-osx"
            "felixkratz/formulae/sketchybar"
            "vpn-slice"
            "wireguard-tools"
            "xcode-build-server"
            "openconnect"
            "zellij"
            "ruby"
            "xcbeautify"
            "coreutils"
            "aicommit2"
            "tree-sitter-cli"
            # "opencode"
            "jira-cli"
            "mas"
            "helm"
            "gromgit/fuse/sshfs-mac"
            "rust"
            "anomalyco/tap/opencode-v2"
            "libpq"
            "libtiff"
            "node"
            "openjdk@17"
            "openssl@4"
            "pake"
            "pngpaste"
            "sshuttle"
            "xcodegen"
          ];
          casks = [
            "nikitabobko/tap/aerospace"
            "tinycast"
            "casavargas/tap/nimbus"
            "chatgpt"
            # "altserver"
            "appcleaner"
            "kitty"
            "microsoft-teams"
            "phpstorm"
            "sf-symbols"
            "spotify"
            # "krita"
            # "jellyfin-media-player"
            # "logi-options+"
            "omnidisksweeper"
            "telegram"
            # "wacom-tablet"
            "microsoft-outlook"
            # "betterdisplay"
            # "visual-studio-code"
            # "microsoft-word"
            # "microsoft-excel"
            # "microsoft-powerpoint"
            # "transmit"
            "moonlight"
            # "figma"
            "whatsapp"
            "steam"
            # "unity"
            # "unity-hub"
            # "blender"
            # "yaak"
            # "dyad"
            # "nordvpn"
            # "notion"
            # "mos"
            # "keyboardcleantool"
            "shottr"
            # "swift-quit"
            "vorssaint"
            # "zen"
            "helium-browser"
            "rustdesk"
            "deckcraft"
            "gridcraft"
            "photocraft"
            "wordcraft"
            "macfuse"
            "libracoder/kiri/kiri"
            "nolight132/tap/sonora"
            "viceverse-cz/serein/serein"
            "affine"
            "android-commandlinetools"
            "appflowy"
            "codex"
            "igolz/tap/immich-gallery"
            "jump-desktop"
            "l0ng-ai/tap/openidea"
            "ladybird"
            "localsend"
            "majorfi/tap/findich"
            "pdfcraft"
          ];
          # masApps = {
          #   "Menu Bar Controller for Sonos" = 6749351423;
          # };
          # Extra untracked apps
          # - CrossOver
          # - Final Cut Pro
          # - Jellium Desktop
          onActivation.cleanup = "zap";
        };
        fonts.packages = with pkgs; [
          iosevka
          nerd-fonts.iosevka
        ];

        # nix.package = pkgs.nix;

        # Necessary for using flakes on this system.
        nix.settings.experimental-features = "nix-command flakes";
        nix.settings.use-xdg-base-directories = true;

        # Create /etc/zshrc that loads the nix-darwin environment.
        programs.zsh.enable = true;  # default shell on catalina
        # programs.fish.enable = true;

        # Set Git commit hash for darwin-version.
        system.configurationRevision = self.rev or self.dirtyRev or null;

        # Used for backwards compatibility, please read the changelog before changing.
        # $ darwin-rebuild changelog
        system.stateVersion = 5;

        # The platform the configuration will be used on.
        nixpkgs.hostPlatform = "aarch64-darwin"; # x86_64-darwin

        nixpkgs.config.allowUnfree = true;
      };
    in
      {
      # Build darwin flake using:
      # $ darwin-rebuild build --flake .#simple
      darwinConfigurations."mira" = nix-darwin.lib.darwinSystem {
        modules = [
          configuration
          nix-homebrew.darwinModules.nix-homebrew
          {
            nix-homebrew = {
              enable = true;
              # Apple Silicon Only
              enableRosetta = true;
              # User owning the Homebrew prefix
              user = username;
              # Automatically migrate existing Homebrew installations
              autoMigrate = true;
              # Homebrew 6.0+ requires third-party taps to be trusted before
              # `brew bundle` will load their formulae/casks. Declare trust here
              # so activation (which runs as root) doesn't fail on untrusted taps.
              # Note: removing entries here does NOT revoke trust; use `brew untrust`.
              trust = {
                taps = [
                  "nikitabobko/tap"
                  "felixkratz/formulae"
                  "shivammathur/extensions"
                  "shivammathur/php"
                  "hashicorp/tap"
                  "oven-sh/bun"
                  "anomalyco/tap"
                  "casavargas/tap"
                  "gromgit/fuse"
                  "igolz/tap"
                  "kartax/tap"
                  "l0ng-ai/tap"
                  "libracoder/kiri"
                  "majorfi/tap"
                  "nolight132/tap"
                  "viceverse-cz/serein"
                ];
                formulae = [
                  "shivammathur/php/php@7.4"
                  "shivammathur/php/php@5.6"
                  "shivammathur/extensions/mcrypt@5.6"
                  "felixkratz/formulae/sketchybar"
                  "oven-sh/bun/bun"
                  "anomalyco/tap/opencode-v2"
                  "gromgit/fuse/sshfs-mac"
                ];
                casks = [
                  "nikitabobko/tap/aerospace"
                  "igolz/tap/immich-gallery"
                  "l0ng-ai/tap/openidea"
                  "libracoder/kiri/kiri"
                  "majorfi/tap/findich"
                  "nolight132/tap/sonora"
                  "viceverse-cz/serein/serein"
                ];
                commands = [ ];
              };
            };
          }
        ];
      };

      # Expose the package set, including overlays, for convenience.
      darwinPackages = self.darwinConfigurations."mira".pkgs;
    };
}
