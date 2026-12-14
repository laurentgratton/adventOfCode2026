:- ['lib/util.pl'].
:- use_module(library(apply)).

% makes_square(+[Pair1, Pair2]): returns true if the pair makes a square
makes_square([AX-AY, AX-BY]) :-
    S is BY - AY,
    S > 0,
    CX is AX + S,
    cell(CX, AY, '#'),
    cell(CX, BY, '#').


% makes_square2(+[Pair1, Pair2]) Returns true if the pair is the edge of a square.
% since this returns true for all 4 edges, results will have to be divided by 4.
makes_square2([AX-AY, BX-BY]) :-
    SX is BX - AX,
    SY is BY - AY,
    ( TX is -SY, TY is SX
    ; TX is SY, TY is -SX
    ), % disjoin the two options (looks both ways when crossing)
    CX is AX + TX,
    CY is AY + TY,
    cell(CX, CY, '#'),
    DX is BX + TX,
    DY is BY + TY,
    cell(DX, DY, '#').

main :-
    load_grid('./data/day3.txt'),
    findall(X-Y, cell(X, Y, '#'), All),
    findall(Option, comb(2, All, Option), Options),
    include(makes_square, Options, Results),
    length(Results, P1),nl,
    write('P1: '), nl,
    write(P1),nl,
    count((comb(2, All, Option), makes_square2(Option)), Edges),
    P2 is Edges // 4,
    write('P2: '),nl,
    write(P2),nl,
    halt.

:- initialization(main).