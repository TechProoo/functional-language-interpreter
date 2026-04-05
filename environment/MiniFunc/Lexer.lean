import MiniFunc.Syntax

namespace MiniFunc

def isDigitChar (c : Char) : Bool :=
  c >= '0' && c <= '9'

def isAlphaChar (c : Char) : Bool :=
  (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_'

def isAlphanumChar (c : Char) : Bool :=
  isDigitChar c || isAlphaChar c

def keywords : List String := ["let", "in", "if", "then", "else", "true", "false"]

def readNum (cs : List Char) (acc : Nat) : Nat × List Char :=
  match cs with
  | [] => (acc, [])
  | c :: rest =>
    if isDigitChar c then
      readNum rest (acc * 10 + (c.toNat - '0'.toNat))
    else
      (acc, c :: rest)

def readIdent (cs : List Char) (acc : List Char) : String × List Char :=
  match cs with
  | [] => (String.mk acc, [])
  | c :: rest =>
    if isAlphanumChar c then
      readIdent rest (acc ++ [c])
    else
      (String.mk acc, c :: rest)

partial def tokenize (cs : List Char) : List Token :=
  match cs with
  | [] => [Token.eof]
  | ' ' :: rest => tokenize rest
  | '\n' :: rest => tokenize rest
  | '\t' :: rest => tokenize rest
  | '(' :: rest => Token.lparen :: tokenize rest
  | ')' :: rest => Token.rparen :: tokenize rest
  | '+' :: rest => Token.op "+" :: tokenize rest
  | '*' :: rest => Token.op "*" :: tokenize rest
  | '/' :: rest => Token.op "/" :: tokenize rest
  | '-' :: '>' :: rest => Token.arrow :: tokenize rest
  | '-' :: rest => Token.op "-" :: tokenize rest
  | ':' :: '=' :: rest => Token.assign :: tokenize rest
  | ':' :: rest => Token.colon :: tokenize rest
  | '<' :: rest => Token.op "<" :: tokenize rest
  | '=' :: rest => Token.op "=" :: tokenize rest
  | c :: rest =>
    if isDigitChar c then
      let (n, rest') := readNum (c :: rest) 0
      Token.num (Int.ofNat n) :: tokenize rest'
    else if isAlphaChar c then
      let (s, rest') := readIdent (c :: rest) []
      if keywords.contains s then Token.kw s :: tokenize rest'
      else Token.ident s :: tokenize rest'
    else tokenize rest

def tokenizeStr (s : String) : List Token := tokenize s.data

end MiniFunc
