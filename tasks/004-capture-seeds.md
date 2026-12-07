# 004 — Capture opposite seeds

Status: Ready for review

## Purpose

Let a player capture seeds by finishing in an empty pit on their own side.

## Description

Extend the shared-device Kalah game for two players with this behavior. Each player owns six pits and one store; games begin with four seeds per pit.

## Acceptance criteria

- If the final seed lands in a pit on the current player’s side that was empty immediately before that seed landed, and the directly opposite pit contains seeds, both the landing seed and all opposite seeds move into the current player’s store.
- Both affected pits are empty after the capture, and the store count reflects all captured seeds.
- No capture occurs when the opposite pit is empty, the landing pit already contained seeds, or the final seed lands on the opponent’s side.
- A capture passes the turn to the other player unless the game has ended.
- Pit opposition is defined by physical alignment across the two rows; captures preserve the total of 48 seeds.

## Scope boundaries

Use this capture rule without an empty-opposite-pit capture variation.

## Dependencies

Task 003, including its dependencies. Read the preceding tasks for the game behavior already established.
