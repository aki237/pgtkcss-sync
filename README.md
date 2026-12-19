# pgtkcss

An Emacs dynamic module that injects GTK3 CSS into the running GTK display for `pgtk` (pure GTK) builds of Emacs.

Includes an optional Elisp wrapper (`pgtkcss-sync.el`) to automatically sync the GTK titlebar, title text, and window control buttons (close/minimize/maximize) with your active Emacs theme—including dynamic theme switchers like `auto-dark`.

## Requirements

* Emacs compiled with `--with-modules` and `--with-pgtk`
* `gtk+-3.0` development headers (`pkg-config`)
* A C compiler and `make`

## Build

```sh
make all
```

This compiles the native module and produces `pgtkcss.so`.

## Installation

### Using built-in `use-package :vc` (Emacs 30+)

```elisp
(use-package pgtkcss-sync
  :vc (:url "https://github.com/aki237/pgtkcss-sync"
       :rev :newest
       :make "all")
  :demand t
  :config
  (pgtkcss-sync-mode 1))
```

### Manual / Local

Clone or place both `pgtkcss.so` and `pgtkcss-sync.el` in the same directory (e.g., `~/.config/emacs/pgtkcss/`), then add to your `init.el`:

```elisp
(use-package pgtkcss-sync
  :ensure nil
  :load-path "~/.config/emacs/pgtkcss/"
  :demand t
  :config
  (pgtkcss-sync-mode 1))

```

## Usage

### Automatic Titlebar Sync (`pgtkcss-sync-mode`)

`pgtkcss-sync-mode` advises `load-theme` to extract the `default` face background and foreground colors and inject matching GTK CSS into `.titlebar`, `.title`, and `.titlebar button.titlebutton`.

If you use `auto-dark`, you can also call `pgtkcss-sync-titlebar` directly from its hooks:

```elisp
(use-package auto-dark
  :ensure t
  :custom
  (auto-dark-themes '((au-mysterium) (au-salina-day)))
  :hook
  ((auto-dark-dark-mode auto-dark-light-mode) . pgtkcss-sync-titlebar)
  :init
  (auto-dark-mode 1))

```

### Manual CSS Injection (`pgtk-inject-css`)

You can also load the module directly and pass any valid GTK3 CSS string:

```elisp
(module-load "/path/to/pgtkcss.so")

(pgtk-inject-css "
  .titlebar {
    background: none;
    background-color: #1e1e2e;
    border-bottom: 1px solid #1e1e2e;
  }
  .title {
    color: #cdd6f4;
  }
")

```

## License

GPL-2.0