# Gathering alerts companion


The optional CoAGatheringAlerts companion addon requests nearby, active herbs, minerals and harvestable trees while the matching
tracking is enabled. The server returns visible nodes only when the character has the profession and meets the
node's gathering skill requirement. Current skill bonuses from gear and buffs count; gaining skill or changing
a bonus updates eligibility on the next scan. Skill filtering happens before the nearest-node limit.

Trees require Find Trees tracking, the Woodcutting gathering skill (732), a learned Woodcutting gathering
spell, and a compatible axe carried in equipment or bags. Woodworking alone and a banked axe do not qualify.
Tree requirements come from the object's native lock data, not a list of tree names. Protocol version 2
adds tree records; version 1 remains herb/mineral-only for older addons. The updated addon tries version 2
and falls back to version 1 when an older server does not answer, retrying negotiation after login or
`/gatherping on`. Once version 2 is confirmed, a lost response does not downgrade it for that session.

The addon keeps its normal minimap pulse, sound and repeat-alert suppression. Ordinary minimap tracking is
unchanged. Meeting the skill requirement does not guarantee reachability, free bag space or an uncontested node.
The gathering alert service is controlled by `Local.GatheringAlerts.Enable` and needs no SQL migration.
