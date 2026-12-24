# Quick Aura Filters — ElvUI Plugin

Quick Aura Filters makes ElvUI's aura filters easier to set up. Choose a ready-to-use preset for your unitframes or nameplates without configuring each filter group by hand.

**Requires ElvUI. Supports Retail and Forever.**

## Features

- Show all buffs or debuffs, or only your own.
- Track short-duration buffs, your HoTs and shields, or buffs on your Whitelist.
- Show major personal and external defensive buffs together with **Defensives**.
- Choose **I Can Dispel** for debuffs you can remove yourself or **Group Dispellable** for those someone in your group can remove.
- Use Blizzard's nameplate filters for buffs, debuffs, and crowd control on both unitframes and nameplates.
- Configure Buffs, Debuffs, Custom, and Aura Bars where supported, with separate Friendly and Enemy setups for Aura Bars.
- Preview each preset's filter strings, duration limits, and active checkbox conditions in its tooltip.
- Restore ElvUI's filter defaults or undo your last setup.

## Getting started

Install Quick Aura Filters alongside ElvUI, then restart WoW.

1. Open ElvUI options with `/ec`.
2. Select a unitframe or nameplate type.
3. Go to **Auras → Quick Filters**.
4. Select **Buffs**, **Debuffs**, **Custom**, or an available **Aura Bars** section.
5. Hover over a preset for details, then click to apply it.

Enable the aura display separately if it is currently turned off.

## What changes?

Each preset replaces the selected section's filter groups in your current ElvUI profile. Frame size, positioning, sorting, icon counts, and global spell lists stay as you configured them.

**Undo** restores that section's filters from before your last preset or defaults action. One undo step is available per section until you reload or log out. **ElvUI Defaults** restores the selected section's filter groups to ElvUI's defaults.

Aura visibility still depends on Blizzard's aura system and your display settings. An **All Buffs** preset removes extra filter restrictions; it does not increase the number of icons your frame can display.

## Tracking crowd control

Use **My Debuffs + CC** to see your debuffs and everyone's crowd control together. Your own crowd control appears only once.

For separate rows, choose **My Debuffs: No CC** under **Debuffs** and **CC Only** under **Custom**. Make sure both displays are enabled.

## Blizzard nameplate presets

On a unitframe or nameplate, choose **Blizzard Buffs** under **Buffs**. To keep regular debuffs and crowd control separate, choose **Blizzard Debuffs** under **Debuffs** and **Blizzard CC** under **Custom**.

All three presets are available under **Custom** and in both **Friendly** and **Enemy** Aura Bars where supported. They use the same nameplate rules on unitframes. **Blizzard CC** also includes other debuffs marked **NP: All** without **NP: Personal**.

## Help and support

Find setup shortcuts and addon links under **Repooc Reforged Plugins → Quick Aura Filters** in ElvUI options.

[Join Repooc Reforged Discord](https://repoocreforged.dev/discord) · [Report an issue](https://github.com/Repooc/ElvUI_QuickAuraFilters/issues)
