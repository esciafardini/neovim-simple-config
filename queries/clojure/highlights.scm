;; extends

; Color the namespace part of :ns/name differently from the name,
; like clojure-lsp's semantic tokens did (see lua/lsp.lua).
(kwd_lit namespace: (kwd_ns) @module)
(kwd_lit "/" @punctuation.delimiter)
