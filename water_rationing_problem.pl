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
/* ---------- PART 5: EXPLANATION AND REPORTING ---------- */

level_name(0, 'normal rationing').
level_name(1, 'shortage').
level_name(2, 'severe shortage').

report :-
    supply(S),
    format("~nDaily supply: ~w cubic metres~n", [S]),
    (   solve(Level, Sched)
    ->  level_name(Level, Name),
        format("Schedule found at level ~w (~w)~n~n", [Level, Name]),
        print_schedule(Sched),
        print_daily_use(Sched),
        explain_all(Level, Sched)
    ;   format("No feasible schedule even at level 2.~n"),
        format("Request extra supply or use bowsers.~n")
    ).

print_schedule(Sched) :-
    forall(member(Z-Days, Sched),
        ( zone(Z, T, _),
          format("  ~w~t~14|~w~t~28|days ~w~n", [Z, T, Days]) )).

print_daily_use(Sched) :-
    format("~nWater used per day:~n"),
    forall(day(D),
        ( findall(Dm, ( member(Z-Ds, Sched), memberchk(D, Ds), zone(Z,_,Dm) ), L),
          sum_list(L, Tot),
          supply(Cap),
          format("  Day ~w: ~w of ~w~n", [D, Tot, Cap]) )).

% explain(+Level, +Zone-Days): WHY the zone got these days
explain_all(Level, Sched) :-
    format("~nWhy each zone got its days:~n"),
    forall(member(Z-Days, Sched), explain(Level, Z, Days)).

explain(Level, Z, Days) :-
    zone(Z, Type, Demand),
    min_days(Level, Type, Min),
    length(Days, N),
    format("  ~w is a ~w zone: level ~w requires >= ~w days, given ~w.~n",
           [Z, Type, Level, Min, N]),
    (   Type == hospital
    ->  format("    Hospitals are never reduced.~n")
    ;   true ),
    (   same_main(Z, Other)
    ->  format("    Shares a pipeline with ~w, so their days never overlap.~n", [Other])
    ;   true ),
    format("    Demand ~w m3 per supply day.~n", [Demand]).

% what changed when supply dropped
why_changed :-
    supply(S),
    format("Supply = ~w. Checking each level:~n", [S]),
    forall(between(0, 2, L),
        (   schedule_at(L, _)
        ->  format("  Level ~w: schedule exists~n", [L])
        ;   format("  Level ~w: NO schedule (rules too strict for this supply)~n", [L]) )).

% run a scenario with a different supply
scenario(S) :-
    retractall(supply(_)),
    assertz(supply(S)),
    report.

/* ---------- HOW TO RUN ----------
   $ swipl water_rationing.pl
   ?- scenario(1000).    % normal      -> level 0
   ?- scenario(900).     % shortage    -> level 1
   ?- scenario(800).     % severe      -> level 2
   ?- scenario(700).     % failure     -> no schedule
   ?- why_changed.       % which levels are feasible at current supply
   Rule check: edit a zone/3 fact (change demand) or add a zone and
   a new schedule is produced without touching any rule.
*/
