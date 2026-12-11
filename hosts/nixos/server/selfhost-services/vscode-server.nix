{ pkgs, ... }: {
  services.openvscode-server = {
    enable = true;
    package = pkgs.openvscode-server;
    port = 9111;
    user = "g8fuentes";
    group = "root";
    host = "0.0.0.0";
    withoutConnectionToken = true;
    telemetryLevel = "off";
  };
}
