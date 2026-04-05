import MiniFunc.Syntax

namespace MiniFunc

partial def eval (env : List (String × Value)) : Expr → Option Value
  | .intLit n => some (.intVal n)
  | .boolLit b => some (.boolVal b)
  | .var name => envLookup name env
  | .binOp op lhs rhs => do
    let lhsV ← eval env lhs
    let rhsV ← eval env rhs
    match op, lhsV, rhsV with
    | "+", .intVal a, .intVal b => some (.intVal (a + b))
    | "-", .intVal a, .intVal b => some (.intVal (b - a))
    | "*", .intVal a, .intVal b => some (.intVal (a * b))
    | "/", .intVal a, .intVal b => if b != 0 then some (.intVal (a / b)) else none
    | "<", .intVal a, .intVal b => some (.boolVal (a < b))
    | "=", .intVal a, .intVal b => some (.boolVal (a == b))
    | "=", .boolVal a, .boolVal b => some (.boolVal (a == b))
    | _, _, _ => none
  | .ifExpr cond thn els => do
    let condV ← eval env cond
    match condV with
    | .boolVal true => eval env thn
    | .boolVal false => eval env els
    | _ => none
  | .letExpr name val body => do
    let v ← eval env val
    eval env body
  | .lam param _paramTy body =>
    some (.closure param body [])
  | .app fn arg => do
    let fnV ← eval env fn
    let argV ← eval env arg
    match fnV with
    | .closure param body closureEnv =>
      eval ((param, argV) :: closureEnv) body
    | _ => none

end MiniFunc
