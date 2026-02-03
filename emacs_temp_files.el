;;;; emacs-temp-files.el --- Temporal files Plugin

;; Author: jgoday@gmail.com
;; Version: 0.0.1
;; URL:
;; Keywords: tempfile

;; configuration
(defgroup tempfile-config nil
  "TempFile Emacs Plugin."
  :tag "TempFile"
  :prefix "tempfile-"
  :group 'tools)

(defcustom tempfile-temporal-dir
  (temporary-file-directory)
  "Path to temporal files directory.
   By default it resolves to system temporal dir."
  :type 'string)

(defcustom tempfile-prefix
  "emacs-tempfile"
  "Default tempfiles prefix."
  :type 'string)

(defcustom tempfile-group-by-date
  "Create tempfiles in a folder groupped by the current date (Ymd)."
  "Group files by date (Ymd)"
  :type 'boolean)

;;
(defun tempfile-get-date-group ()
  "Returns the current date in ymd format."
  (format-time-string "%Y%m%d"))

(defun tempfile-create-dir-if-needed (root-dir &optional dir)
  "Creates the tempfile directory if it does not exists."
  (when (not (file-directory-p root-dir))
    (mkdir root-dir t))
  (when dir
    (mkdir (file-name-concat root-dir dir) t)))

(defun tempfile-get-dir (&optional group-dir)
  "Returns the complete tempfile dir, with the optional group-dir included."
  (cond
   ((and group-dir tempfile-group-by-date) (file-name-concat tempfile-temporal-dir
                                                             (tempfile-get-date-group)
                                                             group-dir))
   (tempfile-group-by-date (file-name-concat tempfile-temporal-dir (tempfile-get-date-group)))
   (t tempfile-temporal-dir)))

(defun tempfile-generate-unique-path (&optional suffix group-dir)
  "Generates an unique file path in the 'tempfile-temporal-dir using the tempfile-prefix
   and the optional suffix."
  (tempfile-create-dir-if-needed (tempfile-get-dir group-dir))
  (message "tempfile-generate-unique-path suffix=%s dir=%s" suffix group-dir)
  (make-temp-file
   (expand-file-name (concat tempfile-prefix "_") (tempfile-get-dir group-dir))
   nil
   (if (string-blank-p suffix) nil (concat "." suffix))))

(defun tempfile-clear-files ()
  "Clear the temporal files on tempfile-temporal-dir"
  (interactive)
  (let ((file-list
         (directory-files tempfile-temporal-dir)))
    (dolist (file-path file-list)
      (when (string-prefix-p tempfile-prefix file-path)
        (message "Removing temporal file %s"
                         (file-name-concat tempfile-temporal-dir file-path))
        (delete-file (file-name-concat tempfile-temporal-dir file-path) t)))))

(defun tempfile-create (&optional suffix)
  "Creates a temporal file with selected suffix on tempfile-temporal-dir"
  (interactive "MFile type: \n")
  (let ((path (tempfile-generate-unique-path suffix)))
    (message "Tempfile create file: %s" path)
    (find-file path)))

(defun tempfile-group-clear-files (group-dir)
  "Removes tempfiles created within a group."
  (interactive "MGroup: \n")
  (let ((file-list
         (directory-files (file-name-concat tempfile-temporal-dir group-dir))))
    (dolist (file-path file-list)
      (when (string-prefix-p tempfile-prefix file-path)
        (message "Removing temporal file %s"
                         (file-name-concat tempfile-temporal-dir group-dir file-path))
        (delete-file (file-name-concat tempfile-temporal-dir group-dir file-path) t)))))

(defun tempfile-group-create (group-dir &optional suffix)
  "Creates a tempfile in a group (folder) inside tempfile-temporal-dir."
  (interactive "MGroup: \nMFile type: \n")
  (message "Group: %s " group-dir)
  (let ((path (tempfile-generate-unique-path suffix group-dir)))
    (message "Tempfile create file: %s" path)
    (find-file path)))

(defun tempfile-goto ()
  "Go to tempfiles dir"
  (interactive)
  (let ((dir (tempfile-get-dir)))
    (tempfile-create-dir-if-needed dir)
    (dired dir)))

(global-set-key (kbd "C-x n") 'tempfile-create)
(global-set-key (kbd "C-x N") 'tempfile-group-create)
