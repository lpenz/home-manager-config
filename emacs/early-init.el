;; early-init.el -*- lexical-binding: t; -*-

(setq-default native-comp-speed 2
              native-comp-async-report-warnings-errors nil
              native-comp-async-query-on-exit t
              native-comp-jit-compilation-deny-list '("\\(?:[/\\\\]\\.dir-locals\\.el$\\)"))
(setq load-prefer-newer t)
;; Packages come from Nix's site-lisp, which is set up before early-init.el.
;; Require use-package and general here and in native compilation subprocesses
;; so `:general' and use-package settings expand identically everywhere.
(require 'use-package)
(require 'general)
(setq use-package-always-defer t)
(defvar native-comp-async-env-modifier-form nil)
(setq native-comp-async-env-modifier-form
      `(progn
         ,native-comp-async-env-modifier-form
         (require 'use-package)
         (require 'general)
         (setq use-package-always-defer t)))
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))
(when (fboundp 'tool-bar-mode) (tool-bar-mode -1))
(when (fboundp 'tooltip-mode) (tooltip-mode -1))
(when (fboundp 'menu-bar-mode) (menu-bar-mode -1))
(when (fboundp 'set-fringe-mode) (set-fringe-mode 10))
(setq visible-bell nil)
(setq-default inhibit-startup-screen t
              inhibit-startup-message t
              inhibit-splash-screen t
              initial-scratch-message nil
              inhibit-startup-buffer-menu t
              inhibit-startup-echo-area-message user-login-name)
(setq initial-major-mode 'fundamental-mode)
;; Keep package activation enabled: Nix's site-lisp relies on package autoloads.
(setq package-enable-at-startup t)
;; rpm-spec-mode's autoload file calls `define-compilation-mode' during
;; `package-activate-all', which runs right after early-init.el.
(require 'compile)
;; some things that are useful for lsp-mode and also during startup
(setq gc-cons-threshold 134217728
      read-process-output-max (* 1024 1024))

(provide 'early-init)
