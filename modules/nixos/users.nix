# User account, shell, and the few packages every box should have.
{ pkgs, inputs, ... }:

{
  users.users.vladko = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "video"
      "input"
    ];
    shell = pkgs.zsh;
    packages = [ pkgs.tree ];
  };

  programs.zsh = {
    enable = true;
    promptInit = "source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme";
  };

  programs.nix-ld = {
    enable = true;
    # Reuse Steam's FHS library set so unpatched binaries mostly just work.
    libraries = pkgs.steam-run.args.multiPkgs pkgs;
  };

  # Escape hatches for binaries nix-ld still can't satisfy.
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  environment.systemPackages = with pkgs; [
    vim
    wget
    git
    steam-run
    inputs.nix-alien.packages.${pkgs.stdenv.hostPlatform.system}.nix-alien
  ];
}
