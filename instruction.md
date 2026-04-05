Lean 4 mini functional language interpreter. The lexer tokenizes source into tokens, the parser builds an AST, the type checker validates types, the evaluator runs programs, and the pretty printer reconstructs source from the AST.

The language supports integer and boolean literals, variables, binary operators (+, -, *, /, <, =), if-then-else, let bindings with :=, lambda functions with type annotations (fn (x : Int) => ...), and function application by juxtaposition.

The interpreter pipeline: tokenize source string, parse tokens into AST, optionally type-check, evaluate with closures and environments, or pretty-print back to text.

The code compiles but produces incorrect results across multiple components:

- The fat arrow operator (=>) is incorrectly tokenized.
- Lambda expressions fail to parse because a keyword is missing from the lexer.
- The parser swaps branches in conditional expressions.
- Comparison operators are confused with each other during parsing.
- Function application type checking compares against the wrong part of the arrow type.
- The type checker accepts if-expressions with mismatched branch types.
- Let-bound variables are invisible in their scope during evaluation.
- Subtraction computes operands in the wrong order.
- Closures lose their captured environment.
- The pretty printer swaps components of let-expressions.

There are 10 bugs across Lexer.lean, Parser.lean, TypeChecker.lean, Evaluator.lean, and PrettyPrinter.lean.

Source code is in /app. Main.lean is the test harness — **do not modify** Main.lean, lakefile.lean, lean-toolchain, or MiniFunc/Syntax.lean.

Fix all bugs so that `lake build && .lake/build/bin/minifunc` prints PASS for every test.
