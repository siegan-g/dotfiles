;;; matugen-theme.el -*- lexical-binding: t; -*-

;;;--- Theme using Matugen CSS variables

;; Copyright (C) 2025

;; Author: Generated (Improved)
;; Version: 1.1
;; Package-Requires: ((emacs "24.1"))
;; Keywords: faces

;;; Commentary:

;; A theme using Matugen CSS variables with quality of life improvements:
;; - Better source block distinction
;; - Improved text visibility when selected
;; - Refined org-mode styling with hidden asterisks
;; - Enhanced contrast and readability
;; - Seamless integration of source blocks with consistent styling

;;; Code:

;;; matugen-theme.el --- Theme generated from Matugen colors.css -*- lexical-binding: t; -*-
;;; matugen-theme.el --- Theme generated from Matugen colors.css -*- lexical-binding: t; -*-


(require 'cl-lib)

(deftheme matugen "Theme using Matugen CSS variables with quality of life improvements.")

;;; Reading colors.css

(defvar matugen-css-file (expand-file-name "colors.css" doom-user-dir)
  "Path to the Matugen-generated colors.css.")

(defun matugen--read-css-colors ()
  "Parse every @define-color in `matugen-css-file' into an alist."
  (let (colors)
    (with-temp-buffer
      (insert-file-contents matugen-css-file)
      (goto-char (point-min))
      (while (re-search-forward
              "@define-color\\s-+\\([a-zA-Z0-9_-]+\\)\\s-+\\(#[0-9a-fA-F]\\{6\\}\\)\\s-*;"
              nil t)
        (push (cons (match-string 1) (match-string 2)) colors)))
    colors))

(defvar matugen--colors nil
  "Alist of (NAME . HEX) parsed from colors.css when the theme was loaded.")

(defun matugen-get-color-from-css (var-name &optional fallback)
  "Return the color for VAR-NAME from colors.css.
If it is missing, return FALLBACK (or \"#000000\") and log a message."
  (or (cdr (assoc var-name matugen--colors))
      (progn (message "matugen: could not find color variable: %s" var-name)
             (or fallback "#000000"))))

;;; Color helpers

(defun matugen--rgb (hex)
  "Return HEX as a list of three integers 0-255."
  (list (string-to-number (substring hex 1 3) 16)
        (string-to-number (substring hex 3 5) 16)
        (string-to-number (substring hex 5 7) 16)))

(defun matugen-adjust-color (hex-color factor)
  "Adjust HEX-COLOR brightness by FACTOR (0-2).
Values < 1 darken, values > 1 lighten."
  (apply #'format "#%02x%02x%02x"
         (mapcar (lambda (c) (max 0 (min 255 (round (* c factor)))))
                 (matugen--rgb hex-color))))

(defun matugen-blend (fg bg alpha)
  "Mix FG over BG with opacity ALPHA (0-1). Useful for tinted backgrounds."
  (apply #'format "#%02x%02x%02x"
         (cl-mapcar (lambda (f b) (round (+ (* alpha f) (* (- 1 alpha) b))))
                    (matugen--rgb fg) (matugen--rgb bg))))

(defun matugen-light-p (hex)
  "Non-nil if HEX is a light color (relative luminance above 0.5)."
  (pcase-let ((`(,r ,g ,b) (matugen--rgb hex)))
    (> (/ (+ (* 0.2126 r) (* 0.7152 g) (* 0.0722 b)) 255.0) 0.5)))

(setq matugen--colors (matugen--read-css-colors))

;;; Faces

(let* ((bg (matugen-get-color-from-css "background"))
       (err (matugen-get-color-from-css "error"))
       (err-container (matugen-get-color-from-css "error_container"))
       (on-background (matugen-get-color-from-css "on_background"))
       (on-err-container (matugen-get-color-from-css "on_error_container"))
       (on-primary-container (matugen-get-color-from-css "on_primary_container"))
       (on-secondary-container (matugen-get-color-from-css "on_secondary_container"))
       (on-surface (matugen-get-color-from-css "on_surface"))
       (on-surface-variant (matugen-get-color-from-css "on_surface_variant"))
       (on-tertiary-container (matugen-get-color-from-css "on_tertiary_container"))
       (outline-color (matugen-get-color-from-css "outline"))
       (outline-variant (matugen-get-color-from-css "outline_variant"))
       (primary (matugen-get-color-from-css "primary"))
       (primary-container (matugen-get-color-from-css "primary_container"))
       (primary-fixed (matugen-get-color-from-css "primary_fixed"))
       (primary-fixed-dim (matugen-get-color-from-css "primary_fixed_dim"))
       (secondary (matugen-get-color-from-css "secondary"))
       (secondary-container (matugen-get-color-from-css "secondary_container"))
       (secondary-fixed (matugen-get-color-from-css "secondary_fixed"))
       (tertiary (matugen-get-color-from-css "tertiary"))
       (tertiary-container (matugen-get-color-from-css "tertiary_container"))
       (surface (matugen-get-color-from-css "surface"))
       (surface-container (matugen-get-color-from-css "surface_container"))
       (surface-container-high (matugen-get-color-from-css "surface_container_high"))
       (surface-container-highest (matugen-get-color-from-css "surface_container_highest"))
       (surface-container-low (matugen-get-color-from-css "surface_container_low"))
       (surface-container-lowest (matugen-get-color-from-css "surface_container_lowest"))
       (surface-variant (matugen-get-color-from-css "surface_variant"))

       ;; Named accent colors. matugen emits light_* (darker, for light
       ;; backgrounds) and dark_* (brighter, for dark backgrounds); pick the
       ;; set that contrasts with the current background. The *_value
       ;; entries keep the real hue, while the plain light_blue etc. are
       ;; harmonised into the scheme (monochrome for a greyscale wallpaper).
       (variant (if (matugen-light-p bg) "light" "dark"))
       (accent (lambda (name fallback)
                 (matugen-get-color-from-css
                  (format "%s_%s_value" variant name) fallback)))
       (red     (funcall accent "red" err))
       (orange  (funcall accent "orange" err))
       (yellow  (funcall accent "yellow" secondary))
       (green   (funcall accent "green" tertiary))
       (cyan    (funcall accent "cyan" tertiary))
       (blue    (funcall accent "blue" primary))
       (magenta (funcall accent "magenta" secondary))

       ;; Tinted backgrounds for diffs and highlights
       (red-bg    (matugen-blend red bg 0.18))
       (green-bg  (matugen-blend green bg 0.18))
       (yellow-bg (matugen-blend yellow bg 0.18))
       (blue-bg   (matugen-blend blue bg 0.18))
       (red-bg-hl   (matugen-blend red bg 0.30))
       (green-bg-hl (matugen-blend green bg 0.30)))

  (custom-theme-set-faces
   'matugen
   ;; Basic faces
   `(default ((t (:background ,bg :foreground ,on-background))))
   `(cursor ((t (:background ,primary))))
   `(highlight ((t (:background ,primary-container :foreground ,on-primary-container))))
   `(hl-line ((t (:background ,surface-container-low :extend t))))
   `(region ((t (:background ,primary-container :foreground ,on-primary-container :extend t))))
   `(secondary-selection ((t (:background ,secondary-container :foreground ,on-secondary-container :extend t))))
   `(isearch ((t (:background ,yellow :foreground ,bg :weight bold))))
   `(isearch-fail ((t (:background ,err-container :foreground ,on-err-container))))
   `(lazy-highlight ((t (:background ,yellow-bg :foreground ,on-surface))))
   `(vertical-border ((t (:foreground ,surface-variant))))
   `(border ((t (:background ,surface-variant :foreground ,surface-variant))))
   `(fringe ((t (:background ,surface :foreground ,outline-variant))))
   `(shadow ((t (:foreground ,outline-variant))))
   `(link ((t (:foreground ,blue :underline t))))
   `(link-visited ((t (:foreground ,magenta :underline t))))
   `(success ((t (:foreground ,green))))
   `(warning ((t (:foreground ,yellow))))
   `(error ((t (:foreground ,err))))
   `(match ((t (:background ,blue-bg :foreground ,on-surface))))
   `(trailing-whitespace ((t (:background ,red-bg))))

   ;; Font-lock
   `(font-lock-builtin-face ((t (:foreground ,cyan))))
   `(font-lock-comment-face ((t (:foreground ,outline-color :slant italic))))
   `(font-lock-comment-delimiter-face ((t (:foreground ,outline-variant))))
   `(font-lock-constant-face ((t (:foreground ,orange :weight bold))))
   `(font-lock-doc-face ((t (:foreground ,on-surface-variant :slant italic))))
   `(font-lock-function-name-face ((t (:foreground ,blue :weight bold))))
   `(font-lock-function-call-face ((t (:foreground ,blue))))
   `(font-lock-keyword-face ((t (:foreground ,magenta :weight bold))))
   `(font-lock-string-face ((t (:foreground ,green))))
   `(font-lock-type-face ((t (:foreground ,yellow))))
   `(font-lock-variable-name-face ((t (:foreground ,on-surface))))
   `(font-lock-number-face ((t (:foreground ,orange))))
   `(font-lock-warning-face ((t (:foreground ,err :weight bold))))
   `(font-lock-preprocessor-face ((t (:foreground ,red))))
   `(font-lock-negation-char-face ((t (:foreground ,red))))
   `(font-lock-regexp-grouping-backslash ((t (:foreground ,cyan))))
   `(font-lock-regexp-grouping-construct ((t (:foreground ,magenta))))

   ;; Show paren
   `(show-paren-match ((t (:background ,primary-container :foreground ,on-primary-container :weight bold))))
   `(show-paren-mismatch ((t (:background ,err-container :foreground ,on-err-container :weight bold))))

   ;; Mode line
   `(mode-line ((t (:background ,surface-container :foreground ,on-surface :box nil))))
   `(mode-line-inactive ((t (:background ,surface :foreground ,on-surface-variant :box nil))))
   `(mode-line-buffer-id ((t (:foreground ,primary :weight bold))))
   `(mode-line-emphasis ((t (:foreground ,primary :weight bold))))
   `(mode-line-highlight ((t (:foreground ,primary :box nil))))

   ;; Org source blocks
   `(org-block ((t (:background ,surface-container-low :extend t :inherit fixed-pitch))))
   `(org-block-begin-line ((t (:background ,surface-container-low :foreground ,primary-fixed-dim :extend t :slant italic :inherit fixed-pitch))))
   `(org-block-end-line ((t (:background ,surface-container-low :foreground ,primary-fixed-dim :extend t :slant italic :inherit fixed-pitch))))
   `(org-code ((t (:background ,surface-container-low :foreground ,orange :inherit fixed-pitch))))
   `(org-verbatim ((t (:background ,surface-container-low :foreground ,green :inherit fixed-pitch))))
   `(org-meta-line ((t (:foreground ,outline-color :slant italic))))

   ;; Org headings and misc
   `(org-level-1 ((t (:foreground ,blue :weight bold :height 1.2))))
   `(org-level-2 ((t (:foreground ,magenta :weight bold :height 1.1))))
   `(org-level-3 ((t (:foreground ,cyan :weight bold))))
   `(org-level-4 ((t (:foreground ,green :weight bold))))
   `(org-level-5 ((t (:foreground ,yellow :weight bold))))
   `(org-level-6 ((t (:foreground ,orange :weight bold))))
   `(org-level-7 ((t (:foreground ,red :weight bold))))
   `(org-level-8 ((t (:foreground ,primary-fixed :weight bold))))
   `(org-document-title ((t (:foreground ,primary :weight bold :height 1.3))))
   `(org-document-info ((t (:foreground ,on-surface-variant))))
   `(org-todo ((t (:foreground ,red :weight bold))))
   `(org-done ((t (:foreground ,green :weight bold))))
   `(org-headline-done ((t (:foreground ,on-surface-variant))))
   `(org-hide ((t (:foreground ,bg))))
   `(org-ellipsis ((t (:foreground ,outline-color :underline nil))))
   `(org-table ((t (:foreground ,cyan :inherit fixed-pitch))))
   `(org-formula ((t (:foreground ,orange :inherit fixed-pitch))))
   `(org-checkbox ((t (:foreground ,blue :weight bold :inherit fixed-pitch))))
   `(org-date ((t (:foreground ,cyan :underline t))))
   `(org-scheduled ((t (:foreground ,green))))
   `(org-scheduled-today ((t (:foreground ,blue :weight bold))))
   `(org-upcoming-deadline ((t (:foreground ,orange))))
   `(org-warning ((t (:foreground ,red :weight bold))))
   `(org-special-keyword ((t (:foreground ,on-surface-variant :slant italic))))
   `(org-tag ((t (:foreground ,outline-color :weight normal))))

   ;; Diff
   `(diff-added ((t (:background ,green-bg :foreground ,green :extend t))))
   `(diff-removed ((t (:background ,red-bg :foreground ,red :extend t))))
   `(diff-changed ((t (:background ,yellow-bg :foreground ,yellow :extend t))))
   `(diff-refine-added ((t (:background ,green-bg-hl :weight bold))))
   `(diff-refine-removed ((t (:background ,red-bg-hl :weight bold))))
   `(diff-header ((t (:background ,surface-container :foreground ,on-surface))))
   `(diff-file-header ((t (:background ,surface-container-high :foreground ,blue :weight bold))))
   `(diff-hl-insert ((t (:background ,green :foreground ,green))))
   `(diff-hl-delete ((t (:background ,red :foreground ,red))))
   `(diff-hl-change ((t (:background ,yellow :foreground ,yellow))))

   ;; Magit
   `(magit-section-highlight ((t (:background ,surface-container-low))))
   `(magit-section-heading ((t (:foreground ,blue :weight bold))))
   `(magit-diff-hunk-heading ((t (:background ,surface-container :foreground ,on-surface-variant))))
   `(magit-diff-hunk-heading-highlight ((t (:background ,surface-container-high :foreground ,on-surface))))
   `(magit-diff-context ((t (:foreground ,on-surface-variant))))
   `(magit-diff-context-highlight ((t (:background ,surface-container-low :foreground ,on-surface))))
   `(magit-diff-added ((t (:background ,green-bg :foreground ,green))))
   `(magit-diff-added-highlight ((t (:background ,green-bg-hl :foreground ,green :weight bold))))
   `(magit-diff-removed ((t (:background ,red-bg :foreground ,red))))
   `(magit-diff-removed-highlight ((t (:background ,red-bg-hl :foreground ,red :weight bold))))
   `(magit-hash ((t (:foreground ,outline-color))))
   `(magit-branch-local ((t (:foreground ,cyan :weight bold))))
   `(magit-branch-remote ((t (:foreground ,green :weight bold))))
   `(magit-branch-current ((t (:foreground ,blue :weight bold :box (:line-width -1)))))
   `(magit-tag ((t (:foreground ,yellow))))

   ;; Company
   `(company-tooltip ((t (:background ,surface-container :foreground ,on-surface))))
   `(company-tooltip-selection ((t (:background ,primary-container :foreground ,on-primary-container))))
   `(company-tooltip-common ((t (:foreground ,blue :weight bold))))
   `(company-tooltip-common-selection ((t (:foreground ,on-primary-container :weight bold))))
   `(company-tooltip-annotation ((t (:foreground ,magenta))))
   `(company-scrollbar-fg ((t (:background ,primary))))
   `(company-scrollbar-bg ((t (:background ,surface-variant))))
   `(company-preview ((t (:foreground ,on-surface-variant :slant italic))))
   `(company-preview-common ((t (:foreground ,blue :slant italic))))

   ;; Corfu / Vertico / Orderless / Marginalia
   `(corfu-default ((t (:background ,surface-container :foreground ,on-surface))))
   `(corfu-current ((t (:background ,primary-container :foreground ,on-primary-container))))
   `(corfu-border ((t (:background ,outline-variant))))
   `(vertico-current ((t (:background ,surface-container-highest :extend t))))
   `(orderless-match-face-0 ((t (:foreground ,blue :weight bold))))
   `(orderless-match-face-1 ((t (:foreground ,magenta :weight bold))))
   `(orderless-match-face-2 ((t (:foreground ,green :weight bold))))
   `(orderless-match-face-3 ((t (:foreground ,orange :weight bold))))
   `(completions-common-part ((t (:foreground ,blue :weight bold))))
   `(marginalia-documentation ((t (:foreground ,on-surface-variant :slant italic))))

   ;; Ido
   `(ido-first-match ((t (:foreground ,blue :weight bold))))
   `(ido-only-match ((t (:foreground ,green :weight bold))))
   `(ido-subdir ((t (:foreground ,cyan))))
   `(ido-indicator ((t (:foreground ,err))))
   `(ido-virtual ((t (:foreground ,outline-color))))

   ;; Helm
   `(helm-selection ((t (:background ,primary-container :foreground ,on-primary-container))))
   `(helm-match ((t (:foreground ,blue :weight bold))))
   `(helm-source-header ((t (:background ,surface-container-high :foreground ,primary :weight bold :height 1.1))))
   `(helm-candidate-number ((t (:foreground ,orange :weight bold))))
   `(helm-ff-directory ((t (:foreground ,blue :weight bold))))
   `(helm-ff-file ((t (:foreground ,on-surface))))
   `(helm-ff-executable ((t (:foreground ,green))))

   ;; Which-key
   `(which-key-key-face ((t (:foreground ,blue :weight bold))))
   `(which-key-separator-face ((t (:foreground ,outline-variant))))
   `(which-key-command-description-face ((t (:foreground ,on-surface))))
   `(which-key-group-description-face ((t (:foreground ,magenta))))
   `(which-key-special-key-face ((t (:foreground ,orange :weight bold))))

   ;; Line numbers
   `(line-number ((t (:foreground ,outline-variant :inherit fixed-pitch))))
   `(line-number-current-line ((t (:foreground ,primary :weight bold :inherit fixed-pitch))))

   ;; Smartparens
   `(sp-show-pair-match-face ((t (:background ,primary-container :foreground ,on-primary-container))))
   `(sp-show-pair-mismatch-face ((t (:background ,err-container :foreground ,on-err-container))))

   ;; Rainbow delimiters
   `(rainbow-delimiters-depth-1-face ((t (:foreground ,blue))))
   `(rainbow-delimiters-depth-2-face ((t (:foreground ,magenta))))
   `(rainbow-delimiters-depth-3-face ((t (:foreground ,green))))
   `(rainbow-delimiters-depth-4-face ((t (:foreground ,orange))))
   `(rainbow-delimiters-depth-5-face ((t (:foreground ,cyan))))
   `(rainbow-delimiters-depth-6-face ((t (:foreground ,yellow))))
   `(rainbow-delimiters-depth-7-face ((t (:foreground ,red))))
   `(rainbow-delimiters-depth-8-face ((t (:foreground ,primary-fixed))))
   `(rainbow-delimiters-depth-9-face ((t (:foreground ,secondary-fixed))))
   `(rainbow-delimiters-mismatched-face ((t (:foreground ,err :weight bold))))
   `(rainbow-delimiters-unmatched-face ((t (:foreground ,err :weight bold))))

   ;; Dired
   `(dired-directory ((t (:foreground ,blue :weight bold))))
   `(dired-ignored ((t (:foreground ,outline-variant))))
   `(dired-flagged ((t (:foreground ,red))))
   `(dired-marked ((t (:foreground ,orange :weight bold))))
   `(dired-symlink ((t (:foreground ,cyan :slant italic))))
   `(dired-header ((t (:foreground ,primary :weight bold :height 1.1))))

   ;; Diredfl (Doom's colourful dired; defaults are hard-coded colours)
   `(diredfl-dir-heading ((t (:foreground ,primary :weight bold :height 1.1))))
   `(diredfl-dir-name ((t (:foreground ,blue :weight bold))))
   `(diredfl-file-name ((t (:foreground ,on-surface))))
   `(diredfl-file-suffix ((t (:foreground ,on-surface-variant))))
   `(diredfl-symlink ((t (:foreground ,cyan :slant italic))))
   `(diredfl-number ((t (:foreground ,orange))))
   `(diredfl-date-time ((t (:foreground ,on-surface-variant))))
   `(diredfl-dir-priv ((t (:foreground ,blue :weight bold))))
   `(diredfl-read-priv ((t (:foreground ,yellow))))
   `(diredfl-write-priv ((t (:foreground ,red))))
   `(diredfl-exec-priv ((t (:foreground ,green))))
   `(diredfl-link-priv ((t (:foreground ,cyan))))
   `(diredfl-rare-priv ((t (:foreground ,magenta :weight bold))))
   `(diredfl-other-priv ((t (:foreground ,magenta))))
   `(diredfl-no-priv ((t (:foreground ,outline-variant))))
   `(diredfl-executable-tag ((t (:foreground ,green))))
   `(diredfl-flag-mark ((t (:foreground ,orange :weight bold))))
   `(diredfl-flag-mark-line ((t (:background ,yellow-bg :extend t))))
   `(diredfl-deletion ((t (:foreground ,red :weight bold))))
   `(diredfl-deletion-file-name ((t (:foreground ,red :background ,red-bg))))
   `(diredfl-compressed-file-name ((t (:foreground ,magenta))))
   `(diredfl-compressed-file-suffix ((t (:foreground ,magenta))))
   `(diredfl-ignored-file-name ((t (:foreground ,outline-variant))))
   `(diredfl-autofile-name ((t (:background ,surface-container))))
   `(diredfl-tagged-autofile-name ((t (:background ,surface-container-high))))

   ;; Terminal / ANSI colors
   `(term-color-black ((t (:foreground ,surface-container-highest :background ,surface-container-highest))))
   `(term-color-red ((t (:foreground ,red :background ,red))))
   `(term-color-green ((t (:foreground ,green :background ,green))))
   `(term-color-yellow ((t (:foreground ,yellow :background ,yellow))))
   `(term-color-blue ((t (:foreground ,blue :background ,blue))))
   `(term-color-magenta ((t (:foreground ,magenta :background ,magenta))))
   `(term-color-cyan ((t (:foreground ,cyan :background ,cyan))))
   `(term-color-white ((t (:foreground ,on-surface :background ,on-surface))))
   `(ansi-color-black ((t (:foreground ,surface-container-highest :background ,surface-container-highest))))
   `(ansi-color-red ((t (:foreground ,red :background ,red))))
   `(ansi-color-green ((t (:foreground ,green :background ,green))))
   `(ansi-color-yellow ((t (:foreground ,yellow :background ,yellow))))
   `(ansi-color-blue ((t (:foreground ,blue :background ,blue))))
   `(ansi-color-magenta ((t (:foreground ,magenta :background ,magenta))))
   `(ansi-color-cyan ((t (:foreground ,cyan :background ,cyan))))
   `(ansi-color-white ((t (:foreground ,on-surface :background ,on-surface))))

   ;; Eshell
   `(eshell-prompt ((t (:foreground ,blue :weight bold))))
   `(eshell-ls-directory ((t (:foreground ,blue :weight bold))))
   `(eshell-ls-symlink ((t (:foreground ,cyan :slant italic))))
   `(eshell-ls-executable ((t (:foreground ,green))))
   `(eshell-ls-archive ((t (:foreground ,magenta))))
   `(eshell-ls-backup ((t (:foreground ,outline-variant))))
   `(eshell-ls-clutter ((t (:foreground ,red))))
   `(eshell-ls-missing ((t (:foreground ,red))))
   `(eshell-ls-product ((t (:foreground ,on-surface-variant))))
   `(eshell-ls-readonly ((t (:foreground ,on-surface-variant))))
   `(eshell-ls-special ((t (:foreground ,yellow))))
   `(eshell-ls-unreadable ((t (:foreground ,outline-variant))))

   ;; Markdown
   `(markdown-header-face ((t (:foreground ,blue :weight bold))))
   `(markdown-header-face-1 ((t (:foreground ,blue :weight bold :height 1.2))))
   `(markdown-header-face-2 ((t (:foreground ,magenta :weight bold :height 1.1))))
   `(markdown-header-face-3 ((t (:foreground ,cyan :weight bold))))
   `(markdown-header-face-4 ((t (:foreground ,green :weight bold))))
   `(markdown-inline-code-face ((t (:foreground ,orange :background ,surface-container-low :inherit fixed-pitch))))
   `(markdown-code-face ((t (:background ,surface-container-low :extend t :inherit fixed-pitch))))
   `(markdown-pre-face ((t (:background ,surface-container-low :inherit fixed-pitch))))
   `(markdown-table-face ((t (:foreground ,cyan :inherit fixed-pitch))))
   `(markdown-link-face ((t (:foreground ,blue))))
   `(markdown-url-face ((t (:foreground ,outline-color :underline t))))

   ;; Web mode
   `(web-mode-html-tag-face ((t (:foreground ,blue))))
   `(web-mode-html-tag-bracket-face ((t (:foreground ,on-surface-variant))))
   `(web-mode-html-attr-name-face ((t (:foreground ,yellow))))
   `(web-mode-html-attr-value-face ((t (:foreground ,green))))
   `(web-mode-css-selector-face ((t (:foreground ,blue))))
   `(web-mode-css-property-name-face ((t (:foreground ,magenta))))
   `(web-mode-css-string-face ((t (:foreground ,green))))

   ;; Shell script (defaults are hard-coded "magenta" / "tan1")
   `(sh-quoted-exec ((t (:foreground ,cyan))))
   `(sh-heredoc ((t (:foreground ,green))))
   `(sh-escaped-newline ((t (:foreground ,outline-color))))

   ;; Flycheck / Flymake
   `(flycheck-error ((t (:underline (:style wave :color ,red)))))
   `(flycheck-warning ((t (:underline (:style wave :color ,yellow)))))
   `(flycheck-info ((t (:underline (:style wave :color ,cyan)))))
   `(flycheck-fringe-error ((t (:foreground ,red))))
   `(flycheck-fringe-warning ((t (:foreground ,yellow))))
   `(flycheck-fringe-info ((t (:foreground ,cyan))))
   `(flymake-error ((t (:underline (:style wave :color ,red)))))
   `(flymake-warning ((t (:underline (:style wave :color ,yellow)))))
   `(flymake-note ((t (:underline (:style wave :color ,cyan)))))

   ;; Minibuffer
   `(minibuffer-prompt ((t (:foreground ,primary :weight bold))))

   ;; LSP highlights
   `(lsp-face-highlight-textual ((t (:background ,blue-bg :weight bold))))
   `(lsp-face-highlight-read ((t (:background ,green-bg :weight bold))))
   `(lsp-face-highlight-write ((t (:background ,yellow-bg :weight bold))))

   ;; Info and help
   `(info-title-1 ((t (:foreground ,blue :weight bold :height 1.3))))
   `(info-title-2 ((t (:foreground ,magenta :weight bold :height 1.2))))
   `(info-title-3 ((t (:foreground ,cyan :weight bold :height 1.1))))
   `(info-title-4 ((t (:foreground ,green :weight bold))))
   `(Info-quoted ((t (:foreground ,orange))))
   `(info-menu-header ((t (:foreground ,primary :weight bold))))
   `(info-menu-star ((t (:foreground ,red))))
   `(info-node ((t (:foreground ,blue :weight bold))))

   ;; Fixed-pitch faces
   `(fixed-pitch ((t (:family "monospace"))))
   `(fixed-pitch-serif ((t (:family "monospace serif"))))

   ;; Variable-pitch face
   `(variable-pitch ((t (:family "sans serif"))))))

;; Hide leading stars in org
(with-eval-after-load 'org
  (setq org-hide-leading-stars t)
  (setq org-startup-indented t))

;;;###autoload
(when load-file-name
  (add-to-list 'custom-theme-load-path
               (file-name-as-directory (file-name-directory load-file-name))))

(provide-theme 'matugen)
;;; matugen-theme.el ends here
