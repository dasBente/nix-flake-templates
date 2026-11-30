{
  perSystem = {
    pkgs,
    ...
  }: let
    deps = import ../nix/dependencies.nix {inherit pkgs;};
    sbcl = pkgs.sbcl.withPackages (_: deps.runtime ++ deps.test);
  in {
    devShells.default = pkgs.mkShell {
      packages = [
        sbcl
        pkgs.rlwrap
        pkgs.git
      ];

      shellHook = ''
        mkdir -p .cache/fasl

        # Use the live project directory, not the flake's store copy. The SBCL
        # wrapper already adds the Nix-provided dependencies at runtime.
        export CL_SOURCE_REGISTRY="$PWD//''${CL_SOURCE_REGISTRY:+:$CL_SOURCE_REGISTRY}"

        # Keep development FASLs out of the source tree.
        export ASDF_OUTPUT_TRANSLATIONS="$PWD:$PWD/.cache/fasl''${ASDF_OUTPUT_TRANSLATIONS:+:$ASDF_OUTPUT_TRANSLATIONS}"

        echo "Common Lisp development shell"
        echo "  Start a REPL:  sbcl"
        echo "  Run the app:   sbcl --script run.lisp"
        echo "  Run the tests: sbcl --non-interactive \\"
        echo "                   --eval '(load (sb-ext:posix-getenv \"ASDF\"))' \\"
        echo "                   --eval '(asdf:load-system :lisp-hello/tests)' \\"
        echo "                   --eval '(asdf:test-system :lisp-hello)'"
      '';
    };
  };
}
