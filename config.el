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
;; accept.
(setq doom-font (font-spec :family "JetBrains Mono" :size 15))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function.
(setq doom-theme 'gruber-darker)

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

;; C-= / C-- (text-scale) her basista %20 buyutsun/kucultsun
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

;; Girinti vurgusu (:ui indent-guides -> indent-bars)
;; Normal seviyelerde cizgi yok; sadece imlecin bulundugu girinti seviyesinde
;; ince, kesintisiz bir dikey cizgi gorunur.
(after! indent-bars
  (setq indent-bars-width-frac 0.1
        indent-bars-pad-frac 0.1
        indent-bars-color '(shadow :face-bg nil :blend 0.5)
        indent-bars-pattern " "            ; bos desen = normal cizgiler cizilmez
        indent-bars-highlight-current-depth '(:pattern "." :blend 0.9) ; aktif seviye: kesintisiz cizgi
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

;; evil-surround: S( / S[ / S{ bosluksuz sarsin: ( ifade ) yerine (ifade)
(after! evil-surround
  (setq-default evil-surround-pairs-alist
                (append '((?\( . ("(" . ")"))
                          (?\[ . ("[" . "]"))
                          (?\{ . ("{" . "}")))
                        (default-value 'evil-surround-pairs-alist))))

;;; ------------------------------------------------------------------
;;; Language documentation (man): C / C++ / CUDA / Verilog / x86 + RISC-V asm
;;; Keys: SPC c k  or  K   (Doom's +lookup/documentation)
;;;       SPC c K          prompt for a name
;;; ~/.local/bin/doc-which picks the section; pages live in ~/.local/share/man
;;; ------------------------------------------------------------------

(defvar +doc-which-executable (expand-file-name "~/.local/bin/doc-which")
  "Path to the doc-which helper script.")

(defvar-local +doc-asm-arch nil
  "ISA of this assembly buffer: `x86' or `riscv'. nil = guess from the text.
Set it as a file-local variable to override, e.g. ;; -*- +doc-asm-arch: riscv -*-")
(put '+doc-asm-arch 'safe-local-variable #'symbolp)

(defun +doc-asm-arch ()
  "Return `riscv' or `x86' for the current assembly buffer (cached)."
  (or +doc-asm-arch
      (setq +doc-asm-arch
            (if (and buffer-file-name
                     (string-match-p "riscv\\|rv32\\|rv64" buffer-file-name))
                'riscv
              (save-excursion
                (let ((case-fold-search t)
                      (end (min (point-max) 200000))
                      (rv 0) (x86 0))
                  (goto-char (point-min))
                  (while (re-search-forward
                          "\\_<\\(?:a[0-7]\\|t[0-6]\\|s1[01]\\|s[0-9]\\|ra\\|zero\\|ecall\\|addi\\|jalr?\\|auipc\\|lui\\)\\_>"
                          end t)
                    (setq rv (1+ rv)))
                  (goto-char (point-min))
                  (while (re-search-forward
                          "%[re]?[a-d]x\\|%[re]?[sb]p\\|%[re]?[sd]i\\|%r[0-9]\\|%[xyz]mm\\|\\_<\\(?:[re][a-d]x\\|[re][sb]p\\|[re][sd]i\\|[xyz]mm[0-9]+\\|[dq]word\\)\\_>"
                          end t)
                    (setq x86 (1+ x86)))
                  (if (> rv x86) 'riscv 'x86)))))))

(defun +doc-word-at-point ()
  "Symbol at point; in assembly buffers keep dots (fmadd.s, amoadd.w.aqrl)."
  (if (derived-mode-p 'asm-mode 'nasm-mode 'masm-mode)
      (save-excursion
        (skip-chars-backward "[:alnum:]._")
        (skip-chars-forward ".")
        (let ((beg (point)))
          (skip-chars-forward "[:alnum:]._")
          (let ((w (buffer-substring-no-properties beg (point))))
            (unless (string-empty-p w) w))))
    (thing-at-point 'symbol t)))

(defun +doc-filetype ()
  "Language name to pass to doc-which for the current buffer."
  (cond ((and buffer-file-name
              (string-match-p "\\.cuh?\\'" buffer-file-name)) "cuda")
        ((derived-mode-p 'cuda-mode) "cuda")
        ((derived-mode-p 'c++-mode) "cpp")
        ((derived-mode-p 'c-mode) "c")
        ((derived-mode-p 'verilog-mode) "verilog")
        ((derived-mode-p 'asm-mode 'nasm-mode 'masm-mode)
         (if (eq (+doc-asm-arch) 'riscv) "riscv" "asm"))
        (t "")))

(defun +doc-resolve (word)
  "Return \"name(section)\" for WORD, or nil when there is no page."
  (when (and word (not (string-empty-p word))
             (file-executable-p +doc-which-executable))
    ;; resolve the filetype in the *current* buffer, before with-temp-buffer
    ;; makes a fundamental-mode buffer current
    (let ((ft (+doc-filetype)))
      (with-temp-buffer
        (when (eq 0 (call-process +doc-which-executable nil t nil ft word))
          (let ((s (string-trim (buffer-string))))
            (unless (string-empty-p s) s)))))))

(defun +doc/man-at-point (&optional identifier)
  "Open the man page for the symbol at point, or for IDENTIFIER."
  (interactive)
  (let* ((word (or identifier
                   (+doc-word-at-point)
                   (read-string "Doc: ")))
         (page (+doc-resolve word)))
    (if page
        (progn (man page) t)
      (message "No documentation found for %s%s" word
               (if (string= (+doc-filetype) "verilog")
                   "  (SystemVerilog keywords have no official man pages; 7vl = Verilator warnings)"
                 ""))
      nil)))

(defun +doc/man-prompt ()
  "Prompt for a page name (defaults to the symbol at point) and open it."
  (interactive)
  (let* ((def (+doc-word-at-point))
         (word (read-string (if def (format "Doc (%s): " def) "Doc: ")
                            nil nil def)))
    (+doc/man-at-point word)))

;; .v / .sv / .vh / .svh -> verilog-mode
(add-to-list 'auto-mode-alist '("\\.s?vh?\\'" . verilog-mode))

;; make SPC c k and K use this handler
(set-lookup-handlers! '(c-mode c++-mode cuda-mode verilog-mode asm-mode nasm-mode)
  :documentation #'+doc/man-at-point)

;; SPC c K -> prompt (SPC s k stays with dash docsets)
(map! :leader :desc "Man/doc lookup (prompt)" "c K" #'+doc/man-prompt)

;;; ------------------------------------------------------------------
;;; hl-todo: TODO / FIXME / FIX ME / XXX ... highlighted in comments
;;; The :ui hl-todo module (init.el) already turns on
;;; `global-hl-todo-mode'; this only extends its keyword list.
;;; Keywords are regexps and are matched inside comments (and strings).
;;; SPC s t / `hl-todo-occur' lists them, M-x hl-todo-next jumps.
;;; ------------------------------------------------------------------

(after! hl-todo
  ;; a trailing ":" is highlighted along with the keyword, but isn't required
  (setq hl-todo-require-punctuation nil
        hl-todo-highlight-punctuation ":")
  (dolist (kw '(("FIX ?ME" error bold)      ; FIXME and FIX ME
                ("XXX+"     font-lock-constant-face bold)
                ("WIP"      warning bold)
                ("OPTIMIZE" warning bold)
                ("TEMP"     warning bold)))
    (setf (alist-get (car kw) hl-todo-keyword-faces nil nil #'equal)
          (cdr kw))))


;;; ---------------------------------------------------------------------------
;;; Syntax checking'i tek komutla ac/kapa
;;
;; `M-x syntax-checking-mode' => kullanilmayan degisken altcizgileri, hata
;; fringe isaretleri, popup mesajlari vs. tamamen acilir/kapanir (global).
;; `SPC t s' ayni komutu calistirir.

(define-minor-mode syntax-checking-mode
  "Globally toggle on-the-fly syntax checking (flycheck).

Enabling turns on `global-flycheck-mode' and rechecks the current
buffer; disabling turns flycheck off in every buffer and removes the
leftover error overlays (underlines), fringe marks and popups."
  :global t
  :group 'flycheck
  :lighter nil
  (if syntax-checking-mode
      (progn
        (global-flycheck-mode +1)
        (when (bound-and-true-p flycheck-mode)
          (ignore-errors (flycheck-buffer))))
    (global-flycheck-mode -1)
    (dolist (buf (buffer-list))
      (with-current-buffer buf
        (when (bound-and-true-p flycheck-mode)
          (flycheck-mode -1))
        (when (fboundp 'flycheck-delete-all-overlays)
          (ignore-errors (flycheck-delete-all-overlays)))))))

;; Doom flycheck'i `doom-first-buffer' ile acar; mod degiskenini gercek
;; duruma esitle, yoksa ilk toggle ters yonde calisir.
(add-hook! 'doom-first-buffer-hook :append
  (defun +syntax-checking-sync-h ()
    (setq syntax-checking-mode (bound-and-true-p global-flycheck-mode))))

(map! :leader :desc "Syntax checking" "t s" #'syntax-checking-mode)
