{ unstable, ... }:
{
  services.netbird = {
    enable = true;
    package = unstable.netbird;
  };
  environment.systemPackages = [ unstable.netbird ];
}
