{
  stdenv,
  lib,
  rustPlatform,
  openssl,
  pkg-config,
  sqlite,
}:

rustPlatform.buildRustPackage {
  pname = "feed-to-epub";
  version = "0.7.1";
  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.difference ./. ./result;
  };

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    openssl
		sqlite
	];

  cargoHash = "sha256-ccTdpeMMfuZ7SQADk36SAmeKM9CmkGHgWiHhe5JWA+E=";
	cargoLock.lockFile = ./Cargo.lock;
}
