{ hostname, ... }:
{
  imports = [ ./${hostname}/default.nix ];
}
