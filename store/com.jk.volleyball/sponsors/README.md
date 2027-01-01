# Sponsor kai rite mukvo

**Sahelo rasto: [button vali page](../../../docs/SPONSOR.md).** Button dabavo, form bharo, Create dabavo. Niche no rasto pan chale che.

1. Game ma **Sponsor > Jaherat banavo**: naam, line, offer, phone, rang, design ane nishan pasand karo. **Medan ma juo** thi tarat dekhase.
2. **Code copy** dabavo.
3. GitHub par Actions > **JK Volleyball sponsor** > Run workflow: `code` ma nakho, `dates` ma tarikh lakho (`2027-01-01 2027-01-31`, samay pan chale: `2027-01-31T10:00`), Run dabavo.

Code vagar pan chale: naam, line, offer, phone, rang ane `look` (jem ke `food rays wipe`) lakho.

Potani photo hoy to PNG ke JPG (2:1 maap, jem ke 1024x512, 1.5 MB thi nani) aa folder ma muko ane naam `image` ma lakho. File na naam ma khali a-z, 0-9, - ane _ rakho. Photo badlo to navu naam aapo.

Nishan: star shop phone tower food tea shirt book plus cut wheel gem gym home party tool | Design: band rays card bold | Badlav: slide roll flip fade wipe open tiles

## Jagya (package ane custom)

Button vali page na form ma package (Nanu, Madhyam, Motu, Badhi 12) ke **Custom** ma tick. Chalu sponsor ma **Jagya umero** ane **Jagya kadho** button.

`sponsors.json` ma `at` e j jagya che: `["gate", "wall:2"]` = gate, ane 6 mathi 2 building board. `at` na hoy to badhi 12. Nam: wall ring floor led hand flag ump gate start break replay result (`tools/vb_sponsor.py` ma `PLACES`, game ma `src/ads.gd` ma `WHERE`). Package badalva: `tools/vb_button.py` ma `SMALL`, `MID`, `BIG`, pachhi `python3 tools/vb_button.py forms` ane `page`.

Game 0.8.0 patch 3 thi chale che. Ena thi juna ma sponsor badhe dekhay.
