;; extends

; Color the namespace part of :ns/name differently from the name,
; like clojure-lsp's semantic tokens did (see lua/lsp.lua).
(kwd_lit namespace: (kwd_ns) @module)
(kwd_lit "/" @punctuation.delimiter)

; >> Reagent / hiccup
; Head symbol of a vector is a component: [my-comp args] / [ns/comp args].
; Dotted names are skipped so (:require [foo.bar :as b]) stays a type.
(vec_lit
  .
  (sym_lit
    name: (sym_name) @_name) @function.call
  (#not-lua-match? @_name "[.&]"))

; ...except binding vectors, which reuse the same shape.
; let-likes: (let [a 1] ...), plus one level of destructuring (let [[a b] x] ...)
(list_lit
  .
  (sym_lit) @_binder
  (#any-of? @_binder
    "let" "loop" "for" "doseq" "dotimes" "binding" "with-open" "with-redefs" "letfn"
    "if-let" "when-let" "if-some" "when-some" "when-first" "with-local-vars")
  .
  (vec_lit
    [(vec_lit . (sym_lit) @variable)
     (sym_lit) @variable]))

; defn/fn params: (defn name "doc"? {attrs}? [params] ...)
(list_lit
  .
  (sym_lit) @_def
  (#any-of? @_def "defn" "defn-" "fn" "fn*" "defmacro")
  .
  ; name only, not (_): a wildcard eats the params of (fn [x] [:div ...])
  ; and then the hiccup body gets colored as params
  (sym_lit)?
  .
  (str_lit)?
  .
  (map_lit)?
  .
  (vec_lit
    [(vec_lit . (sym_lit) @variable)
     (sym_lit) @variable]))

; defmethod params: (defmethod name dispatch-val [params] ...)
(list_lit
  .
  (sym_lit) @_def
  (#eq? @_def "defmethod")
  .
  (sym_lit)
  .
  (_)
  .
  (vec_lit
    [(vec_lit . (sym_lit) @variable)
     (sym_lit) @variable]))

; multi-arity bodies: ([x] ...) ([x y] ...)
(list_lit
  .
  (vec_lit
    [(vec_lit . (sym_lit) @variable)
     (sym_lit) @variable]))

; {:keys [a b]} / {:syms [...]} / {:strs [...]}
(map_lit
  (kwd_lit)
  .
  (vec_lit . (sym_lit) @variable))

; ns/name heads aren't clojure.core builtins: [l/list ...] (l/map ...)
(vec_lit . (sym_lit namespace: (sym_ns) name: (sym_name) @function.call))
(list_lit . (sym_lit namespace: (sym_ns) name: (sym_name) @function.call))

; Namespace part of ns/name symbols, matching keywords above.
(sym_lit namespace: (sym_ns) @module)
(sym_lit "/" @punctuation.delimiter)

; Namespace names in (:require [silmaril.cljs.db :as db]) and its alias.
; (The dots live inside one sym_name node, so the whole name is colored.)
(list_lit
  .
  (kwd_lit) @_req
  (#any-of? @_req ":require" ":require-macros" ":use" ":import")
  (vec_lit . (sym_lit) @module))

(list_lit
  .
  (kwd_lit) @_req
  (#any-of? @_req ":require" ":require-macros" ":use" ":import")
  (sym_lit) @module)

(vec_lit
  (kwd_lit) @_as
  (#any-of? @_as ":as" ":as-alias")
  .
  (sym_lit) @module)
