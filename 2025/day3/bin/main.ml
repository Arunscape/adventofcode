open Base
open Aoc_utils


(* oops this isn't the problem we need to solve *)
(* let find_2_highest l = List.fold_left ~init:(0, 0) ~f:(fun (highest, second_highest) x -> if x > highest then (x, highest) else if x > second_highest then (highest, x) else (highest, second_highest)) l *)
(* let solve_1 input = input |> List.map ~f:find_2_highest |> List.map ~f:joltage_bank |> List.sum (module Int) ~f:Fn.id *)

(*returns index, char of the max char in the string*)
let max s =
  String.foldi s ~init:(0, s.[0]) ~f:(fun i (max_idx, max_c) c -> if Char.(c > max_c) then (i, c) else (max_idx, max_c))

let joltage c1 c2 = 
  10 * Char.get_digit_exn c1 + Char.get_digit_exn c2

let max_joltage s = 
  let (max_idx, max_c) = max s in

  let left = String.prefix s max_idx in
  let right = String.drop_prefix s (max_idx + 1) in

  let left_max_joltage = 
    if String.is_empty left then -1 
    else 
      let (_, left_max) = max left in
      joltage left_max max_c
  in
  let right_max_joltage = 
    if String.is_empty right then -1
    else
      let (_, right_max) = max right in
      joltage max_c right_max
  in

  Int.max left_max_joltage right_max_joltage

let solve_1 input = input |> List.map ~f:max_joltage |> List.sum (module Int) ~f:Fn.id
let () =
  let input = read_input () 
    (* |> List.map ~f:(fun bank -> bank |> String.to_list |> List.map ~f:Char.get_digit_exn) *)
  in
  let total_output_joltage = solve_1 input in
  Stdio.printf "Part 1: %d" total_output_joltage

