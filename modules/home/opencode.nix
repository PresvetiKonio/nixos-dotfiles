{ pkgs, lib, ... }:
let
  opencode = pkgs.stdenvNoCC.mkDerivation rec {
    pname = "opencode";
    version = "2.4.5";
    src = pkgs.fetchurl {
      url = "https://github.com/anomalyco/opencode/releases/download/v${version}/opencode-linux-x64.tar.gz";
      hash = "sha256-UaQ55VItTdBcKsjpfPPP3e/9w9QRb2RKy5AXQdlA/f8=";
    };
    dontUnpack = true;
    nativeBuildInputs = [ pkgs.makeWrapper ];
    installPhase = ''
      mkdir -p $out/libexec $out/bin
      tar -xzf $src -C $out/libexec
      chmod +x $out/libexec/opencode
      makeWrapper $out/libexec/opencode $out/bin/opencode \
        --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ pkgs.stdenv.cc.cc.lib ]}
    '';
  };
in
{
  programs.opencode = {
    enable = true;
    package = opencode;
  };

  systemd.user.services.opencode-web = {
    Unit = {
      Description = "OpenCode web server";
      After = [ "network.target" ];
    };
    Service = {
      ExecStart = "${opencode}/bin/opencode serve --hostname 0.0.0.0 --port 4096";
      Restart = "on-failure";
      RestartSec = 2;
    };
    Install = {
      WantedBy = [ "default.target" ];
    };
  };
}
