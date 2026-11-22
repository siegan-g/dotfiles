;; -*- lexical-binding: t; -*-
;; ############################
;; Package Management 
;; ############################

;; bootstrap straight.el
(defvar bootstrap-version)
(let ((bootstrap-file
       (expand-file-name
        "straight/repos/straight.el/bootstrap.el"
        (or (bound-and-true-p straight-base-dir)
            user-emacs-directory)))
      (bootstrap-version 7))
  (unless (file-exists-p bootstrap-file)
    (with-current-buffer
        (url-retrieve-synchronously
         "https://raw.githubusercontent.com/radian-software/straight.el/develop/install.el"
         'silent 'inhibit-cookies)
      (goto-char (point-max))
      (eval-print-last-sexp)))
  (load bootstrap-file nil 'nomessage))
;; set use-package to invoke from straight.el
(setq straight-use-package-by-default t)
(straight-use-package  'use-package)


(load (expand-file-name "packages.el" user-emacs-directory))

(setq package-quickstart t)

;; ############################
;; Configuration 
;; ############################

(setq ring-bell-function 'ignore)

(global-display-line-numbers-mode 1)

(menu-bar-mode -1)
(tool-bar-mode -1)
(menu-bar-mode -1)
(scroll-bar-mode -1)

(which-key-mode 1)

(electric-pair-mode 1)
;; dired will auto-fill a target location based on open buffers
(setq dired-dwim-target t)

(setq browse-url-generic-program "explorer.exe")

(setq delete-by-moving-to-trash t)

(setq browse-url-browser-function 'browse-url-generic)

(setq confirm-kill-emacs #'yes-or-no-p)

;; auto refresh buffers

(global-auto-revert-mode 1)

(setq auto-revert-use-notify t)

(setq dired-auto-revert-buffer t)

(setq global-auto-revert-non-file-buffers t)

(setq auto-revert-interval 1)

(set-face-attribute 'default nil :family "RobotoMono Nerd Font Mono" :height 150)
