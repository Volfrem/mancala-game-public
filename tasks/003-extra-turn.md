# 003 — Earn an extra turn

Status: Ready for review

## Purpose

Reward a player whose last seed lands in their own store.

## Description

Extend the shared-device Kalah game for two players with this behavior. Each player owns six pits and one store; games begin with four seeds per pit.

## Acceptance criteria

- When the final seed of a move lands in the current player’s store, that player remains the current player.
- The board clearly indicates that the player has another turn.
- Consecutive store-ending moves each grant another turn.
- A move ending in a playing pit passes the turn unless another applicable game rule ends the game.

## Scope boundaries

Game completion takes precedence over extra turns once task 005 is implemented.

## Dependencies

Task 002, including its dependencies. Read the preceding tasks for the game behavior already established.
