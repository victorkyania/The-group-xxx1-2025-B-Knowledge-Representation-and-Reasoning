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
