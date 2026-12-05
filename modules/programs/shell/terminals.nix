{ ... }:
{
  programs.kitty = {
    enable = true;
    font = { name = "monospace"; size = 11; };
    settings = {
      enable_audio_bell = false;
      background = "#1e222a";
      enabled_layouts = "splits";
    };
    keybindings = {
      "ctrl+shift+backslash" = "launch --location=vsplit --cwd=current";
      "ctrl+shift+minus" = "launch --location=hsplit --cwd=current";
      "ctrl+alt+left" = "neighboring_window left";
      "ctrl+alt+down" = "neighboring_window down";
      "ctrl+alt+up" = "neighboring_window up";
      "ctrl+alt+right" = "neighboring_window right";
    };
  };
}
