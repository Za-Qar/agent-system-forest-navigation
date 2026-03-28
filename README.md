# Escape The Forest (Jason MAS)

This project was developed for the **CSCK504 Multi-Agent Systems** module (Master's level AI coursework).  
It demonstrates an autonomous `hero` agent in Jason that solves a quest in an 8x8 grid world by collecting a `gem`, `coin`, and `vase`, then delivering them to `Grodor` the `goblin`.

## Why This Project Exists

This project was built as assessed coursework for an AI Master's module on multi-agent systems.  
The core task was to implement the Hero agent (`hero.asl`) so it behaves rationally across different forest configurations: collect required items, decide when delivery is valid, and complete the quest reliably.

Compared with a basic search-and-deliver implementation, this version also addresses teleporter behavior, edge cases, and richer environment configurations.

## What The Agent Does

- Scans the forest in a systematic slot-by-slot order.
- Collects one of each required item (`gem`, `coin`, `vase`) when available.
- Avoids delivering early if all three items are not secured.
- Navigates to the goblin and drops items for stashing once quest conditions are satisfied.
- Handles teleporter-triggered displacement and resumes coherent search behavior.

## Project Structure

- `src/agt/hero.asl`: main Hero agent logic (beliefs, rules, goals, plans, comments)
- `src/agt/goblin.asl`: Goblin stash behavior
- `src/env/csck504/ForestEnv.java`: environment, percepts/actions, and scenario presets
- `forest.mas2j`: MAS entry point and selected environment configuration

## Run

Prerequisites: Java and Gradle.

```bash
gradle run
```

Default run uses:

- MAS config: `forest.mas2j`
- Environment argument: `csck504.ForestEnv(5)`

## Environment Presets (Configurable)

Change the environment number in `forest.mas2j`:

```text
environment: csck504.ForestEnv(<scenario_number>)
```

Preset meanings (from `ForestEnv.java`):

| Preset | Meaning |
|---|---|
| 0 | All three items present |
| 1 | Not all required items present |
| 2 | Goblin random position; key objects randomized |
| 3 | Duplicate items present |
| 4 | Teleporter present with duplicates |
| 5 | Fully random configuration (objects + possible teleporter + goblin) |
| 6 | Teleporter at last square `(7,7)`, missing one item |
| 7 | Teleporter at first square `(0,0)`, missing one item |
| 8 | All items present; one item placed at final square |
| 9 | Teleporter on grid edge (sequential-wrap test case) |
| 10 | Goblin at `(7,7)` with all items present |
| 11 | Goblin at `(7,7)` with not all items present |

## Screenshots

These screenshots show both runtime behavior and the design logic behind teleport recovery:

![Screenshot 1 - Full run view: left side is the Jason MAS Console showing action/percept trace (e.g., `next(slot)`, `pick(coin)`, sequential position updates), right side is the live 8x8 grid world state](assets/01.png)
![Screenshot 2 - Zoomed grid view: Hero, Goblin, items, and teleporter (`~T~`) placement in one test run](assets/02.png)
![Screenshot 3 - Teleporter mapping concept: sequential index equation used in `hero.asl` logic to translate between `(x,y)` and slot order when recovering after teleport events](assets/03.png)
