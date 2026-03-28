//STUDENT NAME: @TODO ADD MY NAME!!!!!
//STUDENT ID: 200052309

//Hero is at the position of agent P (variable), if agent P's position is identical to Hero's position 
at(P) :- pos(P,X,Y) & pos(hero,X,Y).

// Rule to check if a collectable item is at the Hero agent's current location
// then pick it up if it is
is_collectable_item_present(Item) :- gem(hero) & Item = gem.
is_collectable_item_present(Item) :- coin(hero) & Item = coin.
is_collectable_item_present(Item) :- vase(hero) & Item = vase.

// Other rules
previous_hero_cooridnate(0, 0).
previous_hero_sequential_location(0).
teleporter_location(_).

is_teleported(Previous_location, Current_location) :- not Current_location = Previous_location + 1.
teleported_condition :- 
   previous_hero_sequential_location(PrevLocation) & 
   pos(hero, X, Y) & 
   CurrentLocation = (Y * 8) + X & 
   not (PrevLocation = 0 & CurrentLocation = 0) &
   is_teleported(PrevLocation, CurrentLocation).


//Initial beliefs
-is_collected(gem).
-is_collected(coin).
-is_collected(vase).
-all_items_collected.
-is_quest_completed.
-hero_has_teleported.
-is_teleported_at_last_square.
-is_teleportation_recovery_in_progress.

//Initial goal
!check(slots).
!started.

/*
* In the event that the agent must achieve "started", under all circumstances, print the message.
*/
+!started 
   :true
   <- .print("I'm not scared of that smelly Goblin!").

/* -------- Plans -------- */

// Plan when quest is completed
// This must be the first method in the sequence to be detected first
// because once quest is complete, no further actions should be taken
+!check(slots) : is_quest_completed
   <- 
   .print("_____________________Quest completed, no further action. You are my hero!!").

+!check(slots) : is_teleported_at_last_square
   <- 
   .print("Hero has checked all slots but couldn't find all three items. The task will be aborted and our hero will live to fight another day until he finds the other items").

// TODO: Test
+!check(slots) : teleported_condition & not is_teleportation_recovery_in_progress & not pos(hero,7,7) 
   <-
   +is_teleportation_recovery_in_progress;
   .print(" -------------------------------------------- HERO HAS TELEPORTED --------------------------------------------");
   ?previous_hero_sequential_location(PrevSequentialLocation);

   Teleporter_location = PrevSequentialLocation + 1;

   +teleporter_location(Teleporter_location);

   XCoordinate = (Teleporter_location + 1) mod 8;
   YCoordinate = math.floor((Teleporter_location + 1) / 8);

   !ensure_move_infornt_of_teleporter(XCoordinate, YCoordinate);

   !check(slots).

+!check(slots) : teleported_condition & not is_teleportation_recovery_in_progress & pos(hero,7,7) 
   <-
   .print("Task not yet complete, let us pick up the pieces and continue our search!");
   +is_teleportation_recovery_in_progress;
   .print(" -------------------------------------------- HERO HAS TELEPORTED TO THE END --------------------------------------------");
   ?previous_hero_sequential_location(PrevSequentialLocation);
   Teleporter_location = PrevSequentialLocation + 1;

   +teleporter_location(Teleporter_location);

   XCoordinate = (Teleporter_location + 1) mod 8;
   YCoordinate = math.floor((Teleporter_location + 1) / 8);

   .print("XCoordinate: ", XCoordinate);
   .print("YCoordinate: ", YCoordinate);

   !ensure_move_infornt_of_teleporter(XCoordinate, YCoordinate);

   !check(slots).

// If the hero is not on the final grid sqaure, 
// and if no collectable item is on the grid sqaure,
// keep hero going to the next slot 
// then reset the goal !check(slots)
/*
* Given
*
*
*/
+!check(slots) : not pos(hero,7,7) & not gem(hero) & not coin(hero) & not vase(hero)
   <- 
   .print("_________________________________________________________Going to next slot");
   !go_to_next_slot_and_reset_goal.


// +!check(slots) : not 
//    <- 
//    .print("_____________________Quest completed, no further action. You are my hero!!").

// Plan to pick items up when not at the end of the grid
// and when one of the collectable items is on a sqaure that the hero is on.
// Given all items have been picked up after the `!pick_item_up` is called
// take all items to the goblin
// Otherwise, go to next slot
// and reset the goal !check(slots)
+!check(slots) : not pos(hero,7,7) & (gem(hero) | coin(hero) | vase(hero)) & not all_items_collected
   <- 
   !pick_item_up;
   if (all_items_collected) {
      .print("____________________All items collected, proceeding to goblin.");
      !take_items_to_goblin
   } else {
      !go_to_next_slot_and_reset_goal
   }.

// If the hero is on the final grid sqaure
// and one of the collectable items is on that grid square
// and not all items have already been colllected
// Then pick item up
// and reset the gaol !check(slots)
+!check(slots) : pos(hero,7,7) & (gem(hero) | coin(hero) | vase(hero)) & not all_items_collected & not is_teleportation_recovery_in_progress
   <- 
   .print("We are at the end of the grid - no more slots but there is an item to collect. Better late than never.");
   !pick_item_up;
   !check(slots).

// If the hero is on the final grid sqaure
// and all the collectable items have NOT been successfully collected
// then assume that some are missing
// and do NOT go to the goblin
+!check(slots) : pos(hero,7,7) & not all_items_collected & not is_teleportation_recovery_in_progress
   <- 
   .print("Hero has checked all slots but couldn't find all three items. The task will be aborted and our hero will live to fight another day until he finds the other items").


/* ------------------------ 
      Helper methods 
------------------------ */
// Given a collectable item is present and it has NOT been collected already
// Then pick item item up
// And add a belief that said item is picked up `+is_collected(Item)`
// And ensure that item has indeed been collected
// And check collected items to add a `+all_items_collected` belief if all items have been collected
+!pick_item_up
   <- 
   if (is_collectable_item_present(Item) & not is_collected(Item)) {
      .print("__________________This is the item: ", Item);
      pick(Item);
      +is_collected(Item);
      !ensureItemPickup(Item);
      !check_collected_items
   }.
   

//If there is no item where hero is stood, then do nothing
+!ensureItemPickup(_).

// If the Hero has collected all three collectable items
// set the `all_items_collected` belief (to true)
+!check_collected_items
   <- 
   if(is_collected(gem) & is_collected(coin) & is_collected(vase)) {
      +all_items_collected;
      .print("______________________________All collectable items have been successfully collected");      
   } else {
      .print("__________________________There are still some items to collect")
   }.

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

   ?previous_hero_cooridnate(XPrev, YPrev);
   .print("____________________________________________ The hero's previuos location is: ", XPrev, ",", YPrev);

   

   // Clear any beliefs
   -previous_hero_cooridnate(_, _);
   -previous_hero_sequential_location(_);

   ?pos(hero,XCurr,YCurr);
   +previous_hero_cooridnate(XCurr, YCurr);

   
   NewSequentialLocation = (YCurr * 8) + XCurr;

   .print("NewSequentialLocation is here: ", NewSequentialLocation);
   
   // if (not (NewSequentialLocation - PrevSequentialLocation) = 1) {
   //    .print("We have teleported!!! _______________________________________________________________", PrevSequentialLocation + 2);
   //    Teleporter_location = PrevSequentialLocation + 1;

   //    !is_teleported_at_last_square(Teleporter_location);
      
   //    XCoordinate = (Teleporter_location + 1) mod 8;
   //    YCoordinate = math.floor((Teleporter_location + 1) / 8);

   //    .print("++++++++++++++++++++++++++++", XCoordinate, ",", YCoordinate, "++++++++++++++++++++++++++++" );

   //    +previous_hero_sequential_location(Teleporter_location + 1);

   //    // Question: Maybe add belief
   //    !ensure_move_infornt_of_teleporter(XCoordinate, YCoordinate)
   // };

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
   .print("HERO HAS ARRIVAED IN FRONT OF TELEPORTER - THAT TELEPORTER IS NO MACTH FOR OUR HERO!!!");
   -is_teleportation_recovery_in_progress.

+!is_teleported_at_last_square(Teleporter_location)
   <-
   if (Teleporter_location = 63) {
      +is_teleported_at_last_square;
      +previous_hero_sequential_location(0);
      !check(slots)
   }.
   
// If none of the above apply, then do nothing    
+!check(slots).
