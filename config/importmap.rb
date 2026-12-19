# Pin npm packages by running ./bin/importmap

pin "application"
pin "@hotwired/turbo-rails", to: "turbo.min.js"
pin "@hotwired/stimulus", to: "stimulus.min.js"
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
pin_all_from "app/javascript/controllers", under: "controllers"
pin "bootstrap", to: "bootstrap.min.js", preload: true
pin "@popperjs/core", to: "popper.js", preload: true

# CodeMirror and its dependencies load only when editing a challenge.
pin "@marijn/find-cluster-break", to: "https://cdn.jsdelivr.net/npm/@marijn/find-cluster-break@1.0.4/src/index.js", preload: false
pin "@codemirror/state", to: "https://cdn.jsdelivr.net/npm/@codemirror/state@6.7.6/dist/index.js", preload: false
pin "style-mod", to: "https://cdn.jsdelivr.net/npm/style-mod@4.1.5/src/style-mod.js", preload: false
pin "w3c-keyname", to: "https://cdn.jsdelivr.net/npm/w3c-keyname@2.2.8/index.js", preload: false
pin "crelt", to: "https://cdn.jsdelivr.net/npm/crelt@1.0.7/index.js", preload: false
pin "@codemirror/view", to: "https://cdn.jsdelivr.net/npm/@codemirror/view@6.44.3/dist/index.js", preload: false
pin "@lezer/common", to: "https://cdn.jsdelivr.net/npm/@lezer/common@1.5.7/dist/index.js", preload: false
pin "@lezer/highlight", to: "https://cdn.jsdelivr.net/npm/@lezer/highlight@1.2.5/dist/index.js", preload: false
pin "@codemirror/streamparser", to: "https://cdn.jsdelivr.net/npm/@codemirror/streamparser@6.0.0/dist/index.js", preload: false
pin "@codemirror/language", to: "https://cdn.jsdelivr.net/npm/@codemirror/language@6.13.1/dist/index.js", preload: false
pin "@codemirror/commands", to: "https://cdn.jsdelivr.net/npm/@codemirror/commands@6.11.2/dist/index.js", preload: false
pin "@codemirror/search", to: "https://cdn.jsdelivr.net/npm/@codemirror/search@6.7.3/dist/index.js", preload: false
pin "@codemirror/autocomplete", to: "https://cdn.jsdelivr.net/npm/@codemirror/autocomplete@6.20.4/dist/index.js", preload: false
pin "@codemirror/lint", to: "https://cdn.jsdelivr.net/npm/@codemirror/lint@6.9.8/dist/index.js", preload: false
pin "codemirror", to: "https://cdn.jsdelivr.net/npm/codemirror@6.0.2/dist/index.js", preload: false
pin "@codemirror/legacy-modes/mode/ruby", to: "https://cdn.jsdelivr.net/npm/@codemirror/legacy-modes@6.5.5/mode/ruby.js", preload: false
pin "@codemirror/theme-one-dark", to: "https://cdn.jsdelivr.net/npm/@codemirror/theme-one-dark@6.1.3/dist/index.js", preload: false
