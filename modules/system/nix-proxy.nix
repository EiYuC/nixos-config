{ ... }:

{
  # Clash Verge's verified HTTP/mixed port. Applies to daemon downloads and
  # fixed-output fetchers, without changing other system services' networking.
  systemd.services.nix-daemon.environment = {
    http_proxy = "http://127.0.0.1:7897";
    https_proxy = "http://127.0.0.1:7897";
    no_proxy = "localhost,127.0.0.1,::1";
    HTTP_PROXY = "http://127.0.0.1:7897";
    HTTPS_PROXY = "http://127.0.0.1:7897";
    NO_PROXY = "localhost,127.0.0.1,::1";
  };
}
