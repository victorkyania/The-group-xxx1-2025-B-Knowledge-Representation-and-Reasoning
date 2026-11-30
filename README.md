# Water Rationing Scheduler – Nairobi Estate

### A Prolog Constraint-Solving Version (CLP(FD)) with Explanations

**Unit:** Knowledge Representation and Reasoning  
**Academic Year:** 2025  
**Group:** The-group-xxx1-2025-B  
## Group members  :   
                    Victor Kyania — C026-01-0921/2025
                    Mathew Kibet Mutai — C026-01-0961/2025
                    Namvula Hamisi — C026-01-0941/2025
                    Roy Waititu — C026-01-0931/2025
                 
**Programming Language:** Prolog  
**Prolog Environment:** SWI-Prolog  
**Project Type:** Constraint-Based Knowledge Representation and Reasoning

**Language:** Prolog (SWI-Prolog)

**Main file:** `water_rationing.pl`

---

## 1. What This Version Adds

The original version of this project is a **checker**. You hand it a proposed
allocation ("Embakasi gets 3 days") and it answers `true` or `false`. It never
produces a schedule itself, and the README says so under _Limitations_:

> The current implementation defines individual constraints but does not yet
> integrate them into a complete automatic weekly schedule generator.

This version is the **generator** that closes that gap. You give it the estate
and the water supply, and it **builds a complete 7-day schedule**, relaxes the
rules automatically if the supply is too low, and **explains** its result.

|                          | Original (checker)                                              | This version (generator)       |
| ------------------------ | --------------------------------------------------------------- | ------------------------------ |
| Question it answers      | "Is this allocation valid?"                                     | "What allocation is valid?"    |
| Output                   | `true` / `false`                                                | A full weekly timetable        |
| Zone data                | `zone/1`, `hospital/1`, `school/1`, `residential/1`, `demand/2` | One fact: `zone/3`             |
| Constraints              | Checked one at a time by hand                                   | All solved together by CLP(FD) |
| "No long dry spell" rule | Written in logic (Rule 7), not implemented                      | Implemented (constraint C2)    |
| Shortage levels          | Chosen manually                                                 | Tried automatically, 0 → 1 → 2 |
| Explanations             | Reading the rules yourself                                      | Printed by `report/0`          |
| Changing the supply      | Edit the file                                                   | `scenario(900).`               |

**What stays the same.** The ideas come from the original design: the three
rationing levels, the minimum-days table, hospitals always served, and the
shared-pipeline rule. This version builds on them rather than replacing them.

> **Note on the data.** The two versions use different illustrative zones and
> demands. This version has six zones, one hospital, two schools and three
> residential zones, with `embakasi` and `kibra` sharing a pipeline.
> The numbers are made up for demonstration and can be replaced with real
> utility data.

---

## 2. Quick Start

Install SWI-Prolog from <https://www.swi-prolog.org/>, then:

```bash
swipl water_rationing.pl
```

```prolog
?- scenario(1000).    % normal supply   -> schedule at level 0
?- scenario(900).     % shortage        -> schedule at level 1
?- scenario(800).     % severe shortage -> schedule at level 2
?- scenario(700).     % not enough      -> no schedule
?- why_changed.       % which levels are feasible at the current supply
```

Each `scenario(N)` replaces the daily supply with `N` and prints a report.

---

## 3. The Facts (What Is True About the Estate)

```prolog
% zone(Name, Type, DailyDemand)
zone(upper_hill, hospital,    450).
zone(kilimani,   school,      200).
zone(langata,    school,      150).
zone(kasarani,   residential, 250).
zone(embakasi,   residential, 200).
zone(kibra,      residential, 150).

shared_main(embakasi, kibra).   % fed by the same pipeline
supply(1000).                   % cubic metres available per day
day(1). day(2). day(3). day(4). day(5). day(6). day(7).
```

---

## 4. Concepts Explained

Each concept below says **what it is**, **why it is used here**, and
**where it appears in the code**.

### 4.1 One fact instead of four: `zone/3`

The original stored one zone across several facts:

```prolog
zone(upper_hill).
hospital(upper_hill).
demand(upper_hill, 300).
```

This version keeps everything about a zone in **one fact**:

```prolog
zone(upper_hill, hospital, 450).
```

**Why:** to add a zone you write one line instead of three, and you cannot
forget one of them. The number after the predicate name (`zone/3`) is the
**arity**, meaning how many arguments it takes. Prolog treats `zone/1` and
`zone/3` as completely different predicates.

You can still ask any question by leaving a slot as a variable (a name that
starts with a capital letter). Prolog fills it in by **unification**, which
means matching the pattern against the facts:

```prolog
?- zone(kilimani, Type, Demand).
Type = school,
Demand = 200.

?- zone(Name, hospital, _).        % _ means "I don't care about this one"
Name = upper_hill.
```

### 4.2 Dynamic facts: `:- dynamic supply/1`

Normally Prolog facts are fixed once the file is loaded. This line:

```prolog
:- dynamic supply/1, zone/3.
```

says these facts **may change while the program runs**. That is how
`scenario/1` works:

```prolog
scenario(S) :-
    retractall(supply(_)),    % delete the old supply fact
    assertz(supply(S)),       % add a new one
    report.
```

**Why:** it lets you test "what if the supply drops?" without editing the file.

### 4.3 Rules that run both ways: `same_main/2`

A fact like `shared_main(embakasi, kibra)` only reads one direction. We want
to treat the pair as the same regardless of order, so there are two clauses:

```prolog
same_main(A, B) :- shared_main(A, B).
same_main(A, B) :- shared_main(B, A).
```

Prolog tries the first clause and, if more answers are wanted, the second.
This is the same trick as `pipeline_conflict/2` in the original.

### 4.4 Checking vs. generating (the big idea)

Suppose you want a schedule where every zone's days satisfy several rules.

**Approach A, generate and test (the original style).** Guess a schedule,
check it, throw it away if it fails, guess again. A week has 7 days and each
zone is on or off each day, so one zone has 2⁷ = 128 patterns. Six zones give
128⁶, about 4.4 × 10¹² combinations. Far too many to try blindly.

**Approach B, constraint programming (this version).** Describe the rules
first and let a **solver** rule out impossible choices _before_ trying them.
SWI-Prolog's `clpfd` library does exactly this.

```prolog
:- use_module(library(clpfd)).
```

`CLP(FD)` stands for _Constraint Logic Programming over Finite Domains_. A
finite domain is a small set of allowed whole numbers, here 0 and 1.

### 4.5 The model: seven 0/1 switches per zone

For each zone we create a list of 7 **unknowns**, one per day:

```
upper_hill: [F1, F2, F3, F4, F5, F6, F7]
1 = water supplied that day
0 = no water that day
```

```prolog
zone_flags(Z, Z-Flags) :-
    length(Flags, 7),     % make a list of 7 unknowns
    Flags ins 0..1.       % each one must be 0 or 1
```

`ins` is the CLP(FD) way of saying "each of these is in the range 0 to 1".
The pair `Z-Flags` is just a way to attach a zone name to its list. The
whole thing is called the **table**.

Nothing has been decided yet. The unknowns are just waiting for the
constraints.

### 4.6 Constraints: `#>=`, `#=<`, `sum/3`

Normal Prolog arithmetic (`>=`, `is`) needs numbers it already knows.
CLP(FD) operators start with `#` and work **even when values are unknown**.
They record a rule and shrink the possibilities.

```prolog
sum(Flags, #>=, Min)     % the 7 flags must add up to at least Min
X + Y #=< 1              % X and Y cannot both be 1
```

You can try this by hand:

```prolog
?- X in 0..1, Y in 0..1, X + Y #=< 1, X #= 1.
X = 1,
Y = 0.
```

Prolog worked out that `Y` must be 0 without being told.

### 4.7 The four constraints

The original README wrote these as predicate calculus (Rules 3 to 7). Here each
one is a Prolog predicate. The mapping:

| Constraint                   | Predicate                | Original rule it implements |
| ---------------------------- | ------------------------ | --------------------------- |
| **C1** minimum days per week | `c1_min_days/3`          | Rules 3 and 4               |
| **C2** no long dry spell     | `c2_no_long_dry_spell/2` | Rule 7                      |
| **C3** daily capacity        | `c3_capacity/1`          | Rule 5                      |
| **C4** shared pipeline       | `c4_shared_main/1`       | Rule 6                      |

Rule 2 (hospitals served every day) is covered by C1, because
`min_days(_, hospital, 7)` forces all seven flags to 1.

**C1: minimum days.** Look up the zone's type, then the minimum for that
level, then require the flags to add up to at least that number:

```prolog
c1_min_days(Level, Zone, Flags) :-
    zone(Zone, Type, _),
    min_days(Level, Type, Min),
    sum(Flags, #>=, Min).
```

**C3: capacity.** For each day, add up `Demand × Flag` for every zone and
require the total to stay within the supply. A flag of 0 contributes nothing,
so only supplied zones count.

**C4: shared pipeline.** For each pipeline pair, on every day the two flags
add up to at most 1:

```prolog
at_most_one(X, Y) :- X + Y #=< 1.
```

This runs across both zones' lists at once with `maplist(at_most_one, FA, FB)`,
which pairs the first flag of each, then the second, and so on.

### 4.8 C2: no long dry spell, and why it wraps around

C1 alone has a weakness. A residential zone with a 3-day minimum could be
given days 1, 2, 3 and then go **four days with no water** (days 4 to 7).
The original README spotted this as Rule 7 but never enforced it.

C2 fixes it with a **sliding window**: if the longest allowed dry run is
`Max` days, then **every window of `Max + 1` consecutive days must contain at
least one supply day.**

| Level | `max_dry` | Window checked           |
| ----- | --------- | ------------------------ |
| 0     | 2         | every 3 consecutive days |
| 1     | 3         | every 4 consecutive days |
| 2     | 6         | every 7 consecutive days |

The week **repeats**, so Sunday is followed by Monday. Windows that run past
day 7 must wrap around to day 1. That is what `mod` does:

```prolog
window(Start, Len, Idx) :-
    Last is Start + Len - 1,
    findall(D, ( between(Start, Last, X), D is ((X - 1) mod 7) + 1 ), Idx).
```

For example, a window of length 3 starting at day 6 covers days 6, 7 and 1:

```prolog
?- window(6, 3, Idx).
Idx = [6, 7, 1].
```

Without wrap-around, a zone served only on days 1 to 3 would look fine even
though it waits four days between Wednesday and the next Monday.

**Why `max_dry` is relaxed with the level.** At level 2 a residential zone
gets only **1** supply day per week. Seven days with one supply day always
leaves a 6-day dry spell, so a stricter dry-spell limit would contradict the
minimum-days rule and no schedule could ever exist. Both rules are relaxed
together.

### 4.9 Search: `labeling`

After the constraints are posted, the unknowns are narrowed but may not all
be decided. **Labeling** is the step where Prolog actually tries values:

```prolog
labeling([ff], AllVars)
```

`ff` means _first-fail_: try the variable with the fewest remaining options
first. Dead ends are found sooner, so the search is much faster. If a choice
leads to a contradiction, Prolog automatically **backtracks** (undoes it and
tries another).

The overall pattern is:

```
declare unknowns  ->  post constraints  ->  labeling (search)
```

### 4.10 Higher-order helpers: `maplist`, `findall`, `forall`, `between`

These do looping, which Prolog has no `for` keyword for.

| Predicate              | What it does                                           | Example in the file                 |
| ---------------------- | ------------------------------------------------------ | ----------------------------------- |
| `between(1, 3, X)`     | Counts X through 1, 2, 3 on backtracking               | `between(0, 2, Level)`              |
| `maplist(P, L)`        | Calls `P` on every item of `L`                         | `maplist(zone_rules(Level), Table)` |
| `findall(X, Goal, L)`  | Collects every `X` that satisfies `Goal` into list `L` | collecting a zone's supply days     |
| `forall(Cond, Action)` | Does `Action` for every `Cond`                         | printing each row                   |

Collecting the supply days of a zone from its flags:

```prolog
findall(D, nth1(D, Flags, 1), Days)
```

`nth1(D, Flags, 1)` finds each position `D` (counting from 1) where the flag
is `1`. `findall` gathers those positions, for example `[3, 4, 5, 6, 7]`.

### 4.11 A gotcha worth knowing: lambdas and constraints

You may see `[X,Y]>>Goal` in some Prolog code. This is an anonymous predicate
from the `yall` library. It **copies** any variable that is still unknown
when the lambda is called. Our flags are unknowns carrying constraints, so a
lambda would silently apply the constraint to _copies_ and the real flags
would stay unconstrained.

An earlier draft of this file did exactly that for C2, and the program ran
without any error while ignoring the dry-spell rule. The fix is a small named
helper:

```prolog
flag_at(Flags, I, F) :- nth1(I, Flags, F).
```

**Lesson:** when working with CLP(FD) variables, prefer ordinary named
predicates over lambdas, and always verify the result against the rule.

### 4.12 Graceful degradation: `solve/2`, backtracking and the cut

```prolog
solve(Level, Schedule) :-
    between(0, 2, Level),
    schedule_at(Level, Schedule),
    !.
```

Reading it:

1. `between(0, 2, Level)` proposes level 0 first.
2. `schedule_at(Level, Schedule)` tries to build a schedule at that level.
3. If it **fails** (the constraints are impossible), Prolog backtracks and
   `between` proposes level 1, then level 2.
4. The `!` (**cut**) means "commit to the first level that worked". Without it
   Prolog would offer further levels on backtracking, giving worse schedules
   when a better one was already found.

This is the "relax the rules step by step" idea from the original README's
Rationing Levels section, now done automatically.

### 4.13 Explanations and formatted output

`report/0` is an if-then-else:

```prolog
(   solve(Level, Sched)
->  ... print the schedule and the reasons ...
;   ... print "No feasible schedule" ...
)
```

`format/2` prints text. A few directives used:

| Directive | Meaning                 |
| --------- | ----------------------- | -------------------------------------------------- |
| `~w`      | Print the next argument |
| `~n`      | New line                |
| `~t~14    | `                       | Pad with spaces up to column 14 (aligns the table) |

`explain/3` prints **why** each zone got its days, by quoting the same facts
and rules that produced the schedule (type, required minimum, pipeline
partner, demand). This is the _explainability_ goal from the original
README, now implemented.

---

## 5. Example Runs

### Run 1: Normal supply

```prolog
?- scenario(1000).
```

```
Daily supply: 1000 cubic metres
Schedule found at level 0 (normal rationing)

  upper_hill  hospital      days [1,2,3,4,5,6,7]
  kilimani    school        days [3,4,5,6,7]
  langata     school        days [2,3,4,6,7]
  kasarani    residential   days [1,2,5]
  embakasi    residential   days [1,4,7]
  kibra       residential   days [2,3,6]

Water used per day:
  Day 1: 900 of 1000
  Day 2: 1000 of 1000
  Day 3: 950 of 1000
  Day 4: 1000 of 1000
  Day 5: 900 of 1000
  Day 6: 950 of 1000
  Day 7: 1000 of 1000
```

How to read it:

- `upper_hill` (hospital) gets all 7 days.
- `embakasi` (1, 4, 7) and `kibra` (2, 3, 6) **never share a day**, because they
  share a pipeline.
- No residential zone waits more than 2 days in a row, including across the
  Sunday-to-Monday wrap.
- No day goes above 1000.

The exact schedule may differ in another SWI-Prolog version. Many valid
schedules exist, and the solver returns the first one it finds. What must
always hold is that all constraints are satisfied.

### Run 2: A shortage

```prolog
?- scenario(900).
```

```
Schedule found at level 1 (shortage)
```

At 900, no level-0 schedule fits, so `solve/2` automatically falls back to
level 1. Schools drop to 4 days and residential zones to 2.

### Run 3: Severe shortage

```prolog
?- scenario(800).
```

```
Schedule found at level 2 (severe shortage)
```

Each residential zone gets a single day, and the hospital still gets all 7.

### Run 4: Not enough water

```prolog
?- scenario(700).
```

```
No feasible schedule even at level 2.
Request extra supply or use bowsers.
```

The hospital takes 450 every day, leaving only 250. That is enough for just
one other zone per day (the smallest zone needs 150, and two zones never fit
together). Level 2 still needs 9 zone-days (3 + 3 for the schools and 1 + 1 + 1
for the residential zones), but a week has only 7 days. The program says so
instead of printing a bad schedule.

### Run 5: Which levels are feasible?

```prolog
?- scenario(800), why_changed.
```

```
Supply = 800. Checking each level:
  Level 0: NO schedule (rules too strict for this supply)
  Level 1: NO schedule (rules too strict for this supply)
  Level 2: schedule exists
```

---

## 6. Testing Scenarios

| Test                 | Command                       | Expected result                             |
| -------------------- | ----------------------------- | ------------------------------------------- |
| Normal supply        | `scenario(1000).`             | Schedule at level 0                         |
| Supply drops         | `scenario(900).`              | Schedule at level 1                         |
| Severe shortage      | `scenario(800).`              | Schedule at level 2                         |
| Insufficient supply  | `scenario(700).`              | "No feasible schedule"                      |
| Hospital protected   | any successful scenario       | `upper_hill` has all 7 days                 |
| Pipeline respected   | any successful scenario       | `embakasi` and `kibra` never share a day    |
| Capacity respected   | any successful scenario       | Every "Water used per day" line is ≤ supply |
| Feasibility by level | `scenario(800), why_changed.` | Only level 2 feasible                       |

**Change test (no rule edits needed).** Because the data is separate from the
rules, you can change a zone and re-run:

```prolog
?- retract(zone(kasarani, residential, 250)),
   assertz(zone(kasarani, residential, 400)),
   scenario(1000).
```

A new schedule is produced without touching any constraint. With the larger
demand, level 0 no longer fits within 1000, so the solver falls back to
level 1 on its own.

---

## 7. How the Pieces Fit Together

```
 FACTS                zone/3, shared_main/2, supply/1, day/1
   │
 RULES                min_days/3, max_dry/2, same_main/2
   │
 CONSTRAINTS          c1_min_days, c2_no_long_dry_spell,
   │                  c3_capacity, c4_shared_main      (CLP(FD))
   │
 REASONING            make_table -> schedule_at (labeling) -> solve (levels)
   │
 REPORTING            report, explain, why_changed, scenario
```

Reading the file top to bottom follows this same order.

---

## 8. Limitations and Future Work

- Demands and supply are illustrative, not measured utility data.
- Water pressure, leakage and storage are not modelled.
- The solver returns the **first** valid schedule, not the _fairest_ one.
  Optimising fairness (for example, spreading supply days evenly) could be
  added with `labeling([min(Cost)], Vars)`.
- The cycle is a fixed 7-day week.
- Each day is all-or-nothing per zone, with no partial supply.

---

## 9. Glossary

| Term                       | Plain-English meaning                                        |
| -------------------------- | ------------------------------------------------------------ |
| **Fact**                   | Something stated to be true, e.g. `supply(1000).`            |
| **Rule**                   | "This is true if those are true", written with `:-`          |
| **Predicate / arity**      | A relation name and its argument count, e.g. `zone/3`        |
| **Variable**               | A name starting with a capital letter that Prolog fills in   |
| **Unification**            | Matching a pattern against a fact to bind variables          |
| **Backtracking**           | Undoing a choice and trying another when something fails     |
| **Cut (`!`)**              | Commit to the choices made so far, with no more backtracking |
| **Dynamic predicate**      | Facts that can be added or removed while running             |
| **CLP(FD)**                | Library for constraints over whole numbers                   |
| **Domain**                 | The set of values a variable may take, e.g. `0..1`           |
| **Constraint**             | A rule on unknowns, e.g. `X + Y #=< 1`                       |
| **Labeling**               | Trying actual values after constraints are in place          |
| **Cyclic / wrap-around**   | Treating Sunday as followed by Monday                        |
| **Degradation (relaxing)** | Loosening requirements when the full rules can't be met      |
