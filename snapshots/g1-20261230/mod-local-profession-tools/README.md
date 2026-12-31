# Local profession tools

Adds missing reusable starter tools to player characters when they learn a profession, and checks existing
professions on login. The module uses native skill hooks, so training through the Book of Artisans or another
trainer follows the same behavior.

| Profession | Tools supplied |
| --- | --- |
| Fishing | Fishing Pole (6256) |
| Skinning | Skinning Knife (7005) |
| Mining | Mining Pick (2901) |
| Blacksmithing | Blacksmith Hammer (5956) |
| Engineering | Blacksmith Hammer (5956), Arclight Spanner (6219), Gyromatic Micro-Adjustor (10498) |
| Enchanting | Runed Copper Rod (6218) |
| Inscription | Virtuoso Inking Set (39505) |
| Jewelcrafting | Jeweler's Kit (20815), Simple Grinder (20824) |

Tools go into bags, never replace equipped weapons, and save as ordinary inventory items. Equip the fishing pole
before fishing. The Arclight Spanner requires Engineering 50 to use; receiving it does not bypass that requirement.
Professions without reusable starter tools receive no extra items. Crafting materials, bait, higher-rank
enchanting rods, and advanced Alchemy stones remain part of normal progression.

Existing tools in equipment, bags, or the bank prevent duplicates. Usable upgraded fishing poles, compatible
enchanting rods, and compatible multi-tools count as already owned. A blacksmith/engineer receives only one
hammer. Banked tools stay in the bank. If bags are full, the player receives a message and the next login retries
only the missing tools. Discarded or sold starter tools are also restored on a later login while the profession
is still known. Random Playerbots are excluded.

The installer copies this module into the source tree before CMake configures the build. Starter-tool delivery
requires no SQL migration or client addon.

## Gathering alert protocol

The optional gathering service answers companion requests with nearby active herbs, minerals and harvestable
trees. It sends only visible nodes for which the character has the required profession and effective gathering
skill. Skill bonuses count, and eligibility is checked before applying the nearest-node limit.

Trees require Find Trees tracking, Woodcutting skill (732), a learned gathering spell, and a compatible axe in
bags or equipment. Woodworking alone and a banked axe do not qualify. Requirements come from native object lock
data. Protocol version 2 includes tree records; version 1 remains herb/mineral-only for existing companions.
`Local.GatheringAlerts.Enable` controls the service. No SQL migration is required.

Client UI assets and their isolated Lua fixtures are retained in the external gathering companion bundle.
Set `COA_GATHERING_COMPANION_DIR` to its root when selecting the `g1_gathering_addon` harness through
`tools/verify_all.py`. The bundle supplies `addon/CoAGatheringAlerts/` and `tests/cases.lua`; verification never
falls back to files in the installed game client. The server gameplay scenarios exercise native eligibility
and protocol behavior, while companion Lua checks cover response parsing and display-state decisions.
