# 005 — Finish a game and show the result

Status: Ready for review

## Purpose

Let players complete a game and see the winner or a draw.

## Description

Extend the shared-device Kalah game for two players with this behavior. Each player owns six pits and one store; games begin with four seeds per pit.

## Acceptance criteria

- After every completed move, including any capture, the game ends immediately if either player’s six pits are all empty.
- All seeds remaining in the other player’s pits move into that player’s store, leaving every playing pit empty.
- The higher store count wins; equal store counts produce a draw.
- The final scores and result are clearly displayed, and the two stores together contain 48 seeds.
- No further moves can change a finished game.
- Game completion takes precedence over an extra turn, including when the last seed lands in the current player’s store.

## Scope boundaries

No early finish based solely on a player exceeding 24 seeds. Completing this task provides the full selected ruleset.

## Dependencies

Task 004, including its dependencies. Read the preceding tasks for the game behavior already established.
