;;; doom-gramadoir.el --- Doom Emacs interface to An Gramadóir with Org-mode output -*- lexical-binding: t; -*-

;; Author: Martin Gregory <Martin.Gregory@eur.sas.com>
;; Maintainer: floodntwrk (via Doom Emacs)
;; Keywords: Irish, grammar, Emacs, Doom, Org
;; License: GPL-2+

;;; Commentary:

;; This package provides an interface to the Irish language grammar
;; checking program An Gramadóir, adapted for Doom Emacs with Org-mode output
;; and proper UTF-8 support for fadas.

;;; Code:

(require 'org)

(defcustom gramadoir-program-path "/usr/local/bin/gram-ga.pl"
  "Path to the An Gramadóir executable."
  :type 'string)

(defcustom gramadoir-program-options '("--html" "--charset=UTF-8")
  "List of options passed to An Gramadóir."
  :type '(repeat string))

(defcustom gramadoir-highlight-text t
  "Whether to highlight erroneous words in the source buffer."
  :type 'boolean)

(defvar gramadoir-display-buffer "*Gramadoir Output*"
  "Buffer name for displaying An Gramadóir output.")

(defvar gramadoir-current-file ""
  "File currently being checked.")

(defvar gramadoir-current-line 0
  "Line number of the current error.")

;;;###autoload
(defun gramadoir-check-region (start end)
  "Run An Gramadóir on the selected region."
  (interactive "r")
  (with-current-buffer (get-buffer-create gramadoir-display-buffer)
    (erase-buffer)
    (org-mode))
  (apply #'call-process-region
         start end
         gramadoir-program-path
         nil
         gramadoir-display-buffer
         nil
         gramadoir-program-options)
  (with-current-buffer gramadoir-display-buffer
    (goto-char (point-min))
    (gramadoir-format-org)
    (display-buffer gramadoir-display-buffer)))

;;;###autoload
(defun gramadoir-check-files (file-spec)
  "Run An Gramadóir on a list of files given by FILE-SPEC."
  (interactive "sFiles: ")
  (with-current-buffer (get-buffer-create gramadoir-display-buffer)
    (erase-buffer)
    (org-mode))
  (apply #'call-process
         gramadoir-program-path
         nil
         gramadoir-display-buffer
         nil
         (append gramadoir-program-options
                 (split-string file-spec " ")))
  (with-current-buffer gramadoir-display-buffer
    (goto-char (point-min))
    (gramadoir-format-org)
    (display-buffer gramadoir-display-buffer)))

(defun gramadoir-format-org ()
  "Convert HTML output from Gramadóir to Org-mode format."
  (save-excursion
    (goto-char (point-min))
    ;; Replace bold error tags with Org emphasis
    (while (re-search-forward "<b class=gramadoir>\\(.*?\\)</b>" nil t)
      (replace-match "*\\1*" nil nil))
    ;; Remove <br> tags
    (while (re-search-forward "<br>" nil t)
      (replace-match "" nil t))
    ;; Decode HTML entities
    (goto-char (point-min))
    (while (re-search-forward "&aacute;" nil t) (replace-match "á"))
    (while (re-search-forward "&eacute;" nil t) (replace-match "é"))
    (while (re-search-forward "&iacute;" nil t) (replace-match "í"))
    (while (re-search-forward "&oacute;" nil t) (replace-match "ó"))
    (while (re-search-forward "&uacute;" nil t) (replace-match "ú"))
    (while (re-search-forward "&nbsp;" nil t) (replace-match " "))
    (while (re-search-forward "&lt;" nil t) (replace-match "<"))
    (while (re-search-forward "&gt;" nil t) (replace-match ">"))
    (while (re-search-forward "&amp;" nil t) (replace-match "&"))))

;;;###autoload
(defun gramadoir-dired ()
  "Run An Gramadóir on marked files in a dired buffer."
  (interactive)
  (if (eq major-mode 'dired-mode)
      (let ((files (dired-get-marked-files)))
        (gramadoir-check-files (string-join files " ")))
    (message "Not in a dired buffer.")))

(provide 'gramadoir)

;;; gramadoir.el ends here
