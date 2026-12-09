local E, L, V, P, G = unpack(ElvUI)
local addonName, Engine = ...
local QAF = E:NewModule('QuickAuraFilters')
Engine[1] = QAF

local EP = LibStub('LibElvUIPlugin-1.0')
local next = next
local ipairs = ipairs
local type = type
local print = print

QAF.previous = setmetatable({}, { __mode = 'k' })

local function MatchesGroup(current, setup, enabled)
	if not current or not not current.enable ~= enabled then return false end
	if not enabled then return true end -- Disabled groups do not affect selection.
	if (current.filter or ''):gsub('||', '|') ~= (setup.filter or ''):gsub('||', '|') then return false end
	if (current.maxDuration or 0) ~= (setup.maxDuration or 0) then return false end
	if not not current.useAllowlist ~= not not setup.useAllowlist then return false end
	if not not current.useBlocklist ~= not not setup.useBlocklist then return false end
	if setup.useAllowlist and current.allowList ~= (setup.allowList or E.AuraDefaults.allowList) then return false end
	if setup.useBlocklist and current.blockList ~= (setup.blockList or E.AuraDefaults.blockList) then return false end

	for key in next, E.AuraCandidates do
		local value = current.candidates and current.candidates[key] or false
		local expected = setup.candidates and setup.candidates[key] or false
		if value ~= expected then return false end
	end

	return true
end

function QAF:MatchesPreset(filters, preset)
	if not filters or #preset.filters > E.filterMax then return false end

	for index = 1, E.filterMax do
		local setup = preset.filters[index]
		if not MatchesGroup(filters['group'..index], setup, setup ~= nil) then return false end
	end

	return true
end

function QAF:GetCurrentPreset(module, unit, auraType, reaction)
	local filters = self:GetFilterDB(module, unit, auraType, reaction)
	for _, key in ipairs(self.presetLists[auraType]) do
		local preset = self.presets[key]
		if (not preset.module or preset.module == module) and self:MatchesPreset(filters, preset) then
			return key
		end
	end
end

function QAF:Print(message)
	print('|cff00FF98Quick Aura|r |cffA330C9Filters|r: '..message)
end

function QAF:GetFilterDB(module, unit, auraType, reaction, defaults)
	local root = defaults and P or E.db
	local units = root[module] and root[module].units
	local aura = units and units[unit] and units[unit][auraType]
	if reaction then
		aura = aura and aura[reaction]
	end

	return aura and aura.filterLists
end

function QAF:CanApply(module, unit, auraType, reaction)
	if not E.Modern then return false end

	local filters = self:GetFilterDB(module, unit, auraType, reaction)
	if type(filters) ~= 'table' then return false end

	for index = 1, E.filterMax do
		if type(filters['group'..index]) ~= 'table' then return false end
	end

	return true
end

function QAF:Refresh(module)
	if module == 'unitframe' then
		E:GetModule('UnitFrames'):Update_AllFrames()
	else
		E:GetModule('NamePlates'):ConfigureAll()
	end

	E:RefreshGUI()
end

function QAF:ApplyPreset(module, unit, auraType, reaction, presetKey)
	if not self:CanApply(module, unit, auraType, reaction) then return end

	local preset = self.presets[presetKey]
	if not preset or #preset.filters > E.filterMax then return end
	if preset.module and preset.module ~= module then return end

	local filters = self:GetFilterDB(module, unit, auraType, reaction)
	if self:MatchesPreset(filters, preset) then return false, 'unchanged' end
	self.previous[filters] = E:CopyTable({}, filters)

	for index = 1, E.filterMax do
		local data = filters['group'..index]
		local setup = preset.filters[index]
		if setup then
			for key, value in next, E.AuraDefaults do
				data[key] = value
			end

			-- False is neutral; 1 means exclude in ElvUI's tristate filters.
			data.candidates = {}
			for key in next, E.AuraCandidates do
				data.candidates[key] = (setup.candidates and setup.candidates[key]) or false
			end

			data.enable = true
			data.filter = setup.filter
			data.maxDuration = setup.maxDuration or 0
			data.useAllowlist = setup.useAllowlist or false
			data.allowList = setup.allowList or E.AuraDefaults.allowList
			data.useBlocklist = setup.useBlocklist or false
			data.blockList = setup.blockList or E.AuraDefaults.blockList
		else
			data.enable = false
		end
	end

	self:Refresh(module)
	return true
end

function QAF:RestoreFilters(module, unit, auraType, reaction, undo)
	if not self:CanApply(module, unit, auraType, reaction) then return end

	local filters = self:GetFilterDB(module, unit, auraType, reaction)
	local source
	if undo then
		source = self.previous[filters]
	else
		source = self:GetFilterDB(module, unit, auraType, reaction, true)
	end
	if not source then return end
	if not undo then
		local unchanged = true
		for index = 1, E.filterMax do
			local name = 'group'..index
			local setup = source[name]
			if not MatchesGroup(filters[name], setup, setup and not not setup.enable or false) then
				unchanged = false
				break
			end
		end
		if unchanged then return false, 'unchanged' end
	end

	if undo then
		self.previous[filters] = nil
	else
		self.previous[filters] = E:CopyTable({}, filters)
	end

	-- Keep the filterLists table so Undo remains tied to this profile/section.
	for key in next, filters do
		filters[key] = nil
	end
	E:CopyTable(filters, source)

	self:Refresh(module)
	return true
end

function QAF:Initialize()
	if not E.Modern then return end

	EP:RegisterPlugin(addonName, function() QAF:InsertOptions() end)
end

