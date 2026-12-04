# 002 — Make a move and pass the turn

Status: Ready for review

## Purpose

Let players select a pit and see its seeds distributed around the board.

## Description

Extend the shared-device Kalah game for two players with this behavior. Each player owns six pits and one store; games begin with four seeds per pit.

## Acceptance criteria

- Only the current player can select one of their own nonempty pits; selecting an empty pit, the other player’s pit, or a store leaves the game unchanged.
- Picking a pit removes all its seeds and distributes them one at a time counterclockwise, beginning with the next pit.
- The current player’s store receives a seed when passed; the opponent’s store is always skipped.
- Distribution continues around the board for as many laps as necessary, including the original pit when reached again.
- For a move ending in an occupied playing pit, the other player becomes the current player and the board shows the updated counts.
- The total number of seeds across pits and stores remains 48.

## Scope boundaries

Extra turns, captures, and game completion are covered by tasks 003–005. This increment does not yet provide a complete Kalah ruleset.

## Dependencies

Task 001, including its dependencies. Read the preceding tasks for the game behavior already established.
