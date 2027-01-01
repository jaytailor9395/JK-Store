# Sponsor page (https://jaytailor9395.github.io/sponsor/)

- `src/index.html`, `src/sponsor.js`, `src/board.js`: the page. `board.js` draws a board like `game/src/adart.gd`; change both together.
- Build: `npx esbuild src/sponsor.js --bundle --minify --outfile=<website repo>/sponsor/sponsor.js` and copy `index.html`.
- New photos: `game/tools/t_cal.gd` photographs the 12 places with patterns on the boards (to `/tmp/cal`). `game/tools/tour_cal.gd` is `src/adtour.gd` without the name plates. Then `python3 cal_proc.py <website repo>/sponsor` and `python3 cal_join.py <website repo>/sponsor` write the photos, the masks and `places.json`. Needs numpy, scipy, scikit-image, pillow.
- The owner's button opens the form `sponsor-photo.yml` of JK-Store; `tools/vb_button.py` there reads it.
