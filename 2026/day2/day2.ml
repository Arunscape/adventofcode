#!/usr/bin/env ocaml
#use "topfind";;
#require "base";;
#require "stdio";;
#use "../../lib/ocaml/aoc_utils.ml";;



let farmland = "roygbv" |> String.to_list |> Sequence.cycle_list_exn

(*
let len_farmland = String.length farmland

let distance_to_next_waypoint i colour =
  let current_colour = Seq.get farmland (i % 6)

  let next_colour_i = 
*)

(* base sequence is doing weird mutations
let rec go_to_colour distance f target =
  match Sequence.next f with
  | None -> assert false
  | Some (colour, rest) -> 
      if Char.(colour = target) then 
        (distance, rest) 
      else 
        go_to_colour (distance + 1) rest target

let rec solve_1 total_distance f instructions = 
  match Sequence.next instructions with
  | None -> total_distance
  | Some (next_colour, rest_instructions) -> 
      let (next_distance, rest_f) = go_to_colour 1 (Sequence.drop f 1) next_colour in
      solve_1 (total_distance + next_distance) rest_f  rest_instructions
*)

let colour_index = function
  | 'r' -> 0
  | 'o' -> 1
  | 'y' -> 2
  | 'g' -> 3
  | 'b' -> 4
  | 'v' -> 5
  | _ -> assert false

let palette = "roygbv"
let period = String.length palette

let step_distance ~from_idx ~to_idx =
  ((to_idx - from_idx + period - 1) % period) + 1

let solve_1 instructions =
  let total_distance, _final_pos =
    Sequence.fold instructions ~init:(0, period - 1) ~f:(fun (dist, pos) colour ->
      let target = colour_index colour in
      let delta = step_distance ~from_idx:pos ~to_idx:target in
      (dist + delta, target))
  in
  total_distance


let rec solve_2 total_distance i instructions =
  let biggest_step =
    Array.filter_mapi instructions ~f:(fun target count ->
      if count > 0 then
        Some (target, step_distance ~from_idx:i ~to_idx:target)
      else None)
    |> Array.max_elt ~compare:(fun (_, a) (_, b) -> a-b)
  in
  match biggest_step with
  | None -> total_distance
  | Some (target, biggest_step) ->
      instructions.(target) <- instructions.(target) - 1;
      solve_2 (total_distance + biggest_step) target instructions

          

let () =
  let instructions = read_input() |> List.hd_exn |> String.to_sequence in
  let ans_1 = solve_1 instructions in
  Stdio.print_endline ("Part 1: " ^ (Int.to_string ans_1));

  (* instructions is now a count of how many colours there are 
     e.g.: rggbbbyyyyvvvvv is now [1; 2; 3; 4; 5]
   and the index is the target distance 
   *)

  let instructions = 
    Sequence.fold instructions
      ~init:(Array.create ~len:period 0)
      ~f:(fun counts colour ->
          let i = colour_index colour in
          counts.(i) <- counts.(i) + 1;
          counts)

    in

  let ans_2 = solve_2 0 0 instructions in
  Stdio.print_endline ("Part 2: " ^ (Int.to_string ans_2));


  
