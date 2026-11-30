(in-package #:lisp-hello)

(defun greet (&optional name)
  "Return a greeting, optionally addressed to NAME."
  (alexandria:if-let ((name name))
    (format nil "Hello, ~A!" name)
    "Hello from lisp-hello!"))

(defun main ()
  (format t "~A~%" (greet))
  0)
