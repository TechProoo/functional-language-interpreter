import MiniFunc.Syntax
import MiniFunc.Lexer
import MiniFunc.Parser
import MiniFunc.TypeChecker
import MiniFunc.Evaluator
import MiniFunc.PrettyPrinter

open MiniFunc

def containsSubstr (s sub : String) : Bool :=
  (s.splitOn sub).length > 1

def testEval (name : String) (src : String) (expected : Value) : IO Unit := do
  let tokens := tokenizeStr src
  match parse tokens with
  | none => IO.println s!"FAIL: {name} (parse error)"
  | some expr =>
    match eval [] expr with
    | none => IO.println s!"FAIL: {name} (eval error)"
    | some v =>
      if valueEq v expected then
        IO.println s!"PASS: {name}"
      else
        IO.println s!"FAIL: {name} (expected {valueToString expected}, got {valueToString v})"

def testParse (name : String) (src : String) : IO Unit := do
  let tokens := tokenizeStr src
  match parse tokens with
  | none => IO.println s!"FAIL: {name} (parse error)"
  | some _ => IO.println s!"PASS: {name}"

def testTypeError (name : String) (src : String) : IO Unit := do
  let tokens := tokenizeStr src
  match parse tokens with
  | none => IO.println s!"FAIL: {name} (parse error)"
  | some expr =>
    match typeCheck [] expr with
    | none => IO.println s!"PASS: {name}"
    | some ty => IO.println s!"FAIL: {name} (expected type error, got {tyToString ty})"

def testTypeOk (name : String) (src : String) : IO Unit := do
  let tokens := tokenizeStr src
  match parse tokens with
  | none => IO.println s!"FAIL: {name} (parse error)"
  | some expr =>
    match typeCheck [] expr with
    | none => IO.println s!"FAIL: {name} (type check failed unexpectedly)"
    | some _ => IO.println s!"PASS: {name}"

def testPrettyContains (name : String) (src : String) (needle : String) : IO Unit := do
  let tokens := tokenizeStr src
  match parse tokens with
  | none => IO.println s!"FAIL: {name} (parse error)"
  | some expr =>
    let pp := prettyPrint expr
    if containsSubstr pp needle then
      IO.println s!"PASS: {name}"
    else
      IO.println s!"FAIL: {name} (expected '{needle}' in '{pp}')"

def main : IO Unit := do
  -- Basic arithmetic
  testEval "eval_add" "1 + 2" (.intVal 3)
  testEval "eval_sub" "10 - 3" (.intVal 7)
  testEval "eval_mul" "2 * 3" (.intVal 6)
  testEval "eval_precedence" "2 + 3 * 4" (.intVal 14)
  testEval "eval_chain_sub" "10 - 3 - 2" (.intVal 5)

  -- Conditionals
  testEval "eval_if_true" "if true then 42 else 0" (.intVal 42)
  testEval "eval_if_false" "if false then 1 else 2" (.intVal 2)

  -- Let bindings
  testEval "eval_let" "let x := 5 in x + 1" (.intVal 6)
  testEval "eval_let_nested" "let x := 10 in let y := 3 in x - y" (.intVal 7)

  -- Lambda parsing
  testParse "parse_lambda" "fn (x : Int) => x + 1"

  -- Lambda application
  testEval "eval_app" "(fn (x : Int) => x + 1) 5" (.intVal 6)
  testEval "eval_identity" "(fn (x : Int) => x) 42" (.intVal 42)
  testEval "eval_closure" "let a := 10 in (fn (x : Int) => x + a) 3" (.intVal 13)

  -- Comparisons
  testEval "eval_less_than" "1 < 2" (.boolVal true)
  testEval "eval_equals" "5 = 5" (.boolVal true)

  -- Type checking
  testTypeError "type_if_mismatch" "if true then 1 else true"
  testTypeOk "type_app_ok" "(fn (x : Int) => x < 1) 5"

  -- Pretty printing
  testPrettyContains "pretty_let" "let x := 5 in x + 1" ":= 5"

  IO.println s!"DONE: 18 tests executed"
