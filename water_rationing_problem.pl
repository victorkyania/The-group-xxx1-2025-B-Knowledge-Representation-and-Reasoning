/* ==========================================================
   WATER RATIONING SCHEDULE FOR A NAIROBI ESTATE
   Knowledge Representation and Reasoning - Prolog KB
   ========================================================== */

:- use_module(library(clpfd)).
:- use_module(library(yall)).
:- dynamic supply/1, zone/3.   % dynamic so demands can change (Change test)

/* ---------- PART 1: FACTS (what is true about the estate) ---------- */

% zone(Name, Type, DailyDemand)
zone(upper_hill, hospital,    450).
zone(kilimani,   school,      200).
zone(langata,    school,      150).
zone(kasarani,   residential, 250).
zone(embakasi,   residential, 200).
zone(kibra,      residential, 150).

% shared_main(ZoneA, ZoneB): fed by the same pipeline
shared_main(embakasi, kibra).

% supply(Cubic): total water available to the whole area each day
supply(1000).

% weekly cycle
day(1). day(2). day(3). day(4). day(5). day(6). day(7).

/* ---------- PART 2: RULES (knowledge about priorities) ---------- */

% min_days(Level, Type, Days): minimum supply days per week
min_days(0, hospital, 7).
min_days(0, school, 5).
min_days(0, residential, 3). 

min_days(1, hospital, 7).
min_days(1, school, 4).  
min_days(1, residential, 2).

min_days(2, hospital, 7).
min_days(2, school, 3).
min_days(2, residential, 1).

% max_dry(Level, N): longest allowed run of unserved days (constraint C2).
% Relaxed together with the minimum days, otherwise C1 and C2 contradict
% each other (1 supply day per week always leaves a 6-day dry spell).
max_dry(0, 2).    % never 3 days in a row without water
max_dry(1, 3).
max_dry(2, 6).

% symmetric view of the shared pipeline
same_main(A, B) :- shared_main(A, B).
same_main(A, B) :- shared_main(B, A).

/* ---------- PART 3: CONSTRAINTS (as CLP(FD) relations) ----------
   Each zone Z gets a list of 7 variables, one per day:
   1 = zone is supplied that day, 0 = it is not.                     */

% C1: at least the minimum supply days for the zone's type
c1_min_days(Level, Zone, Flags) :-
    zone(Zone, Type, _),
    min_days(Level, Type, Min),
    sum(Flags, #>=, Min).

% C2: no dry spell longer than max_dry(Level); the week repeats, so
%     every cyclic window of (Max+1) days must contain a supply day
c2_no_long_dry_spell(Level, Flags) :-
    max_dry(Level, Max),
    Window is Max + 1,
    findall(S, day(S), Starts),
    maplist(window_has_supply(Window, Flags), Starts).

window_has_supply(Window, Flags, Start) :-
    window(Start, Window, Idx),
    maplist([I,F]>>nth1(I, Flags, F), Idx, Fs),
    sum(Fs, #>=, 1).

window(Start, Len, Idx) :-
    Last is Start + Len - 1,
    findall(D, ( between(Start, Last, X), D is ((X - 1) mod 7) + 1 ), Idx).

% C3: total demand served on each day cannot exceed the daily supply
c3_capacity(Table) :-
    supply(Cap),
    findall(D, day(D), Days),
    maplist(day_within_capacity(Table, Cap), Days).

day_within_capacity(Table, Cap, D) :-
    maplist(term_for_day(D), Table, Terms),
    sum_terms(Terms, Sum),
    Sum #=< Cap.

term_for_day(D, Z-Flags, Dm*F) :-
    zone(Z, _, Dm),
    nth1(D, Flags, F).

sum_terms([], 0).
sum_terms([T|Ts], T + S) :- sum_terms(Ts, S).

% C4: zones on a shared pipeline are never served on the same day
c4_shared_main(Table) :-
    findall(A-B, shared_main(A, B), Pairs),
    maplist(no_clash(Table), Pairs).

no_clash(Table, A-B) :-
    member(A-FA, Table), member(B-FB, Table),
    maplist(at_most_one, FA, FB).

at_most_one(X, Y) :- X + Y #=< 1.

/* ---------- PART 4: REASONING (search for a schedule) ---------- */

% build the day-by-day table for all zones
make_table(Table) :-
    findall(Z, zone(Z,_,_), Zones),
    maplist(zone_flags, Zones, Table).

zone_flags(Z, Z-Flags) :-
    length(Flags, 7),
    Flags ins 0..1.

% schedule_at(+Level, -Schedule): Schedule = [Zone-[SupplyDays]]
schedule_at(Level, Schedule) :-
    make_table(Table),
    maplist(zone_rules(Level), Table),
    c3_capacity(Table),
    c4_shared_main(Table),
    pairs_values(Table, FlagLists),
    append(FlagLists, AllVars),
    labeling([ff], AllVars),
    findall(Z-Days,
        ( member(Z-Fl, Table),
          findall(D, ( nth1(D, Fl, 1) ), Days) ),
        Schedule).

zone_rules(Level, Z-Flags) :-
    c1_min_days(Level, Z, Flags),
    c2_no_long_dry_spell(Level, Flags).

% solve(-Level, -Schedule): try level 0, relax one level at a time
solve(Level, Schedule) :-
    between(0, 2, Level),
    schedule_at(Level, Schedule),
    !.
