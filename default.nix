let
  sources = import ./.tack;
  nixpkgs = sources.nixpkgs;
  pkgs = import nixpkgs { config = {}; overlays = []; };
in
{
  feed-to-epub = pkgs.callPackage ./feed-to-epub.nix { };
}
