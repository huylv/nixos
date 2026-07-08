# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{
  inputs,
  config,
  pkgs,
  ...
}:

let
  pkgs-unstable = import inputs.nixpkgs-unstable {
    system = pkgs.stdenv.hostPlatform.system;
    config = config.nixpkgs.config;
  };

  # Workaround for LogSeq, see https://github.com/nixos/nixpkgs/issues/535206
  pkgs' = import (fetchTarball {
    url = "https://github.com/NixOS/nixpkgs/archive/ec0c722e017dfccbb2f66a8aafbe003320266d33.tar.gz";
    sha256 = "0jws2i94asr1yish76799gmyw51dj98n8badq3snc8prifmsd3a5";
  }) { system = pkgs.stdenv.hostPlatform.system; };
in
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    inputs.noctalia-greeter.nixosModules.default
  ];

  hardware.bluetooth.enable = true;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    substituters = [
      "https://noctalia.cachix.org"
      "https://wezterm.cachix.org"
    ];
    trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "wezterm.cachix.org-1:kAbhjYUC9qvblTE+s7S+kl5XM1zVa4skO+E/1IDWdH0="
    ];
  };

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "EULT-PF3RWA81"; # Define your hostname.
  networking.wireless.enable = true; # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager = {
    enable = true;
    plugins = with pkgs; [
      networkmanager-openconnect
    ];
  };

  # networking.hosts = {
  #   "127.0.0.1" = [ "silverbullet.local" ];
  # };

  # Set your time zone.
  time.timeZone = "Europe/Berlin";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "de_DE.UTF-8";
    LC_IDENTIFICATION = "de_DE.UTF-8";
    LC_MEASUREMENT = "de_DE.UTF-8";
    LC_MONETARY = "de_DE.UTF-8";
    LC_NAME = "de_DE.UTF-8";
    LC_NUMERIC = "de_DE.UTF-8";
    LC_PAPER = "de_DE.UTF-8";
    LC_TELEPHONE = "de_DE.UTF-8";
    LC_TIME = "de_DE.UTF-8";
  };

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";

    fcitx5.addons = with pkgs; [
      qt6Packages.fcitx5-configtool
      qt6Packages.fcitx5-qt
      qt6Packages.fcitx5-unikey
      fcitx5-gtk
    ];

    fcitx5.waylandFrontend = true;
  };

  # Configure keymap in X11
  services = {
    xserver.xkb = {
      layout = "us";
      variant = "";
    };

    # For Noctalia V5
    #power-profiles-daemon.enable = true;
    tuned.enable = true;
    upower.enable = true;

    # For Niri
    greetd = {
      enable = true;
      settings = {
        default_session = {
          command = "${
            inputs.noctalia-greeter.packages.${pkgs.stdenv.hostPlatform.system}.default
          }/bin/noctalia-greeter-session -- --session niri";
          user = "greeter";
        };
      };
    };

    espanso = {
      enable = true;
      package = pkgs.espanso-wayland;
    };

    timesyncd.enable = true;

    # silverbullet = {
    #   enable = true;
    #   spaceDir = "/var/lib/silverbullet";
    # };

    # # For SilverBullet, so that one can open silverbullet.local in the browser
    # caddy = {
    #   enable = true;

    #   virtualHosts."silverbullet.local" = {
    #     extraConfig = ''
    #       tls internal
    #       reverse_proxy localhost:3000
    #     '';
    #   };
    # };
  };

  systemd.user.services.niri.enableDefaultPath = false;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."huyle" = {
    isNormalUser = true;
    description = "Huy Le";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    shell = pkgs.fish;
    # packages = with pkgs; [];
  };

  # Allow unfree packages
  nixpkgs.config = {
    allowUnfree = true;
    permittedInsecurePackages = [
      "openssl-1.1.1w"
    ];
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = [
    #  vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    pkgs.nh
    pkgs.helix
    pkgs.wget
    pkgs.git
    pkgs.jujutsu
    pkgs.jjui
    pkgs.fish
    pkgs.zsh
    pkgs.starship
    # Wezterm nightly
    inputs.wezterm.packages.${pkgs.stdenv.hostPlatform.system}.default
    pkgs.nil
    pkgs.nixd
    pkgs.tigervnc
    pkgs.xwayland
    pkgs.xwayland-satellite
    # Noctalia V5 Alpha
    inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
    pkgs.google-chrome
    pkgs.firefox
    pkgs.sublime4
    pkgs.gram
    pkgs.tree
    pkgs.jetbrains.idea
    pkgs.jetbrains.ruby-mine
    pkgs.socat
    pkgs.jq
    pkgs.htop
    pkgs-unstable.broot
    pkgs-unstable.flameshot

    pkgs.openconnect
    pkgs.networkmanager
    pkgs.networkmanagerapplet

    pkgs'.logseq
  ];

  environment.sessionVariables = {
    XMODIFIERS = "@im=fcitx";
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  programs = {
    niri.enable = true;
    fish.enable = true;

    noctalia-greeter = {
      enable = true;
      package = inputs.noctalia-greeter.packages.${pkgs.stdenv.hostPlatform.system}.default;

      # # Optional configuration
      # greeter-args = "";
      # settings = {
      #   cursor = {
      #     theme = "Adwaita";
      #     size = 24;
      #   };
      #   keyboard = {
      #     layout = "us";
      #   };
      # };
    };
  };

  fonts.packages = with pkgs; [ nerd-fonts.jetbrains-mono ];

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?
}
