local _G          = GLOBAL
local STRINGS     = _G.STRINGS
local SUBCATS     = STRINGS.SCRAPBOOK.SUBCATS
local SPECIALINFO = STRINGS.SCRAPBOOK.SPECIALINFO

-- Sub Categories.
SUBCATS.BLOWPIPEAMMO = "Darts Ammo"
SUBCATS.PLAYERACCESSORY = "Accessory"

-- Special Infos.
SPECIALINFO.DEBUFF_SUNDER =
[[
Sundered: Reduces target's Defense by 10%. Stacking up to 30%.
]]

SPECIALINFO.DEBUFF_CHILLED =
[[
Chilled: Reduces target's Movement Speed and Damage by 10%. Stacking up to 30%.
]]

SPECIALINFO.DEBUFF_BLEEDING =
[[
Bleeding: Deals 2 damage per second to the target. Stacking up to 6.
]]

SPECIALINFO.DEBUFF_HEMORRHAGE =
[[
Hemorrhage: Deals 3 damage every 5 seconds to the target until healed. Stacking up to 9.
]]

SPECIALINFO.BOOMERANG_REWORK =
[[
The survivor will automatically catch the boomerang when it comes back to them.

Can ricochet up to 3 additional targets after the initial hit. 10% Less damage for each successful ricochet.
]]

SPECIALINFO.FIRESTAFF_REWORK =
[[
Shoots projectiles that ignite targets on fire.

Fire Mastery: Projectiles are Controlled Burning.
]]

SPECIALINFO.ICESTAFF2_REWORK =
[[
Shoots freezing projectiles and inflicts targets with Chilled Debuff.

Chilled: Reduces the target's Movement Speed by 10%.
]]

SPECIALINFO.ICESTAFF3_REWORK =
[[
Shoots freezing projectiles and inflicts targets with Chilled Debuff.

Chilled: Reduces the target's Movement Speed and Damage by 10%.
]]

SPECIALINFO.HOWLITZER_REWORK =
[[
Hound's Tooth and Darts can be used as Ammo.
Planar Damage is added to Ammo that does not have it.

Can be further upgraded with an Elastispacer to enhance its storage capabilities.

When fully charged, press right-click to use its Special Ability.

Special Ability - Lunar Strike: Fires a projectile that explodes on the first target hit, dealing damage in a small area. Damage and Effects are based on the current Ammo used.

Lunar Strike has a 15 seconds Cooldown.
]]

SPECIALINFO.FIRESTAFF_UPGRADED =
[[
Shoots projectiles that ignite targets on fire.

When fully charged, press right-click to use its Special Ability.

Special Ability - Ignis Ardere: Summons a Meteor from the sky that deals Area Damage on impact, leaving a magma pool behind that burn targets for a few seconds.

Ignis Ardere has a 25 seconds Cooldown.

Fire Mastery: Projectiles are Controlled Burning.
]]

SPECIALINFO.ICESTAFF_UPGRADED =
[[
Does not freeze targets, it instead shoots projectiles that inflicts targets with Chilled Debuff.

When fully charged, press right-click to use its Special Ability.

Special Ability - Glacies Claudere: Summons an Ice Burst that lowers the temperature of everything around it, eventually freezing them. It can also convert Boulders into Mini Glaciers and create temporary ice tiles on the ocean.

Glacies Claudere has a 25 seconds Cooldown.

Chilled: Reduces target's Movement Speed and Damage by 10%. Stacking up to 30%.
]]

SPECIALINFO.BLOWPIPE =
[[
A weapon with a 1 slot container that can shoot darts.
Damage and Effects are based on the current Ammo used.
]]

SPECIALINFO.BLOWPIPE_RUINS =
[[
A weapon with a 1 slot container that can shoot darts.
Damage and Effects are based on the current Ammo used.

When fully charged, press right-click to use its Special Ability.

Special Ability - Darts Barrage: Fires 5 high velocity projectiles that damages the first target hit. Each projectile deals 17 Damage and can strike the same target multiple times.

Darts Barrage does not copy the Effects of the Ammo used.
Darts Barrage has a 15 seconds Cooldown.
]]

SPECIALINFO.BLOWPIPEAMMO_FIRE =
[[
Does Fire Damage which ignites targets.
]]

SPECIALINFO.BLOWPIPEAMMO_SLEEP =
[[
Puts targets to Sleep for 15 seconds.
]]

SPECIALINFO.BLOWPIPEAMMO_ELECTRIC =
[[
Does Electrical Damage which does more damage to wet targets.
]]

SPECIALINFO.BLOWPIPEAMMO_MOOSE =
[[
Galeforce: 30% Chance to create a Tornado that moves around randomly dealing 5 Damage every second to nearby targets.
]]

SPECIALINFO.BLOWPIPEAMMO_MALBATROSS =
[[
Feathered: Creates a flock of feathers around the main target that damages other nearby targets.
]]

SPECIALINFO.ABACUS =
[[
Damage is based on how smart the survivor is.
]]

SPECIALINFO.BLACKAMULET = 
[[
Abscond: Damage Taken is increased by 20%.

Hijack: Continuously drains Health from the wearer. Damage increases as Health decreases up to 200% bonus damage.

"This is where you fall."
]]

SPECIALINFO.BOOK_BIRCHNUT =
[[
Summons up to 8 Friendly Birchnutters to fight enemies.

"Protect me, squire!"
]]

SPECIALINFO.BOOK_LOOTING =
[[
Increases the chance of loot by 2.5% up to 15% from nearby targets.

"It is low indeed to profit in destruction."
]]

SPECIALINFO.BOOK_LUNARSTRIKE =
[[
Calls upon the power of the Moon to obliterate your enemies.

Lunar Beam: Summons up to 10 Lunar Beams on nearby targets. Targets inside the beam radius will consantly take damage.

"The Moon also rises."
]]

SPECIALINFO.COMPASS_KLAUS =
[[
Tracks and Reveals the Loot Stash.

Will reveal the user's location on the map to other survivors also holding a Naughty Compass.
]]

SPECIALINFO.FROZENSWORD =
[[
Chilled: Increased damage during the Winter. Decreases temperature by 15 degrees when held.

Blizzard: When fully charged, the next attack will instantly freeze the target. 6 seconds Cooldown between uses.

Intent: Increases Critical Strike Chance by 5% up to 15% during Winter.

Resolve: Increases Critical Strike Damage by 5% up to 15% during Winter.

"A frozen sword imbued with the winter's might."
]]

SPECIALINFO.DIVINGHAT =
[[
Decreases Movement Speed by 15%.

Ohmwrecker: Upon drowning, Prevents the survivor from losing items, taking damage and getting moisture. Drowning also damages the helmet.

"TOWER DIVE THIS GUY, NOW!"
]]

SPECIALINFO.MONKEYQUEENCROWNHAT =
[[
Moon Quay's Blessing: Prevents Accursed Trinkets from affecting the survivor.

Powder Gang: Powder Monkeys will not steal from the survivor and they can be recruited as followers.

Friendly Powder Monkeys will follow the survivor around and help them while on a boat, rowing in the same direction and attacking enemies with Cannons.

"Yes, that was a banana. *giggles* No one expects the banana."
]]

SPECIALINFO.ROCKYGAUNTLET =
[[
Increased Hammer Efficiency.

Decreases Movement Speed by 20%.

Vault Breaker: Increases Attack Speed by 25%. Inflicts targets with Sundered Debuff.

Sundered: Reduces target's Defense by 10%. Stacking up to 30%.

"If I want your opinion, I'll beat it out of you."
]]

SPECIALINFO.WAGSTAFF_RADIO =
[[
Allows the survivor to stay informed about important events happening in the world.

Some radio frequencies are only available after the specific conditions are met.

"A radio is just a death ray with a smaller power supply!"
]]

SPECIALINFO.WAGSTAFF_TRACKER =
[[
Tracks the item stored inside its container.

The dial pulse grows stronger as the survivor gets closer to the nearest item or thing that can give a copy of it.
]]

SPECIALINFO.SLINGSHOTAMMO_EXECUTE =
[[
Deathsworn: Critical Strikes have a chance to execute targets.

Does not work against some creatures and Giants.
]]

SPECIALINFO.SLINGSHOTAMMO_OPALPRECIOUS =
[[
Divine Intervention: Critical Strikes grants Invincibility for 2 seconds stacking up indefinitely.
]]

SPECIALINFO.SLINGSHOT_BAND_BEARGER =
[[
Resolve: Increases Critical Strike Damage by 30%.

It greatly increases how far you can shoot and how fast your ammo travels.
]]

SPECIALINFO.SLINGSHOT_HANDLE_DRAGONFLY =
[[
Intent: Increases Critical Strike Chance by 30%.

It moderately increases your firing rate, which will ramp up if you shoot continuously.

Prevents your Slingshot from catching on fire.
]]

SPECIALINFO.WX78MODULE_MAXSTATS =
[[
Plugs into WX-78's Alpha circuit board. Crafting recipe is scanned from Enlightened W.A.R.B.O.T or Shrouded Queen.

Requires 2 sockets and increases Maximum Health, Hunger and Sanity by 100 points.

Alpha Circuits Tinkering I boosts this circuit to have a 50% modifier to negative sanity auras and Hunger drain reduction by 25%.

Alpha Circuits Tinkering II boosts this circuit to provide 5% armor, increase the sanity gain of clothing items by 30% and Hunger drain reduction by 30%.
]]

SPECIALINFO.WX78MODULE_WATERPROOF =
[[
Plugs into WX-78's Beta circuit board. Crafting recipe is scanned from a Tentacle, Big Tentacle or Baby Tentacle.

Requires 1 socket and provides 25% waterproofness.

Beta Circuits Tinkering II boosts this circuit to provide 50% waterproofness.
]]

-- OMG what a bloated circuit.......
SPECIALINFO.WX78MODULE_SHADOWBOT =
[[
Plugs into WX-78's Beta circuit board. Crafting recipe is scanned from Umbral Abomination. Its effects can only be activated if WX-78 is Shadow Aligned.

Requires 2 sockets and Pacifies Shadow Creatures, every 6 consecutive hits against the same target within 3 seconds, performs Shadow Lunge, an attack that summons 6 Shadow Clones of WX-78 to strike the target. Shadow Lunge can be used every 20 seconds.

WX-78 can double tap or double click a direction to perform Shadowstep, a short distance dash that consumes 20 Hunger. Shadowstep can be used every 15 seconds.

If a Possessed Shadow Atrium is implanted in the chassis, WX-78 will receive a Shadow Shield that blocks an instance of damage every 5 seconds.

Beta Circuits Tinkering II boosts this circuit to provide 10% Critical Strike Chance and Critical Strike Damage, increases the damage of Shadow Lunge, and decreases the cooldown of both Shadow Lunge and Shadowstep.
]]

SPECIALINFO.WX78MODULE_LUNARBOT =
[[
Plugs into WX-78's Beta circuit board. Crafting recipe is scanned from Celestial Scion. Its effects can only be activated if WX-78 is Lunar Aligned.

Requires 2 sockets and Pacifies Lunar Creatures, provides immunity against major Crowd Control effects, Night vision and Enlightenment. Attacks deal 10% more damage, are 10% faster and ignore Planar Defense.

Beta Circuits Tinkering II boosts this circuit to provide 10% Critical Strike Chance and Critical Strike Damage, critical strikes inflicts targets with Sundered Debuff.

Additional immunity against being Pinned, Mind Control, Diziness and improves vision inside storms. Also removes Night vision and Enlightenment filters.
]]

SPECIALINFO.WX78MODULE_THIEF =
[[
Plugs into WX-78's Beta circuit board. Crafting recipe is scanned from a Splumonkey or Powder Monkey.

Requires 3 sockets and provides a 10% chance of dropping additional loot.

Beta Circuits Tinkering II boosts this circuit to prevent creatures from stealing items from WX-78's inventory and increases loot chance by 1.5%.
]]

SPECIALINFO.BALATRO_DECK =
[[
Each attack throws the first card of the hand. The hand is always visible and the deck is shuffled again when it runs out of cards.

Suits: Inflicts different kinds of Debuffs. Including Sundered, Chilled, Bleeding and Lifesteal.

Ranks: Each one from Two to King adds a different tricks. Aces are the strongest and have their own effects.

Joker: There are two in each deck. Their effect is unique for each survivor and cannot be used by other survivors.

"The house always wins."
]]

SPECIALINFO.VAULT_DAGGER =
[[
Intent: Increases Critical Strike Chance by 20%.

Thousand Blades: Every 5 consecutive hits against the same target within 3 seconds strikes them multiple times.

When fully charged, press right-click to use its Special Ability.

Special Ability - Shadow Hurl: Throws the Possessed Dagger and stops at the first target hit dealing twice the damage, then returns to its wielder.

Shadow Hurl has a 2 seconds Cooldown.

"The only thing I know for real."
]]

SPECIALINFO.VAULT_SPEAR =
[[
Resolve: Increases Critical Strike Damage by 20%.

When fully charged, press right-click to use its Special Ability.

Special Ability - Grim Deliverance: Leaps into the air to the target location and slams the ground unleashing a shockwave that deals twice the damage to all targets and heals the survivor for 1% of every target's maximum health.

Targets near the center always receive Critical Damage and are inflicted with Sundered Debuff.

Grim Deliverance has a 30 seconds Cooldown.

"SALVATION IN BLOODSHED!"
]]

SPECIALINFO.ACCESSORY_BISHOPHEAD =
[[
Decreases Movement Speed by 10%.

High Voltage: When attacking creates a Shockwave that deals Electric Damage. 10 seconds Cooldown between uses.
]]

SPECIALINFO.ACCESSORY_BLACK_ROSE =
[[
Mirror: Reflects 50% of the damage back to the attacker.

"The Black Rose shall bloom once more."
]]

SPECIALINFO.ACCESSORY_BOOTS_MOOSE =
[[
Slippery When Wet: Increases Movement Speed by 25% when it's raining or Wetness is above 50%.

"Woaahooohhhhwoahwooaahhhh!!!"
]]

SPECIALINFO.ACCESSORY_CATCUBE =
[[
Feline Prowess: Increases Damage by 25% and Decreases Damage Taken by 10% against Hounds and Vargs.

"Yayyyyyyyyyy!!!!!!!!!!!"
]]

SPECIALINFO.ACCESSORY_LUCK_DICE =
[[
Wheel of Fortune: At the start of each day, gives the survivor between 0-2 of Luck.

"It ain't luck. It's destiny."
]]

SPECIALINFO.ACCESSORY_MAGIC_CANDLE =
[[
Haunted: Summons a Magic Candle that provides light.

"Hey, it's me. Geist, the Candle."
]]

SPECIALINFO.ACCESSORY_MINOTAURBLOOD =
[[
Ancient Power: Increases Health by 50.
Ancient Curse: Decreases Sanity by 50.

"It takes more than that to kill a bull moose."
]]

SPECIALINFO.ACCESSORY_MINOTAURBOOK =
[[
Ancient Power: Increases Sanity by 50.
Ancient Curse: Decreases Health by 50.

"Some things are best left forgotten."
]]

SPECIALINFO.ACCESSORY_MINOTAURFRUIT =
[[
Ancient Power: Increases Hunger by 50.
Ancient Curse: Decreases Health and Sanity by 25.

"Hunger will never sleep."
]]

SPECIALINFO.ACCESSORY_MOON_PENDANT =
[[
Moonlight Vigil: Grants bonuses based on the Moon Phase.

New: Grants -18 Sanity per minute.

Quarter: Increases Movement Speed by 5% and grants +3 Sanity per minute.

Half: Increases Movement Speed by 10% and grants +4 Sanity per minute.

Three Quarter: Increases Movement Speed by 15% and grants +6 Sanity per minute.

Full: Increases Movement Speed by 20%, Increases Damage by 20%, grants +18 Sanity per minute and regenerates 1 Health per second.

Lunar Rays: During Full Moon slowly regenerates itself by 2% every 20 seconds while on the ground.

"Everlasting as the Moon."
]]

SPECIALINFO.ACCESSORY_REDRING =
[[
Boiling Blood: Killing creatures increases the survivor's temperature by 2-3 degrees.

Thermal Absorption: Freezing Damage affects the ring instead of the survivor. Consumes 1 use per point of damage absorbed.

"My blood... boils!"
]]

SPECIALINFO.ACCESSORY_BLUERING =
[[
Cold Blood: Killing creatures lowers the survivor's temperature by 2-3 degrees.

Thermal Absorption: Overheat Damage affects the ring instead of the survivor. Consumes 1 use per point of damage absorbed.

"Keep it cool, man! Keep it cool."
]]

SPECIALINFO.ACCESSORY_PURPLERING =
[[
Intent: Increases Critical Strike Chance by 1% up to 40% as Sanity decreases.

Resolve: Increases Critical Strike Damage by 10%.

"Mortality clarified in a single strike!"
]]

SPECIALINFO.ACCESSORY_ORANGERING =
[[
Haste: Allows the survivor to perform actions much faster and doubles Work Efficiency for Chopping, Hammering and Mining.

"I am lightning. I am speed."
]]

SPECIALINFO.ACCESSORY_YELLOWRING =
[[
Frenesi: Increases Attack Speed by 25%.

Mindfulness: Killing creatures restores 1-3 Sanity.

"Let's end this quickly. I have things to do."
]]

SPECIALINFO.ACCESSORY_GREENRING =
[[
Overflow: 10% Chance to Duplicate the item crafted.

"His greed sickens me. He doesn't need two items."
]]

SPECIALINFO.ACCESSORY_BLACKRING =
[[
Tiamat: Allows the survivor to deal Area Damage but halves every Damage Dealt.

"Hear the silence after annihilation."
]]

SPECIALINFO.ACCESSORY_OPALPRECIOUSRING =
[[
Lifeline: Upon falling below 25% Health, grants Invincibility for 10 seconds. 30 seconds cooldown between uses.

"By the light of the Moon!"
]]

SPECIALINFO.ACCESSORY_WAGDRONEALLY =
[[
Blitz: Summons a friendly Warbler that provides assistance.

"A flying drone gathers no rust."
]]

SPECIALINFO.ACCESSORY_GLOVES_LIFESTEAL =
[[
Bloodlust: Killing creatures restores health equal to 10% of the target's maximum health over 5 seconds.

"Our thirst for blood satiates us, soothes our fears."
]]

SPECIALINFO.ACCESSORY_CRIT_STONE =
[[
Practice Makes Lethal: Permanently increases Critical Strike Chance by 1.66% each time the survivor defeats a Giant up to 25%.

Sharpness: On max stacks, permanently increases Critical Strike Damage by 10%.

"Passed from Huntress to Huntress, to fell foe after foe."
]]