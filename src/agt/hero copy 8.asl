//STUDENT NAME: @TODO ADD MY NAME!!!!!
//STUDENT ID: 200052309

//Hero is at the position of agent P (variable), if agent P's position is identical to Hero's position 
at(P) :- pos(P,X,Y) & pos(hero,X,Y).

/* ------------------------ 
      Rules 
------------------------ */
// Rule to check if a collectable item is at the Hero agent's current location
is_collectable_item_present(Item) :- gem(hero) & Item = gem.
is_collectable_item_present(Item) :- coin(hero) & Item = coin.
is_collectable_item_present(Item) :- vase(hero) & Item = vase.

previous_hero_coordinate(0, 0).
previous_hero_sequential_location(0).
teleporter_location(_).

is_teleported(Previous_location, Current_location) :- not Current_location = Previous_location + 1.
teleported_condition :- 
   previous_hero_sequential_location(PrevLocation) & 
   pos(hero, X, Y) & 
   CurrentLocation = (Y * 8) + X & 
   not (PrevLocation == 0 & CurrentLocation == 0) &
   is_teleported(PrevLocation, CurrentLocation).
   
is_teleporter_on_last_square :-
   teleporter_location(X) & X == 63.

//Initial beliefs
-is_collected(gem).
-is_collected(coin).
-is_collected(vase).
-all_items_collected.
-is_quest_completed.
-is_teleportation_recovery_in_progress.
-is_teleporter_on_last_sqaure.

//Initial goals
!check(slots).
!started.

/*
* In the event that the agent must achieve "started", under all circumstances, print the message.
*/
+!started 
   :true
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
   .print("_____________________Quest completed, no further action. You are my hero!!").

/* -------- Plan Teleportation --------*/
/*
* Plan to detect if the Hero agent has teleported
*
* Event: Teleportation has been detected
* Circumstance: 
* - The `teleported_condition` rule is satisfied 
* - The belief is `is_teleportation_recovery_in_progress` is absent
* 
* Procedure:
* 1. Add the `is_teleportation_recovery_in_progress` belief
* 2. Fetch the previous hero sequential location and assign it to `PrevSequentialLocation`
* 3. Calculate the location of the teleporter as `Teleporter_location`
* 4. Add the `teleporter_location` belief with the value of `Teleporter_location`
* 5. Reset the goal by triggering  `!check(slots)`
*
* Description and outcomes:
* - The agent transitions to a teleportation recovery mode
* - The teleporter's sequential location is stored for the recovery steps
*
*/
+!check(slots) : teleported_condition & not is_teleportation_recovery_in_progress
   <-
   +is_teleportation_recovery_in_progress;
   ?previous_hero_sequential_location(PrevSequentialLocation);

   Teleporter_location = PrevSequentialLocation + 1;
   +teleporter_location(Teleporter_location);

   !check(slots).

/*
* Plan to consider the situation where teleportation recovery is in progress and Hero agent is on the least grid square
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
* Plan to consider the situation where teleportation recovery is in progress and Hero agent is NOT on the least grid square
*
* Circumstance: 
* - The `is_teleportation_recovery_in_progress` belief is present
* - The `is_teleporter_on_last_square` rule is NOT satisfied meaning that the teleporter is NOT on the grid square (7, 7)
* 
* Procedure:
* 1. Print out a message
* 2. Query the `previous_hero_sequential_location` belief and assign the value to `PrevSequentialLocation`
* 3. Calculate the location of the teleported and assign to `Teleporter_location`
* 4. Calculate both the X Coordinate and the Y Coordinate ensuring that the coordinates are the square in front of the teleporter
*    and assign both values to `XCoordinate` and `YCoordinate` respectively
* 5. Invoke the `ensure_move_infornt_of_teleporter` plan with the calculated X and Y coordinates
* 6. When the `ensure_move_infornt_of_teleporter` is invoked reset the `previous_hero_sequential_location` belief
* 7. Add the calculated `Teleporter_location` value to the `previous_hero_sequential_location` belief
* 8. Reset the goal by triggering  `!check(slots)`
*
* Description and outcomes:
* The previous sequential position will be used to calculate the teleporter sequential location. Then, the sequential location will
* be converted into the respective X and Y coordinates and be passed into the `ensure_move_infornt_of_teleporter` plan. The agent will 
* then successfully position itself in front of the teleporter. When that is done, the `previous_hero_sequential_location` belief is 
* reset and the teleporter location will be added to that belief. This is because the teleporter location is the new previous location
* of the Hero agent after the Hero agent has navigated in front of the teleporter. The `previous_hero_sequential_location` belief value
* will be used in subsequent events. Finally, the goal by triggering  `!check(slots)`
* 
*/
+!check(slots) : is_teleportation_recovery_in_progress & not is_teleporter_on_last_square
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
   // !go_to_next_slot_and_reset_goal.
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
* -- Either the belief that the hero is on a square with a gem in it (`(gem(hero)`) is present
* -- Or the belief that the hero is on a square with a coin in it (`(coin(hero)`) is present
* -- Or belief that the hero is on a square with a vase in it (`(vase(hero)`) is present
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
+!check(slots) : pos(hero,7,7) & (gem(hero) | coin(hero) | vase(hero)) & not all_items_collected & not is_teleportation_recovery_in_progress
   <- 
   .print("We are at the end of the grid - no more slots but there is an item to collect. Better late than never.");
   !pick_item_up;
   !check(slots).

/*
* Plan to end quest if one or many collectable items are missing from the Hero Agent's inventory and the Hero Agent has checked all grid squares
* 
* Circumstance: 
* - The Hero agent's position is at the last grid square (7, 7)
* - And the belief that the Hero agent is not on a square with either a gem, coin or vase item in it is present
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
+!check(slots) : pos(hero,7,7) & not (gem(hero) | coin(hero) | vase(hero)) & not all_items_collected & not is_teleportation_recovery_in_progress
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
* - If there is a collectable item present on the grid square that the Hero agent is on and an identical collectable item has not been previously collected 
* - Then pick that item up
* - And ensure that the item has been picked up 
* - Finally, check if all the collectable items have been collected
*/
+!pick_item_up
   <- 
   if (is_collectable_item_present(Item) & not is_collected(Item)) {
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
* 2. Add a `is_collected(Item)` belief
*
* Description and outcomes:
* - If there is a collectable item present on the grid square that the Hero agent is on and an identical collectable item has not been previously collected 
* - Then pick that item up
* - And ensure that the item has been picked up 
* - Finally, check if all the collectable items have been collected
*/
+!ensure_item_pick_up(Item): hero(Item)
   <-
   .print("The item ", Item, " has been successfully picked up - you clearly haven't been skipping biceps day!");
   +is_collected(Item).

+!ensure_item_pick_up(Item): not hero(Item)
   <-
   .print("The item ", Item, " has been NOT been successfully picked up - don't skip biceps day! I will retry though");
   pick(Item);
   !retry_item_pick_up(Item).

+!retry_item_pick_up(Item): hero(Item)
   <-
   .print("The item ", Item, " has been finally picked up, phew!! It is heavy though!");
   +is_collected(Item).

+!retry_item_pick_up(Item): not hero(Item)
   <-
   .print("The item ", Item, " cannot be picked up. Maybe it's glued to the floor. Anyways, check the Java code to ensure there are no errors and try again.").

// If the Hero has collected all three collectable items
// set the `all_items_collected` belief (to true)

+!check_collected_items: is_collected(gem) & is_collected(coin) & is_collected(vase)
   <- 
   +all_items_collected;
   .print("______________________________All collectable items have been successfully collected").      

+!check_collected_items: not (is_collected(gem) & is_collected(coin) & is_collected(vase))
   <- 
   .print("__________________________There are still some items to collect").


+!take_items_to_goblin : not at(goblin)
   <- 
   .print("_______________________Taking collected items to goblin");
   ?pos(goblin,X,Y);
   .print("The location of the Goblin is: ", X, ",", Y);
   move_towards(X,Y);
   !take_items_to_goblin.
   
+!take_items_to_goblin: at (goblin)
   <- 
   .print("At the goblin's sqaure - grrr I am the Goblin - Give me three items or I will eat YOU!!");
   !drop_collected_item(gem);
   !drop_collected_item(coin);
   !drop_collected_item(vase);

   +is_quest_completed;
   !check(slots).

+!drop_collected_item(Item) : is_collected(Item)
   <- 
   drop(Item);
   // Remove the belief that Item is collected
   -is_collected(Item);
   !drop_collected_item(Item).

+!drop_collected_item(Item) : not is_collected(Item)
   <- 
   .print("______________________Item has already been dropped. Nice work!").

+!go_to_next_slot_and_reset_goal
   <- 
   .print("______________________Hero is going to next slot");
   ?previous_hero_sequential_location(PrevSequentialLocation);
   .print("______________________PrevLocation: ________________________________", PrevSequentialLocation);

   ?previous_hero_coordinate(XPrev, YPrev);
   .print("____________________________________________ The hero's previuos location is: ", XPrev, ",", YPrev);

   // Clear any beliefs
   -previous_hero_coordinate(_, _);
   -previous_hero_sequential_location(_);

   ?pos(hero,XCurr,YCurr);
   +previous_hero_coordinate(XCurr, YCurr);

   
   NewSequentialLocation = (YCurr * 8) + XCurr;

   .print("NewSequentialLocation is here: ", NewSequentialLocation);
   
   +previous_hero_sequential_location(NewSequentialLocation);
   next(slot);
   !check(slots).


+!ensure_move_infornt_of_teleporter(X, Y): not pos(hero, X, Y)
   <-
   .print("Hero going infront of teleporter: ", X, ", ", Y);
   move_towards(X, Y);
   !is_hero_at_expected_location(X, Y).

/* 
* If Hero is at pos(hero, X, Y) then do nothing 
* 
* The condition `: pos(hero, X, Y)` does not have to be here but has been kept for readability purposes
*/
+!ensure_move_infornt_of_teleporter(X, Y): pos(hero, X, Y)
   <- 
   .print("Hero is already in front of the teleporter: ", X, ", ", Y).

+!is_hero_at_expected_location(X, Y): not pos(hero, X, Y)
   <- 
   .wait(10);
   move_towards(X, Y);
   !is_hero_at_expected_location(X, Y).

+!is_hero_at_expected_location(X, Y): pos(hero, X, Y)
   <- 
   .print("HERO HAS ARRIVED IN FRONT OF TELEPORTER - THAT TELEPORTER IS NO MATCH FOR OUR HERO!!!");
   -is_teleportation_recovery_in_progress.


// If none of the above apply, then do nothing    
+!check(slots).
