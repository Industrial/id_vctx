{
  description = "id_vctx: Policy-enforcing read, search, tree and glob for agents, and a code index that refuses to answer when stale, as an MCP server over stdio (GH-355, GH-661): the fleet replacement for lean-ctx read tools and roam-code";

  # Consumers set `inputs.nixpkgs.follows`, so this pin only matters for
  # building the repository on its own. The flake takes nothing from devenv:
  # devenv.nix is the development environment, this file is what consumers get.
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = {
    self,
    nixpkgs,
  }: let
    systems = ["x86_64-linux" "aarch64-linux"];
    forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
  in {
    packages = forAllSystems (pkgs: rec {
      id_vctx = pkgs.callPackage ./nix/package.nix {};
      default = id_vctx;
    });

    overlays.default = final: _prev: {
      id_vctx = final.callPackage ./nix/package.nix {};
    };

    # The package builds with its tests on (nix/package.nix: doCheck). `contained`
    # holds vctx to what it must not have: a way to run commands or open
    # connections. Its direct dependencies are the runtime, the policy's globs,
    # the walk, the pattern and the wire, and the source never reaches for a
    # process or a socket.
    checks = forAllSystems (pkgs: let
      inherit (nixpkgs) lib;
      manifest = lib.importTOML ./Cargo.toml;
      sources = builtins.attrNames (builtins.readDir ./src);
      vlt = builtins.filter (lib.hasSuffix ".vlt") sources;
      text = lib.concatMapStrings (f: builtins.readFile (./src + "/${f}")) vlt;
      # builtins.split, not lib.hasInfix: std::regex recurses out of stack on a source this size.
      names = s: builtins.length (builtins.split (lib.escapeRegex s) text) > 1;
      claims = {
        directDependencies = builtins.attrNames manifest.dependencies == ["globset" "id_effect" "ignore" "regex" "serde_json"];
        noProcessOrSocketInSource = map names ["process::Command" "std::net" "TcpStream" "UdpSocket" "TcpListener"] == [false false false false false];
        sourceSearchSees = map names ["serde_json::{Map, Value}" "no-such-token-in-vctx"] == [true false];
        allSourceIsVoltaic = builtins.sort builtins.lessThan sources == builtins.sort builtins.lessThan (vlt ++ ["lib.rs" "main.rs"]);
      };
      failed = builtins.attrNames (lib.filterAttrs (_: ok: !ok) claims);
    in {
      package = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
      contained =
        if failed == []
        then pkgs.runCommand "id_vctx-contained" {} "touch $out"
        else throw "id_vctx contained: failed ${lib.concatStringsSep ", " failed}";
    });

    formatter = forAllSystems (pkgs: pkgs.alejandra);
  };
}
