{
  pkgs,
  lib,
  username,
  ...
}:

{

  home.username = username;
  home.homeDirectory = "/Users/${username}";
  home.stateVersion = "24.05";

  home.packages = with pkgs; [
    fastfetch
    fd
    ripgrep
  ];

  programs.git = {
    enable = true;
    settings = {
      init.defaultBranch = "main";
      credential.helper = "osxkeychain";
    };
  };

  programs.zellij = {
    enable = true;
  };


  home.activation.installSegoeUI = let
    font = name: hash: {
      inherit name;
      path = pkgs.fetchurl {
        inherit hash;
        url = "https://media.githubusercontent.com/media/microsoft/MixedReality-AzureCommunicationServices-Sample/0be22d2d10aa8172053206fa3d3a29799817313a/unity/acsShowcase/Assets/Resources/Fonts/Segue%20UI/${name}";
      };
    };
    fonts = pkgs.linkFarm "segoe-ui" [
      (font "SegoeUI.ttf" "sha256-UgTdsxVMCHGkhDOuhezneXwY+HD6WNpD6XHI+T4vu7k=")
      (font "SegoeUI-Bold.ttf" "sha256-LMO76M+n10zvV6AZ7dLdqSZ021874s8o+6+1MagAZnQ=")
      (font "SegoeUI-SemiBold.ttf" "sha256-qw6wberphuy66f5h7cP7520HNTFq9N3kiK3yfY+l5FM=")
      (font "SegoeUI-Italic.ttf" "sha256-0aKKZ4TwaUQ24W2999PjLCLsch845UpLQXdEOqBlwrc=")
    ];
  in lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p "$HOME/Library/Fonts/SegoeUI"
    run cp -L -n ${fonts}/*.ttf "$HOME/Library/Fonts/SegoeUI/"
  '';

  home.file.".aerospace.toml".source = ./cfg/aerospace/aerospace.toml;
  home.file.".config/skhd/skhdrc".source = ./cfg/skhd/skhdrc;

  programs.helix = {
    enable = true;
#    package = pkgs.evil-helix;
    settings = {
      theme = "onedark";
      editor.bufferline = "always";
    };
  };

  programs.zsh.enable = true;

  programs.starship = {
    enable = true;
    enableFishIntegration = true;
    enableZshIntegration = true;
  };

  xdg.configFile."starship.toml".source =
    pkgs.runCommand "catppuccin-powerline.toml" {} ''
      ${pkgs.starship}/bin/starship preset catppuccin-powerline \
        | sed 's/^show_notifications = true$/show_notifications = false/' > "$out"
    '';

  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      fish_add_path --move --prepend /run/current-system/sw/bin
      set -gx EDITOR hx
      set -gx VISUAL hx
    '';
    shellAliases = {
      v = "hx";
      lg = "lazygit";
      rebuild = "darwin-rebuild switch --flake /etc/nixos#darwin";
      nixclean = "nix-collect-garbage -d && nix store optimise";
    };
  };

}
