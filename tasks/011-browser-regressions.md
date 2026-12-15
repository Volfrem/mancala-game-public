# 011 — Cover animated moves with browser regression tests

Status: Ready for review

## Purpose

Protect the timing and keyboard behavior of animated moves that cannot be exercised by server-side tests alone.

## Acceptance criteria

- Browser tests verify that stones and counts update on landing during sowing, capture, and the final sweep.
- Browser tests verify that rapid input cannot play the next move during an animation, including on an extra turn.
- Reduced-motion tests verify that moves still update the board and leave a readable summary without animation.
- A held Enter cannot restart a finished game; a fresh keypress still can.
- Contributors can run the browser suite locally, and pull requests run it automatically with diagnostic output on failure.

## Scope

Regression coverage only. No changes to rules, board graphics, or gameplay.

## Dependency

Task 010 provides board animations.
