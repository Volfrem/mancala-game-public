# 001 — Start a new Kalah game

Status: Ready for review

## Purpose

Let two people sharing a device start a Kalah game and understand the initial board and whose turn comes first.

## Description

From the game's opening screen, players can start a new game. The game uses Kalah with six pits per player and four seeds in each pit. Each player also has a store for collected seeds.

The new board clearly distinguishes the two players, their pits, and their stores. Players can see the number of seeds in every pit and store, and which player takes the first turn.

## Acceptance criteria

- The opening screen offers a clearly labeled action to start a new game.
- Starting a game displays two rows of six pits, with four seeds in every pit: 48 seeds in total.
- Both players' stores begin empty.
- Each player's pits and store are clearly identifiable.
- Player 1 is clearly identified as the first player to move.
- Each seed count is readable without relying on counting decorative seed images.

## Scope boundaries

This task covers starting a game and viewing its initial state. Making moves, captures, extra turns, completing a game, restarting an existing game, computer opponents, and players joining from separate devices are separate tasks.

## Dependencies

None. This is the first player-facing increment.
