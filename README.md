#  Water Rationing Scheduler – Nairobi Estate

### A Prolog-Based Knowledge Representation and Reasoning System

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

---

## 1. Project Overview

Water scarcity is a significant challenge affecting households, businesses and essential public services in Nairobi and other parts of Kenya.

Due to limited water supply, water utilities sometimes introduce rationing schedules to distribute available water among different residential and public-service zones.

However, creating a fair rationing schedule is challenging because different zones have different water requirements and priorities.

This project presents a **Prolog-based Water Rationing Scheduler** that applies Knowledge Representation and Reasoning techniques to model water distribution across six zones in a Nairobi estate.

The system represents information about water zones, daily demand, priority users, shared pipelines and available water capacity using logical facts and rules.

It applies predefined constraints to determine whether a proposed water allocation satisfies the established rationing requirements.

The system also models different rationing levels to demonstrate how water allocation requirements change when the available supply decreases.

The main objective is to demonstrate how artificial intelligence and logical reasoning can support fair, consistent and explainable water distribution decisions.

---

## 2. Problem Statement

Piped water supply in Nairobi does not always meet the demand of all consumers. Consequently, water must sometimes be rationed among different zones.

The allocation process must consider several conditions:

1. Hospitals require a continuous water supply because of patient care, sanitation and infection prevention.
2. Schools require sufficient water for sanitation and normal learning activities.
3. Residential zones require fair access to available water.
4. The total daily water allocation must not exceed the available supply.
5. Zones sharing the same pipeline cannot receive water simultaneously.
6. No school or residential zone should experience three consecutive days without water.

Manually creating a schedule that satisfies all these conditions can be difficult and time-consuming.

This project applies Knowledge Representation and Reasoning to represent these conditions formally and establish a rule-based approach to water allocation.

---

## 3. Project Objectives

The main objectives are:

- To represent water rationing knowledge using predicate calculus.
- To define logical facts and rules using Prolog.
- To classify water zones into hospitals, schools and residential areas.
- To establish minimum weekly water supply requirements.
- To protect hospitals by ensuring they receive water every day.
- To enforce daily water capacity restrictions.
- To prevent simultaneous water allocation to zones sharing pipelines.
- To promote fairness by limiting consecutive days without water.
- To demonstrate how rationing rules change under different shortage conditions.
- To provide explainable reasoning through logical queries and results.

---

## 4. Scope and Assumptions

The project operates under the following assumptions:

1. The estate consists of six water distribution zones.
2. Each zone has a predefined daily water demand.
3. Every zone belongs to one category: hospital, school or residential.
4. The water supply is distributed over a seven-day weekly cycle.
5. The utility provides a predefined daily water capacity.
6. Some zones share the same distribution pipeline.
7. The numerical values used in the implementation are illustrative and can be replaced with actual utility data.
8. Water pressure, leakage, underground storage, borehole supply and water bowser distribution are outside the current implementation scope.

---

# 5. Knowledge Representation

Knowledge Representation is the process of organizing information about a particular problem in a form that a computer system can understand and reason with.

In this project, knowledge is represented using predicates, facts, logical relationships and constraints.

### 5.1 Definition of Predicates

The following predicates are used to represent the knowledge in the water rationing system.

| Predicate | Meaning |
|---|---|
| Zone(x) | x is a water zone. |
| Hospital(x) | x is a hospital zone. |
| School(x) | x is a school zone. |
| Residential(x) | x is a residential zone. |
| Demand(x,q) | Zone x requires q cubic metres of water daily. |
| Served(x,d) | Zone x receives water on day d. |
| Pipeline(x,y) | Zones x and y share a pipeline. |
| Capacity(d,c) | Available water capacity on day d is c. |
| SupplyDays(x,n) | Zone x receives water for n days per week. |

### 5.2 Logical Operators

The following logical operators are used in predicate calculus.

| Symbol | Meaning |
|---|---|
| ∀ | For all |
| ∃ | There exists |
| ∧ | AND |
| ∨ | OR |
| → | Implies |
| ¬ | NOT |

---

# 6. Predicate Calculus Rules

The following logical expressions represent the constraints governing water distribution.

### Rule 1: Every estate zone is a water zone.

For all x:

EstateZone(x) → Zone(x)

**Meaning:** Every zone belonging to the estate is recognized as a water zone.

### Rule 2: Hospitals receive water every day.

For all x and d:

Hospital(x) → Served(x,d)

Where d belongs to Monday, Tuesday, Wednesday, Thursday, Friday, Saturday and Sunday.

**Meaning:** Every hospital zone must receive water on all seven days of the week.

### Rule 3: Schools receive minimum supply days.

Normal rationing:

For all x: School(x) → SupplyDays(x,n) AND n >= 5

Shortage:

For all x: School(x) → SupplyDays(x,n) AND n >= 4

Severe shortage:

For all x: School(x) → SupplyDays(x,n) AND n >= 3

**Meaning:** School zones receive at least five, four or three days of water depending on the rationing level.

### Rule 4: Residential zones receive minimum supply days.

Normal rationing:

For all x: Residential(x) → SupplyDays(x,n) AND n >= 3

Shortage:

For all x: Residential(x) → SupplyDays(x,n) AND n >= 2

Severe shortage:

For all x: Residential(x) → SupplyDays(x,n) AND n >= 1

**Meaning:** Residential zones are guaranteed minimum water supply days even during shortages.

### Rule 5: Daily water demand must not exceed capacity.

For all d:

SUM of Demand(x) for all zones served on day d <= Capacity(d)

**Meaning:** The total water allocated to all zones on any particular day must not exceed the available water capacity.

### Rule 6: Zones sharing a pipeline cannot receive water simultaneously.

For all x, y and d:

Pipeline(x,y) → NOT (Served(x,d) AND Served(y,d))

**Meaning:** If two zones share a pipeline, they cannot both receive water on the same day.

### Rule 7: No school or residential zone should go three consecutive days without water.

For all x and d:

(School(x) OR Residential(x)) →

(Served(x,d) OR Served(x,d+1) OR Served(x,d+2))

**Meaning:** Every three consecutive days must contain at least one day of water supply for school and residential zones.

---

# 7. Rationing Levels

The system uses three rationing levels to represent different water supply conditions.

| Rationing Level | Situation | Hospital | School | Residential |
|---|---|---:|---:|---:|
| Level 0 | Normal supply | 7 days | 5 days | 3 days |
| Level 1 | Water shortage | 7 days | 4 days | 2 days |
| Level 2 | Severe shortage | 7 days | 3 days | 1 day |

### Explanation

**Level 0 – Normal Rationing**

When sufficient water is available, schools receive at least five days of supply while residential zones receive at least three days.

**Level 1 – Shortage**

When water availability decreases, school supply is reduced to four days and residential supply to two days.

**Level 2 – Severe Shortage**

During severe shortages, school supply is reduced to three days and residential supply to one day.

Hospitals maintain their seven-day supply requirement at every rationing level.

The system therefore gives priority to essential public services while adjusting the allocation requirements for other zones.

---

# 8. Prolog Implementation

Prolog is a declarative programming language commonly used in artificial intelligence and Knowledge Representation and Reasoning.

Unlike procedural programming languages, Prolog represents knowledge through facts and rules and uses logical inference to answer queries.

In this project:

- Facts represent known information about the estate.
- Rules represent the conditions governing water distribution.
- Queries allow the system to reason about the available knowledge.
- The Prolog inference mechanism determines whether a particular condition can be satisfied.

### 8.1 Prolog Facts

The following facts describe the six zones, their classifications, daily water demands, shared pipelines and available capacity.

```prolog
% =====================================
% WATER RATIONING SYSTEM
% =====================================

% Zones in the estate

zone(embakasi).
zone(kibera).
zone(upper_hill).
zone(karen).
zone(westlands).
zone(roysambu).


% Types of zones

hospital(upper_hill).

school(karen).

residential(embakasi).
residential(kibera).
residential(westlands).
residential(roysambu).


% Daily water demand (cubic metres)

demand(embakasi, 250).
demand(kibera, 200).
demand(upper_hill, 300).
demand(karen, 150).
demand(westlands, 180).
demand(roysambu, 220).


% Shared pipelines

shared_pipeline(embakasi, kibera).
shared_pipeline(karen, westlands).


% Daily water capacity

capacity(1000).
```

**Note:** The zone names, demand values and pipeline relationships are illustrative test data used to demonstrate the system. They should be replaced with actual project data where available.

### 8.2 Prolog Rules

**Rule 1: Identify the type of a zone.**

```prolog
zone_type(X, hospital) :-
    hospital(X).

zone_type(X, school) :-
    school(X).

zone_type(X, residential) :-
    residential(X).
```

This rule identifies the classification of a particular zone.

**Rule 2: Define minimum supply days.**

```prolog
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
```

This rule stores the minimum water supply requirements for each category of zone at different rationing levels.

**Rule 3: Check minimum supply days.**

```prolog
enough_days(Zone, Days, Level) :-
    zone_type(Zone, Type),
    minimum_days(Type, Level, Minimum),
    Days >= Minimum.
```

This rule checks whether a zone has received its required minimum number of supply days.

**Rule 4: Check daily water capacity.**

```prolog
within_capacity(TotalDemand) :-
    capacity(Maximum),
    TotalDemand =< Maximum.
```

This rule ensures that the total water demand does not exceed the available capacity.

**Rule 5: Check shared pipeline conflicts.**

```prolog
pipeline_conflict(X, Y) :-
    shared_pipeline(X, Y).

pipeline_conflict(X, Y) :-
    shared_pipeline(Y, X).
```

This rule identifies zones that share the same water distribution pipeline.

**Rule 6: Check whether two zones can receive water together.**

```prolog
can_supply_together(X, Y) :-
    \+ pipeline_conflict(X, Y).
```

This rule succeeds when the two zones do not have a recorded shared-pipeline conflict.

---

# 9. Example Trials and Expected Results

The following trials demonstrate how the Prolog knowledge base answers queries and applies the water rationing rules.

They can be executed in the SWI-Prolog environment after loading the program.

### Trial 1: Identify a Hospital Zone

**Query:**

```prolog
?- hospital(upper_hill).
```

**Expected Output:**

```prolog
true.
```

**Explanation:**

The system confirms that Upper Hill is classified as a hospital zone.

This demonstrates how Prolog uses stored facts to identify the category of a particular zone.

### Trial 2: Identify a Residential Zone

**Query:**

```prolog
?- residential(embakasi).
```

**Expected Output:**

```prolog
true.
```

**Explanation:**

The system confirms that Embakasi is a residential zone.

### Trial 3: Determine the Type of a Zone

**Query:**

```prolog
?- zone_type(karen, Type).
```

**Expected Output:**

```prolog
Type = school.
```

**Explanation:**

The system uses the zone classification rules to determine that Karen belongs to the school category.

### Trial 4: Check Minimum Supply Days Under Normal Rationing

**Query:**

```prolog
?- enough_days(embakasi, 3, 0).
```

**Expected Output:**

```prolog
true.
```

**Explanation:**

Embakasi is a residential zone.

Under normal rationing, residential zones require at least three supply days per week.

Since the allocated three days satisfy the requirement, Prolog returns true.

### Trial 5: Check Minimum Supply Days During a Shortage

**Query:**

```prolog
?- enough_days(embakasi, 2, 1).
```

**Expected Output:**

```prolog
true.
```

**Explanation:**

During a water shortage, residential zones require at least two supply days per week.

The allocated two days satisfy the requirement.

### Trial 6: Check Minimum Supply Days During Severe Shortage

**Query:**

```prolog
?- enough_days(embakasi, 1, 2).
```

**Expected Output:**

```prolog
true.
```

**Explanation:**

During severe shortage conditions, residential zones require at least one supply day per week.

The system confirms that the allocation satisfies the minimum requirement.

### Trial 7: Test an Invalid Supply Allocation

**Query:**

```prolog
?- enough_days(embakasi, 2, 0).
```

**Expected Output:**

```prolog
false.
```

**Explanation:**

Embakasi is a residential zone and requires at least three supply days under normal rationing.

An allocation of two days violates the minimum supply requirement.

Therefore, Prolog returns false.

### Trial 8: Check Available Water Capacity

**Query:**

```prolog
?- within_capacity(900).
```

**Expected Output:**

```prolog
true.
```

**Explanation:**

The available daily capacity is 1,000 cubic metres.

A total demand of 900 cubic metres is within the available capacity.

### Trial 9: Test Water Capacity Exceeding the Limit

**Query:**

```prolog
?- within_capacity(1200).
```

**Expected Output:**

```prolog
false.
```

**Explanation:**

A demand of 1,200 cubic metres exceeds the available capacity of 1,000 cubic metres.

The system rejects this allocation because it violates the daily capacity constraint.

### Trial 10: Identify Shared Pipeline Conflicts

**Query:**

```prolog
?- pipeline_conflict(embakasi, kibera).
```

**Expected Output:**

```prolog
true.
```

**Explanation:**

Embakasi and Kibera share the same pipeline.

The system identifies a conflict because the two zones cannot receive water simultaneously.

### Trial 11: Check Whether Two Zones Can Receive Water Together

**Query:**

```prolog
?- can_supply_together(embakasi, kibera).
```

**Expected Output:**

```prolog
false.
```

**Explanation:**

Since Embakasi and Kibera share a pipeline, they cannot receive water simultaneously.

The system therefore returns false.

### Trial 12: Check Two Zones Without a Shared Pipeline

**Query:**

```prolog
?- can_supply_together(embakasi, roysambu).
```

**Expected Output:**

```prolog
true.
```

**Explanation:**

There is no recorded shared-pipeline relationship between Embakasi and Roysambu.

Therefore, the pipeline restriction does not prevent them from receiving water together.

This result only confirms pipeline compatibility; daily water capacity must still be checked separately.

---

# 10. Testing and Evaluation

The system can be evaluated using different rationing scenarios.

| Test Scenario | Input | Expected Result |
|---|---|---|
| Normal residential allocation | 3 days at Level 0 | Valid |
| Insufficient normal allocation | 2 days at Level 0 | Invalid |
| Residential shortage allocation | 2 days at Level 1 | Valid |
| Severe shortage allocation | 1 day at Level 2 | Valid |
| Hospital allocation | 7 days at Level 0 | Valid |
| Water demand within capacity | 900 m³ | Valid |
| Water demand above capacity | 1,200 m³ | Invalid |
| Shared pipeline conflict | Embakasi and Kibera | Conflict detected |
| No recorded pipeline conflict | Embakasi and Roysambu | No conflict detected |

### Evaluation

The test cases demonstrate that the Prolog knowledge base can:

1. Identify the different categories of water zones.
2. Determine the minimum supply requirements under different rationing levels.
3. Reject allocations that do not satisfy minimum supply requirements.
4. Identify water demand exceeding the available capacity.
5. Detect conflicts between zones sharing pipelines.
6. Distinguish between valid and invalid conditions using logical queries.

The tests demonstrate individual constraint checks. A complete weekly scheduling evaluation would additionally require testing the combined constraints against an actual seven-day allocation.

---

# 11. How to Install and Run the Project

### Requirements

- SWI-Prolog
- A computer running Windows, Linux or macOS.
- The project source file.

### Step 1: Install SWI-Prolog

Download and install SWI-Prolog from:

https://www.swi-prolog.org/

### Step 2: Clone the Repository

```bash
git clone https://github.com/YOUR-USERNAME/The-group-xxx1-2025-B-Knowledge-Representation-and-Reasoning.git
```

Replace YOUR-USERNAME with the actual GitHub username.

### Step 3: Open the Project

Navigate to the downloaded project folder and locate the Prolog source file.

The source file should have the `.pl` extension.

Example:

```text
water_rationing.pl
```

### Step 4: Load the Program

Open SWI-Prolog and load the source file:

```prolog
?- consult('water_rationing.pl').
```

Alternatively:

```prolog
?- [water_rationing].
```

### Step 5: Execute Queries

You can now execute the example queries provided in Section 9.

For example:

```prolog
?- enough_days(embakasi, 3, 0).
```

SWI-Prolog should return:

```prolog
true.
```

---

# 12. Advantages of the Approach

The Prolog-based approach offers several advantages.

**1. Declarative Knowledge Representation**

The system represents knowledge using facts and rules rather than requiring every decision to be manually programmed as a sequence of instructions.

**2. Consistency**

The same logical rules are applied whenever a query is executed, reducing arbitrary allocation decisions.

**3. Flexibility**

Rationing requirements can be modified by changing the facts and rules in the knowledge base.

**4. Priority Protection**

Hospitals maintain their seven-day supply requirement across all three rationing levels.

**5. Explainability**

The system uses identifiable facts and rules, making it easier to understand why a particular condition succeeds or fails.

**6. Reusability**

The knowledge base can be adapted to other estates or towns by changing the zone information, demand values and available capacity.

---

# 13. Limitations and Future Improvements

Although the system demonstrates the application of Knowledge Representation and Reasoning, several improvements can be introduced.

### Current Limitations

- The water demand values are illustrative rather than actual measured utility data.
- The current implementation defines individual constraints but does not yet integrate them into a complete automatic weekly schedule generator.
- Water pressure and pipeline flow rates are not modelled.
- Leakage and unexpected infrastructure failures are not considered.
- The current model uses a fixed weekly rationing cycle.

### Future Improvements

1. Implement an automatic weekly scheduling algorithm using Prolog constraint-solving capabilities.
2. Integrate real water consumption and utility supply data.
3. Introduce dynamic scheduling when water availability changes.
4. Develop a graphical interface for displaying weekly water allocation.
5. Introduce an explanation component that identifies which constraints caused a proposed schedule to fail.
6. Extend the system to support multiple estates and water distribution networks.

---

# 14. Why This Project Is Relevant to Computer Science

This project demonstrates several important Computer Science concepts.

**Artificial Intelligence:** Prolog uses logical reasoning to evaluate facts and rules.

**Knowledge Representation:** Real-world information about water zones, demand and distribution is represented formally.

**Constraint Satisfaction Problems:** Water allocation involves finding solutions that satisfy several conditions simultaneously.

**Declarative Programming:** The system describes the conditions that must hold rather than specifying every procedural step.

**Decision Support Systems:** Logical reasoning can support transparent and consistent resource allocation decisions.

**Responsible Computing:** The system considers fairness and priority when distributing a limited public resource.

---

# 15. Conclusion

The Water Rationing Scheduler demonstrates how Knowledge Representation and Reasoning can be applied to a real-world challenge affecting communities in Nairobi.

Through predicate calculus, the problem is represented using formal logical expressions that describe the relationships, priorities and constraints involved in water distribution.

Prolog provides an implementation environment where these facts and rules can be stored, evaluated and queried using logical inference.

The different rationing levels demonstrate how allocation requirements can change when water availability decreases, while maintaining the priority given to hospitals.

Overall, the project illustrates the importance of artificial intelligence, declarative programming and constraint-based reasoning in developing explainable solutions to resource allocation problems.

**The ultimate goal is to demonstrate how computer science can contribute to fairer, more transparent and more reliable access to essential resources such as water.**

---

## 16. Project Information

| Item | Details |
|---|---|
| Project Name | Water Rationing Scheduler |
| Group | The-group-xxx1-2025-B |
| Unit | Knowledge Representation and Reasoning |
| Programming Language | Prolog |
| Implementation Environment | SWI-Prolog |
| File Extension | `.pl` |
| Main Concepts | Predicate Calculus, Logic Programming, Constraint Satisfaction |
| Application Area | Water Resource Management |
| Location | Nairobi, Kenya |

---

**Developed as an academic project for Knowledge Representation and Reasoning.**
