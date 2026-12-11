local E = unpack(ElvUI)
local addonName, Engine = ...
local QAF = Engine[1]

local ipairs = ipairs
local sort = table.sort
local concat = table.concat
local GetAddOnMetadata = C_AddOns.GetAddOnMetadata

local pluginTitle = '|cff00FF98Quick Aura|r |cffA330C9Filters|r'
local discord = 'https://repoocreforged.dev/discord'
local projectLinks = {
	{ 'curse', 'Curseforge', 'https://www.curseforge.com/wow/addons/quick-aura-filters-elvui-plugin' },
	{ 'wago', 'Wago', 'https://addons.wago.io/addons/quick-aura-filters-elvui-plugin' },
	{ 'issues', 'Issue Tracker', 'https://github.com/Repooc/ElvUI_QuickAuraFilters/issues' },
	{ 'discord', 'Discord', discord }
}
local communityLinks = {
	{ 'curse', 'AddOns on Curseforge', 'https://legacy.curseforge.com/members/repooc/projects' },
	{ 'wago', 'AddOns on Wago', 'https://addons.wago.io/user/Repooc' },
	{ 'discord', 'Discord', discord }
}

local function AddLinks(parent, links)
	for index, link in ipairs(links) do
		local url = link[3]
		parent.args[link[1]] = E.Libs.ACH:Execute(link[2], nil, index, function() E:StaticPopup_Show('ELVUI_EDITBOX', nil, nil, url) end, nil, nil, 140)
	end
end

function QAF:InsertSupportOptions()
	local ACH = E.Libs.ACH
	local rrp = E.Options.args.rrp
	if not rrp then
		rrp = ACH:Group('|cff00FF98Repooc Reforged|r |cffA330C9Plugins|r', nil, 6)
		E.Options.args.rrp = rrp
	end

	-- Share the legacy library's category without replacing other plugins or Help.
	if not rrp.args.help then
		local help = ACH:Group('Help', nil, 99)
		rrp.args.help = help
		help.args.support = ACH:Group('Support', nil, 1)
		help.args.support.inline = true
		AddLinks(help.args.support, communityLinks)

		local supporters = {
			'|cFF08E8DEBotanica|r',
			E:TextGradient('Eltreum', 0.50, 0.70, 1, 0.67, 0.95, 1),
			'Jiberish',
			E:TextGradient('Simpy but my name needs to be longer.', 0.18, 1.00, 0.49, 0.32, 0.85, 1.00, 0.55, 0.38, 0.85, 1.00, 0.55, 0.71, 1.00, 0.68, 0.32),
			'|cFFb8bb26Thurin|r',
			'Tsxy'
		}
		sort(supporters, function(a, b) return E:StripString(a) < E:StripString(b) end)
		help.args.supporters = ACH:Group('Supporters', nil, 8)
		help.args.supporters.inline = true
		help.args.supporters.args.string = ACH:Description('|cff00FF98Repooc Reforged|r |cffA330C9Community|r|n'..concat(supporters, '|n'), 1, 'medium')
	end

	if rrp.args.qaf then return end

	local page = ACH:Group(pluginTitle, nil, 6)
	rrp.args.qaf = page
	page.args.version = ACH:Header(pluginTitle..' — |cff99ff33'..(GetAddOnMetadata(addonName, 'Version') or '')..'|r', 0)
	page.args.description = ACH:Description('Quick filter setups for ElvUI unitframes and nameplates.', 1, 'medium', nil, nil, nil, nil, 'full')
	local setup = ACH:Group('Setup', nil, 2)
	page.args.setup = setup
	setup.inline = true
	setup.args.usage = ACH:Description('Select a frame > Auras > Quick Filters.', 1, 'medium', nil, nil, nil, nil, 'full')
	setup.args.unitframes = ACH:Execute('UnitFrames', 'Open unitframe settings.', 2, function() E.Libs.AceConfigDialog:SelectGroup('ElvUI', 'unitframe') end)
	setup.args.nameplates = ACH:Execute('Nameplates', 'Open nameplate settings.', 3, function() E.Libs.AceConfigDialog:SelectGroup('ElvUI', 'nameplates') end)
	setup.args.note = ACH:Description('Changes filters only. Undo available until reload.', 4, 'medium', nil, nil, nil, nil, 'full')
	page.args.support = ACH:Group('Support', nil, 10)
	page.args.support.inline = true
	AddLinks(page.args.support, projectLinks)
end
