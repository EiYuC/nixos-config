{ pkgs, ... }:
{
  home.packages = [ pkgs.clash-verge-rev ];

  programs.bash = {
    enable = true;
    initExtra = ''
      if [[ $- == *i* && -z ''${BASH_EXECUTION_STRING-} ]]; then
        exec ${pkgs.fish}/bin/fish
      fi
    '';
  };
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableFishIntegration = true;
    enableBashIntegration = true;
  };
  home.stateVersion = "26.05";
}
