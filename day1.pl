:- ['./lib/util'].

% process(+File, +Op -Hash)
% given a list of integers, find the 3 most common ids
% and multiply them together. Updated for part2 to include
% providing an operator for the sort.
process(File, Op, Hash) :-
    read_lines(File, Lines),
    maplist(ints, Lines, Rows),
    frequencies(Rows, Counts),
    sort(2, Op, Counts, SortedCounts),
    take(3, SortedCounts, TopThree),
    pairs_keys(TopThree, [A, B, C]),
    Hash is A * B * C.

main:-
    process('./data/day1.txt', @>=, Part1),
    write("Part 1: "), write(Part1), nl,
    process('./data/day1.txt', @=<, Part2),
    write("Part 2: "),write(Part2), nl,
    halt.

:- initialization(main).