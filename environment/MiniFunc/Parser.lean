import MiniFunc.Syntax

namespace MiniFunc

mutual
  partial def parseExpr (tokens : List Token) : Option (Expr × List Token) :=
    parseComp tokens

  partial def parseComp (tokens : List Token) : Option (Expr × List Token) := do
    let (lhs, rest) ← parseAdd tokens
    match rest with
    | Token.op "<" :: rest' => do
      let (rhs, rest'') ← parseAdd rest'
      some (Expr.binOp "=" lhs rhs, rest'')
    | Token.op "=" :: rest' => do
      let (rhs, rest'') ← parseAdd rest'
      some (Expr.binOp "<" lhs rhs, rest'')
    | _ => some (lhs, rest)

  partial def parseAdd (tokens : List Token) : Option (Expr × List Token) := do
    let (lhs, rest) ← parseMul tokens
    parseAddLoop lhs rest

  partial def parseAddLoop (lhs : Expr) (tokens : List Token) : Option (Expr × List Token) :=
    match tokens with
    | Token.op "+" :: rest =>
      match parseMul rest with
      | some (rhs, rest') => parseAddLoop (Expr.binOp "+" lhs rhs) rest'
      | none => some (lhs, tokens)
    | Token.op "-" :: rest =>
      match parseMul rest with
      | some (rhs, rest') => parseAddLoop (Expr.binOp "-" lhs rhs) rest'
      | none => some (lhs, tokens)
    | _ => some (lhs, tokens)

  partial def parseMul (tokens : List Token) : Option (Expr × List Token) := do
    let (lhs, rest) ← parseApp tokens
    parseMulLoop lhs rest

  partial def parseMulLoop (lhs : Expr) (tokens : List Token) : Option (Expr × List Token) :=
    match tokens with
    | Token.op "*" :: rest =>
      match parseApp rest with
      | some (rhs, rest') => parseMulLoop (Expr.binOp "*" lhs rhs) rest'
      | none => some (lhs, tokens)
    | Token.op "/" :: rest =>
      match parseApp rest with
      | some (rhs, rest') => parseMulLoop (Expr.binOp "/" lhs rhs) rest'
      | none => some (lhs, tokens)
    | _ => some (lhs, tokens)

  partial def parseApp (tokens : List Token) : Option (Expr × List Token) := do
    let (fn, rest) ← parseAtom tokens
    parseAppLoop fn rest

  partial def parseAppLoop (fn : Expr) (tokens : List Token) : Option (Expr × List Token) :=
    match tokens with
    | Token.num _ :: _ | Token.ident _ :: _ | Token.kw "true" :: _
    | Token.kw "false" :: _ | Token.lparen :: _ =>
      match parseAtom tokens with
      | some (arg, rest') => parseAppLoop (Expr.app fn arg) rest'
      | none => some (fn, tokens)
    | _ => some (fn, tokens)

  partial def parseAtom (tokens : List Token) : Option (Expr × List Token) :=
    match tokens with
    | Token.num n :: rest => some (Expr.intLit n, rest)
    | Token.kw "true" :: rest => some (Expr.boolLit true, rest)
    | Token.kw "false" :: rest => some (Expr.boolLit false, rest)
    | Token.ident name :: rest => some (Expr.var name, rest)
    | Token.lparen :: rest => do
      let (expr, rest') ← parseExpr rest
      match rest' with
      | Token.rparen :: rest'' => some (expr, rest'')
      | _ => none
    | Token.kw "if" :: rest => do
      let (cond, rest1) ← parseExpr rest
      match rest1 with
      | Token.kw "then" :: rest2 => do
        let (thn, rest3) ← parseExpr rest2
        match rest3 with
        | Token.kw "else" :: rest4 => do
          let (els, rest5) ← parseExpr rest4
          some (Expr.ifExpr cond els thn, rest5)
        | _ => none
      | _ => none
    | Token.kw "let" :: Token.ident name :: Token.assign :: rest => do
      let (val, rest1) ← parseExpr rest
      match rest1 with
      | Token.kw "in" :: rest2 => do
        let (body, rest3) ← parseExpr rest2
        some (Expr.letExpr name val body, rest3)
      | _ => none
    | Token.kw "fn" :: Token.lparen :: Token.ident param :: Token.colon :: rest => do
      let (paramTy, rest1) ← parseTy rest
      match rest1 with
      | Token.rparen :: Token.darrow :: rest2 => do
        let (body, rest3) ← parseExpr rest2
        some (Expr.lam param paramTy body, rest3)
      | _ => none
    | _ => none

  partial def parseTy (tokens : List Token) : Option (Ty × List Token) :=
    match tokens with
    | Token.ident "Int" :: rest => parseTyArrow Ty.int rest
    | Token.ident "Bool" :: rest => parseTyArrow Ty.bool rest
    | Token.lparen :: rest => do
      let (ty, rest') ← parseTy rest
      match rest' with
      | Token.rparen :: rest'' => parseTyArrow ty rest''
      | _ => none
    | _ => none

  partial def parseTyArrow (lhs : Ty) (tokens : List Token) : Option (Ty × List Token) :=
    match tokens with
    | Token.arrow :: rest => do
      let (rhs, rest') ← parseTy rest
      some (Ty.arrow lhs rhs, rest')
    | _ => some (lhs, tokens)
end

def parse (tokens : List Token) : Option Expr :=
  match parseExpr tokens with
  | some (expr, [Token.eof]) => some expr
  | some (expr, []) => some expr
  | _ => none

end MiniFunc
