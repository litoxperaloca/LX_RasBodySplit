# Changelog

## v1.1.0

### Added

- Character screen with a gamepad: the body hair button can be reached, and the menu to shave a short beard opens ready to use.
- Character creation with a gamepad: the body hair panel can be reached and used. X removes all clothes while you are in the clothing panel.
- Turning in place with the stick gets the same visual adjustment as with the keyboard.
- A notice on screen when an update of ra's Body Mod changed something this mod patches.

### Fixed

- Sitting: the adjustment looked at player 1 to know when anyone stood up, and never started when sitting down from the stick menu. It now follows each player.
- Sit-ups: when one player stopped, the other one could keep the wrong model. Cancelling from the exercise window acted on player 1.
- With two gamepads, the keyboard no longer changes player 1's model; if player 2 is the one on the keyboard, the keys are theirs.
- Grouping stains could make the game skip another mod's update for one frame.

## v1.0.0

First version.

- Player 2 comes back complete: The original only rebuilds player 1's body when a save is loaded. Any saved character that joins later now gets theirs, with the skin and hair they had.
- Hair and beard grow on everyone: Daily growth only ran for one player.
- Visual adjustments per player: A female player joining switched off the crouch adjustments of the other one, and the start-up calibration always ran on player 1.
- Lighter fights: The whole body was recalculated on every blood or dirt stain. The first one is still shown at once; the rest are grouped, four times per second at most.
