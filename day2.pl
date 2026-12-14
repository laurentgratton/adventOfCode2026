:- ['./lib/util'].
:- set_prolog_flag(double_quotes, chars).

% distance(+Item, +Item, +List, -Dist): Given two items in a list,
% return the distance between the two as though you were looping through it.
% Will error / false, if the items are not present in the list.
distance(A, A, List, Dist) :- length(List, Dist).
distance(A, B, List, Dist) :-
    nth1(IndexB, List, B),
    nth1(IndexA, List, A),
    InitialDist is IndexB - IndexA,
    ( InitialDist @>= 1 ->
        Dist = InitialDist
    ;
        length(List, Offset),
        Dist is InitialDist + Offset
    ).

% traverse(+Start, +Instructions, +Order, -Distance):
% Using Order, travers through the instructions tallying up the distance between steps.
% Starting at Start. An empty list has a distance of 0.
traverse(_, [], _, 0).
traverse(A, [B|List], Order, Dist) :-
    distance(A, B, Order, D1),
    traverse(B, List, Order, D2),
    Dist is D1 + D2.

% mul_by(+Factor, +X, -Y): for use with maplist.
mul_by(Factor, X, Y) :- Y is X * Factor.

main:-
    read_lines('./data/day2.txt', [Path]),
    string_chars(Path, PathList),
    traverse('r', PathList, "roygbv", D1),
    write('P1: '),
    write(D1), nl,
    frequencies(PathList, F2_1),
    pairs_values(F2_1, F2_2),
    maplist(plus(-1), F2_2, F2_3),  % get frequencies, minus 1 for the transitions.
    maplist(mul_by(6), F2_3, F2_4), % multiply frequencies by 6, since they loop
    sum_list(F2_4, F2_5),
    length(F2_1, F2_6),
    F2_7 is F2_6 * 5, % hack for my data, one char has no entries
    F2 is F2_5 + F2_7,
    write('P2: '),
    write(F2),nl,
    halt.

:- initialization(main).