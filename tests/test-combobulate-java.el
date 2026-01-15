;;; test-combobulate-java.el --- Tests for Java language support  -*- lexical-binding: t; -*-

;; Copyright (C) 2021-23  Mickey Petersen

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

;; Tests for Java language support in Combobulate

;;; Code:

(require 'combobulate-test-prelude)

(ert-deftest test-combobulate-java-pretty-print ()
  "Test Java pretty printing functionality."
  (with-temp-buffer
    (java-ts-mode)
    (insert "public class TestClass {
    public void testMethod() {
        System.out.println(\"test\");
    }
}")
    (goto-char (point-min))
    (when (treesit-ready-p 'java)
      (let ((node (treesit-node-at (point))))
        (should (stringp (combobulate-java-pretty-print node "default")))))))

(ert-deftest test-combobulate-java-method-name-extraction ()
  "Test method name extraction from Java nodes."
  (with-temp-buffer
    (java-ts-mode)
    (insert "public void testMethod() { }")
    (goto-char (point-min))
    (when (treesit-ready-p 'java)
      (let ((node (treesit-node-at (point))))
        (when (equal (treesit-node-type node) "method_declaration")
          (should (string-match "method testMethod" 
                                (combobulate-java--get-method-name node))))))))

(ert-deftest test-combobulate-java-class-name-extraction ()
  "Test class name extraction from Java nodes."
  (with-temp-buffer
    (java-ts-mode)
    (insert "public class TestClass { }")
    (goto-char (point-min))
    (when (treesit-ready-p 'java)
      (let ((node (treesit-node-at (point))))
        (when (equal (treesit-node-type node) "class_declaration")
          (should (string-match "class TestClass" 
                                (combobulate-java--get-class-name node))))))))

(provide 'test-combobulate-java)
;;; test-combobulate-java.el ends here
