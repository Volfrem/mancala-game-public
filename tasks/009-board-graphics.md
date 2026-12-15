# 009 — Add graphics to the Kalah board

Status: Ready for review

## Purpose

Make the board read like a physical Kalah board while keeping each move and seed count easy to understand.

## Description

Give the existing two-player board a graphical treatment for pits, stores, and seeds. Keep the current game rules and controls intact.

## Acceptance criteria

- Players can distinguish pits from stores, see which pits face one another, and read exact seed counts even when a pit contains many seeds.
- The graphics stay in sync after sowing, captures, and the final seed sweep. The current turn, extra turn, and final result remain clear.
- The board is usable on narrow and wide screens. Legal moves and keyboard focus are visible without relying on color alone, and accessible names still convey each pit or store and its seed count.
- Storybook shows the graphical board at the start, during play, and at game end, including an empty pit and a high seed count.

## Scope boundaries

Board graphics only. No rule changes, animations, sound, or site-wide redesign. The visual style and implementation approach are not prescribed.

## Dependencies

Task 005, so the graphics can represent the complete board lifecycle. No dependency on replay or the in-app rules page.
