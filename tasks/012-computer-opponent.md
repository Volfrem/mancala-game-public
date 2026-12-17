# 012 — Play against the computer

Status: Ready for review

## Purpose

Let one person play a complete game of Kalah locally without a second player.

## Acceptance criteria

- The opening screen offers solo play and keeps the existing shared-browser game.
- The human plays Player 1 and starts. The computer uses legal moves as Player 2, takes earned extra turns, and cannot be controlled by the human.
- Computer moves wait for the previous animation to finish and work with reduced motion. The board distinguishes the two sides and announces whose turn it is.
- The same rules and scoring apply. Play again keeps the selected mode.

## Scope

One local computer opponent. No difficulty settings, online play, or external services.

## Dependencies

Tasks 006, 010, and 011 cover replay, animations, and browser regression coverage.
