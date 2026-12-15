# 010 — Animate Kalah moves

Status: Ready for review

## Purpose

Help players follow where seeds go and understand what changed during a move.

## Description

Add motion to the graphical board to show sowing, captures, and the final sweep. Keep the existing rules, counts, and controls usable with or without animation.

## Acceptance criteria

- Sowing shows the direction and destinations of the seeds, including wraparound and the skipped opponent's store.
- Captures and the end-of-game sweep show seeds moving to the correct store. After motion ends, displayed counts, turn, and result match the game state.
- Rapid clicks or key presses never cause a duplicate or out-of-turn move while motion is playing. Keyboard operation and focus remain usable.
- With reduced motion enabled, state changes are shown without movement and no information is lost.
- Storybook demonstrates sowing, capture, and final sweep with motion enabled and reduced.

## Scope boundaries

Board motion and two refinements to task 009: a beveled wooden tray with recessed wells, and overlapping heaps for wells with many seeds. No changes to rules or scoring. Sound is outside this task.

## Dependencies

Task 009 supplies the graphical board and depends on task 005 for the complete game rules.
