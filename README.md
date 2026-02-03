# Emacs temp files
Simple extension to create temporary files.

This command allows to create temporary files of a chosen type.

The goal is to quickly and easily create files in a customizable folder, organized by date or by custom group folders.

## Installation
```el
;; Adding `/path/to/emacs_temp_files.el` to load-path
(add-to-list 'load-path "/path/to/emacs_temp_files.el")
```

## Functions
- tempfile-create *(C-x n)*
- tempfile-clear-files
- tempfile-group-create *(C-x N)*
- tempfile-group-clear-files
- tempfile-goto

## Customization keys
- tempfile-prefix

Prefix name of the files
Default emacs-tempfile

- tempfile-temporal-dir

Directory in which temporal files are saved
Default system temporary dir

- tempfile-group-by-date

Group temporary files by date folder (Ymd)
Default false
