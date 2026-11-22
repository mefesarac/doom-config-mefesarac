;;; quiet-theme.el --- Neovim'in `quiet' renk temasinin Emacs karsiligi -*- lexical-binding: t; -*-

;; Kaynak: /usr/share/nvim/runtime/colors/quiet.vim (background=dark, GUI renkleri)
;; Neredeyse tamamen monokrom: kod #dadada, yorumlar #707070 kalin, renk sadece
;; arama/secim/diff/hata gibi yerlerde.

(deftheme quiet "Neovim quiet (dark) temasinin portu.")

(let ((bg      "#000000")
      (fg      "#dadada")
      (dim     "#707070")   ; Comment, NonText, EndOfBuffer
      (linenr  "#585858")   ; LineNr
      (curline "#303030")   ; CursorLine
      (colcol  "#1c1c1c")   ; ColorColumn
      (pmenu   "#a8a8a8")   ; Pmenu
      (orange  "#ffaf00")   ; Visual, IncSearch
      (blue    "#00afff")   ; Search
      (magenta "#ff5fff")   ; CurSearch
      (paren   "#ff00af")   ; MatchParen
      (red     "#ff005f")   ; Error
      (todo    "#00ffaf")   ; Todo
      (spell-r "#d7005f") (spell-b "#0087d7") (spell-c "#00afaf")
      (add     "#00af00") (chg "#87afd7") (del "#d75f5f") (dtext "#d787d7"))
  (custom-theme-set-faces
   'quiet
   ;; Temel
   `(default ((t (:foreground ,fg :background ,bg))))
   `(cursor ((t (:background ,fg))))
   `(fringe ((t (:background ,bg :foreground ,dim))))
   `(region ((t (:foreground ,bg :background ,orange))))
   `(secondary-selection ((t (:background ,curline))))
   `(highlight ((t (:background ,curline))))
   `(hl-line ((t (:background ,curline))))
   `(line-number ((t (:foreground ,linenr :background ,bg))))
   `(line-number-current-line ((t (:foreground ,fg :background ,curline))))
   `(fill-column-indicator ((t (:foreground ,colcol))))
   `(vertical-border ((t (:foreground ,dim))))
   `(window-divider ((t (:foreground ,dim))))
   `(window-divider-first-pixel ((t (:foreground ,dim))))
   `(window-divider-last-pixel ((t (:foreground ,dim))))
   `(minibuffer-prompt ((t (:foreground ,fg :weight bold))))
   `(shadow ((t (:foreground ,dim))))
   `(link ((t (:foreground ,fg :underline t))))
   `(link-visited ((t (:foreground ,dim :underline t))))
   `(error ((t (:foreground ,red :weight bold))))
   `(warning ((t (:foreground ,orange))))
   `(success ((t (:foreground "#00af5f"))))
   `(trailing-whitespace ((t (:background ,red))))
   `(escape-glyph ((t (:foreground ,dim :weight bold))))
   `(nobreak-space ((t (:foreground ,dim :underline t))))
   `(tooltip ((t (:foreground ,bg :background ,pmenu))))
   `(header-line ((t (:foreground ,fg :background ,curline))))

   ;; Arama / parantez
   `(isearch ((t (:foreground ,bg :background ,orange))))
   `(isearch-fail ((t (:foreground ,red :inverse-video t))))
   `(lazy-highlight ((t (:foreground ,bg :background ,blue))))
   `(match ((t (:foreground ,bg :background ,blue))))
   `(evil-ex-substitute-matches ((t (:foreground ,bg :background ,magenta))))
   `(evil-ex-substitute-replacement ((t (:foreground ,bg :background ,orange))))
   `(show-paren-match ((t (:foreground ,paren :weight bold))))
   `(show-paren-mismatch ((t (:foreground ,red :inverse-video t))))

   ;; Sozdizimi: hepsi duz metin, sadece yorumlar soluk + kalin
   `(font-lock-comment-face ((t (:foreground ,dim :weight bold))))
   `(font-lock-comment-delimiter-face ((t (:inherit font-lock-comment-face))))
   `(font-lock-doc-face ((t (:inherit font-lock-comment-face))))
   `(font-lock-doc-markup-face ((t (:inherit font-lock-comment-face))))
   `(font-lock-warning-face ((t (:foreground ,red :weight bold))))
   `(hl-todo ((t (:foreground ,todo :weight bold :inverse-video t))))

   ;; Mode-line / tab-bar (StatusLine, StatusLineNC, TabLine)
   `(mode-line ((t (:foreground ,bg :background ,fg :weight bold :box nil))))
   `(mode-line-active ((t (:inherit mode-line))))
   `(mode-line-inactive ((t (:foreground ,bg :background ,dim :box nil))))
   `(mode-line-emphasis ((t (:weight bold))))
   `(mode-line-buffer-id ((t (:weight bold))))
   `(doom-modeline-bar ((t (:background ,fg))))
   `(doom-modeline-bar-inactive ((t (:background ,dim))))
   `(tab-bar ((t (:foreground ,fg :background ,bg))))
   `(tab-bar-tab ((t (:foreground ,bg :background ,fg :weight bold))))
   `(tab-bar-tab-inactive ((t (:foreground ,bg :background ,dim))))

   ;; Tamamlama (Pmenu, PmenuSel)
   `(corfu-default ((t (:foreground ,bg :background ,pmenu))))
   `(corfu-current ((t (:foreground ,bg :background ,fg))))
   `(corfu-border ((t (:background ,dim))))
   `(corfu-bar ((t (:background ,fg))))
   `(vertico-current ((t (:background ,curline :extend t))))
   `(completions-common-part ((t (:foreground ,blue))))
   `(orderless-match-face-0 ((t (:foreground ,blue :weight bold))))
   `(orderless-match-face-1 ((t (:foreground ,orange :weight bold))))
   `(orderless-match-face-2 ((t (:foreground ,magenta :weight bold))))
   `(orderless-match-face-3 ((t (:foreground ,spell-c :weight bold))))

   ;; Diff / vc-gutter
   `(diff-added ((t (:foreground ,add))))
   `(diff-changed ((t (:foreground ,chg))))
   `(diff-removed ((t (:foreground ,del))))
   `(diff-refine-added ((t (:foreground ,bg :background ,add))))
   `(diff-refine-changed ((t (:foreground ,bg :background ,dtext))))
   `(diff-refine-removed ((t (:foreground ,bg :background ,del))))
   `(diff-hl-insert ((t (:foreground ,add :background ,add))))
   `(diff-hl-change ((t (:foreground ,chg :background ,chg))))
   `(diff-hl-delete ((t (:foreground ,del :background ,del))))
   `(magit-diff-added ((t (:foreground ,add))))
   `(magit-diff-added-highlight ((t (:foreground ,add :background ,curline))))
   `(magit-diff-removed ((t (:foreground ,del))))
   `(magit-diff-removed-highlight ((t (:foreground ,del :background ,curline))))
   `(magit-section-highlight ((t (:background ,curline))))

   ;; Lint alti cizgileri (SpellBad/SpellCap/SpellRare renkleri)
   `(flycheck-error ((t (:underline (:style wave :color ,spell-r)))))
   `(flycheck-warning ((t (:underline (:style wave :color ,orange)))))
   `(flycheck-info ((t (:underline (:style wave :color ,spell-c)))))
   `(flymake-error ((t (:underline (:style wave :color ,spell-r)))))
   `(flymake-warning ((t (:underline (:style wave :color ,orange)))))
   `(flymake-note ((t (:underline (:style wave :color ,spell-c)))))
   `(spell-fu-incorrect-face ((t (:underline (:style wave :color ,spell-r)))))

   ;; Diger
   `(vi-tilde-fringe-face ((t (:foreground ,dim))))
   `(whitespace-space ((t (:foreground ,linenr))))
   `(whitespace-tab ((t (:foreground ,linenr))))
   `(whitespace-newline ((t (:foreground ,linenr))))
   `(dired-directory ((t (:foreground ,fg :weight bold))))
   `(org-block ((t (:background ,colcol :extend t))))
   `(org-level-1 ((t (:foreground ,fg :weight bold))))
   `(org-level-2 ((t (:foreground ,fg :weight bold))))
   `(org-level-3 ((t (:foreground ,fg :weight bold))))
   `(org-level-4 ((t (:foreground ,fg :weight bold))))
   `(org-todo ((t (:foreground ,todo :weight bold))))
   `(org-done ((t (:foreground ,dim :weight bold)))))

  (apply #'custom-theme-set-faces 'quiet
   (mapcar (lambda (f) `(,f ((t (:foreground ,fg :weight normal :slant normal)))))
             '(font-lock-keyword-face font-lock-builtin-face font-lock-constant-face
               font-lock-function-name-face font-lock-function-call-face
               font-lock-variable-name-face font-lock-variable-use-face
               font-lock-type-face font-lock-string-face font-lock-preprocessor-face
               font-lock-number-face font-lock-operator-face font-lock-property-name-face
               font-lock-property-use-face font-lock-bracket-face font-lock-delimiter-face
               font-lock-punctuation-face font-lock-escape-face font-lock-regexp-face
               font-lock-negation-char-face font-lock-misc-punctuation-face
               highlight-numbers-number highlight-quoted-symbol highlight-quoted-quote
               rainbow-delimiters-depth-1-face rainbow-delimiters-depth-2-face
               rainbow-delimiters-depth-3-face rainbow-delimiters-depth-4-face
               rainbow-delimiters-depth-5-face rainbow-delimiters-depth-6-face
               rainbow-delimiters-depth-7-face rainbow-delimiters-depth-8-face
               rainbow-delimiters-depth-9-face)))

  (custom-theme-set-variables
   'quiet
   `(ansi-color-names-vector
     ["#000000" "#d7005f" "#00af5f" "#d78700" "#0087d7" "#d787d7" "#00afaf" "#dadada"])))

(provide-theme 'quiet)
;;; quiet-theme.el ends here
