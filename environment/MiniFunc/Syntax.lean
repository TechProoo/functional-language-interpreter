namespace MiniFunc

inductive Ty where
  | int
  | bool
  | arrow : Ty → Ty → Ty
  deriving Repr, BEq, Inhabited

inductive Token where
  | num : Int → Token
  | ident : String → Token
  | kw : String → Token
  | op : String → Token
  | lparen : Token
  | rparen : Token
  | colon : Token
  | arrow : Token
  | darrow : Token
  | assign : Token
  | eof : Token
  deriving Repr, BEq, Inhabited

inductive Expr where
  | intLit : Int → Expr
  | boolLit : Bool → Expr
  | var : String → Expr
  | binOp : String → Expr → Expr → Expr
  | ifExpr : Expr → Expr → Expr → Expr
  | letExpr : String → Expr → Expr → Expr
  | lam : String → Ty → Expr → Expr
  | app : Expr → Expr → Expr
  deriving Repr, Inhabited

inductive Value where
  | intVal : Int → Value
  | boolVal : Bool → Value
  | closure : String → Expr → List (String × Value) → Value
  deriving Inhabited

def envLookup (name : String) : List (String × α) → Option α
  | [] => none
  | (k, v) :: rest => if k == name then some v else envLookup name rest

def tyToString : Ty → String
  | .int => "Int"
  | .bool => "Bool"
  | .arrow dom cod => s!"({tyToString dom} -> {tyToString cod})"

def valueToString : Value → String
  | .intVal n => toString n
  | .boolVal b => toString b
  | .closure .. => "<closure>"

def valueEq : Value → Value → Bool
  | .intVal a, .intVal b => a == b
  | .boolVal a, .boolVal b => a == b
  | _, _ => false

end MiniFunc
