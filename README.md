# id_vctx

`vctx`: policy-enforcing read, search, tree and glob for agents, and a code index
that refuses to answer when stale, as an MCP server over stdio. Written in
[Voltaic](https://github.com/Industrial/voltaic) on
[id_effect](https://github.com/Industrial/id_effect).

- `vctx mcp`: the MCP server. Tools `read`, `search`, `tree`, `glob`, and the code
  index: `index`, `symbols`, `uses`, `deps`, `impact`, `map`.
- `map`: a ranked outline of the repository within a token budget (default 1500):
  files by PageRank over the index's imports and resolvable uses, each with its
  most-used definitions. Prior art: Aider's repo map.
- `search` with `ast=true` (`vctx search --ast`): the pattern is code with
  metavariables, matched on token trees (brackets nest; layout and comments
  ignored) for Rust, Voltaic, Nix, Python, Lua and shell: `$X` one node, `$$$` any
  run, `$_` one node unbound; the same `$X` twice must be the same text.
- Every path goes through one policy: built-in deny globs for credentials and keys
  (`~/.ssh`, `~/.gnupg`, `~/.config/gh`, `*.pem`, `*.key`, `.env`, …), which
  `~/.config/vctx/policy.json` can extend but never shrink. Each call writes one
  audit line (never contents) to `~/.local/state/vctx/audit.jsonl`.
- vctx has no tool that runs a command or opens a connection (the flake check
  `contained` holds it to that).
- From a shell: `vctx read|search|tree|glob|symbols|uses|deps|impact|map`,
  `vctx check PATH`, `vctx policy`, `vctx export read-rules|sandbox`, and the
  agent hooks `vctx hook pre-tool-use [--rewrite]`, `post-tool-use`, `pre-compact`.
- `.vctxignore` at a repository's root names what search, glob and the index leave out.

## Install

```nix
inputs.id_vctx.url = "github:Industrial/id_vctx/v0.1.0";
# then inputs.id_vctx.packages.${system}.default, or overlays.default (pkgs.id_vctx)
```

or `cargo install id_vctx` (the binary is `vctx`).

## History

Extracted with its history from
[nixos-dotfiles](https://github.com/Industrial/nixos-dotfiles) `rust/tools/vctx`,
whose `features/ai/vctx` installs it.

## License

MIT
