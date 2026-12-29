;;; my-pkgmgmt.el --- My pkgmgmt configuration -*- lexical-binding: t; -*-

;;; Commentary:
;; Packages are installed and activated by Nix (home-manager).

;;; Code:

;; `use-package' is built-in since Emacs 29; `general' provides `:general'.
(require 'use-package)
(require 'general)

(setq use-package-always-defer t)

(provide 'my-pkgmgmt)
;;; my-pkgmgmt.el ends here
