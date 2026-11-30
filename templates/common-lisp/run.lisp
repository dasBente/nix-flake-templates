#!/usr/bin/env -S sbcl --script

;; Prefer the ASDF provided by the Nix SBCL wrapper. Outside `nix develop`,
;; fall back to the ASDF bundled with SBCL.
(if (sb-ext:posix-getenv "ASDF")
    (load (sb-ext:posix-getenv "ASDF"))
    (require :asdf))

(asdf:load-system "lisp-hello")
(uiop:quit (lisp-hello:main))
