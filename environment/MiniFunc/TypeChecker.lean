import MiniFunc.Syntax

namespace MiniFunc

def typeCheck (env : List (String × Ty)) : Expr → Option Ty
  | .intLit _ => some .int
  | .boolLit _ => some .bool
  | .var name => envLookup name env
  | .binOp op lhs rhs => do
    let lhsTy ← typeCheck env lhs
    let rhsTy ← typeCheck env rhs
    match op with
    | "+" | "-" | "*" | "/" =>
      if lhsTy == .int && rhsTy == .int then some .int else none
    | "<" =>
      if lhsTy == .int && rhsTy == .int then some .bool else none
    | "=" =>
      if lhsTy == rhsTy then some .bool else none
    | _ => none
  | .ifExpr cond thn els => do
    let condTy ← typeCheck env cond
    if condTy != .bool then none
    else do
      let thnTy ← typeCheck env thn
      let _elsTy ← typeCheck env els
      some thnTy
  | .letExpr name val body => do
    let valTy ← typeCheck env val
    typeCheck ((name, valTy) :: env) body
  | .lam param paramTy body => do
    let bodyTy ← typeCheck ((param, paramTy) :: env) body
    some (.arrow paramTy bodyTy)
  | .app fn arg => do
    let fnTy ← typeCheck env fn
    let argTy ← typeCheck env arg
    match fnTy with
    | .arrow _dom cod =>
      if argTy == cod then some cod else none
    | _ => none

end MiniFunc
