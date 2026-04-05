import MiniFunc.Syntax

namespace MiniFunc

def prettyPrint : Expr → String
  | .intLit n => toString n
  | .boolLit b => toString b
  | .var name => name
  | .binOp op lhs rhs => s!"({prettyPrint lhs} {op} {prettyPrint rhs})"
  | .ifExpr cond thn els =>
    s!"if {prettyPrint cond} then {prettyPrint thn} else {prettyPrint els}"
  | .letExpr name val body =>
    s!"let {name} := {prettyPrint body} in {prettyPrint val}"
  | .lam param paramTy body =>
    s!"fn ({param} : {tyToString paramTy}) => {prettyPrint body}"
  | .app fn arg => s!"({prettyPrint fn} {prettyPrint arg})"

end MiniFunc
