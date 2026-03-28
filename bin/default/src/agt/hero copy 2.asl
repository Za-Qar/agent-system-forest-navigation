//STUDENT NAME: @TODO ADD MY NAME!!!!!
//STUDENT ID: @TODO ADD MY ID

//Hero is at the position of agent P (variable), if agent P's position is identical to Hero's position 
at(P) :- pos(P,X,Y) & pos(hero,X,Y).

// Rule to check if a collectable item is at the Hero agent's current location
// then pick it up if it is
is_collectable_item_present(Item) :- gem(hero) & Item = gem.
is_collectable_item_present(Item) :- coin(hero) & Item = coin.
is_collectable_item_present(Item) :- vase(hero) & Item = vase.

//Initial beliefs
-is_collected(gem).
-is_collected(coin).
-is_collected(vase).
-all_items_collected.
-is_quest_completed.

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
// If the hero is not on the final grid sqaure, 
// and if no collectable item is on the grid sqaure,
// keep hero going to the next slot 
// then reset the goal !check(slots)
+!check(slots) : not pos(hero,7,7) & not gem(hero) & not coin(hero) & not vase(hero)
   <- .print("Going to next slot");
   next(slot);
   !check(slots).

// +!check(slots) : not pos(hero,7,7) & (gem(hero) | coin(hero) | vase(hero))
//    <- !pick_item_up;
//    .print("__________________Is quest complete? ", is_quest_completed);
//    next(slot);
//    .print("__________________Next is called");
//    !check(slots).

// Plan to pick items up when not at the end of the grid
// and when one of the collectable items is on a sqaure that the hero is on.
// Given all items have been picked up after the `!pick_item_up` is called
// take all items to the goblin
// Otherwise, go to next slot
// and reset the goal !check(slots)
+!check(slots) : not pos(hero,7,7) & (gem(hero) | coin(hero) | vase(hero)) & not all_items_collected
   <- !pick_item_up;
   if (all_items_collected) {
      .print("____________________All items collected, proceeding to goblin.");
      !take_items_to_goblin
   } else {
      next(slot);
      !check(slots)
   }.

// If the hero is on the final grid sqaure
// and one of the collectable items is on that grid square
// then pick item up
// and reset the gaol !check(slots)
+!check(slots) : pos(hero,7,7) & (gem(hero) | coin(hero) | vase(hero))
   <- .print("We are at the end of the grid - no more slots");
   .print("_________________Hero curr loc is ", X, ",", Y);
   !pick_item_up;
   !check(slots).

// If the hero is on the final grid sqaure
// and all the collectable items have NOT been successfully collected
// then assume that some are missing
// and do NOT go to the goblin
+!check(slots) : pos(hero,7,7) & not all_items_collected
   <- .print("We are at the end of the grid - no more slots");
   ?pos(hero,X,Y);
   .print("_________________Hero curr loc is ", X, ",", Y).


/* -------- Helper methods -------- */
+!pick_item_up
   <- if (is_collectable_item_present(Item)) {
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
   <- if(is_collected(gem) & is_collected(coin) & is_collected(vase)) {
      +all_items_collected;
      .print("______________________________All collectable items have been successfully collected");
      // If all items have been collected
      // then there is no need to continue the grid
      // and take the collected items to the goblin
      !take_items_to_goblin
      
   } else {
      .print("__________________________There are still some items to collect")
   }.

+!take_items_to_goblin : not at(goblin)
   <- .print("_______________________Taking collected items to goblin");
   // ?pos(hero,X,Y); // Save current location
   // .print("Hero's current location is ", X, ",", Y);
   ?pos(goblin,X,Y);
   .print("The location of the Goblin is: ", X, ",", Y);
   move_towards(X,Y);
   !take_items_to_goblin.
   
+!take_items_to_goblin: at (goblin)
   <- .print("At the goblin's sqaure");
   drop(gem);
   drop(coin);
   drop(vase);
   +is_quest_completed.

//Move agent Hero to the location of Agent Goblin
//If Hero is NOT at the same location as Agent Goblin, then Hero needs to move
+!at(Goblin): not at(Goblin) 
   <- ?pos(Goblin,X,Y); //Query the location of Agent Goblin
   .print("___________________________The location of the Goblin is: ", X, ",", Y);
   move_towards(X,Y).
   // !check(slots).
   // !goTo(X,Y). //Move Agent Hero to the known location of Agent Goblin

+!at(Goblin): at(Goblin). //If I am already at the location of Agent L, then do nothing

/* Plan when quest is completed */
+!check(slots) : is_quest_completed
   <- .print("_____________________Quest completed, no further action").

/* Triggers */

// Given all items have been collected
// and this trigger is triggered
// when there is no need to continue the grid
// then drop the `!check(slots)` goal
// and take the collected items to the goblin
// +all_items_collected
//    <- .print("______________________________All collectable items have been successfully collected");
//       .drop_goal(check(slots));
//       !take_items_to_goblin.

/* If none of the above apply, then do nothing */	    
+!check(slots).



//Move agent Hero to the location of Agent Goblin
//If Hero is NOT at the same location as Agent Goblin, then Hero needs to move
// +!at(Goblin): not at(Goblin) 
//    <- ?pos(Goblin,XGoblin,YGoblin); //Query the location of Agent Goblin
//    .print("The location of the Goblin is: ", XGoblin,YGoblin);
//    moveTowards(XGoblin,YGoblin).
   // !goTo(X,Y). //Move Agent Hero to the known location of Agent Goblin

//Make Agent Hero go to a known location X,Y
//If agent Hero is NOT currently at location X, Y then I Hero needs to move
// +!goTo(X,Y): not pos(r1,X,Y)  
//    <- .print("Moving Towards ", X, ",", Y); 
//    moveTowards(X,Y); //Move one step towards X,Y
//    !goTo(X,Y). //And check again if I still need to move
