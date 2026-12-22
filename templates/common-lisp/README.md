# Common Lisp Nix template

A minimal Common Lisp project using SBCL, ASDF, and Nix. It provides:

- a library package built with `pkgs.sbcl.buildASDFSystem`
- a standalone executable built with ASDF's `program-op`
- a FiveAM test suite exposed as `checks.tests`
- a development shell with SBCL and all project dependencies
- a `swank-server` helper for editor REPL/SLIME/Sly connections
- a `run.lisp` entrypoint for development

No Quicklisp installation is needed. Lisp dependencies come from the
nixpkgs package set (`pkgs.sbclPackages`) and are pinned by the nixpkgs
revision in `flake.lock`.

## Commands

```bash
# Development shell
nix develop

# Run the development entrypoint
sbcl --script run.lisp

# Build the library package
nix build .#library

# Build the executable
nix build .#default
./result/bin/lisp-hello

# Run without a separate build step
nix run . -- --help

# Run the test suite through the flake
nix flake check
```

Inside `nix develop`, you can also use a normal REPL. Load the ASDF supplied by
the Nix wrapper first:

```lisp
(load (sb-ext:posix-getenv "ASDF"))
(asdf:load-system "lisp-hello")
(asdf:test-system "lisp-hello")
```

For an editor-backed REPL, start a Swank server from the dev shell and connect
to it with SLIME/Sly:

```bash
nix develop
swank-server        # default: 127.0.0.1:4005
# or: swank-server 4006
# or: SWANK_PORT=4006 swank-server
```

The server listens on localhost only and stays in the foreground so it is easy
to stop with `Ctrl-C`.

## Layout

```text
.
├── flake.nix
├── nix/dependencies.nix
├── modules/
│   ├── flake-parts.nix
│   ├── packages.nix
│   ├── checks.nix
│   └── devShells.nix
├── lisp-hello.asd
├── src/
│   ├── package.lisp
│   └── main.lisp
├── tests/
│   └── main.lisp
└── run.lisp
```

## Adding a dependency

Dependencies are declared in two places, and both must be kept in sync:

1. The ASDF system definition in `lisp-hello.asd`:

   ```lisp
   :depends-on ("alexandria" "cl-ppcre")
   ```

2. The Nix dependency list in `nix/dependencies.nix`:

   ```nix
   runtime = with sbclPackages; [
     alexandria
     cl-ppcre
   ];
   ```

Test-only dependencies belong in the `test` list instead.

The Nix list is what makes the dependency available to `sbcl.withPackages`,
`buildASDFSystem`, and the dev shell. ASDF will not find a library just because
it appears in the `.asd` file.

The package set can lag behind upstream releases. If a library is missing or
too old, define it locally with `pkgs.sbcl.buildASDFSystem` and pass it as a
`lispLib`, or inject it with `pkgs.sbcl.withOverrides`. See the nixpkgs
[lisp-modules documentation](https://nixos.org/manual/nixpkgs/stable/#lisp)
for details.

## Package outputs

- `packages.library` contains the ASDF system and its compiled FASLs. Use it as
  a dependency from another Nix package.
- `packages.default` contains the executable produced by ASDF's `program-op`.
  Its entrypoint is `lisp-hello:main` from `lisp-hello.asd`.

## Renaming the project

Replace `lisp-hello` in the following places:

- `lisp-hello.asd` and its system names
- `src/main.lisp` package references
- `tests/main.lisp` package references
- `run.lisp`
- `modules/packages.nix`
- `modules/checks.nix`
- `modules/devShells.nix`
- `nix/dependencies.nix` (only if you rename the package itself)
