% For SICStus, uncomment line below: (needed for member/2)
:- use_module(library(lists)).
% Load model, initial state and formula from file.
verify(Input) :-
see(Input), read(T), read(L), read(S), read(F), seen,
check(T, L, S, [], F).

%T
%[[s0, [s0]],
% [s1, [s1]],
%[s2, [s2, s1, s0]]]

% L
%[[s0, [q]],
% [s1, []],
% [s2, []]]

%S
%s0

%F
%ag(ef(ag(neg(r)))).

% check(T, L, S, U, F)
% T - The transitions in form of adjacency lists
% L - The labeling
% S - Current state
% U - Currently recorded states
% F - CTL Formula to check.
%
% Should evaluate to true iff the sequent below is valid.
%
% (T,L), S |- F
% U
% To execute: consult('your_file.pl'). verify('input.txt').
% Literals
check(_, L, S, U, X) :-
    atom(X),
    member([S, Atoms], L),
    member(X, Atoms).

check(_, L, S, U, neg(X)) :-
    atom(X),
    member([S, Atoms], L),
    \+ member(X, Atoms).
% And
check(T, L, S, U, and(F,G)) :-
    check(T, L, S, U, F),
    check(T, L, S, U, G).
% Or
check(T, L, S, U, or(F,G)) :-
    check(T, L, S, U, F);
    check(T, L, S, U, G).
    
% AX
check(T, L, S, U, ax(F)) :-
    member([S, Successors], T),
    forall(member(S1, Successors), check(T, L, S1, U, F)).
% EX
check(T, L, S, U, ex(F)) :-
    member([S, Successors], T),
    member(S1, Successors),
    check(T, L, S1, U, F).
    
% AG1 base case
check(T, L, S, U, ag(F)) :-
    member(S, U).
% AG2
check(T, L, S, U, ag(F)) :-
    \+ member(S, U),
    check(T, L, S, U, F),
    member([S, Successors], T),
    forall(member(S1, Successors), check(T, L, S1, [S|U], ag(F))).
% EG1 base case
check(T, L, S, U, eg(F)) :-
    member(S, U).
% EG2
check(T, L, S, U, eg(F)) :-
    \+ member(S, U),
    check(T, L, S, U, F),
    member([S, Successors], T),
    member(S1, Successors),
    check(T, L, S1, [S|U], eg(F)).

% EF1
check(T, L, S, U, ef(F)) :-
    \+ member(S, U),
    check(T, L, S, U, F).
    
% EF2
check(T, L, S, U, ef(F)) :-
    \+ member(S, U),
    member([S, Successors], T),
    member(S1, Successors),
    check(T, L, S1, [S|U], ef(F)).
    
% AF1
check(T, L, S, U, af(F)) :-
    \+ member(S,U),
    check(T, L, S, U, F).
% AF2
check(T, L, S, U, af(F)) :-
    \+ member(S, U),
    member([S, Successors], T),
    forall(member(S1, Successors), check(T, L, S1, [S|U], af(F))).