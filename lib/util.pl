:- module(util, [
    read_lines/2, read_blocks/2, ints/2,
    first/2, take/3, frequencies/2, unclumped/2,
    cell/3, grid_size/2, load_grid/1, count/2,
    comb/3
]).
:- use_module(library(dcg/basics)).
:- use_module(library(heaps)).
:- use_module(library(assoc)).
:- use_module(library(yall)).
:- use_module(library(apply)).
:- use_module(library(aggregate)).

%% Input

% read_lines(+File, -Lines): non-empty lines as strings.
read_lines(File, Lines) :-
    read_file_to_string(File, S, []),
    split_string(S, "\n", "\r", Ls0),
    exclude(==(""), Ls0, Lines).

% read_blocks(+File, -Blocks): sections separated by blank lines,
% each a list of line strings.
read_blocks(File, Blocks) :-
    read_file_to_string(File, S0, []),
    re_replace("\r"/g, "", S0, S),
    re_split("\n\n+", S, Parts0),
    exclude([P]>>(P == "" ; sub_string(P,0,_,_,"\n")), Parts0, Parts),
    maplist([P, Ls]>>(split_string(P, "\n", "", L0),
                      exclude(==(""), L0, Ls)), Parts, Blocks).

% ints(+String, -Ints): every integer in a string, including negatives.
% Note: "3-5" reads as [3, -5]; parse ranges with a dedicated DCG.
ints(S, Ns) :-
    string_codes(S, Cs),
    phrase(ints_(Ns), Cs).
ints_([N|Ns]) --> string(_), integer(N), !, ints_(Ns).
ints_([])     --> remainder(_).

% first(+List, -Element): returns the first element of a list
first([H|_], H).

% take(+Number, +List, -Result): Take N numbers from List and return as Result.
% If the list has less then N, return the list.
take(0, _, []) :- !.
take(N, [H|T], [H|R]) :-
    N > 0,
    N1 is N - 1,
    take(N1, T, R).

% frequencies(+List, -Counts): Sorts a list, then uses clumped to return a list of
% [Item]-Count records.
frequencies(List, Counts) :-
    msort(List, Sorted),
    clumped(Sorted, Counts).

% unclumped(+Pairs, -List): Given a list of clumps, expand them.
unclumped([], []).
unclumped([Item-Count|Pairs], Expanded) :-
    length(Chunk, Count),
    maplist(=(Item), Chunk),
    unclumped(Pairs, Rest),
    append(Chunk, Rest, Expanded).

:- dynamic cell/3, grid_size/2.

% load_grid(+File): asserts cell(X, Y, Char) with (0,0) top left.
load_grid(File) :-
    retractall(cell(_,_,_)), retractall(grid_size(_,_)),
    read_lines(File, Ls),
    forall(nth0(Y, Ls, L),
           ( string_chars(L, Cs),
             forall(nth0(X, Cs, C), assertz(cell(X, Y, C))) )),
    length(Ls, H), Ls = [L0|_], string_length(L0, W),
    assertz(grid_size(W, H)).

% count(:Goal, -N): number of solutions.
:- meta_predicate count(0, -).
count(G, N) :- aggregate_all(count, G, N).

% Base case: choosing 0 elements always yields an empty list.
comb(0, _, []).

% Recursive case 1: include the head element H in the combination.
comb(K, [H|T], [H|Comb]) :-
    K > 0,
    K1 is K - 1,
    comb(K1, T, Comb).

% Recursive case 2: skip the head element H and search the tail.
comb(K, [_|T], Comb) :-
    K > 0,
    comb(K, T, Comb).