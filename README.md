# “Please Play Demand at MSG” Productions presents: Phish – Midnight at the Garden

[![The flying hot dog, the whale, the clones, the lizards, the giant face, the milk carton and the balloon drop](preview.gif)](https://alicht.github.io/midnight-at-msg/)

18 Phish New Year's Eve shows, rebuilt in 3D: **https://alicht.github.io/midnight-at-msg/**

On a phone you swipe through a short film of each show. On a computer you can walk around the room. There is no sound.

It's rough, and it was made with Claude. Please make it better, or make your own version. Not created, endorsed by or affiliated with Phish or Madison Square Garden.

## What's here

- **The files at the top** are the finished website, exactly as it runs.
- **`source/game`** is the project itself. Open `source/game/project.godot` in [Godot 4.7](https://godotengine.org) and press Play.
- **`source/tools`** holds the scripts that made the models, pictures and films. Many run in Blender, and the ones that make people also need the MakeHuman base files, which are not included. You don't need any of them to change the game.
- **`source/docs/GAGS.md`** says what each show is based on, and what is a guess.

## Where to change things

| To change | Look in `source/game/scripts` |
|---|---|
| One show (its props, timing, lights) | the file named after it: `gamehendge.gd`, `ship.gd`, `clones.gd`, `hourglass.gd`... |
| The camera shots | `cuts.gd` |
| The room and the crowd | `arena.gd`, `crowd.gd` |
| The balloons in the ceiling | `nets.gd` |
| The order, names and descriptions | `tour.gd`, and each show's own file |

The web page itself is `source/docs/hosted_index.html`.

## Rebuild the website

You need Godot 4.7 with its web export templates, and Python 3 with `pillow`, `fonttools` and `brotli`.

```bash
source/build_site.sh /path/to/godot
```

This remakes the 3D part and the front page. It does not remake the films (`f_*.mp4` and `v_*.mp4`), which come from `source/tools/film.sh`.

## Help wanted

- Faces and people that look less like a video game
- Shows where the details are guesses: see `source/docs/GAGS.md`
- Corrections from anyone who was there

Open an issue or send a pull request.

## License

The code and our own models and pictures are under the [MIT License](LICENSE). Some things in here belong to other people and are **not** covered by it: read [NOTICE.md](NOTICE.md) before you reuse the art.
