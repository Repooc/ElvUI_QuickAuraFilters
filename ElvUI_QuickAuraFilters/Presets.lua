local addonName, Engine = ...
local QAF = Engine[1]

QAF.presets = {
	-- Nameplate selections supplied by plusmouse. Candidate 1 means exclude (gray).
	blizzardBuffs = {
		name = 'Blizzard Buffs',
		desc = 'Two groups: non-important stealable buffs, then important buffs. Matches the supplied Blizzard nameplate filter selection; no duration or list restrictions.',
		module = 'nameplates',
		filters = {
			{ filter = 'HELPFUL||!IMPORTANT', candidates = { isStealable = true } },
			{ filter = 'HELPFUL||IMPORTANT' }
		}
	},
	blizzardDebuffs = {
		name = 'Blizzard Debuffs',
		desc = 'One group: your non-crowd-control debuffs, including nameplate-only auras. Requires NP: Personal and excludes NP: All (gray). No duration or list restrictions.',
		module = 'nameplates',
		filters = {
			{ filter = 'HARMFUL||PLAYER||INCLUDE_NAME_PLATE_ONLY||!CROWD_CONTROL', candidates = { nameplateShowPersonal = true, nameplateShowAll = 1 } }
		}
	},
	blizzardCC = {
		name = 'Blizzard CC',
		desc = 'Two groups: crowd-control debuffs, then other debuffs marked NP: All while excluding NP: Personal (gray). Keep separate from the Blizzard Debuffs selection. No duration or list restrictions.',
		module = 'nameplates',
		filters = {
			{ filter = 'HARMFUL||CROWD_CONTROL' },
			{ filter = 'HARMFUL||!CROWD_CONTROL', candidates = { nameplateShowAll = true, nameplateShowPersonal = 1 } }
		}
	},
	allBuffs = { name = 'All Buffs', desc = 'All available buffs, with no duration, list, or candidate restrictions.', filters = { { filter = 'HELPFUL' } } },
	allDebuffs = { name = 'All Debuffs', desc = 'All available debuffs, with no duration, list, or candidate restrictions.', filters = { { filter = 'HARMFUL' } } },
	ownBuffs = { name = 'My Buffs', desc = 'Your buffs, with no duration limit.', filters = { { filter = 'HELPFUL||PLAYER' } } },
	ownDebuffs = { name = 'My Debuffs', desc = 'Your debuffs, with no duration limit.', filters = { { filter = 'HARMFUL||PLAYER' } } },
	shortBuffs = { name = 'My Buffs ≤ 5 min', desc = 'Your buffs lasting up to five minutes. Enables Player or Pet and sets maximum duration to 300 seconds.', filters = { { filter = 'HELPFUL||PLAYER', maxDuration = 300, candidates = { isFromPlayerOrPlayerPet = true } } } },
	allowBuffs = { name = 'Whitelist Buffs', desc = 'Buffs selected by the Whitelist allow list. Enables Use: Allow, with no duration limit. Edit the spell list in ElvUI Filters; Blizzard limits which aura IDs lists can control.', filters = { { filter = 'HELPFUL', useAllowlist = true, allowList = 'Whitelist' } } },
	ownDebuffsNoCC = { name = 'My Debuffs: No CC', desc = 'Your debuffs, excluding Blizzard-classified crowd control. Enables Player or Pet, with no duration limit.', filters = { { filter = 'HARMFUL||PLAYER||!CROWD_CONTROL', candidates = { isFromPlayerOrPlayerPet = true } } } },
	healingBuffs = { name = 'My HoTs & Shields', desc = 'Your healing-over-time effects and shields tracked by Blizzard for combat raid frames. Maximum duration: 300 seconds.', filters = { { filter = 'HELPFUL||RAID_IN_COMBAT||PLAYER', maxDuration = 300 } } },
	dispellableDebuffs = { name = 'Group Dispellable', desc = 'Debuffs someone in your party or raid can dispel, as classified by Blizzard. No duration limit.', filters = { { filter = 'HARMFUL||RAID_PLAYER_DISPELLABLE' } } },
	allAuras = { name = 'All Buffs & Debuffs', desc = 'Two groups: all buffs and all debuffs. No duration, list, or candidate restrictions.', filters = { { filter = 'HELPFUL' }, { filter = 'HARMFUL' } } },
	ownAuras = { name = 'My Buffs & Debuffs', desc = 'Two groups: your buffs and your debuffs. No duration limit.', filters = { { filter = 'HELPFUL||PLAYER' }, { filter = 'HARMFUL||PLAYER' } } }
}

QAF.presetLists = {
	buffs = { 'allBuffs', 'blizzardBuffs', 'ownBuffs', 'shortBuffs', 'allowBuffs', 'healingBuffs' },
	debuffs = { 'allDebuffs', 'blizzardDebuffs', 'blizzardCC', 'ownDebuffs', 'ownDebuffsNoCC', 'dispellableDebuffs' },
	auras = { 'allBuffs', 'allDebuffs', 'allAuras', 'blizzardBuffs', 'blizzardDebuffs', 'blizzardCC', 'ownBuffs', 'ownDebuffs', 'ownAuras', 'shortBuffs', 'allowBuffs', 'healingBuffs', 'ownDebuffsNoCC', 'dispellableDebuffs' },
	aurabar = { 'allBuffs', 'allDebuffs', 'allAuras', 'ownBuffs', 'ownDebuffs', 'ownAuras', 'shortBuffs', 'allowBuffs', 'healingBuffs', 'ownDebuffsNoCC', 'dispellableDebuffs' }
}
