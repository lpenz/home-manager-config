;;; my-compilation.el --- My compilation configuration -*- lexical-binding: t; -*-

;;; Commentary:
;; My compilation configuration.

;;; Code:

;; Make compilation buffer follow output until the first error

(with-eval-after-load 'compile
  ;; follow output, but stop scrolling when the first error appears
  (setq compilation-scroll-output 'first-error))

;; Kill the compilation with "SPC k" while in a compilation buffer

(use-package emacs
  :general
  (:predicate '(derived-mode-p 'compilation-mode)
   "SPC k" 'kill-compilation))

;; Add ansi support to compilation buffer:

(require 'ansi-color)

(defun colorize-compilation-buffer ()
  (let ((inhibit-read-only t))
    (ansi-color-apply-on-region (point-min) (point-max))))

(add-hook 'compilation-filter-hook 'colorize-compilation-buffer)

(provide 'my-compilation)
;;; my-compilation.el ends here
