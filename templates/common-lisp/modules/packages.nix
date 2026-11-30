{
  perSystem = {
    pkgs,
    lib,
    ...
  }: let
    deps = import ../nix/dependencies.nix {inherit pkgs;};

    pname = "lisp-hello";
    version = "0.1.0";

    # Only copy the files needed by ASDF into the build. This keeps flake
    # files, the dev shell entrypoint, and local caches out of the package.
    source = lib.fileset.toSource {
      root = ../.;
      fileset = lib.fileset.unions [
        ../lisp-hello.asd
        ../src
        ../tests
      ];
    };

    library = pkgs.sbcl.buildASDFSystem {
      inherit pname version;
      src = source;
      systems = [pname];
      lispLibs = deps.runtime;
      nativeLibs = [];

      meta = with lib; {
        description = "A Common Lisp project built with Nix";
        license = licenses.mit;
        platforms = platforms.unix;
        maintainers = [];
      };
    };

    # SBCL wrapper with all runtime dependencies on CL_SOURCE_REGISTRY. The
    # application itself is loaded from the local source below, not from the
    # already-installed library derivation.
    sbcl = pkgs.sbcl.withPackages (_: deps.runtime);

    application = pkgs.stdenv.mkDerivation {
      inherit pname version;
      src = source;

      nativeBuildInputs = [sbcl];

      # SBCL images must not be stripped.
      dontStrip = true;

      buildPhase = ''
        runHook preBuild

        export HOME="$TMPDIR"
        export CL_SOURCE_REGISTRY="$PWD//''${CL_SOURCE_REGISTRY:+:$CL_SOURCE_REGISTRY}"

        sbcl --non-interactive \
          --eval '(load (sb-ext:posix-getenv "ASDF"))' \
          --eval '(asdf:load-system "lisp-hello")' \
          --eval '(asdf:make "lisp-hello")'

        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall

        install -Dm755 lisp-hello "$out/bin/lisp-hello"

        runHook postInstall
      '';

      meta = library.meta // {mainProgram = pname;};
    };
  in {
    packages = {
      default = application;
      inherit library;
    };
  };
}
