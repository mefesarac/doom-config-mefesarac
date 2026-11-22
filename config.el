;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;  :weight 'semi-light
;; (setq doom-font (font-spec :family "Comic Mono" :size 15))
(setq doom-font (font-spec :family "JetBrains Mono" :size 15))
;; (setq doom-font (font-spec :family "GohuFont 14 Nerd Font Mono" :size 14))
;; (setq doom-font (font-spec :family "Px437 IBM VGA 8x16" :size 12))
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'gruber-darker)
;; (setq doom-theme 'quiet)

;; (setq doom-theme 'doom-one)

;; Specify both a dark and light theme, like so and Doom will choose which one
;; to load based on your system light/dark setting:
;;
;;   (setq doom-theme '(doom-one   . doom-one-light))   ; (DARK . LIGHT)
;;
;; If you want more pro-active theme switching based on OS light/dark mode, look
;; up the `auto-dark' package.

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
;; Normal hali icin de "relative"
(setq display-line-numbers-type 'relative)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")


;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `with-eval-after-load' block, otherwise Doom's defaults may override your
;; settings. E.g.
;;
;;   (with-eval-after-load 'PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look them up).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.


;; cursors
;;(after! evil
;;  (setq         evil-normal-state-cursor        '(box "#89b4fa")
;;                evil-insert-state-cursor        '(box "#89b4fa")
;;                evil-visual-state-cursor        '(hollow "#f9e2af")
;;                evil-replace-state-cursor       '(hollow "#f9e2af")
;;                evil-operator-state-cursor      '((hbar . 6) "#cba6f7")))

;; Normal modda imlec sabit (blink yok), insert modda block + blink (bar yok).
(setq blink-cursor-blinks 0)            ; 0 = sinirsiz blink (varsayilan 10'da durur)
(blink-cursor-mode -1)
(after! evil
  (setq evil-normal-state-cursor 'box
        evil-insert-state-cursor 'box)
  (add-hook 'evil-insert-state-entry-hook (lambda () (blink-cursor-mode 1)))
  (add-hook 'evil-insert-state-exit-hook  (lambda () (blink-cursor-mode -1))))

;; `_' kelimenin parcasi sayilsin: viw, ciw, w, b, * vs. snake_case'i tek kelime gorsun.
(add-hook 'after-change-major-mode-hook
          (defun +underscore-as-word-char-h ()
            (modify-syntax-entry ?_ "w")))

;; Alt + l/h ile aktif pencereyi genislet/daralt (nvim'deki :vertical resize +2/-2)
(map! :n "M-l" (cmd! (enlarge-window-horizontally 2))
      :n "M-h" (cmd! (shrink-window-horizontally 2)))

;; C-= / C-- (text-scale) her basista %20 yerine %5 buyutsun/kucultsun
(setq text-scale-mode-step 1.20)

;; Tab mesafesi 4 bosluk; girintiler de bosluklarla yapilsin
(setq-default tab-width 4
              indent-tabs-mode nil
              standard-indent 4)
(after! evil
  (setq evil-shift-width 4))
;; Kendi girinti degiskeni olan modlar tab-width'e bakmaz; onlari da 4'e cek
(setq-default c-basic-offset 4
              sh-basic-offset 4
              python-indent-offset 4
              js-indent-level 4
              css-indent-offset 4
              lua-indent-level 4)

;; cc-mode (C/C++/CUDA) TAB icin tab-always-indent yerine kendi degiskenine
;; bakar; varsayilan t "her zaman sadece hizala" demek, yorumda imlec ilerlemez.
;; nil = Doom geneliyle ayni: girintideyken hizala, baska yerde bosluk ekle.
(setq c-tab-always-indent nil)

;; Dikey girinti cizgileri (:ui indent-guides -> indent-bars)
;; Her 4 boslukluk seviyede ince bir dikey cizgi; imlecin bulundugu seviye vurgulu.
(after! indent-bars
  (setq indent-bars-width-frac 0.1
        indent-bars-pad-frac 0.1
        indent-bars-color '(shadow :face-bg nil :blend 0.5)
        indent-bars-pattern "."            ; kesintisiz cizgi
        indent-bars-highlight-current-depth '(:blend 0.9)
        indent-bars-display-on-blank-lines t
        indent-bars-starting-column 0))

;; ---------------------------------------------------------------------------
;; CUDA (.cu / .cuh): C++ gibi davran (c++-mode), ama kontrolu clang -x cuda yapsin
;; ---------------------------------------------------------------------------
(add-to-list 'auto-mode-alist '("\\.cuh?\\'" . c++-mode))

(defun +cuda-buffer-p ()
  (and buffer-file-name
       (string-match-p "\\.cuh?\\'" buffer-file-name)))

;; CUDA anahtar kelimeleri / yerlesik degiskenler icin ek vurgulama
(defun +cuda-font-lock-h ()
  (when (+cuda-buffer-p)
    (font-lock-add-keywords
     nil
     '(("\\_<__\\(?:global\\|device\\|host\\|shared\\|constant\\|managed\\|restrict\\|forceinline\\|noinline\\|launch_bounds\\|grid_constant\\)__\\_>"
        . font-lock-keyword-face)
       ("\\_<\\(?:threadIdx\\|blockIdx\\|blockDim\\|gridDim\\|warpSize\\)\\_>"
        . font-lock-builtin-face)
       ("\\_<__\\(?:syncthreads\\|syncwarp\\|threadfence\\|shfl_\\w+\\)\\_>"
        . font-lock-builtin-face)
       ("<<<\\|>>>" . font-lock-preprocessor-face)))))
(add-hook 'c++-mode-hook #'+cuda-font-lock-h)

;; .cu <-> .cuh/.h arasinda gecis (ff-find-other-file / SPC p a benzeri)
(after! find-file
  (add-to-list 'cc-other-file-alist '("\\.cu\\'" (".cuh" ".h" ".hpp")))
  (add-to-list 'cc-other-file-alist '("\\.cuh\\'" (".cu"))))

;; flycheck: standart c/c++-clang checker'i "-x c++" dayattigi icin CUDA
;; sozdizimini (<<<>>>, __global__) hata sayar; .cu dosyalarinda bunu kullan.
(after! flycheck
  (flycheck-define-checker cuda-clang
    "CUDA syntax checker using clang -x cuda."
    :command ("clang" "-fsyntax-only"
              "-fno-color-diagnostics" "-fno-caret-diagnostics"
              "-fno-diagnostics-show-option"
              "-Wno-unknown-cuda-version" "-nocudalib"
              (eval (when (file-directory-p "/usr/lib/cuda")
                      "--cuda-path=/usr/lib/cuda"))
              "-iquote" (eval (flycheck-c/c++-quoted-include-directory))
              (option "-std=" flycheck-clang-language-standard concat)
              (option-list "-D" flycheck-clang-definitions concat)
              (option-list "-I" flycheck-clang-include-path)
              (eval flycheck-clang-args)
              "-x" "cuda" "-")
    :standard-input t
    :error-patterns
    ((info line-start (or "<stdin>" (file-name)) ":" line ":" column
           ": note: " (optional (message)) line-end)
     (warning line-start (or "<stdin>" (file-name)) ":" line ":" column
              ": warning: " (optional (message)) line-end)
     (error line-start (or "<stdin>" (file-name)) ":" line ":" column
            ": " (or "fatal error" "error") ": " (optional (message)) line-end))
    :error-filter
    (lambda (errors)
      (flycheck--c/c++-discard-pragma-once-in-header
       (flycheck-sanitize-errors errors)))
    :modes (c++-mode c++-ts-mode)
    :predicate +cuda-buffer-p)
  (add-to-list 'flycheck-checkers 'cuda-clang))

(add-hook! 'c++-mode-hook
  (defun +cuda-flycheck-h ()
    (when (+cuda-buffer-p)
      (setq-local flycheck-checker 'cuda-clang))))

;; ---------------------------------------------------------------------------
;; multiple-cursors (magnars/multiple-cursors.el)
(use-package! multiple-cursors
  :commands (mc/edit-lines mc/mark-next-like-this mc/mark-previous-like-this
             mc/mark-all-like-this mc/skip-to-next-like-this
             mc/unmark-next-like-this mc/add-cursor-on-click)
  :init
  (map! "C-S-c C-S-c" #'mc/edit-lines
        "C->"         #'mc/mark-next-like-this
        "C-<"         #'mc/mark-previous-like-this
        "C-c C-<"     #'mc/mark-all-like-this
        "C-S-<mouse-1>" #'mc/add-cursor-on-click)
  :config
  ;; Evil ile daha uyumlu calissin: imlecler aktifken insert/emacs state'te kal
  (add-hook 'multiple-cursors-mode-enabled-hook
            (lambda () (when (and (bound-and-true-p evil-local-mode)
                                  (evil-normal-state-p))
                         (evil-insert-state)))))

;; ---------------------------------------------------------------------------
;; wdired: dired buffer'ini metin editoru gibi duzenle.
;;   `i'            -> duzenleme modu (buffer yazilabilir olur, normal modda kalir)
;;   vim komutlari  -> cw, ciw, A, I, :s/.../.../, multiple-cursors vs.
;;   `:w' / `ZZ'    -> degisiklikleri diske uygula (rename)
;;   `:q!' / `ZQ'   -> degisiklikleri iptal et
;; ESC artik duzenleme modundan cikmaz, sadece normal moda doner.
(after! wdired
  (setq wdired-allow-to-change-permissions t
        wdired-create-parent-directories t
        wdired-use-dired-vertical-movement 'sometimes)) ; j/k dosya adinin basina gitsin

(after! dired
  ;; Doom'un "ESC ile wdired'den cik" hook'unu kaldir
  (remove-hook 'doom-escape-hook #'+dired-wdired-exit-h))

(after! (evil-collection wdired)
  ;; evil-collection'in normal moddaki <escape> -> wdired-exit baglamasini kaldir
  (evil-define-key* 'normal wdired-mode-map (kbd "<escape>") nil)
  (evil-define-key* 'normal wdired-mode-map (kbd "ESC") nil))

;; wdired'de :q / :q! degisiklikleri iptal etsin, :wq / :x uygulasin (pencere kapanmasin)
(defadvice! +wdired-evil-quit-a (fn &rest args)
  :around #'evil-quit
  (if (derived-mode-p 'wdired-mode) (wdired-abort-changes) (apply fn args)))
(defadvice! +wdired-evil-save-and-close-a (fn &rest args)
  :around #'evil-save-and-close
  (if (derived-mode-p 'wdired-mode) (wdired-finish-edit) (apply fn args)))

;; evil-surround: S( / S[ / S{ bosluksuz sarsin: ( ifade ) yerine (ifade)
(after! evil-surround
  (setq-default evil-surround-pairs-alist
                (append '((?\( . ("(" . ")"))
                          (?\[ . ("[" . "]"))
                          (?\{ . ("{" . "}")))
                        (default-value 'evil-surround-pairs-alist))))
