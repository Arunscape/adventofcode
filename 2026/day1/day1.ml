#!/usr/bin/env ocaml
#use "topfind";;
#require "base";;
#require "stdio";;
#use "../../lib/ocaml/aoc_utils.ml";;



let () =
  let counts = Hashtbl.create (module Int) in
  read_input ()
  |> List.iter ~f:(fun s ->
       Hashtbl.incr counts (Int.of_string (String.strip s)));


  let sorted_counts = Hashtbl.to_alist counts |> List.sort ~compare:(fun (_, a) (_, b) -> (b-a)) in

  let solve_1 = sorted_counts
    |> (fun xs -> List.take xs 3)
    |> List.map ~f:(fun (k, v) -> 
        Stdio.printf "%d (count: %d)\n" k v;
        k
      )
    |> List.fold ~init:1 ~f:Int.( * )

  in

  Stdio.print_endline ("Part 1: " ^ (Int.to_string solve_1));

  let solve_2 = List.rev sorted_counts
    |> (fun xs -> List.take xs 3)
    |> List.map ~f:(fun (k, v) -> 
        k
      )
    |> List.fold ~init:1 ~f:Int.( * )

  in
  Stdio.print_endline ("Part 2: " ^ (Int.to_string solve_2));
  
