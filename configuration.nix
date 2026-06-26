# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ inputs, config, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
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
  networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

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
          command = "${inputs.noctalia-greeter.packages.${pkgs.system}.default}/bin/noctalia-greeter-session -- --session niri";
          user = "greeter";
        };
      };
    };

    espanso = {
      enable = true;
      package = pkgs.espanso-wayland;
    };

    timesyncd.enable = true;
  };

  systemd.user.services.niri.enableDefaultPath = false;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."huyle" = {
    isNormalUser = true;
    description = "Huy Le";
    extraGroups = [ "networkmanager" "wheel" ];
    shell = pkgs.fish;
    # packages = with pkgs; [];
  };

  # Allow unfree packages
  nixpkgs.config = {
    allowUnfree = true;
    permittedInsecurePackages = [ "openssl-1.1.1w" ];
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
  #  vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    nh
    helix
    wget
    git
    jujutsu
    jjui
    fish
    zsh
    # Wezterm nightly
    inputs.wezterm.packages.${pkgs.system}.default
    nil
    nixd
    tigervnc
    xwayland
    xwayland-satellite
    # Noctalia V5 Alpha
    inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
    google-chrome
    firefox
    sublime4
    gram
    tree
    jetbrains.idea
    jetbrains.ruby-mine
  ];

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
