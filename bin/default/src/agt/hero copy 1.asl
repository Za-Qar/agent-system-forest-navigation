//STUDENT NAME: @TODO ADD MY NAME!!!!!
//STUDENT ID: @TODO ADD MY ID

//Hero is at the position of agent P (variable), if agent P's position is identical to Hero's position 
at(P) :- pos(P,X,Y) & pos(hero,X,Y).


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
// If the hero is not on the final grid sqaure, keep hero going to the next slot then reset the goal !check(slots)
+!check(slots) : not pos(hero,7,7) & not gem(hero) & not coin(hero) & not vase(hero)
   <- .print("Going to next slot");
   next(slot);
   !check(slots).

+!check(slots) : not pos(hero,7,7) & gem(hero)
   <- .print("Found gem_____________________");
   !ensureGemPick(gem);
   next(slot);
   !check(slots).

+!check(slots) : not pos(hero,7,7) & coin(hero)
   <- .print("Found coin_____________________");
   !ensureCoinPick(coin);
   next(slot);
   !check(slots).

+!check(slots) : not pos(hero,7,7) & vase(hero)
   <- .print("Found vase_____________________");
   !ensureVasePick(vase);
   next(slot);
   !check(slots).

// If the hero is on the final grid sqaure, do not go to the next slot
+!check(slots) : pos(hero,7,7)
   <- .print("We are at the end of the grid - no more slots");
   .print("_________________Hero curr loc is ", X, ",", Y);
   !take(gem, goblin);
   !take(coin, goblin);
   !take(vase, goblin).
   // moveTowards(X,Y).
   // !check(slots).


+!ensureGemPick(gem) : gem(hero)
   <- pick(gem);
   !ensureGemPick(gem).

//If there is no coin where here is stood, then do nothing
+!ensureGemPick(_). 

+!ensureCoinPick(coin) : coin(hero)
   <- pick(coin);
   !ensureGemPick(coin).

//If there is no coin where here is stood, then do nothing
+!ensurePick(_). 

+!ensureVasePick(vase) : vase(hero)
   <- pick(vase);
   !ensureGemPick(vase).

//If there is no coin where here is stood, then do nothing
+!ensureVasePick(_).

+!take(Something,Goblin) : true
   <- .print("Taking", Something, " to ", Goblin);
   ?pos(hero,X,Y); // Save current location
   .print("Hero's current location is ", X, ",", Y);
   !at(Goblin).

//Move agent Hero to the location of Agent Goblin
//If Hero is NOT at the same location as Agent Goblin, then Hero needs to move
+!at(Goblin): not at(Goblin) 
   <- ?pos(Goblin,X,Y); //Query the location of Agent Goblin
   .print("The location of the Goblin is: ", X, ",", Y);
   move_towards(X,Y).
   // !check(slots).
   // !goTo(X,Y). //Move Agent Hero to the known location of Agent Goblin

+!at(Goblin): at(Goblin). //If I am already at the location of Agent L, then do nothing


// Getters
// isOnItem :- gem(hero) ; coin(hero) ; vase(hero).

// foundItem(Item) :- Item = gem & gem(hero);
//                    Item = coin & coin(hero);
//                    Item = vase & vase(hero).

//If none of the above apply, then do nothing	    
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
