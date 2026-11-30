(defsystem "lisp-hello"
  :version "0.1.0"
  :description "A Common Lisp project built with Nix"
  :author "Your Name <you@example.com>"
  :license "MIT"
  :depends-on ("alexandria")
  :serial t
  :components ((:module "src"
                :components ((:file "package")
                             (:file "main"))))
  :in-order-to ((test-op (test-op "lisp-hello/tests")))

  ;; Used by `asdf:make` in the executable package. `main` is called without
  ;; arguments; use `uiop:command-line-arguments` if you need CLI arguments.
  :build-operation "program-op"
  :build-pathname "lisp-hello"
  :entry-point "lisp-hello:main")

(defsystem "lisp-hello/tests"
  :description "Tests for lisp-hello"
  :depends-on ("lisp-hello" "fiveam")
  :components ((:module "tests"
                :components ((:file "main"))))
  :perform (test-op (op c)
             (unless (uiop:symbol-call :lisp-hello/tests :run-tests)
               (error "FiveAM tests failed"))))
