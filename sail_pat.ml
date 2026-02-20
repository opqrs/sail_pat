open Libsail

open Interactive.State
open Ast

let pat_opt = ref None
let func_opt = ref None

let sail_options =
  [
    ( "sail_sail_dir",
      Arg.String (fun dir -> Frontend.opt_reformat := Some dir),
      "<directory> set a directory to output pretty-printed Sail"
    );
    ( "pat-hex",
      Arg.String (fun str -> pat_opt := Some str),
      "pattern to search");
    ( "pat-fun",
      Arg.String (fun str -> func_opt := Some str),
      "function to search in")
  ]
 
(* TODO: allow holes in bit pattern *)
let c_a = Char.code 'a'
let c_f = Char.code 'f'
let c_0 = Char.code '0'
let c_9 = Char.code '9'
let dec0 c =
  let c = Char.code c in
  if c_a <= c && c <= c_f then c - c_a
  else if c_0 <= c && c <= c_9 then c - c_0
  else failwith "bad char"

let dec c =
  let n = dec0 c in
  let b0 = n mod 2 in
  let n = n / 2 in
  let b1 = n mod 2 in
  let n = n / 2 in
  let b2 = n mod 2 in
  let n = n / 2 in
  let b3 = n mod 2 in
  [b3; b2; b1; b0]

let decode s =
  Scanf.sscanf s "%c%c%c%c%c%c%c%c" (fun a b c d e f g h ->
  List.concat [dec a; dec b; dec c; dec d; dec e; dec f; dec g; dec h])


let process f l =
  List.fold_left
    (fun acc x ->
    match acc with
    | None -> f x
    | Some y -> Some y
    )
    None
    l

let extract_string_of_id_aux = function
| Id x -> Some x
| Operator _ -> None

let extract_string_of_id = function
| Id_aux (ia, _) -> extract_string_of_id_aux ia

let decode_id id =
  match extract_string_of_id id with
  | None -> None
  | Some x ->
    List.assoc_opt
      x
      ["bitone", 1;
        "bitzero", 0]

(* do some unification *)
let matches exp (P_aux (got, _)) =
  match got with
  | P_id id ->
    (match decode_id id with
    | None -> false
    | Some b -> exp = b)
  | P_wild -> true
  | _ -> false

let scan_pat2 pat_exp pats =
   List.for_all2 matches pat_exp pats



let scan_pat pat_exp = function
| Pat_when _ -> None
| Pat_exp (P_aux (P_tuple [_; P_aux (P_vector pats, (l, _))], _), _) ->
  if scan_pat2 pat_exp pats then Some l
  else None
| Pat_exp _ -> None

let scan_funcls (func : string) pat funcls =
  process
    (function
            | FCL_aux (FCL_funcl (id, Pat_aux (pexp, _)), _) ->
    if extract_string_of_id id = Some func then scan_pat pat pexp
    else None)
    funcls

let print_pat pat =
  print_string (String.concat "" (List.map (function 0 -> "0" | 1 -> "1" | _ -> failwith "?") pat) ^ "\n")

let scan (func : string) pat ast =
  let r =
    process
      (function
       | DEF_aux (DEF_scattered _, _) -> failwith "yay"
       | DEF_aux (DEF_fundef (FD_aux (FD_function (_, _, funcls), _)), _) -> scan_funcls func pat funcls
       | _ -> None)
       ast.Ast_defs.defs in
  match r with
  | None -> failwith "sad"
  | Some l -> print_string ("line " ^ Ast_util.simple_string_of_loc l ^ "\n")

let sail_target _out_file { ast; _ } =
  match !func_opt with
  | None -> failwith "specify function"
  | Some func ->
  match !pat_opt with
  | None -> failwith "specify pattern"
  | Some s ->
  let pat = decode s in
  print_pat pat;
  (*let close, output_chan = match out_file with Some f -> (true, open_out (f ^ ".sail")) | None -> (false, stdout) in
  Pretty_print_sail.output_ast output_chan (Type_check.strip_ast ast);
  if close then close_out output_chan*)
  scan func pat ast

let _ =
  Target.register ~name:"pat" ~flag:"pat" ~options:sail_options
    ~description:"scattered function pattern search" sail_target
