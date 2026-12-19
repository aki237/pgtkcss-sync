;;; pgtkcss-sync.el --- Sync GTK titlebar CSS with Emacs theme -*- lexical-binding: t; -*-

;;; Commentary:
;; Wrapper around `pgtkcss.so' in the same directory that injects
;; background, foreground, and titlebutton CSS to match the active theme.

;;; Code:

(defgroup pgtkcss-sync nil
  "Sync GTK3 titlebar colors with the active Emacs theme."
  :group 'appearance)

(defcustom pgtkcss-sync-module-path
  (expand-file-name "pgtkcss.so"
                    (file-name-directory (or load-file-name buffer-file-name)))
  "Path to the compiled `pgtkcss.so' native module."
  :type 'file
  :group 'pgtkcss-sync)

(defun pgtkcss-sync-ensure-loaded ()
  "Load `pgtkcss.so' if running under pgtk.
If the compiled module is missing, prompt the user to run `make'."
  (when (bound-and-true-p pgtk-initialized)
    (cond
     ((fboundp 'pgtk-inject-css) t)
     ((file-exists-p pgtkcss-sync-module-path)
      (module-load pgtkcss-sync-module-path)
      (fboundp 'pgtk-inject-css))
     ((y-or-n-p (format "pgtkcss.so not found in %s. Run `make` to build it? "
                        (file-name-directory pgtkcss-sync-module-path)))
      (let ((default-directory (file-name-directory pgtkcss-sync-module-path)))
        (if (zerop (call-process "make" nil "*pgtkcss-build*" t))
            (progn
              (module-load pgtkcss-sync-module-path)
              (fboundp 'pgtk-inject-css))
          (display-buffer "*pgtkcss-build*")
          (message "pgtkcss build failed; see *pgtkcss-build* for details.")
          nil)))
     (t nil))))

;;;###autoload
(defun pgtkcss-sync-titlebar (&rest _)
  "Extract Emacs background/foreground colors and inject into the GTK titlebar."
  (when (pgtkcss-sync-ensure-loaded)
    (let* ((bg-color (face-background 'default nil t))
           (fg-color (face-foreground 'default nil t))
           (css (format "
             .titlebar {
                 background: none;
                 background-color: %s;
                 border-bottom: 1px solid %s;
             }
             .title {
                 color: %s;
             }
             .titlebar button.titlebutton,
             .titlebar button.titlebutton image {
                 color: %s;
                 -gtk-icon-style: symbolic;
             }"
             bg-color bg-color fg-color fg-color)))
      (pgtk-inject-css css))))

;;;###autoload
(define-minor-mode pgtkcss-sync-mode
  "Automatically sync the GTK titlebar color whenever a theme is loaded."
  :global t
  :group 'pgtkcss-sync
  (if pgtkcss-sync-mode
      (progn
        (advice-add 'load-theme :after #'pgtkcss-sync-titlebar)
        (pgtkcss-sync-titlebar))
    (advice-remove 'load-theme #'pgtkcss-sync-titlebar)))

(provide 'pgtkcss-sync)
;;; pgtkcss-sync.el ends here
