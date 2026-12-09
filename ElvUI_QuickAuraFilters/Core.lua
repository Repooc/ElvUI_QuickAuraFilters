local E, L, V, P, G = unpack(ElvUI)
local addonName, Engine = ...
local QAF = E:NewModule('QuickAuraFilters')
Engine[1] = QAF

local EP = LibStub('LibElvUIPlugin-1.0')
local next = next
local type = type
local print = print

QAF.previous = setmetatable({}, { __mode = 'k' })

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

