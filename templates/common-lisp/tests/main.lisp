(defpackage #:lisp-hello/tests
  (:use #:cl #:fiveam))

(in-package #:lisp-hello/tests)

(def-suite lisp-hello-tests
  :description "Tests for lisp-hello")

(in-suite lisp-hello-tests)

(test greet-default
  (is (string= "Hello from lisp-hello!" (lisp-hello:greet))))

(test greet-name
  (is (string= "Hello, Nix!" (lisp-hello:greet "Nix"))))

(defun run-tests ()
  (fiveam:run! 'lisp-hello-tests))
