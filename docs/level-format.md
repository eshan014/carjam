\# Level format (levels/\*.json)



\- `name`: text shown in the game.

\- `setting`: `construction`, `parking\_lot` or `traffic\_jam` (picks the scenery).

\- `arena`: `{ "center": \[x, y], "half": \[w, h] }`. Walls ring this box.

\- `exit`: `{ "side": "top|bottom|left|right", "offset": n, "width": n }`.

&#x20; A gap in that wall. `offset` slides it along the side (right on top/bottom, down on

&#x20; left/right). A closed pocket outside the gap holds the goal. Leave about 160 px of

&#x20; screen outside the exit side.

\- `walls`: optional extra obstacles, `{ "center": \[x, y], "half": \[w, h], "angle": degrees }`.

\- `cars`: `{ "type": name, "position": \[x, y], "heading": degrees, "fuel": n, "primary": true }`.

&#x20; Exactly one car is primary. `fuel` is optional (default: full tank).



Vehicle types are listed in `src/core/vehicle\_catalog.gd`; suggested vehicles per setting

are in `src/core/level\_settings.gd`.

