% =====================================
% WATER RATIONING SYSTEM
% KNOWLEDGE REPRESENTATION AND REASONING
% =====================================

% 1. ZONES IN THE ESTATE

zone(embakasi).
zone(kibera).
zone(upper_hill).
zone(karen).
zone(westlands).
zone(roysambu).


% 2. TYPES OF ZONES

hospital(upper_hill).

school(karen).

residential(embakasi).
residential(kibera).
residential(westlands).
residential(roysambu).


% 3. DAILY WATER DEMAND (CUBIC METRES)

demand(embakasi, 250).
demand(kibera, 200).
demand(upper_hill, 300).
demand(karen, 150).
demand(westlands, 180).
demand(roysambu, 220).


% 4. SHARED PIPELINES

shared_pipeline(embakasi, kibera).
shared_pipeline(karen, westlands).


% 5. DAILY WATER CAPACITY

capacity(1000).


% =====================================
% PROLOG RULES
% =====================================

% RULE 1: IDENTIFY ZONE TYPES

zone_type(X, hospital) :-
    hospital(X).

zone_type(X, school) :-
    school(X).

zone_type(X, residential) :-
    residential(X).


% RULE 2: MINIMUM SUPPLY DAYS

% Normal rationing - Level 0

minimum_days(hospital, 0, 7).
minimum_days(school, 0, 5).
minimum_days(residential, 0, 3).

% Shortage - Level 1

minimum_days(hospital, 1, 7).
minimum_days(school, 1, 4).
minimum_days(residential, 1, 2).

% Severe shortage - Level 2

minimum_days(hospital, 2, 7).
minimum_days(school, 2, 3).
minimum_days(residential, 2, 1).


% RULE 3: CHECK MINIMUM SUPPLY DAYS

enough_days(Zone, Days, Level) :-
    zone_type(Zone, Type),
    minimum_days(Type, Level, Minimum),
    Days >= Minimum.


% RULE 4: CHECK DAILY WATER CAPACITY

within_capacity(TotalDemand) :-
    capacity(Maximum),
    TotalDemand =< Maximum.


% RULE 5: CHECK SHARED PIPELINE CONFLICTS

pipeline_conflict(X, Y) :-
    shared_pipeline(X, Y).

pipeline_conflict(X, Y) :-
    shared_pipeline(Y, X).


% RULE 6: CHECK IF TWO ZONES CAN SHARE
% WATER SUPPLY ON THE SAME DAY

can_supply_together(X, Y) :-
    \+ pipeline_conflict(X, Y).


% =====================================
% END OF PROGRAM
% =====================================