# idk — Godot 4 Third-Person Action-Adventure Vertical Slice

## Overview
This repository contains a lightweight Godot 4 project scaffolded for a solo/indie-friendly 3D action-adventure vertical slice (third-person). It includes:
- Player controller (CharacterBody3D) with walk/sprint/jump, mouse-driven camera orbit, and basic animation states.
- Enemy AI using NavigationAgent3D with patrol, chase, and attack behaviors.
- Main level with navigation, spawn points, checkpoint, lighting, and world geometry.
- HUD with health bar and objective text.
- GameManager autoload for state, health, objectives, and checkpoint handling.
- Input map preconfigured for keyboard/mouse.

Godot 4 is chosen because it is free, open-source, lightweight, and Git-friendly (text-based scenes, no massive binaries). It is well-suited for rapid iteration and version control in a solo workflow.

## Getting Started
1. Install **Godot 4.2+ (Mono not required)** from https://godotengine.org/.
2. Clone this repository:
   ```bash
   git clone https://github.com/pranavpreeth2007-dotcom/idk.git
   cd idk
   ```
3. Open `project.godot` in Godot (Project Manager → Import → select this folder).
4. Press **Play** to open the Main Menu, then start the level. The player can move (WASD), sprint (Shift), jump (Space), attack (Left Mouse / F), interact (E), and pause (Esc).

## Project Structure
- `project.godot` — Godot project configuration (autoloads, input map, main scene points to MainMenu).
- `.gitignore` — Ignores Godot-generated imports and temp files.
- `scenes/`
  - `player/Player.tscn` — Player scene with CharacterBody3D, camera rig, and animation player.
  - `enemy/Enemy.tscn` — Enemy scene with NavigationAgent3D and combat logic.
  - `levels/Main.tscn` — Playable level with navigation, multiple enemy spawns, checkpoint trigger, pickups, lighting, and environment.
  - `ui/HUD.tscn` — CanvasLayer HUD with health bar and objective text.
  - `ui/MainMenu.tscn` — Main menu with Play/Settings/Quit.
  - `ui/PauseMenu.tscn` — Pause overlay with Resume/Quit to Menu.
  - `ui/DeathScreen.tscn` — Dark overlay with “You Died” label and Respawn button.
- `scripts/`
  - `game_manager.gd` — Autoloaded global state (health, objectives, checkpoint, respawn).
  - `main.gd` — Level bootstrapper (spawns player/enemy, wires checkpoint, sets objective).
  - `player.gd` — Player controller script.
  - `enemy.gd` — Enemy AI script.
  - `hud.gd` — HUD logic.
  - `main_menu.gd`, `pause_menu.gd`, `death_screen.gd` — UI flows.
  - `checkpoint.gd`, `pickup.gd` — Checkpoint and collectible logic.
- `config/player_config.json`, `config/enemy_config.json` — Tunable gameplay values.

## Gameplay Loop (vertical slice)
1. Spawn in the test arena.
2. Explore and fight a patrolling enemy; it will chase within detection range and attack in melee range.
3. Reach the checkpoint to save respawn position.
4. On death, respawn at the last checkpoint with full health.
5. HUD displays health and current objective.

## Controls
| Action   | Mapping                         |
|----------|---------------------------------|
| Move     | WASD / Arrow Keys               |
| Jump     | Space                           |
| Sprint   | Left Shift                      |
| Attack   | Left Mouse Button / F           |
| Interact | E                               |
| Pause    | Esc                             |
| Camera   | Mouse movement (captured)       |

## Development Notes
- Navigation: `NavigationRegion3D` with a simple baked mesh allows AI pathfinding across the arena.
- Animation: Placeholder `AnimationPlayer` states (`Idle`, `Walk`, `Run`, `Attack`) are wired for future asset swaps.
- Modularity: Key values are exported on scripts for easy tuning in the editor (speed, damage, detection radii, etc.).
- Persistence: `GameManager` tracks checkpoint position and updates HUD; hooking up save/load can extend from here.
- Extensibility: Add more enemies, weapons, pickups, or quests by instancing new scenes and registering them with `GameManager` or level scripts.

## Roadmap
- Add real character/enemy meshes and animation assets; plug them into the `AnimationPlayer` or an `AnimationTree`.
- Implement lock-on, combo attacks, hit reactions, and stagger systems.
- Expand level geometry and add interactable pickups (health, stamina).
- Add audio (footsteps, attacks, ambient, UI).
- Add pause menu, settings, and save/load slots.
- Implement unit/integration tests with GUT/GDUnit once assets stabilize.

## Performance & Risks
- Scenes use primitive meshes and a simple navmesh; performance should be stable on most hardware. Replace primitives with optimized meshes and LODs when available.
- Keep `.import/` out of version control (already ignored). Large binary assets should be handled via Git LFS if introduced.
- AI and combat are deliberately simple; extend with steering/behavior trees as needed.
