# Truco 2

![Godot](https://img.shields.io/badge/Godot-4.7-478CBF?style=for-the-badge&logo=godotengine&logoColor=white)
![GDScript](https://img.shields.io/badge/GDScript-Language-478CBF?style=for-the-badge&logo=godotengine&logoColor=white)
![Steam](https://img.shields.io/badge/Steam-Multiplayer-171A21?style=for-the-badge&logo=steam&logoColor=white)
![Tests](https://img.shields.io/badge/Tests-GUT-2EA44F?style=for-the-badge)
![Status](https://img.shields.io/badge/Status-In_development-yellow?style=for-the-badge)

**Truco 2** is a pixel art card game based on **Truco Paulista**, the Brazilian trick-taking card game, with online multiplayer through Steam. It is built with Godot and GDScript.

The project started as my final project (TCC) for the Systems Analysis and Development degree. I plan to release it on **Steam by the end of 2027**.

> Status: MVP in development, with 1v1 matches (local against a bot, or online through Steam).

## About the game

Truco is played with a 40-card deck. Each hand has up to three tricks ("quedas"), the strongest cards ("manilhas") change every hand based on the face-up card ("vira"), and any player can call **Truco** to raise the stakes from 1 to 3, 6, 9 and 12 points. The first team to reach 12 points wins the match.

Truco 2 keeps the traditional rules and adds its own art and, in future versions, new mechanics, items and customization.

## Features

### Implemented

- 40-card deck, shuffling, dealing and the vira.
- Card strength and manilhas, including the suit order (clubs > hearts > spades > diamonds).
- Turn management and move validation.
- Trick evaluation, ties and scoring up to 12 points.
- Truco calls and raises (1, 3, 6, 9, 12).
- Drag-and-drop cards.
- Local mode against a basic bot.
- Steam lobbies: create and join.
- Online multiplayer with SteamMultiplayerPeer.
- Host-authoritative game state, with public and private data kept apart.
- Pixel art sprites and sound effects made for the game.
- Automated tests with GUT.

### Planned

- [ ] 2v2 matches.
- [ ] Items and special mechanics.
- [ ] Character and card customization.
- [ ] Collectibles.
- [ ] More animations, sound effects and visual polish.
- [ ] Interactions and easter eggs.
- [ ] Steam release (target: end of 2027).

## Tech stack

| Technology | Use |
|---|---|
| Godot Engine 4.7 | 2D game engine |
| GDScript | Game logic, UI and systems |
| Steamworks / GodotSteam | Steam services |
| SteamMultiplayerPeer | Multiplayer transport |
| Godot Multiplayer API | RPC communication |
| GUT (Godot Unit Test) | Automated tests |
| Aseprite | Pixel art and sprites |

## Multiplayer architecture

The main technical challenge is keeping both players on the same match state without leaking private information, such as the opponent's cards.

The game uses a **host-authoritative** model: the host keeps the official match state, and clients only send requests.

### How a move works

1. The player picks a card and requests a move.
2. The request goes to the host.
3. The host checks that the move is valid (turn, and that the card is really in that player's hand).
4. The game logic updates the match state.
5. The host sends the result to the players.
6. Each client updates its interface with the data it is allowed to see.

### Public and private state

Data sent over the network is split in two:

- **Public state:** vira, current turn, score, bets, trick history and how many cards each player holds.
- **Private state:** the cards in each player's hand, sent only to that player.

Every payload is serialized and validated on arrival: required keys, data types, card ranges and the **protocol version**, so outdated or tampered data is rejected.

## Code structure

| Component | Responsibility |
|---|---|
| `GameManager` | Rules, turns, bets and scoring |
| `NetworkManager` | Steam connection, lobbies and peers |
| `OnlineMatchCoordinator` | Online match coordination and sync |
| `MatchController` | Connects game logic and interface |
| `DeckManager` | Deck creation, shuffling and dealing |
| `CardData` | Card values, suits and strength |
| `CardSerializer` | Card serialization and validation |
| `MatchStateSerializer` | Match state serialization and validation |

Components talk through Godot signals, which keeps game logic apart from the visuals and the network layer.

## Tests

Automated tests use [GUT (Godot Unit Test)](https://github.com/bitwes/Gut) and live in `test/unit/`.

| File | What it covers |
|---|---|
| `test_cartas.gd` | Card strength, manilha from the vira (including 3 → 4), manilha suit order, the 40-card deck and dealing |
| `test_serializacao.gd` | Network data validation: card round trip, invalid cards, wrong types, old protocol version, tampered private hand, inconsistent trick result |
| `test_regras.gd` | Game rules: card not in hand, playing out of turn or during a Truco call, the 1 → 3 → 6 → 9 → 12 sequence, running from a Truco |
| `test_rodada.gd` | Who wins a hand, including ties |

### Running the tests

- **In the editor:** open the GUT panel at the bottom, set the directory to `res://test/unit` and click **Run All**.
- **From the command line:**

  ```bash
  godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://test/unit -gexit
  ```

## Running the project

The project is still in development and needs some setup.

1. Clone the repository:

   ```bash
   git clone https://github.com/Joao-Marcos-Melo/Truco-2.git
   ```

2. Open Godot 4.7 and import `project.godot`.
3. Make sure the GodotSteam addon is installed (it is in `addons/godotsteam`).
4. Run the main scene.

**Note:** online multiplayer uses Steam, so the Steam client needs to be open.

## Author

Developed by João Marcos as the final project (TCC) of the Systems Analysis and Development degree at FUNDEC - Unifadra Dracena.

I handle the whole project: game logic, multiplayer architecture, Steam integration, interface, pixel art, sound effects, tests and debugging.
