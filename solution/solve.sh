#!/bin/bash
cd /app

# Bug 1: Fix => tokenization - check for => before =
python3 << 'FIX_DARROW'
code = open("/app/MiniFunc/Lexer.lean").read()
code = code.replace(
    "| '=' :: rest => Token.op \"=\" :: tokenize rest",
    "| '=' :: '>' :: rest => Token.darrow :: tokenize rest\n    | '=' :: rest => Token.op \"=\" :: tokenize rest"
)
open("/app/MiniFunc/Lexer.lean", "w").write(code)
FIX_DARROW

# Bug 2: Add "fn" to keywords list
python3 << 'FIX_FN'
code = open("/app/MiniFunc/Lexer.lean").read()
code = code.replace(
    '"let", "in", "if", "then", "else", "true", "false"',
    '"let", "in", "if", "then", "else", "fn", "true", "false"'
)
open("/app/MiniFunc/Lexer.lean", "w").write(code)
FIX_FN

# Bug 3: Fix if-branch swap in parser
python3 << 'FIX_IF_PARSE'
code = open("/app/MiniFunc/Parser.lean").read()
code = code.replace(
    "Expr.ifExpr cond els thn",
    "Expr.ifExpr cond thn els"
)
open("/app/MiniFunc/Parser.lean", "w").write(code)
FIX_IF_PARSE

# Bug 4: Fix comparison operator swap in parser
python3 << 'FIX_COMP'
code = open("/app/MiniFunc/Parser.lean").read()
code = code.replace('binOp "=" lhs rhs', 'binOp "SWAP_TEMP" lhs rhs')
code = code.replace('binOp "<" lhs rhs', 'binOp "=" lhs rhs')
code = code.replace('binOp "SWAP_TEMP" lhs rhs', 'binOp "<" lhs rhs')
open("/app/MiniFunc/Parser.lean", "w").write(code)
FIX_COMP

# Bug 5: Fix application type check - check domain not codomain
python3 << 'FIX_APP_TYPE'
code = open("/app/MiniFunc/TypeChecker.lean").read()
code = code.replace("_dom", "dom")
code = code.replace(
    "if argTy == cod then some cod else none",
    "if argTy == dom then some cod else none"
)
open("/app/MiniFunc/TypeChecker.lean", "w").write(code)
FIX_APP_TYPE

# Bug 6: Fix if-expression type check - verify branch types match
python3 << 'FIX_IF_TYPE'
code = open("/app/MiniFunc/TypeChecker.lean").read()
code = code.replace("_elsTy", "elsTy")
code = code.replace(
    "      some thnTy",
    "      if thnTy == elsTy then some thnTy else none"
)
open("/app/MiniFunc/TypeChecker.lean", "w").write(code)
FIX_IF_TYPE

# Bug 7: Fix let-binding to use extended env for body
python3 << 'FIX_LET_ENV'
code = open("/app/MiniFunc/Evaluator.lean").read()
code = code.replace(
    "    eval env body",
    "    eval ((name, v) :: env) body"
)
open("/app/MiniFunc/Evaluator.lean", "w").write(code)
FIX_LET_ENV

# Bug 8: Fix subtraction operand order
python3 << 'FIX_SUB'
code = open("/app/MiniFunc/Evaluator.lean").read()
code = code.replace(
    "(.intVal (b - a))",
    "(.intVal (a - b))"
)
open("/app/MiniFunc/Evaluator.lean", "w").write(code)
FIX_SUB

# Bug 9: Fix closure to capture current env
python3 << 'FIX_CLOSURE'
code = open("/app/MiniFunc/Evaluator.lean").read()
code = code.replace(
    "    some (.closure param body [])",
    "    some (.closure param body env)"
)
open("/app/MiniFunc/Evaluator.lean", "w").write(code)
FIX_CLOSURE

# Bug 10: Fix pretty printer let-expression val/body swap
python3 << 'FIX_PRETTY'
code = open("/app/MiniFunc/PrettyPrinter.lean").read()
code = code.replace(
    "prettyPrint body} in {prettyPrint val}",
    "prettyPrint val} in {prettyPrint body}"
)
open("/app/MiniFunc/PrettyPrinter.lean", "w").write(code)
FIX_PRETTY

# Rebuild
lake build
