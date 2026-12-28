# What the license does not cover

The MIT License covers the code, and the models and pictures made for this project. It gives you no rights in the things below, which belong to others.

| What | Where | Belongs to |
|---|---|---|
| Phish's name, logo and song titles; the designs of the shows, props and characters | throughout; the logo is `source/game/textures/flag_2017.png` | Phish and the shows' designers |
| The look of the band members | `crowd.glb`, `riders.glb`, `band_*.png` | the people shown |
| The picture of Spock on the milk carton, and the carton's design | `source/game/textures/spock_2025.png` | the owners of Star Trek, Leonard Nimoy's estate, and Phish |
| Knicks, Rangers and performers' names and marks on the banners; the Madison Square Garden name | `banners.png`, `ring.png` | their owners |
| The volleyball face, drawn after the prop in *Cast Away* | `shows.png` | the film's owners |

Want a version without these? `source/tools/public_art.py` draws plain replacements for the pictures (not for the band), and `source/tools/public_copy.sh` makes a copy of the project that uses them.

The films, link pictures and built website files show the same things.

# Made with

- **Godot Engine**, MIT License: https://godotengine.org/license. The website includes the engine (`wasm.bin`, `index.js`).
- **MakeHuman** base body, clothes, hair and skins, for the people. The MakeHuman project says its bundled assets are released under CC0 1.0. The copies used here came from Ubuntu's older `makehuman-data` 1.1.1 package, whose files still carry AGPL headers from the same copyright holders. We have not compared the two file by file.
- **Anton** font, SIL Open Font License: `source/docs/Anton-OFL.txt`. Other lettering in the pictures uses Google Fonts under the same license.
- **Claude**, by Anthropic, which wrote the code and models.
