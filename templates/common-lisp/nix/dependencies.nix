{pkgs}: let
  # Libraries are looked up in the nixpkgs Lisp package set. They are pinned
  # by the nixpkgs revision used by this flake.
  sbclPackages = pkgs.sbclPackages;
in {
  # Dependencies of the library and executable.
  runtime = with sbclPackages; [
    alexandria
  ];

  # Extra dependencies used only by the test suite.
  test = with sbclPackages; [
    fiveam
  ];
}
