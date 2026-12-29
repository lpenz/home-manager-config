;;; my-eshell.el --- My eshell configuration -*- lexical-binding: t; -*-

;;; Commentary:
;; My eshell configuration.

;;; Code:

;; eshell -*- lexical-binding: t; -*-

(use-package aweshell
  :general
  ("SPC #" 'aweshell-switch-buffer)
  :config
  (defun my-eshell-hook ()
    (general-define-key :keymaps 'eshell-mode-map "TAB" 'completion-at-point))
  (add-hook 'eshell-mode-hook 'my-eshell-hook))

(use-package esh-autosuggest
  :hook (eshell-mode . esh-autosuggest-mode))

(provide 'my-eshell)
;;; my-eshell.el ends here
