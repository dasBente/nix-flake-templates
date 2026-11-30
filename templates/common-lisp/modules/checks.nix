{
  perSystem = {
    pkgs,
    lib,
    ...
  }: let
    deps = import ../nix/dependencies.nix {inherit pkgs;};

    source = lib.fileset.toSource {
      root = ../.;
      fileset = lib.fileset.unions [
        ../lisp-hello.asd
        ../src
        ../tests
      ];
    };

    sbcl = pkgs.sbcl.withPackages (_: deps.runtime ++ deps.test);
  in {
    checks.tests = pkgs.runCommand "lisp-hello-tests" {
      src = source;
      nativeBuildInputs = [sbcl];
    } ''
      cp -r "$src"/. .
      chmod -R u+w .

      export HOME="$TMPDIR"
      export CL_SOURCE_REGISTRY="$PWD//''${CL_SOURCE_REGISTRY:+:$CL_SOURCE_REGISTRY}"

      sbcl --non-interactive \
        --eval '(load (sb-ext:posix-getenv "ASDF"))' \
        --eval '(asdf:load-system "lisp-hello/tests")' \
        --eval '(asdf:test-system "lisp-hello")'

      touch "$out"
    '';
  };
}
