# The-group-xxx1-2025-B-Knowledge-Representation-and-Reasoning
Prolog-based water rationing scheduler for a Nairobi estate. It builds a fair weekly schedule, always protects hospitals and schools, and explains what changed when supply drops.

# PREDICATE CALCULUS: WATER RATIONING SCHEDULE

Predicate calculus is a formal knowledge representation technique used to represent facts, relationships and rules using predicates, variables, logical operators and quantifiers.

In this problem,therefore  predicate calculus is used to represent the conditions that must be satisfied when allocating water to six zones in a Nairobi estate.

Zone(x) - x is a water zone.  
Hospital(x) - x is a hospital zone.  
School(x) - x is a school zone.  
Residential(x) - x is a residential zone.  
Demand(x,q) - Zone x requires q cubic metres of water daily.  
Served(x,d) - Zone x receives water on day d.  
Pipeline(x,y) - Zones x and y share a pipeline.  
Capacity(d,c) - Available water capacity on day d is c.  
SupplyDays(x,n) - Zone x receives water for n days per week.

## Predicate Calculus Rules

**Rule 1:** Every estate zone is a water zone.  
For all x: EstateZone(x) -> Zone(x)  
*Meaning:* Every zone belonging to the estate is recognized as a water zone.

**Rule 2:** Hospitals receive water every day.  
For all x and d: Hospital(x) -> Served(x,d)  
Where d belongs to Monday, Tuesday, Wednesday, Thursday, Friday, Saturday and Sunday.  
*Meaning:* Every hospital zone must receive water on all seven days of the week.

**Rule 3:** Schools receive minimum supply days.  
Normal rationing:  
For all x: School(x) -> SupplyDays(x,n) AND n >= 5  
Shortage:  
For all x: School(x) -> SupplyDays(x,n) AND n >= 4  
Severe shortage:  
For all x: School(x) -> SupplyDays(x,n) AND n >= 3  
*Meaning:* School zones receive at least five, four or three days of water depending on the rationing level.

**Rule 4:** Residential zones receive minimum supply days.  
Normal rationing:  
For all x: Residential(x) -> SupplyDays(x,n) AND n >= 3  
Shortage:  
For all x: Residential(x) -> SupplyDays(x,n) AND n >= 2  
Severe shortage:  
For all x: Residential(x) -> SupplyDays(x,n) AND n >= 1  
*Meaning:* Residential zones are guaranteed a minimum number of water supply days.

**RULE 5:** Daily water demand must not exceed capacity.  
For all d:  
SUM of Demand(x) for all zones served on day d <= Capacity(d)  
*Meaning:* The total water allocated to all zones on any day must not exceed the available water capacity.

**RULE 6:** Zones sharing a pipeline cannot receive water simultaneously.  
For all x, y and d:  
Pipeline(x,y) -> NOT (Served(x,d) AND Served(y,d))  
*Meaning:* If two zones share a pipeline, they cannot both receive water on the same day.

**RULE 7:** No school or residential zone should go three consecutive days without water.  
For all x and d:  
(School(x) OR Residential(x)) -> (Served(x,d) OR Served(x,d+1) OR Served(x,d+2))  
*Meaning:* Every three consecutive days must contain at least one day of water supply for school and residential zones.

Predicate calculus provides a formal and logical representation of the water rationing constraints.  
It defines the zones, their categories, water demands, available capacity and shared pipelines.  
The rules ensure that hospitals receive water every day, schools and residential zones receive their minimum supply days, daily water demand does not exceed capacity, shared pipelines are not used simultaneously, and no school or residential zone experiences three consecutive days without water.  
Therefore, predicate calculus provides the logical foundation for implementing the water rationing problem using Prolog.
