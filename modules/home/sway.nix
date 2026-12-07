{ pkgs, ... }:

{
  wayland.windowManager.sway = {
    enable = true;
    package = pkgs.swayfx;
    wrapperFeatures.gtk = true;
    xwayland = true;
    checkConfig = false;
    config = null; # config is owned by the repo copy linked below
  };

  # The whole directory (config, outputs, workspaces, scripts) is the single
  # source of truth. Disable the module-generated ~/.config/sway/config so it
  # cannot shadow or conflict with the repo copy.
  home.file.".config/sway".source = ../../config/sway;
  xdg.configFile."sway/config".enable = false;
}
