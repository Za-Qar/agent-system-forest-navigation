//STUDENT NAME: ZAID QAROUT
//STUDENT ID: 200052309


/* ------------------------ 
      Rules 
------------------------ */
/*
* Hero is at the position of agent P (variable), if agent P's position is identical to Hero's position 
*/
at(P) :- pos(P,X,Y) & pos(hero,X,Y).
/*
* The following 3 rules infer the presence of a collectable item (gem, coin or vase)
* as the Hero's current location based on the beliefs gem(hero), coin(hero) and vase(hero).
* If the belief is, the `Item` variable is unified with the gem, coin or vase constant to 
* allow the programme to associate the variable with the corresponding value. Without the
* variable `Item`, the value passed in will remain unbound in the rule and cannot be matched
* with a constant.
*/
is_collectable_item_present(Item) :- 
   gem(hero) & Item = gem.
is_collectable_item_present(Item) :- 
   coin(hero) & Item = coin.
is_collectable_item_present(Item) :- 
   vase(hero) & Item = vase.

/*
* Determines if the Hero agent has been teleported by comparing the passed in `Current_location`
* variable with the expected sequential value of the passed in `Previous_location` variable + 1. 
* If the value of `Current_location` does NOT equal the value of `Previous_location + 1` then it will be satisfied.
*/
is_teleported(Previous_location, Current_location) :- not Current_location == Previous_location + 1.

/*
* A conditional predicate that is satisfied if the Hero has teleported. This happens by:
* - Query the `previous_hero_sequential_location` value as `PrevLocation`
* - Query the X and Y coordinates position of the Hero as X and Y respectively
* - Convert the X and Y coordinates position into a sequential value and assigning the calculation to a
*   a variable named `CurrentLocation`
* 
* Now that the required information is available, in order for the `teleported_condition` rule to be satisfied,
* the following 2 conditions must also be satisfied
* 1. If the value of the `PrevLocation` variable is NOT 0 and value of the `CurrentLocation` variable is NOT 0.
*    This is done because when the Hero first starts, it is on position (0, 0) on the grid and without this condition,
*    false positive detections may occur.
* 2. The rule `is_teleported` is satisfied.
*    This was made into a separate rule for readability purposes.
*/
teleported_condition :- 
   previous_hero_sequential_location(PrevLocation) & 
   pos(hero, X, Y) & 
   CurrentLocation = (Y * 8) + X & 
   not (PrevLocation == 0 & CurrentLocation == 0) &
   is_teleported(PrevLocation, CurrentLocation).

/*
* Determines if the teleporter is on the final grid square (7, 7) but using the sequential value.
* The location of the teleporter is queried from the `teleporter_location` belief and assigned to
* the X variable.
*
* If the X variable is equal to the value of 63, that means that the teleporter is on the grid
* square (7, 7) because the sequential value of (7, 7) is 63. This is because the sequential values
* start at index 0 (0-based indexing) and the grid is an 8 * 8 grid. Also (7, 7) is the last grid square because the
* grid starts at index 0 as well. So the 8th grid square on in the X and Y axis has the coordinate
* (7, 7) and the sequential value of 63.
*/   
is_teleporter_on_last_square :-
   teleporter_location(X) & X == 63.

/* ------------------------ 
      Initial Beliefs 
------------------------ */
/*
* A base belief that initialises the Hero's previous position on the grid using X and Y coordinate as values.
* The initial value is set to (0, 0) indicating that the Hero is on the first grid square.
* This belief is used to reference and update the Hero's past locations for subsequent calculations and plans.
*/  
previous_hero_coordinate(0, 0).

/*
* A base belief that initialises the Hero's previous position on the grid using sequential values.
* The initial value is set to (0) indicating that the Hero is on the first grid square.
* This belief is used to reference and update the Hero's past locations for subsequent calculations and plans.
*/  
previous_hero_sequential_location(0).

/*
* A base belief that initialises the teleporter's location on the grid using sequential values.
* The initial value is set to (_) indicating that the initial location is undefined.
* This belief is used to reference and update the Teleporter's locations for subsequent calculations and plans.
*/  
teleporter_location(_).

/*
* A base belief that initialises the Hero's regarding the state of the item collection.
* The initial value is negative indicating that not all collectable items have been collected.
* This belief is used to reflect if the Hero has found one instance of each of the three 
* collectable items (coin, gem and vase) for subsequent calculations and plans. It is reference and updated
* in subsequent plans.
*/  
-all_items_collected.

/*
* A base belief that initialises the Hero's state regarding the completion of the quest.
* The initial value is negative indicating that the quest has not been completed.
* When this belief is added, then the all the requirements of the quest is completed and
* in a subsequent step, it is used to invoke an action like ending the current run with a
* success message.
*/  
-is_quest_completed.

/*
* A base belief that initialises the Hero's recovery from a teleportation event.
* The initial value is negative indicating that teleportation recovery in not in progress.
* When this belief is added, then the Hero goes into a mode of recovering from the teleportation
* event to retrieve knowledge of it's location and state. This belief is important to ensure
* that:
* - The teleportation recovery plans are not invoked while recovering from a teleportation event
* - Infinite loops are avoided
* - Ensures that the system cleanly transitions in and out of the recovery state before proceeding
*   with other goals, therefore eliminating interruptions
*/  
-is_teleportation_recovery_in_progress.

/*
* A base belief that initialises the the belief that the teleported is on the first grid square (0, 0).
* The initial value is negative indicating teleported is not in the first grid square.
* This belief exists to deal with an edge case when the teleported is on the first grid square.
* When this belief is added, subsequent plans can be invoked to detect and deal with this edge case.
*/  
-is_teleporter_on_first_square.

/* ------------------------ 
      Initial Goals 
------------------------ */
/*
* A foundational goal that triggers the process of evaluation the current state of the environment as well
* as the Hero's progression. The goal checks and ensures the following:
* - The grid for collectable items
* - The Hero's position
* - The Goblin's position
* - Teleportation events
* - Teleporter location
* - Triggers item collections where applicable
* - Handle the Hero's movement to subsequent grid slots (squares) on the grid
* - Confirms task completion
* - Handles edge cases
* - Handles whether all collectable items are collected by the Hero
* Amongst other conditions required for the progression of the quest
*
* The `!check(slots)` is invoked iteratively throughout the Hero's journey. The goal guides the Hero's actions 
* ensuring that the system responds dynamically to the changes in the environment state. It is like a control loop.
*/  
!check(slots).

/*
* A foundational goal that marks the initialisation of the Hero's quest
*/  
!started.

/*
* In the event that the agent must achieve "started", under all circumstances, print the message.
*/
+!started : true
   <- .print("I'm not scared of that smelly Goblin!").

/* ------------------------ 
      Plans 
------------------------ */

/*
* Plan to complete quest and end the `check(slots)` goal
*
* Circumstance: 
* - The `is_quest_completed` belief is present 
* 
* Procedure:
* 1. Print a message
*
* Description and outcomes:
* - If the `is_quest_completed` belief is present, this plan indicates that the quest is complete
* - Print a message
* - No further actions, effectively ending the handling of the `!check(slots)` goal
*
*/
+!check(slots) : is_quest_completed
   <- 
   .print("Quest completed, no further action. You are my hero!!").

/* -------- Plan Teleportation --------*/
/*
* Plan to detect if the Hero agent has teleported
*
* Circumstance: 
* - The `teleported_condition` rule is satisfied 
* - The belief `is_teleportation_recovery_in_progress` is absent indicating that the Hero is not currently
*   in the process of recovering from a teleportation
* - The belief `previous_hero_sequential_location(0)` is absent indicating the the Hero's previous sequential
*   location is NOT 0. This means that the Hero did not teleport on the first grid square (0, 0).
* 
* Procedure:
* 1. Add the `is_teleportation_recovery_in_progress` belief
* 2. Query the previous hero sequential location and assign it to `PrevSequentialLocation`
* 3. Calculate the location of the teleporter as `Teleporter_location`
* 4. Add the `teleporter_location` belief with the value of `Teleporter_location`
* 5. Reset the goal by triggering  `!check(slots)`
*
* Description and outcomes:
* - The agent transitions to a teleportation recovery mode
* - The teleporter's sequential location is stored for the recovery steps
*
*/
+!check(slots) : teleported_condition & not is_teleportation_recovery_in_progress & not previous_hero_sequential_location(0)
   <-
   +is_teleportation_recovery_in_progress;
   ?previous_hero_sequential_location(PrevSequentialLocation);

   Teleporter_location = PrevSequentialLocation + 1;
   +teleporter_location(Teleporter_location);

   !check(slots).

/*
* Plan to detect if the Hero agent has teleported
*
* Circumstance: 
* - The `teleported_condition` rule is satisfied 
* - The belief `is_teleportation_recovery_in_progress` is absent indicating that the Hero is not currently
*   in the process of recovering from a teleportation
* - The belief `previous_hero_sequential_location(0)` is present indicating the the Hero's previous sequential
*   location is indeed 0. This means that the Hero teleported on the first grid square (0, 0).
* 
* Procedure:
* 1. Print a message
* 2. Add the `is_teleportation_recovery_in_progress` belief
* 3. Add the `is_teleporter_on_first_square` belief. This will not be removed even after recovery because the
*    teleporter's location will remain constant throughout the session meaning that the belief will remain
*    true and therefore would be inaccurate to remove.
* 4. Add the `teleporter_location` belief with the value of `0`
* 5. Reset the goal by triggering  `!check(slots)`
*
* Description and outcomes:
* - The agent transitions to a teleportation recovery mode
* - The belief `is_teleporter_on_first_square` is added
* - The teleporter's sequential location is stored for the recovery steps
*
*/
+!check(slots) : teleported_condition & not is_teleportation_recovery_in_progress & previous_hero_sequential_location(0)
   <-
   .print("Teleporter on first square detected!!");
   +is_teleportation_recovery_in_progress;
   +is_teleporter_on_first_square;

   +teleporter_location(0);

   !check(slots).

/*
* Plan to recover from teleportation when the teleporter is on the first grid square
*
* Circumstance: 
* - The `is_teleportation_recovery_in_progress` belief is present
* - The `is_teleporter_on_first_square` belief is present meaning that the teleporter is on the grid square (0, 0)
* 
* Procedure:
* 1. Print out a message
* 2. Assign the teleporter location sequential value to `Teleporter_location`
* 3. Invoke the `ensure_move_infornt_of_teleporter` plan with the X and Y coordinates to move infront of the teleporter
* 4. When the `ensure_move_infornt_of_teleporter` is invoked remove the `previous_hero_sequential_location` belief
* 5. Add the `Teleporter_location` value to the `previous_hero_sequential_location` belief
* 6. Reset the goal by triggering  `!check(slots)`
*
* Description and outcomes:
* If the teleporter is at the first grid square (0, 0), then the Hero agent must bypass the teleporter and recover
* by moving infront of the teleporter. Afterwards, the `previous_hero_sequential_location` is updated with `0` since
* that is the previous sequential location of the Hero. This is done for subsequent actions. Finally, the `!check(slots)`
* goal is reset.
* 
*/
+!check(slots) : is_teleportation_recovery_in_progress & is_teleporter_on_first_square
   <-
   .print("HERO HAS TELEPORTED FROM FIRST SQUARE!!");

   Teleporter_location = 0;

   !ensure_move_infornt_of_teleporter(1, 0);

   -previous_hero_sequential_location(_);
   +previous_hero_sequential_location(Teleporter_location); 

   !check(slots).

/*
* Plan to recover from teleportation when the teleporter is on the last grid square
*
* Circumstance: 
* - The `is_teleportation_recovery_in_progress` belief is present
* - The `is_teleporter_on_last_square` rule is satisfied meaning that the teleporter is on the grid square (7, 7)
* 
* Procedure:
* 1. Print out a message
*
* Description and outcomes:
* The agent conducts no further actions and the task can be considered completed. This is because if the teleporter is on the last square
* that means that there is no collectable item on that square and that the agent has not found all the items. So there will be no need to wrap
* the agent's location back to square (0, 0) because the agent has already checked the entire grid without finding all the items.
* 
* Because of this, there will be no need to remove the belief of `is_teleportation_recovery_in_progress`.
*
*/
+!check(slots) : is_teleportation_recovery_in_progress & is_teleporter_on_last_square
   <-
   .print("Teleporter is at the last square. This means our Hero has checked all square for the items but could not find them. It's okay, we'll get them next time!").

/*
* Plan to recover from teleportation when the teleporter is NOT on the first grid square and NOT on the last grid square
*
* Circumstance: 
* - The `is_teleportation_recovery_in_progress` belief is present
* - The `is_teleporter_on_last_square` rule is NOT satisfied meaning that the teleporter is NOT on the grid square (7, 7)
* - The `is_teleporter_on_first_square` belief is NOT satisfied meaning that the teleporter is NOT on the grid square (0, 0)
* 
* Procedure:
* 1. Print out a message
* 2. Query the `previous_hero_sequential_location` belief and assign the value to `PrevSequentialLocation`
* 3. Calculate the location of the teleported and assign to `Teleporter_location`
* 4. Calculate both the X Coordinate and the Y Coordinate ensuring that the coordinates are the square in front of the teleporter
*    and assign both values to `XCoordinate` and `YCoordinate` respectively
* 5. Invoke the `ensure_move_infornt_of_teleporter` plan with the calculated X and Y coordinates
* 6. When the `ensure_move_infornt_of_teleporter` is invoked remove the `previous_hero_sequential_location` belief
* 7. Add the calculated `Teleporter_location` value to the `previous_hero_sequential_location` belief
* 8. Reset the goal by triggering  `!check(slots)`
*
* Description and outcomes:
* The Hero's previous sequential position will be used to calculate the teleporter's sequential location. Then, the teleporter's sequential location 
* will be converted into its respective X and Y coordinates and then passed into the `ensure_move_infornt_of_teleporter` plan. The agent will 
* then successfully position itself in front of the teleporter. When that is done, the `previous_hero_sequential_location` belief is 
* reset and the teleporter location will be added to that belief. This is because the teleporter location is the new previous location
* of the Hero agent after the Hero agent has navigated in front of the teleporter. The `previous_hero_sequential_location` belief value
* will be used in subsequent events. Finally, the goal by triggering  `!check(slots)`
* 
*/
+!check(slots) : is_teleportation_recovery_in_progress & not is_teleporter_on_last_square & not is_teleporter_on_first_square
   <-
   .print("HERO HAS TELEPORTED");
   ?previous_hero_sequential_location(PrevSequentialLocation);

   Teleporter_location = PrevSequentialLocation + 1;

   XCoordinate = (Teleporter_location + 1) mod 8;
   YCoordinate = math.floor((Teleporter_location + 1) / 8);

   !ensure_move_infornt_of_teleporter(XCoordinate, YCoordinate);

   -previous_hero_sequential_location(_);
   +previous_hero_sequential_location(Teleporter_location);

   !check(slots).

/*
* Plan to take the collected items to the goblin
* 
* Circumstance: 
* - The `all_items_collected` belief is present
* 
* Procedure:
* 1. Invoke the `take_items_to_goblin` plan
*
* Description and outcomes:
* When all the collectable items have been collected and are in the possession of the Hero agent, the items will be taken and dropped
* at the location of the Goblin
* 
*/
+!check(slots) : all_items_collected
   <- 
   !take_items_to_goblin.

/*
* Plan to move to next slot and reset goal
* 
* Circumstance: 
* - The Hero agent's position is not at the last grid square (7, 7)
* - The belief that the hero is on a square with a gem in it (`(gem(hero)`) is absent
* - The belief that the hero is on a square with a coin in it (`(coin(hero)`) is absent
* - The belief that the hero is on a square with a vase in it (`(vase(hero)`) is absent
* 
* Procedure:
* 1. Invoke the `go_to_next_slot_and_reset_goal` plan
*
* Description and outcomes:
* If the Hero agent is not on the final grid square (7, 7) and is not on a grid square that has a collectable item on it, this will mean that
* the Hero agent should move onto the next slot and reset the `!check(slots)` goal.
* 
*/
+!check(slots) : not pos(hero,7,7) & not gem(hero) & not coin(hero) & not vase(hero)
   <- 
   !go_to_next_slot_and_reset_goal.

/*
* Plan to pick items up when not at the end of the grid
* 
* Circumstance: 
* - The Hero agent's position is not at the last grid square (7, 7)
* -- Either the belief that the hero is on a square with a gem in it (`(gem(hero)`) is present
* -- Or the belief that the hero is on a square with a coin in it (`(coin(hero)`) is present
* -- Or belief that the hero is on a square with a vase in it (`(vase(hero)`) is present
* - And the belief that all items have been collected is absent
* 
* Procedure:
* 1. Invoke the `pick_item_up` plan
* 2. If the `all_items_collected` belief is added, print a message and invoke the `take_items_to_goblin` plan
* 3. Else (the `all_items_collected` is still absent), invoke the `go_to_next_slot_and_reset_goal` plan
*
* Description and outcomes:
* If the Hero agent is not on the final grid square (7, 7) and is on a grid square that has a collectable item on it and the belief `all_items_collected`
* is absent, this will mean that the Hero agent has not collected at least one of each of the three collectable item and therefore the Hero agent should 
* pick up the collectable item that is in the same grid square as the Hero agent. Once picked up, the `all_items_collected` belief may change the Hero
* agent has now collected one of each of the three collectable items. If `all_items_collected` belief is present after the `pick_item_up` plan is invoked
* then the Hero agent should invoke the `take_items_to_goblin` plan and take the items to the goblin. Otherwise, the Hero agent should invoke the 
* `go_to_next_slot_and_reset_goal` plan and move to the next slot and reset the `!check(slots)` goal.
* 
*/
+!check(slots) : not pos(hero,7,7) & (gem(hero) | coin(hero) | vase(hero)) & not all_items_collected
   <- 
   !pick_item_up;
   if (all_items_collected) {
      .print("All items collected, proceeding to goblin.");
      !take_items_to_goblin
   } else {
      !go_to_next_slot_and_reset_goal
   }.

/*
* Plan to pick items up when at the end of the grid but item is present
* 
* Circumstance: 
* - The Hero agent's position is at the last grid square (7, 7)
* - The `is_collectable_item_present` rule is present which means:
* -- Either the belief that the hero is on a square with a gem in it (`(gem(hero)`) is present
* -- Or the belief that the hero is on a square with a coin in it (`(coin(hero)`) is present
* -- Or belief that the hero is on a square with a vase in it (`(vase(hero)`) is present
*  The above condition depend on the value of the variable `Item`
* - And the belief that all items have been collected is absent
* - And the belief that the teleportation recovery in progress belief is absent
* 
* Procedure:
* 1. Invoke the `pick_item_up` plan
* 2. Invoke the `go_to_next_slot_and_reset_goal` plan
*
* Description and outcomes:
* If the Hero agent is on the final grid square (7, 7) and is on a grid square that has a collectable item on it and the belief `all_items_collected`
* is absent and the belief `is_teleportation_recovery_in_progress` is also absent, this will mean that the Hero agent has not collected at least one 
* of each of the three collectable item and therefore the Hero agent should pick up the collectable item that is in the same grid square as the Hero agent. 
* That is done by invoking the `pick_item_up`. Finally the the Hero agent should invoke the `!check(slots)` goal to reset it.
* 
*/
+!check(slots) : pos(hero,7,7) & is_collectable_item_present(Item) & not all_items_collected & not is_teleportation_recovery_in_progress
   <- 
   .print("We are at the end of the grid - no more slots but there is an item to collect. Better late than never.");
   !pick_item_up;
   !check(slots).

/*
* Plan to end quest if one or many collectable items are missing from the Hero Agent's inventory and the Hero Agent has checked all grid squares
* 
* Circumstance: 
* - The Hero agent's position is at the last grid square (7, 7)
* - And the `is_collectable_item_present` rule is not present 
* -- The `is_collectable_item_present` rule means that the Hero agent is not on a square with either a gem, coin or vase item in it
* - And the belief that all items have been collected is absent
* - And the belief that the teleportation recovery in progress belief is absent
* 
* Procedure:
* 1. Print a message
*
* Description and outcomes:
* If the Hero agent is on the final grid square and there is no gem or coin or vase on that square and the Hero agent's belief that all items are collected
* is absent and the teleportation recovery in progress belief is absent, then that means that the Hero agent has visited all the squares and has not yet found
* all items and is also not being teleported to the final grid square. Therefore, the Hero agent cannot go to the Goblin and the task is aborted.
* 
*/
+!check(slots) : pos(hero,7,7) & not is_collectable_item_present(Item) & not all_items_collected & not is_teleportation_recovery_in_progress
   <- 
   .print("Hero has checked all slots but couldn't find all three items. The task will be aborted and our hero will live to fight another day until he finds the other items").


/* ------------------------ 
      Helper Plans 
------------------------ */

/*
* Plan to pick a collectable item up if it is present
* 
* Circumstance: 
* - None
* 
* Procedure:
* 1. If a collectable item is present on the grid square that the Hero agent is on and the belief that this item has been collected is absent
* 2. Then pick that item up
* 3. Then ensure that the item has been picked up
* 4. Check the collected item
*
* Description and outcomes:
* - If there is a collectable item present on the grid square that the Hero agent is on (the `is_collectable_item_present` belief is present) and 
*   an identical collectable item has not been previously collected (the `hero(Item)` environment percept is absent, meaning the Hero is not carrying
*   and instance of the Item variable)
* - Then pick that item up
* - And ensure that the item has been picked up 
* - Finally, check if all the collectable items have been collected
*/
+!pick_item_up
   <- 
   if (is_collectable_item_present(Item) & not hero(Item)) {
      pick(Item);
      !ensure_item_pick_up(Item);
      !check_collected_items
   }.
   

/*
* Plan to ensure item is picked up
* 
* Circumstance: 
* - The environment has the percept that the Hero agent has the item 
* 
* Procedure:
* 1. Print a message
*
* Description and outcomes:
* - If the environment perceives the Hero to have the item
* - Then print a message of success
*
*/
+!ensure_item_pick_up(Item) : hero(Item)
   <-
   .print("The item ", Item, " has been successfully picked up - you clearly haven't been skipping biceps day!").

/*
* Plan to ensure item is picked up
* 
* Circumstance: 
* - The environment has the percept that the Hero agent does NOT have the item 
* 
* Procedure:
* 1. Print a message
* 2. Pick item up
* 3. Invoke the `retry_item_pick_up` plan to re-assert that the Hero agent has indeed picked the item up
*
* Description and outcomes:
* - If the environment perceives the Hero to NOT have the item
* - Then print a message
* - And invoke the `pick(Item)` action
* - Then invoke the `retry_item_pick_up` plan to ensure that the item has indeed been picked up or print a message
*
*/
+!ensure_item_pick_up(Item) : not hero(Item)
   <-
   .print("The item ", Item, " has been NOT been successfully picked up - don't skip biceps day! I will retry though");
   pick(Item);
   !retry_item_pick_up(Item).

/*
* Plan to ensure item is picked up
* 
* Circumstance: 
* - The environment has the percept that the Hero agent has the item 
* 
* Procedure:
* 1. Print a message
*
* Description and outcomes:
* - If the environment perceives the Hero to have the item
* - Then print a message of success
*
*/
+!retry_item_pick_up(Item) : hero(Item)
   <-
   .print("The item ", Item, " has been finally picked up, phew!! It is heavy though!").

/*
* Plan to ensure item is picked up
* 
* Circumstance: 
* - The environment has the percept that the Hero agent does NOT have the item
* 
* Procedure:
* 1. Print a message
*
* Description and outcomes:
* - If the environment perceives the Hero to NOT have the item
* - Then print a message to indicate that there may be an error with the Java code
*
*/
+!retry_item_pick_up(Item) : not hero(Item)
   <-
   .print("The item ", Item, " cannot be picked up. Maybe it's glued to the floor. Anyways, check the Java code to ensure there are no bugs and try again.").

/*
* Plan to check if one instance of each of the three collectable item is picked up
* 
* Circumstance: 
* - The environment has the percept that the Hero agent has one instance of each of the three collectable items
* 
* Procedure:
* 1. Add the belief that all items have been collected
* 2. Print a message
*
* Description and outcomes:
* - If the environment perceives the Hero to have all three items
* - Add the `all_items_collected` belief
* - Then print a message
*
*/
+!check_collected_items: hero(gem) & hero(coin) & hero(vase)
   <- 
   +all_items_collected;
   .print("All collectable items have been successfully collected").      

/*
* Plan to check if one or more instance of each of the three collectable items is NOT picked up
* 
* Circumstance: 
* - The environment has the percept that the Hero agent has NOT collected one or more of each of the three collectable items
* 
* Procedure:
* 1. Print a message
*
* Description and outcomes:
* - If the environment perceives the Hero to NOT have one instance of one or more of the collectable items
* - Then print a message
*
*/
+!check_collected_items: not (hero(gem) & hero(coin) & hero(vase))
   <- 
   .print("There are still some items to collect").

/*
* Plan take items to Goblin
* 
* Circumstance: 
* - The environment has the percept that the Hero agent is NOT at the grid square which the Goblin occupies
* 
* Procedure:
* 1. Retrieve the X and Y coordinates of the goblin
* 2. Print a message
* 3. Invoke the `move_towards` action with the retrieved coordinates
* 4. Invoke the `take_items_to_goblin` plan
*
* Description and outcomes:
* - If the environment perceives the Hero to NOT be on the same grid square as the Goblin
* - Then retrieve the position of the goblin and assign the X and Y coordinates to X and Y respectively
* - And invoke the `move_towards` with the previous coordinates
* - Then invoke the `take_items_to_goblin` plan once more
* - If the Hero agent is still not at the square which the Goblin occupies then the process will be repeated until
*   `not at(goblin)` is not satisfied
*
*/
+!take_items_to_goblin : not at(goblin)
   <- 
   ?pos(goblin,X,Y);
   .print("The location of the Goblin is: ", X, ",", Y);
   move_towards(X,Y);
   !take_items_to_goblin.

/*
* Plan take items to Goblin
* 
* Circumstance: 
* - The environment has the percept that the Hero agent is at the grid square which the Goblin occupies
* 
* Procedure:
* 1. Print a message
* 2. Drop the previously collected gem
* 3. Drop the previously collected coin
* 4. Drop the previously collected vase
* 5. Add the `is_quest_completed` belief
* 6. Invoke the `check(slots)` goal
*
* Description and outcomes:
* - If the environment perceives the Hero to be on the same grid square as the Goblin
* - Then invoke the `drop_collected_item` to drop the items
* - Then add the `is_quest_completed` belief to be used in subsequent events
* - And invoke the `check(slots)` goal 
*
*/
+!take_items_to_goblin: at (goblin)
   <- 
   .print("At the goblin's square - grrr I am the Goblin - Give me three items or I will eat YOU!!");
   !drop_collected_item(gem);
   !drop_collected_item(coin);
   !drop_collected_item(vase);

   +is_quest_completed;
   !check(slots).

/*
* Plan to drop a collected item
* 
* Circumstance: 
* - The environment has the percept that the Hero agent possesses the Item passed into the plan
* 
* Procedure:
* 1. Invoke the `drop` action on the item passed in
* 2. Invoke this plan (`drop_collected_item`) once more
*
* Description and outcomes:
* - If the environment perceives the Hero have an item
* - Then invoke the `drop` action to drop the item
* - And invoke the `drop_collected_item(Item)` goal once more to ensure that the item has been dropped
*
*/
+!drop_collected_item(Item) : hero(Item)
   <- 
   drop(Item);
   !drop_collected_item(Item).

/*
* Plan to drop a collected item
* 
* Circumstance: 
* - The environment does NOT have the percept that the Hero agent possesses the Item passed into the plan
* 
* Procedure:
* 1. Print a message
*
* Description and outcomes:
* - If the environment perceives the Hero does NOT have an item
* - Then it will print a message
* This plan is to confirm that the Hero agent has indeed dropped the item as it was expected to in the previous plan
*
*/
+!drop_collected_item(Item) : not hero(Item)
   <- 
   .print("Item has already been dropped. Nice work!").

/*
* Plan go to next slot and reset the `check(slots)` goal
* 
* Circumstance: 
* - None
* 
* Procedure:
* 1. Print a message
* 2. Query the belief of the previous coordinates of the Hero and assign the values to `XPrev` and `YPrev` respectively
* 3. Print the queried values
* 4. Clear the `previous_hero_coordinate` and the `previous_hero_sequential_location` belief
* 5. Query the current position of the Hero agent and assign the coordinates to `XCurr` and `YCurr` respectively
* 6. Add the `XCurr` and `YCurr` values to the `previous_hero_coordinate` belief
* 7. Calculate the new sequential location of the Hero agent
* 8. Print out the calculated value
* 9. Add the calculated `NewSequentialLocation` value to the `previous_hero_sequential_location` belief
* 10. Invoke the `next(slot)` action
* 11. Reset the `check(slots)` to reset it
*
* Description and outcomes:
* This plan is to handle the movement while keeping track of the location of the Hero agent. This is done to ensure that
* the Hero agent's current sequential location is the value of the previous sequential location plus one. This way when the
* Hero agent is teleported, the sudden change in sequential movement can be detected and subsequent events can handle the
* recovery from the teleportation to ensure that the Hero agent visits all squares as intended and side effects like the
* teleportation can be controlled.
*
* The mathematical equation used here to convert X and Y coordinates into sequential numbers is as follows:
*                       (Y Coordinate * 8) + X Coordinate
* The reason the Y coordinate is multiplied by 8 is because the environment consists of an 8 * 8 grid. However, the highest
* number of sequential locations is 63 because the first square starts at index 0 and not 1.
*
*/
+!go_to_next_slot_and_reset_goal
   <- 
   .print("Hero is going to next slot");

   ?previous_hero_coordinate(XPrev, YPrev);
   .print("The hero's previous location is: ", XPrev, ",", YPrev);

   -previous_hero_coordinate(_, _);
   -previous_hero_sequential_location(_);

   ?pos(hero,XCurr,YCurr);
   +previous_hero_coordinate(XCurr, YCurr);

   NewSequentialLocation = (YCurr * 8) + XCurr;

   .print("Hero's new sequential location is here: ", NewSequentialLocation);
   
   +previous_hero_sequential_location(NewSequentialLocation);
   next(slot);
   !check(slots).

/*
* Plan to ensure the Hero agent moves to specific coordinates as perceived by the environment and as dictated by the
* X and Y coordinate values passed into the plan from where it was invoked
* 
* Circumstance: 
* - The environment does NOT have the percept that the Hero agent's position is at the X and Y coordinate location values
*   passed into the plan
* 
* Procedure:
* 1. Print a message
* 2. Invoke the `move_towards` action with the X and Y coordinate values passed into this plan
* 3. Invoke the `is_hero_at_expected_location` passing in the X and Y coordinate values
*
* Description and outcomes:
* This plan is ensure that the Hero agent moves in front of the teleporter by invoking the `move_towards` action with the
* desired X and Y coordinate values. Once that is done, another plan is invoked (`is_hero_at_expected_location`) to assert 
* that the Hero agent is indeed at the expected location so as not to proceed with any further action before that happens.
* That is because if the Hero agent proceeds with any further action before it arrives to the expected location, consequent
* side effects can happen.
*
*/
+!ensure_move_infornt_of_teleporter(X, Y) : not pos(hero, X, Y)
   <-
   .print("Hero going in front of teleporter: ", X, ", ", Y);
   move_towards(X, Y);
   !is_hero_at_expected_location(X, Y).

/*
* Plan to ensure that the Hero agent is as the desired X and Y coordinate location as perceived by the environment
* 
* Circumstance: 
* - The environment has the percept that the Hero agent's position is at the X and Y coordinate location values
*   passed into the plan
* 
* Procedure:
* 1. Print a message
*
* Description and outcomes:
* If the environment perceives that the Hero agent is at the expected location, then no further actions are required.
*
*/
+!ensure_move_infornt_of_teleporter(X, Y) : pos(hero, X, Y)
   <- 
   .print("Hero is already in front of the teleporter: ", X, ", ", Y).

/*
* Plan to assert that the Hero agent is at the expected position as perceived by the environment
* 
* Circumstance: 
* - The environment does NOT have the percept that the Hero agent's position is at the X and Y coordinate location values
*   passed into the plan
* 
* Procedure:
* 1. Invoke the `move_towards` action
* 2. Wait for 10 milliseconds. 10 milliseconds was choses prevent unnecessary prolonged wait times 
*    balancing responsiveness and performance
* 3. Invoke the `is_hero_at_expected_location` once more to assert again
*
* Description and outcomes:
* If the environment perceives that the Hero agent is NOT at the expected location, then invoke the `move_towards` action.
* Afterwards, wait 10 milliseconds to give the Hero agent time to navigate to the desired location. Finally, invoke the
* `is_hero_at_expected_location` plan to assert once more if the Hero agent is not at the desired location.
*
* If the environment perceives that the Hero has not yet arrived at the desired location, then this plan will be invoked again.
* If the environment perceives that the Hero has arrived at the desired location, then a subsequent plan will be invoked.
*
*/
+!is_hero_at_expected_location(X, Y) : not pos(hero, X, Y)
   <- 
   move_towards(X, Y);
   .wait(10);
   !is_hero_at_expected_location(X, Y).

/*
* Plan to confirm that the Hero agent is at the expected location.
* 
* Circumstance: 
* - The environment does has the percept that the Hero agent's position is at the X and Y coordinate location values
*   passed into the plan
* 
* Procedure:
* 1. Print a message of success
* 2. Remove the `is_teleportation_recovery_in_progress` belief
*
* Description and outcomes:
* If the environment perceives that the Hero agent is at the expected location, then print a message. Afterwards, remove the
* `is_teleportation_recovery_in_progress` belief because this means that the Hero agent has recovered from the teleportation
* action and has not recollected its state. So by removing the `is_teleportation_recovery_in_progress` belief, subsequent
* plans to deal with the teleportation recovery will not be invoked and subsequent plans unrelated to the the teleportation
* recovery process will be invoked.
*
*/
+!is_hero_at_expected_location(X, Y) : pos(hero, X, Y)
   <- 
   .print("HERO HAS ARRIVED IN FRONT OF TELEPORTER - THAT TELEPORTER IS NO MATCH FOR OUR HERO!!!");
   -is_teleportation_recovery_in_progress.


/*
* A fallback invocation to re-trigger the `!check(slots)` goal if no plan matches the current state of the Hero agent.
*
*/   
+!check(slots).
