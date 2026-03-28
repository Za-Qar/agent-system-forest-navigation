// STUDENT NAME: [Your Name]
// STUDENT ID: [Your ID]

// Hero is at the position of agent P if their positions are identical
at(P) :- pos(P, X, Y) & pos(hero, X, Y).

// Rule to check if a collectable item is at the Hero agent's current location
is_collectable_item_present(Item) :- gem(hero) & Item = gem.
is_collectable_item_present(Item) :- coin(hero) & Item = coin.
is_collectable_item_present(Item) :- vase(hero) & Item = vase.

// Initial beliefs
-is_collected(gem).
-is_collected(coin).
-is_collected(vase).
-all_items_collected.
-is_quest_completed.

// Initial goal
!check(slots).
!started.

/*
 * When the agent achieves "started", print the message.
 */
+!started 
   <- .print("I'm not scared of that smelly Goblin!").

 /* -------- Plans -------- */

// Plan when quest is completed
+!check(slots) : is_quest_completed
   <- .print("Quest completed, no further action. You are my hero!!").

// If the hero is not on the final grid square
+!check(slots) : not pos(hero, 7, 7) & not gem(hero) & not coin(hero) & not vase(hero)
   <- !save_position;
      next(slot);
      !check_for_teleportation;
      !check(slots).

// If an item is present
+!check(slots) : not pos(hero, 7, 7) & (gem(hero) | coin(hero) | vase(hero)) & not all_items_collected
   <- !pick_item_up;
      if (all_items_collected) {
         .print("All items collected, proceeding to goblin.");
         !take_items_to_goblin
      } else {
         next(slot);
         !check(slots)
      }.

// At the final grid square with an item
+!check(slots) : pos(hero, 7, 7) & (gem(hero) | coin(hero) | vase(hero)) & not all_items_collected
   <- !pick_item_up;
      !check(slots).

// At the final grid square and all items are missing
+!check(slots) : pos(hero, 7, 7) & not all_items_collected
   <- .print("Checked all slots, but some items are missing. Aborting task.").

/* -------- Helper Methods -------- */

+!save_position
   <- ?pos(hero, X, Y);
      +current_position(X, Y).

+!check_for_teleportation
   <- ?pos(hero, X, Y);
      current_position(XPrev, YPrev);
      DX = X - XPrev;
      DY = Y - YPrev;
      if (DX > 1) {
          .print("Teleportation detected! (DX > 1)");
          !handle_teleportation(XPrev, YPrev, X, Y)
      } else if (DX < -1) {
          .print("Teleportation detected! (DX < -1)");
          !handle_teleportation(XPrev, YPrev, X, Y)
      } else if (DY > 1) {
          .print("Teleportation detected! (DY > 1)");
          !handle_teleportation(XPrev, YPrev, X, Y)
      } else if (DY < -1) {
          .print("Teleportation detected! (DY < -1)");
          !handle_teleportation(XPrev, YPrev, X, Y)
      } else {
          -current_position(XPrev, YPrev);
          +current_position(X, Y)
      }.

+!handle_teleportation(XPrev, YPrev, XCurr, YCurr)
   <- .print("Handling teleportation from (", XPrev, ", ", YPrev, ") to (", XCurr, ", ", YCurr, ").");
      +teleporter_location(XPrev, YPrev);
      !resume_scanning.

+!resume_scanning
   <- .print("Resuming scanning after teleportation.");
      !check(slots).

+!pick_item_up
   <- if (is_collectable_item_present(Item)) {
         pick(Item);
         +is_collected(Item);
         !check_collected_items
      }.

+!check_collected_items
   <- if (is_collected(gem) & is_collected(coin) & is_collected(vase)) {
         +all_items_collected;
         .print("All items collected.")
      }.

+!take_items_to_goblin : not at(goblin)
   <- ?pos(goblin, X, Y);
      move_towards(X, Y);
      !take_items_to_goblin.

+!take_items_to_goblin : at(goblin)
   <- .print("At goblin, delivering items.");
      !drop_collected_item(gem);
      !drop_collected_item(coin);
      !drop_collected_item(vase);
      +is_quest_completed.

+!drop_collected_item(Item) : is_collected(Item)
   <- drop(Item);
      -is_collected(Item).

/* -------- Default Plan -------- */

+!check(slots).
