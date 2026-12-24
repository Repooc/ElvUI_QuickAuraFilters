local E = unpack(ElvUI)
local addonName, Engine = ...
local QAF = Engine[1]

local ipairs = ipairs
local next = next
local type = type
local concat = table.concat

local function PrintResult(action, context)
	local separator = ' '..(E.media.hexvaluecolor or '|cff00b3ff')..'>|r |cffffffff'
	QAF:Print(action..' |cffffffff'..concat(context, separator)..'|r.')
end

local candidateLabels = {
	{ 'isStealable', 'Stealable' },
	{ 'nameplateShowAll', 'NP: All' },
	{ 'nameplateShowPersonal', 'NP: Personal' },
	{ 'isFromPlayerOrPlayerPet', 'Player or Pet' },
	{ 'isRoleAura', 'Role' },
	{ 'isPriorityAura', 'Priority' },
	{ 'canApplyAura', 'Can Apply' },
	{ 'isBossAura', 'Boss' },
	{ 'isBossOrRoleAura', 'Boss or Role' }
}

local function GetPresetDescription(preset)
	local desc = preset.desc
	for number, setup in ipairs(preset.filters) do
		desc = desc..'\n\n|cffffd100Group '..number..':|r '..setup.filter..'\n|cffffd100Maximum Duration:|r '..(setup.maxDuration or 0)
		for _, candidate in ipairs(candidateLabels) do
			local value = setup.candidates and setup.candidates[candidate[1]]
			if value == true or value == 1 then
				local state = value == true and '|cff33ff33Required|r' or '|cffff3333Excluded|r'
				desc = desc..'\n|cffffd100'..candidate[2]..':|r '..state
			end
		end
		if setup.useAllowlist then
			desc = desc..'\n|cffffd100Allow List:|r '..(setup.allowList or E.AuraDefaults.allowList)
		end
		if setup.useBlocklist then
			desc = desc..'\n|cffffd100Block List:|r '..(setup.blockList or E.AuraDefaults.blockList)
		end
	end

	return desc
end

local auraTypes = { 'buffs', 'debuffs', 'auras' }
local plateUnits = {
	playerGroup = 'PLAYER',
	friendlyPlayerGroup = 'FRIENDLY_PLAYER',
	friendlyNPCGroup = 'FRIENDLY_NPC',
	enemyPlayerGroup = 'ENEMY_PLAYER',
	enemyNPCGroup = 'ENEMY_NPC'
}

function QAF:GetSectionOptions(module, unit, auraType, reaction, name, order, unitName)
	local ACH = E.Libs.ACH
	local section = type(name) == 'function' and name() or name
	local frame = type(unitName) == 'function' and unitName() or unitName or unit
	local context = { module == 'unitframe' and 'UnitFrames' or 'Nameplates', frame, section }
	local disabled = function() return not QAF:CanApply(module, unit, auraType, reaction) end
	local group = ACH:Group(name, nil, order, nil, nil, nil, disabled)
	group.args.description = ACH:Description('Replaces this section\'s filter groups. Undo available until reload.', 0, 'medium', nil, nil, nil, nil, 'full')
	group.args.current = ACH:Description(function()
		local key = QAF:GetCurrentPreset(module, unit, auraType, reaction)
		return 'Current: |cffffd100'..(key and QAF.presets[key].name or 'Custom')..'|r'
	end, 0.5, 'medium', nil, nil, nil, nil, 'full')

	local presets = self.presetLists[auraType]
	for index, key in ipairs(presets) do
		local preset = self.presets[key]
		if not preset.module or preset.module == module then
			group.args[key] = ACH:Execute(preset.name, GetPresetDescription(preset), index, function()
				local applied, reason = QAF:ApplyPreset(module, unit, auraType, reaction, key)
				if applied then
					PrintResult('Applied |cffffd100'..preset.name..'|r to', context)
				elseif reason == 'unchanged' then
					PrintResult('Already applied |cffffd100'..preset.name..'|r to', context)
				end
			end)
		end
	end

	group.args.spacer = ACH:Description(' ', #presets + 1, 'medium', nil, nil, nil, nil, 'full')
	group.args.defaults = ACH:Execute('ElvUI Defaults', 'Restore only this section\'s filter groups to ElvUI defaults.', #presets + 2, function()
		local restored, reason = QAF:RestoreFilters(module, unit, auraType, reaction)
		if restored then
			PrintResult('Restored ElvUI defaults for', context)
		elseif reason == 'unchanged' then
			PrintResult('ElvUI defaults already applied to', context)
		end
	end)
	group.args.undo = ACH:Execute('Undo', 'Restore the filters from before the last quick setup or defaults action in this section. Available until reload.', #presets + 3, function()
		if QAF:RestoreFilters(module, unit, auraType, reaction, true) then
			PrintResult('Undid last setup for', context)
		end
	end, nil, nil, nil, nil, nil, function()
		local filters = QAF:GetFilterDB(module, unit, auraType, reaction)
		return disabled() or not (filters and QAF.previous[filters])
	end)

	return group
end

function QAF:AddQuickFilters(parent, module, unit, unitName)
	local ACH = E.Libs.ACH
	local group = ACH:Group('Quick Filters', nil, 9, 'tree')
	group.args.description = ACH:Description('Apply a filter setup to this frame. Hover for details.', 0, 'medium', nil, nil, nil, nil, 'full')

	for index, auraType in ipairs(auraTypes) do
		local options = parent.args[auraType]
		if options and self:GetFilterDB(module, unit, auraType) then
			group.args[auraType] = self:GetSectionOptions(module, unit, auraType, nil, options.name, index, unitName)
		end
	end

	local bars = parent.args.aurabar
	if bars then
		if self:GetFilterDB(module, unit, 'aurabar', 'friendlyFilter') then
			group.args.friendlyBars = self:GetSectionOptions(module, unit, 'aurabar', 'friendlyFilter', 'Aura Bars: Friendly', 4, unitName)
		end
		if self:GetFilterDB(module, unit, 'aurabar', 'enemyFilter') then
			group.args.enemyBars = self:GetSectionOptions(module, unit, 'aurabar', 'enemyFilter', 'Aura Bars: Enemy', 5, unitName)
		end
	end

	parent.args.quickAuraFilters = group
end

function QAF:InsertOptions()
	if not E.Modern then return end
	self:InsertSupportOptions()

	local unitframe = E.Options.args.unitframe
	if unitframe then
		for _, category in ipairs({ 'individualUnits', 'groupUnits' }) do
			local units = unitframe.args[category]
			if units then
				for unit, options in next, units.args do
					local auras = options.args and options.args.auraGroup
					if auras then
						self:AddQuickFilters(auras, 'unitframe', unit, options.name)
					end
				end
			end
		end
	end

	local nameplates = E.Options.args.nameplates
	if nameplates then
		for key, unit in next, plateUnits do
			local options = nameplates.args[key]
			local auras = options and options.args.aurasGroup
			if auras then
				self:AddQuickFilters(auras, 'nameplates', unit, options.name)
			end
		end
	end
end

E:RegisterModule(QAF:GetName())
