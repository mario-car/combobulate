;;; combobulate-java.el --- structured editing for Java in combobulate  -*- lexical-binding: t; -*-

;; Copyright (C) 2021-23  Mickey Petersen

;; Author: Mickey Petersen <mickey at masteringemacs.org>
;; Package-Requires: ((emacs "29"))
;; Version: 0.1
;; Homepage: https://www.github.com/mickeynp/combobulate
;; Keywords: convenience, tools, languages

;; This program is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:

;; Java language support for Combobulate

;;; Code:

(require 'combobulate-settings)
(require 'combobulate-navigation)
(require 'combobulate-manipulation)
(require 'combobulate-interface)
(require 'combobulate-rules)
(require 'combobulate-setup)

(defgroup combobulate-java nil
  "Configuration switches for Java."
  :group 'combobulate
  :prefix "combobulate-java-")

(defun combobulate-java--get-method-name (node)
  "Extract method name from a method declaration node."
  (concat "method "
          (car (combobulate-query-node-text
                '((method_declaration) name: (_) @name)
                node t))))

(defun combobulate-java--get-class-name (node)
  "Extract class name from a class declaration node."
  (concat "class "
          (car (combobulate-query-node-text
                '((class_declaration) name: (_) @name)
                node t))))

(defun combobulate-java--get-field-name (node)
  "Extract field name from a field declaration node."
  (concat "field "
          (car (combobulate-query-node-text
                '((field_declaration (variable_declarator name: (_) @name)))
                node t))))

(defun combobulate-java-pretty-print-node-name (node default-name)
  "Pretty printer for Java nodes"
  (combobulate-string-truncate
   (replace-regexp-in-string
    (rx (| (>= 2 " ") "\n")) ""
    (pcase (combobulate-node-type node)
      ("method_declaration" (combobulate-java--get-method-name node))
      ("class_declaration" (combobulate-java--get-class-name node))
      ("interface_declaration" (concat "interface " 
                                       (car (combobulate-query-node-text
                                             '((interface_declaration) name: (_) @name)
                                             node t))))
      ("field_declaration" (combobulate-java--get-field-name node))
      ("constructor_declaration" (concat "constructor "
                                         (car (combobulate-query-node-text
                                               '((constructor_declaration) name: (_) @name)
                                               node t))))
      ("enum_declaration" (concat "enum "
                                  (car (combobulate-query-node-text
                                        '((enum_declaration) name: (_) @name)
                                        node t))))
      ("identifier" (combobulate-node-text node))
      (_ default-name)))
   40))

(eval-and-compile
  (defvar combobulate-java-definitions
    '((context-nodes
       '("string_literal" "identifier" "type_identifier"
         "field_identifier" "decimal_integer_literal"
         "hex_integer_literal" "octal_integer_literal"
         "binary_integer_literal" "decimal_floating_point_literal"
         "hex_floating_point_literal" "character_literal"
         "null_literal" "true" "false"))
      
      (highlight-queries-default
       '(;; highlight System.out.println calls
         (((method_invocation
            object: (field_access
                     object: (field_access
                              object: (identifier) @obj
                              field: (identifier) @out)
                     field: (identifier) @method)
            (:match "^System$" @obj)
            (:match "^out$" @out)
            (:match "^println$" @method)) @hl.blue))
         ;; highlight TODO comments
         ((line_comment) @hl.gold (:match "TODO" @hl.gold))))
      
      (envelope-procedure-shorthand-alist
       '((method-body
          . ((:activation-nodes
              ((:nodes (rule "method_declaration" :body) :has-parent "method_declaration")))))
         (class-body
          . ((:activation-nodes
              ((:nodes (rule "class_body") :has-parent "class_declaration")))))
         (block-statement
          . ((:activation-nodes
              ((:nodes (rule "block") :has-parent (irule "statement"))))))
         (expressions
          . ((:activation-nodes
              ((:nodes ((rule "primary_expression") (rule "expression")))))))
         (statements
          . ((:activation-nodes
              ((:nodes (rule "statement") :has-parent (irule "statement"))))))))
      
      (envelope-list
       '((:description
          "public static void main(String[] args) { ... }"
          :key "m"
          :mark-node t
          :shorthand statements
          :name "main-method"
          :template ("public static void main(String[] args) {" n>
                     > @ r> n
                     > "}"))
         
         (:description
          "System.out.println(...)"
          :key "p"
          :mark-node nil
          :shorthand expressions
          :name "println"
          :template ("System.out.println(" @ ");"))
         
         (:description
          "for (int i = 0; i < ...; i++) { ... }"
          :key "fi"
          :mark-node t
          :shorthand statements
          :name "for-int"
          :template ("for (int " (p i "Variable") " = 0; " 
                     (f i) " < " (p length "Length") "; " 
                     (f i) "++) {" n>
                     > @ r> n
                     > "}"))
         
         (:description
          "for (Type item : collection) { ... }"
          :key "fe"
          :mark-node t
          :shorthand statements
          :name "for-each"
          :template ("for (" (p Type "Type") " " (p item "Item") 
                     " : " (p collection "Collection") ") {" n>
                     > @ r> n
                     > "}"))
         
         (:description
          "if (...) { ... } [else { ... }]"
          :key "i"
          :mark-node t
          :shorthand statements
          :name "if-statement"
          :template ("if (" @ (p condition "Condition") ") {" n>
                     (choice* :missing
                              nil
                              :rest
                              (> r> n)
                              :name "if-block")
                     > "}"
                     (choice* :missing
                              nil
                              :rest
                              (" else {" n> > @ r> n > "}")
                              :name "else-block")))
         
         (:description
          "try { ... } catch (Exception e) { ... }"
          :key "t"
          :mark-node t
          :shorthand statements
          :name "try-catch"
          :template ("try {" n>
                     > @ r> n
                     > "} catch (" (p Exception "Exception") " " 
                     (p e "Variable") ") {" n>
                     > r> n
                     > "}"))
         
         (:description
          "public ... method(...) { ... }"
          :key "M"
          :mark-node t
          :shorthand class-body
          :name "public-method"
          :template ("public " (p void "Return Type") " " 
                     (p methodName "Method Name") "(" @ ") {" n>
                     > r> n
                     > "}"))
         
         (:description
          "private ... field;"
          :key "F"
          :mark-node nil
          :shorthand class-body
          :name "private-field"
          :template ("private " (p String "Type") " " 
                     (p fieldName "Field Name") ";"))
         
         (:description
          "public class ... { ... }"
          :key "C"
          :mark-node t
          :name "class"
          :template ("public class " (p ClassName "Class Name") " {" n>
                     > @ r> n
                     > "}"))
         
         (:description
          "public interface ... { ... }"
          :key "I"
          :mark-node t
          :name "interface"
          :template ("public interface " (p InterfaceName "Interface Name") " {" n>
                     > @ r> n
                     > "}"))
         
         (:description
          "while (...) { ... }"
          :key "w"
          :mark-node t
          :shorthand statements
          :name "while-loop"
          :template ("while (" @ (p condition "Condition") ") {" n>
                     > r> n
                     > "}"))
         
         (:description
          "switch (...) { case ...: ... }"
          :key "s"
          :mark-node t
          :shorthand statements
          :name "switch-statement"
          :template ("switch (" @ (p variable "Variable") ") {" n>
                     > "case " (p value "Value") ":" n>
                     > > r> n
                     > > "break;" n
                     > "default:" n>
                     > > "break;" n
                     > "}"))))
      
      (indent-after-edit nil)
      (envelope-indent-region-function #'indent-region)
      (pretty-print-node-name-function #'combobulate-java-pretty-print-node-name)
      (plausible-separators '(";" "," "\n"))
      
      (procedures-defun
       '((:activation-nodes ((:nodes ("method_declaration" "constructor_declaration" "class_declaration" "interface_declaration"))))))
      
      (procedures-sexp
       '((:activation-nodes ((:nodes ("method_declaration" "constructor_declaration" "class_declaration" "interface_declaration" "block" "expression"))))))
      
      (procedures-logical
       '((:activation-nodes ((:nodes (all))))))
      
      (procedures-sibling
       '((:activation-nodes
          ((:nodes (rule "block") :has-parent ("method_declaration" "constructor_declaration" "class_declaration")))
          :selector (:choose parent :match-children (:match-rules (rule "statement"))))
         (:activation-nodes
          ((:nodes (rule "class_body") :has-parent "class_declaration")
           :selector (:choose parent :match-children t)))
         (:activation-nodes
          ((:nodes ((rule "formal_parameters") (rule "argument_list"))
                   :position at
                   :has-parent ((rule "formal_parameters") (rule "argument_list"))))
          :selector (:choose parent :match-children t))))
      
      (procedures-hierarchy
       '((:activation-nodes
          ((:nodes ("method_declaration" "constructor_declaration" "class_declaration" "interface_declaration")
                   :position at))
          :selector (:choose node :match-children (:match-rules ("block" "class_body" "interface_body"))))
         (:activation-nodes
          ((:nodes ("if_statement" "while_statement" "for_statement" "try_statement" "switch_statement")
                   :position at))
          :selector (:choose node :match-children (:match-rules ("block"))))
         (:activation-nodes
          ((:nodes (rule "block") :position at))
          :selector (:choose node :match-children (:match-rules (rule "statement"))))
         (:activation-nodes
          ((:nodes ((rule "formal_parameters") (rule "argument_list")) :position at))
          :selector (:choose node :match-children t)))))))

(define-combobulate-language
 :name java
 :language java
 :major-modes (java-mode java-ts-mode)
 :custom combobulate-java-definitions
 :setup-fn combobulate-java-setup)

(defun combobulate-java-setup (_)
  "Setup function for Java language support."
  ;; Java-specific setup can go here
  ;; For example, setting up specific keybindings or configurations
  )

(provide 'combobulate-java)
;;; combobulate-java.el ends here
