;; init.el -*- lexical-binding: t; -*-

(add-hook 'emacs-startup-hook
          (lambda ()
            (message "Emacs loaded in %s with %d garbage collections."
                     (format "%.2f seconds"
                             (float-time (time-subtract after-init-time before-init-time)))
                     gcs-done)))

(let ((normal-gc-cons-threshold (* 20 1024 1024))
      (init-gc-cons-threshold 134217728))
  (setq gc-cons-threshold init-gc-cons-threshold)
  (add-hook 'emacs-startup-hook
            (lambda () (setq gc-cons-threshold normal-gc-cons-threshold))))
(setq-default gnutls-algorithm-priority "NORMAL:-VERS-TLS1.3")

(add-to-list 'load-path (expand-file-name "user-lisp" user-emacs-directory))

(let ((file-name-handler-alist nil))
  (dolist (mod '(my-basics
                 my-pkgmgmt
                 my-theme
                 my-evil
                 my-git
                 my-whichkey
                 my-vertico
                 my-corfu
                 my-keys
                 my-eshell
                 my-flycheck
                 my-counshell
                 my-compilation
                 my-treesitter
                 my-apheleia
                 my-lsp
                 my-dev-bash
                 my-dev-cpp
                 my-dev-python
                 my-dev-rust
                 my-formats-misc
                 my-misc
                 ))
        (require mod)))

(when (get-buffer "*scratch*")
  (kill-buffer "*scratch*"))
