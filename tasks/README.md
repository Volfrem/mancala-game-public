# Planned work

Each numbered task describes one small, reviewable business increment. Tasks state desired behavior and acceptance criteria without prescribing technical implementation.

Read a task's description, scope, and dependencies before starting. Keep enough context in each task for an agent to take it independently. Use a separate branch and pull request per task; identify dependencies explicitly when stacking work.

| Task | Description | Status | Dependencies |
| --- | --- | --- | --- |
| [001](001-start-kalah-game.md) | Start a new Kalah game | Done | None |
| [002](002-sow-seeds.md) | Make a move and pass the turn | Done | 001 |
| [003](003-extra-turn.md) | Earn an extra turn | Done | 002 |
| [004](004-capture-seeds.md) | Capture opposite seeds | Done | 003 |
| [005](005-finish-game.md) | Finish a game and show the result | Done | 004 |
| [006](006-play-again.md) | Play again after a finished game | Done | 005 |
| [007](007-read-rules.md) | Read the rules of Kalah | Done | 005 |
| [008](008-vulnerability-scanning.md) | Add vulnerability scanning | Done | 001 |
| [009](009-board-graphics.md) | Add graphics to the Kalah board | Done | 005 |
| [010](010-board-animations.md) | Animate Kalah moves | Done | 009 |
| [011](011-browser-regressions.md) | Cover animated moves with browser regression tests | Done | 010 |
| [012](012-computer-opponent.md) | Play against the computer | Ready for review | 006, 010, 011 |
