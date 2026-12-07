# 006 — Play again after a finished game

Status: Ready for review

## Purpose

Let the same two players begin another game after viewing a result.

## Description

Extend the shared-device Kalah game for two players with this behavior. Each player owns six pits and one store; games begin with four seeds per pit.

## Acceptance criteria

- A finished game offers a clearly labeled action to play again.
- Playing again replaces the finished board with six pits per player containing four seeds each and two empty stores.
- Player 1 takes the first turn, and the previous result and extra-turn indication are cleared.
- Players can complete another game using the same rules.

## Scope boundaries

Restarting an unfinished game, player accounts, computer opponents, and separate-device play are outside this task.

## Dependencies

Task 005, including its dependencies. Read the preceding tasks for the game behavior already established.
