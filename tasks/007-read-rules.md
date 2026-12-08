# 007 — Read the rules of Kalah

Status: Ready for review

## Purpose

Help players understand the game without leaving the application.

## Description

Extend the shared-device Kalah game for two players with this behavior. Each player owns six pits and one store; games begin with four seeds per pit.

## Acceptance criteria

- Players can access rules from the opening screen and during a game.
- The rules explain the goal, initial setup, pit and store ownership, counterclockwise sowing, skipping the opponent’s store, extra turns, captures, game completion, and draws.
- The rules state that captures require seeds in the opposite pit and that remaining seeds are collected by their owner at game end.
- Opening and closing the rules during a game preserves the board, current player, and result.

## Scope boundaries

Explain the selected six-pit, four-seed Kalah rules only; alternative variants and strategy tutorials are outside this task.

## Dependencies

Task 005, including its dependencies. Read the preceding tasks for the game behavior already established.
