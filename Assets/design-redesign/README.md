# On Air — Redesign mockups

Eight screens of the redesign, drawn at three sizes. These are design mockups with invented shows and episodes, not captures of the app.

- iPhone, 1170 × 2532: `../Redesign-1170x2532/`
- iPad 13-inch portrait, 2064 × 2752: `../Redesign-iPad-2064x2752/`
- Mac window, 2880 × 1800: `../Redesign-macOS-2880x1800/`

`phone.py` holds the shared colors, icons, covers and controls, and the iPhone screens. `render.py` holds the iPad and Mac layouts and draws the PNGs, replacing the existing ones.

```sh
python3 render.py            # all three sets
python3 render.py ipad mac   # only these
python3 render.py --out DIR  # write somewhere else
```

It needs macOS, Python 3 with Pillow, Google Chrome in `/Applications`, and a network connection for the Archivo and Inter fonts from Google Fonts.
