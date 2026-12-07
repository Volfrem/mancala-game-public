# Planned work

Each numbered task describes one small, reviewable business increment. Tasks state desired behavior and acceptance criteria without prescribing technical implementation.

Read a task's description, scope, and dependencies before starting. Keep enough context in each task for an agent to take it independently. Use a separate branch and pull request per task; identify dependencies explicitly when stacking work.

| Task | Description | Status | Dependencies |
| --- | --- | --- | --- |
| [001](001-start-kalah-game.md) | Start a new Kalah game | Done | None |
| [002](002-sow-seeds.md) | Make a move and pass the turn | Done | 001 |
| [003](003-extra-turn.md) | Earn an extra turn | Done | 002 |
| [004](004-capture-seeds.md) | Capture opposite seeds | Done | 003 |
| [005](005-finish-game.md) | Finish a game and show the result | Ready for review | 004 |
| [006](006-play-again.md) | Play again after a finished game | Planned | 005 |
| [007](007-read-rules.md) | Read the rules of Kalah | Planned | 005 |
| [008](008-vulnerability-scanning.md) | Add vulnerability scanning | Planned | 001 |
| [009](009-board-graphics.md) | Add graphics to the Kalah board | Planned | 005 |
| [010](010-board-animations.md) | Animate Kalah moves | Planned | 009 |
