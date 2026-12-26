# Pong demo

Two-player Pong implemented with the framework's current `Game`, `Input`, `Renderer`, `Rect`, and `Color` APIs.

## Build and run

```sh
mkdir -p bin
crystal build src/ping_pong.cr -o bin/ping_pong
./bin/ping_pong
```

Or build the Shards target:

```sh
shards build ping_pong
./bin/ping_pong
```

## Controls

| Player | Up | Down |
|---|---|---|
| Left | W | S |
| Right | Up arrow | Down arrow |

Escape quits the game.

## Rules

- The ball bounces off the top and bottom edges.
- Paddle hits reverse horizontal direction.
- The vertical bounce angle depends on the ball's hit position on the paddle.
- Ball speed increases slightly after paddle collisions, up to a cap.
- A player scores when the ball passes the opponent's paddle.
- First to five points wins.

## Implementation notes

`src/ping_pong.cr` contains the complete game. The update method handles input, movement, collision, and scoring. The draw method draws the court, paddles, ball, and a seven-segment score using `Renderer#fill_rect`.

The current framework has no text renderer, so the scoreboard and victory banner are geometric shapes. The game uses a fixed 960 × 540 playfield to match its non-resizable window.
