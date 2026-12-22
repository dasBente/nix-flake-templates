{
  perSystem = {
    pkgs,
    lib,
    ...
  }: let
    deps = import ../nix/dependencies.nix {inherit pkgs;};
    sbcl = pkgs.sbcl.withPackages (_: deps.runtime ++ deps.test ++ [pkgs.sbclPackages.swank]);
    swank-server = pkgs.writeShellScriptBin "swank-server" ''
      set -euo pipefail
      port="''${1:-''${SWANK_PORT:-4005}}"
      case "$port" in
        ""|*[!0-9]*)
          echo "swank-server: port must be a number" >&2
          exit 1
          ;;
      esac

      exec ${sbcl}/bin/sbcl --noinform \
        --eval '(if (sb-ext:posix-getenv "ASDF") (load (sb-ext:posix-getenv "ASDF")) (require :asdf))' \
        --eval '(asdf:load-system :swank)' \
        --eval "(swank:create-server :interface \"127.0.0.1\" :port $port :dont-close t :style :spawn)" \
        --eval "(format t \"~&Swank server listening on 127.0.0.1:~A~%\" $port)" \
        --eval '(loop (sleep 3600))'
    '';
  in {
    devShells.default = pkgs.mkShell {
      packages = [
        sbcl
        pkgs.rlwrap
        pkgs.git
        swank-server
      ];

      shellHook = ''
        mkdir -p .cache/fasl

        # Use the live project directory, not the flake's store copy. The SBCL
        # wrapper already adds the Nix-provided dependencies at runtime.
        export CL_SOURCE_REGISTRY="$PWD//''${CL_SOURCE_REGISTRY:+:$CL_SOURCE_REGISTRY}"

        # Keep development FASLs out of the source tree.
        export ASDF_OUTPUT_TRANSLATIONS="$PWD:$PWD/.cache/fasl''${ASDF_OUTPUT_TRANSLATIONS:+:$ASDF_OUTPUT_TRANSLATIONS}"

        echo "Common Lisp development shell"
        echo "  Start a REPL:    sbcl"
        echo "  Start a Swank:   swank-server [port]  (or SWANK_PORT=4005)"
        echo "  Run the app:     sbcl --script run.lisp"
        echo "  Run the tests:   sbcl --non-interactive \\"
        echo "                     --eval '(load (sb-ext:posix-getenv \"ASDF\"))' \\"
        echo "                     --eval '(asdf:load-system :lisp-hello/tests)' \\"
        echo "                     --eval '(asdf:test-system :lisp-hello)'"
      '';
    };
  };
}
