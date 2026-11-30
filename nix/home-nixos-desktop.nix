# Desktop PC user layer (home-manager inside nixos-desktop.nix). Shared packages: home.nix.
# Packages land in /etc/profiles/per-user/brian/bin. Switch with the system:
#   sudo nixos-rebuild switch --flake ~/Projects/dotfiles/nix
{ pkgs, ... }:

{
  imports = [ ./home.nix ];

  home.username = "brian";
  home.homeDirectory = "/home/brian";

  dotfiles.linuxDesktop = true; # links.nix: Hyprland and friends' configs

  home.packages = with pkgs; [
    # Build tools nvim plugins use at install time (the Mac gets these from Xcode).
    gcc
    gnumake
    unzip

    # Hyprland session pieces (configs in .config/hypr, linked by links.nix)
    kitty # terminal (SUPER+Enter)
    noctalia # shell: bar, notifications, dock, launcher, panels (config in .config/noctalia)
    hyprlock # spare lock screen: the way out if Noctalia's gets stuck (.config/noctalia/config.toml)
    hyprpolkitagent # password prompts for apps that need root
    wl-clipboard # wl-copy/wl-paste; nvim's clipboard uses them
    grim # screenshots...
    slurp # ...of a selected region
    satty # annotate a screenshot
    brightnessctl
    playerctl # media keys
    pavucontrol # audio devices and volumes
    networkmanagerapplet # nm-applet: Wi-Fi/VPN password prompts (hidden from Noctalia's tray)
    nautilus # file manager
    loupe # image viewer

    # Apps
    discord
    lutris # non-Steam launchers (HoYoPlay, Kuro, ...)
    heroic # Epic and GOG
    mangohud # FPS overlay: `mangohud %command%` in Steam

    # Wallpaper Engine
    linux-wallpaperengine
    ffmpeg-headless # wallpaper-mode grabs a still of each video for Noctalia's colors

    # AppImages (apps not in nixpkgs): Gear Lever keeps them in ~/AppImages and writes their launcher
    # entries to ~/.local/share/applications (untracked). They run via programs.appimage in nixos-desktop.nix.
    gearlever

    # Icons the Rosé Pine icon theme doesn't have fall back to Breeze.
    kdePackages.breeze-icons
  ];

  # Vicinae: Raycast-style launcher, kept as a fallback since Noctalia's launcher took SUPER+Space (no key;
  # run `vicinae toggle`). Apps, open windows across workspaces ("Switch Windows"), calculator, emoji, files,
  # clipboard history, and the Hyprland actions in .config/vicinae/scripts (linked by links.nix).
  # mutableSettings: the keys below win, but changes made in Vicinae's settings window are kept
  # (they go to ~/.config/vicinae/settings.json, which isn't tracked).
  programs.vicinae = {
    enable = true;
    systemd.enable = true; # background server, so the window opens instantly
    mutableSettings = true;
    settings = {
      telemetry.system_info = false;
      theme.dark.name = "rose-pine-moon"; # ships with Vicinae
      theme.light.name = "rose-pine-moon"; # the GTK theme is always dark anyway
      pop_to_root_on_close = true; # opens on a fresh search each time, like Raycast
      launcher_window = {
        rounding = 18;
        opacity = 0.95; # Hyprland's blur shows through
        # "exclusive" (Vicinae's default): it holds the keyboard while open. "on_demand" let Hyprland's
        # follow_mouse hand focus to whatever window was under the pointer. Vicinae warns that exclusive
        # can break mouse clicks in popups (the Ctrl+B action panel) on Hyprland; the keyboard still works.
        # If that bites, the fallback is a regular window with Hyprland's stay_focused rule.
        layer_shell.keyboard_interactivity = "exclusive";
      };
      # Start apps as part of the uwsm session (own systemd scope, stop at logout), as fuzzel did.
      # Shows under Settings → Extensions → Applications → Launch prefix.
      providers.applications.preferences.launchPrefix = "uwsm app --";
    };
  };

  # Rosé Pine Moon for GTK apps: Adwaita-dark recolored by CSS (nixpkgs dropped the Rosé Pine GTK theme,
  # and libadwaita ignores GTK themes anyway, so CSS is what reaches GTK 4 apps).
  gtk = let rosePineCss = builtins.readFile ./rose-pine-moon-gtk.css; in {
    enable = true;
    theme = { name = "Adwaita-dark"; package = pkgs.gnome-themes-extra; };
    gtk4.theme = null; # Adwaita-dark has no gtk-4.0 folder to @import; libadwaita's own dark style is the base
    gtk3.extraCss = rosePineCss;
    gtk4.extraCss = rosePineCss;
    # Its index.theme falls back to Breeze for icons it lacks.
    iconTheme = { name = "rose-pine-moon"; package = pkgs.rose-pine-icon-theme; };
  };
  home.pointerCursor = {
    enable = true;
    name = "BreezeX-RosePine-Linux";
    package = pkgs.rose-pine-cursor;
    size = 24;
    gtk.enable = true;
  };
  # Hyprland draws its own cursor from hyprcursor themes (HYPRCURSOR_THEME in hyprland.lua).
  # pointerCursor.hyprcursor can't be used: it reuses the XCursor theme name.
  home.file.".local/share/icons/rose-pine-hyprcursor".source =
    "${pkgs.rose-pine-hyprcursor}/share/icons/rose-pine-hyprcursor";
  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
}
