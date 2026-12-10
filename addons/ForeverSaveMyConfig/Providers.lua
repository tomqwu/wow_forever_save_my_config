local _, NS = ...
local C = NS.Codec
local L,T=NS.L,NS.Text
local P = {}; NS.Providers = P
local function same(a,b)
    local oka,pa=pcall(C.Pack,a);local okb,pb=pcall(C.Pack,b)
    return oka and okb and pa==pb
end
local function issue(audit,message)
    audit.count=audit.count+1
    if #audit.lines<50 then audit.lines[#audit.lines+1]=message end
end
NS.AuditIssue = issue
-- Player-facing options from Forever's own Settings definitions (UI source
-- 1.60.1.70888, extended at 1.60.1.71309), plus earlier entries kept so older profiles still
-- validate. Settings missing on the running client are skipped and reported.
-- Left out on purpose because they belong to the computer, not the player: graphics and
-- display, language, sound devices and channels, voice chat, and network options.
NS.CVars = {
    'ActionButtonUseKeyHeldSpell', 'CameraKeepCharacterCentered', 'CameraReduceUnexpectedMovement',
    'ClipCursor', 'Outline', 'ReplaceMyPlayerPortrait', 'ReplaceOtherPlayerPortraits',
    'ShakeStrengthCamera', 'ShakeStrengthUI', 'ShowQuestUnitCircles', 'SoftTargetIconEnemy',
    'SoftTargetIconGameObject', 'SoftTargetIconInteract', 'SoftTargetLowPriorityIcons',
    'SoftTargetTooltipEnemy', 'SoftTargetTooltipInteract', 'Sound_AmbienceVolume',
    'Sound_DialogVolume', 'Sound_EnableAllSound', 'Sound_EnableAmbience', 'Sound_EnableDialog',
    'Sound_EnableMusic', 'Sound_EnableSFX', 'Sound_EnableSoundWhenGameIsInBG',
    'Sound_MasterVolume', 'Sound_MusicVolume', 'Sound_SFXVolume', 'UberTooltips',
    'UnitNameEnemyMinionName', 'UnitNameEnemyPlayerName', 'UnitNameFriendlyMinionName',
    'UnitNameFriendlyPlayerName', 'UnitNameFriendlySpecialNPCName', 'UnitNameHostleNPC',
    'UnitNameInteractiveNPC', 'UnitNameNPC', 'UnitNameNonCombatCreatureName', 'UnitNameOwn',
    'UnitSurnameOwn', 'alwaysShowActionBars', 'arachnophobiaMode', 'autoAcceptQuickJoinRequests',
    'autoClearAFK', 'autoDismountFlying', 'autoLootDefault', 'autoRangedCombat', 'autoSelfCast',
    'autointeract', 'blockChannelInvites', 'blockTrades', 'buffDurations', 'cameraBobbing',
    'cameraDistanceMaxZoomFactor', 'cameraPitchMoveSpeed', 'cameraPitchSmoothSpeed', 'cameraPivot',
    'cameraSmoothStyle', 'cameraSmoothTrackingStyle', 'cameraTerrainTilt', 'cameraWaterCollision',
    'cameraYawMoveSpeed', 'cameraYawSmoothSpeed', 'chatBubbles', 'chatBubblesParty',
    'chatBubblesRaid', 'chatStyle', 'classicStyleWorldText', 'colorblindMode',
    'colorblindSimulator', 'colorblindWeaknessFactor', 'coordsByTenths', 'countdownForCooldowns',
    'cursorSizePreferred', 'deselectOnClick', 'displayFreeBagSlots',
    'displaySpellActivationOverlays', 'doNotFlashLowHealthWarning', 'empowerTapControls',
    'enableCollectionToasts', 'enableFloatingCombatText', 'enableLearnedRecipeToasts',
    'enableLootToasts', 'enableMouseSpeed', 'enableMouseoverCast', 'enableMovePad',
    'findYourselfAnywhere', 'findYourselfModeCircle', 'findYourselfModeIcon',
    'findYourselfModeOutline', 'floatingCombatTextFloatMode_v2', 'guildMemberNotify',
    'instantQuestText', 'interactOnLeftClick', 'lockActionBars', 'lootUnderMouse', 'lossOfControl',
    'minimapShowPlayerCoords', 'mouseInvertPitch', 'mouseSpeed', 'nameplateAuraScale',
    'nameplateDebuffPadding', 'nameplateMaxDistance', 'nameplateMotion', 'nameplateShowAll',
    'nameplateShowClassColor', 'nameplateShowEnemies', 'nameplateShowEnemyMinions',
    'nameplateShowEnemyMinus', 'nameplateShowEnemyPets', 'nameplateShowEnemyTotems',
    'nameplateShowFriendlyClassColor', 'nameplateShowFriendlyNpcs', 'nameplateShowFriendlyPets',
    'nameplateShowFriendlyPlayerMinions', 'nameplateShowFriendlyPlayers',
    'nameplateShowFriendlyRealmName', 'nameplateShowFriends', 'nameplateShowOffscreen',
    'nameplateShowOnlyNameForFriendlyPlayerUnits', 'nameplateShowSelf', 'nameplateSize',
    'nameplateStyle', 'nameplateUseClassColorForFriendlyPlayerUnitNames',
    'occludedSilhouettePlayer', 'overrideScreenFlash', 'predictedHealth', 'profanityFilter',
    'pvpFramesDisplayClassColor', 'pvpFramesDisplayOnlyHealerPowerBars', 'pvpFramesDisplayPowerBars',
    'pvpFramesHealthText', 'pvpOptionDisplayPets', 'raidFramesCenterBigDefensive',
    'raidFramesDispelIndicatorAnimatedBorder', 'raidFramesDispelIndicatorOverlay',
    'raidFramesDispelIndicatorOverlayAnimation', 'raidFramesDispelIndicatorType',
    'raidFramesDisplayAggroHighlight', 'raidFramesDisplayClassColor', 'raidFramesDisplayDebuffs',
    'raidFramesDisplayIncomingHeals', 'raidFramesDisplayLargerRoleSpecificDebuffs',
    'raidFramesDisplayOnlyDispellableDebuffs', 'raidFramesDisplayOnlyHealerPowerBars',
    'raidFramesDisplayPowerBars', 'raidFramesHealthBarColor', 'raidFramesHealthBarColorBG',
    'raidFramesHealthText', 'raidOptionDisplayMainTankAndAssist', 'raidOptionDisplayPets',
    'restrictCalendarInvites', 'showInGameNavigation', 'showLoadingScreenTips', 'showNPETutorials',
    'showQuestTrackingTooltips', 'showTargetCastbar', 'showTargetOfTarget', 'showTimestamps',
    'showToastFriendRequest', 'showToastOffline', 'showToastOnline', 'showToastWindow',
    'showTutorials', 'showVKeyCastbar', 'softTargetEnemy', 'softTargetInteract',
    'softTargettingInteractKeySound', 'spellActivationOverlayOpacity', 'statusText',
    'statusTextDisplay', 'useUiScale', 'uiScale', 'whisperMode', 'worldMapShowCursorCoords',
    'worldMapShowPlayerCoords',
    -- Added in 0.11.0 from the 1.60.1.71309 source: nameplate display, aura, threat and stacking
    -- options, floating combat text, more sound toggles, combat audio alerts and text to speech,
    -- gamepad, and a few camera, logging, bank and Mac options.
    'nameplateCastBarDisplay', 'nameplateEnemyNpcAuraDisplay',
    'nameplateEnemyPlayerAuraDisplay', 'nameplateFriendlyPlayerAuraDisplay',
    'nameplateInfoDisplay', 'nameplateSimplifiedTypes', 'nameplateStackingTypes',
    'nameplateThreatDisplay', 'nameplateForceShowUnitName', 'nameplateShowAllPersonalAuras',
    'nameplateShowDebuffsOnFriendly', 'SoftTargetNameplateSize', 'SoftTargetIconFriend',
    'floatingCombatTextAuras_v2', 'floatingCombatTextCombatDamage_v2',
    'floatingCombatTextCombatHealingAbsorbSelf_v2',
    'floatingCombatTextCombatHealingAbsorbTarget_v2', 'floatingCombatTextCombatHealing_v2',
    'floatingCombatTextCombatLogPeriodicSpells_v2', 'floatingCombatTextCombatState_v2',
    'floatingCombatTextComboPoints_v2', 'floatingCombatTextDamageReduction_v2',
    'floatingCombatTextDodgeParryMiss_v2', 'floatingCombatTextEnergyGains_v2',
    'floatingCombatTextFriendlyHealers_v2', 'floatingCombatTextHonorGains_v2',
    'floatingCombatTextLowManaHealth_v2', 'floatingCombatTextPeriodicEnergyGains_v2',
    'floatingCombatTextReactives_v2', 'floatingCombatTextRepChanges_v2',
    'floatingCombatTextSpellMechanicsOther_v2', 'floatingCombatTextSpellMechanics_v2',
    'Sound_EnableEmoteSounds', 'Sound_EnableErrorSpeech', 'Sound_EnablePetSounds',
    'Sound_EnablePositionalLowPassFilter', 'Sound_EnableReverb', 'Sound_ZoneMusicNoDelay',
    'WorldTextMinSize', 'CAADebuffSelfAlert', 'CAAEnabled', 'CAAInterruptCast',
    'CAAInterruptCastSuccess', 'CAAPartyHealthFrequency', 'CAAPartyHealthPercent',
    'CAAPartyHealthVoice', 'CAAPlayerCastMinTime', 'CAAPlayerCastMode', 'CAAPlayerCastVoice',
    'CAAPlayerHealthPercent', 'CAAPlayerHealthVoice', 'CAAPulsePlayerHealthPercent',
    'CAASayCombatEnd', 'CAASayCombatStart', 'CAASayTargetName', 'CAASayYourDebuffs',
    'CAASayYourDebuffsFormat', 'CAASayYourDebuffsMinDuration', 'CAASayYourDebuffsVoice',
    'CAATargetCastMinTime', 'CAATargetCastMode', 'CAATargetCastVoice', 'CAATargetDeathBehavior',
    'CAATargetHealthPercent', 'CAATargetHealthVoice', 'CAAVoice',
    'accessibilityScreenNarrationEnabled', 'accessibilityScreenNarrationSpeechRate',
    'accessibilityScreenNarrationSpeechVolume', 'accessibilityScreenNarrationVoice',
    'remoteTextToSpeech', 'remoteTextToSpeechVoice', 'speechToText', 'textToSpeech',
    'GamePadBackPedalThreshold', 'GamePadCameraPitchSpeed', 'GamePadCameraYawSpeed',
    'GamePadFaceMovementFreeFlying', 'GamePadFaceMovementMaxAngle',
    'GamePadFaceMovementMaxAngleCombat', 'GamePadFaceMovementMount',
    'GamePadFaceMovementSwimming', 'GamePadRunThreshold', 'GamepadCameraFollowOnStick',
    'GamepadCameraFollowPitchOffset', 'GamepadFocusStateOpacity',
    'GamepadShowPersistentInputLegend', 'GamepadSwapFriendlyTargetActions',
    'GamepadSwapHostileTargetActions', 'GamepadSwapTargetModifiers', 'GamepadUsePartyTargeting',
    'gamepadInvertPitch', 'gamepadInvertYaw', 'cameraFov', 'advancedCombatLogging',
    'bankConfirmTabCleanUp', 'MacDisableOsShortcuts', 'MacUseCommandLeftClickAsRightClick',
}
local function api(name) assert(type(_G[name]) == 'function', T('ERR_API',name)); return _G[name] end
function NS.OutOfCombat()
    assert(not InCombatLockdown or not InCombatLockdown(), L.ERR_COMBAT)
end
function NS.Loaded(addon)
    local fn = C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded
    return fn and fn(addon)
end
function NS.MacroLimits()
    local c = Constants and Constants.MacroConsts
    return c and c.MAX_ACCOUNT_MACROS or MAX_ACCOUNT_MACROS or 120,
        c and c.MAX_CHARACTER_MACROS or MAX_CHARACTER_MACROS or 30
end

-- Keybindings ---------------------------------------------------------------
-- Profiles store, per binding set: sets[set] = {key = command} for the default
-- context, and (from 0.8.0) contexts[set][context] = {key = command} for
-- commands that belong to another binding context, such as gamepad mode.
-- direct = true marks profiles that also captured keys bound straight to a
-- SPELL, MACRO, ITEM or CLICK action, which the command list does not include.
local keyUniverse
local function universe()
    if keyUniverse then return keyUniverse end
    local base = {}
    for c in ('ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'):gmatch('.') do base[#base+1] = c end
    for i = 1,12 do base[#base+1] = 'F'..i end
    for i = 0,9 do base[#base+1] = 'NUMPAD'..i end
    for i = 1,31 do base[#base+1] = 'BUTTON'..i end
    for _,k in ipairs({'NUMPADPLUS','NUMPADMINUS','NUMPADMULTIPLY','NUMPADDIVIDE','NUMPADDECIMAL',
        'ENTER','SPACE','TAB','ESCAPE','BACKSPACE','INSERT','DELETE','HOME','END','PAGEUP',
        'PAGEDOWN','UP','DOWN','LEFT','RIGHT','`','-','=','[',']','\\',';',"'",',','.','/',
        'MOUSEWHEELUP','MOUSEWHEELDOWN'}) do base[#base+1] = k end
    keyUniverse = {}
    for _,mod in ipairs({'','SHIFT-','CTRL-','ALT-','CTRL-SHIFT-','ALT-SHIFT-','ALT-CTRL-','ALT-CTRL-SHIFT-'}) do
        for _,key in ipairs(base) do keyUniverse[#keyUniverse+1] = mod..key end
    end
    return keyUniverse
end
local function contextFor(command)
    local kb = C_KeyBindings
    local ctx = kb and kb.GetBindingContextForAction and kb.GetBindingContextForAction(command)
    return (type(ctx) == 'number' and ctx > 0) and ctx or 0
end
local function currentBindings(direct)
    local maps = {[0] = {}}
    for i = 1, api('GetNumBindings')() do
        local values = { api('GetBinding')(i) }
        local command = values[1]
        if command then
            local ctx = contextFor(command)
            maps[ctx] = maps[ctx] or {}
            for j = 3, #values do if values[j] and values[j] ~= '' then maps[ctx][values[j]] = command end end
        end
    end
    if direct and type(GetBindingAction) == 'function' then
        for _,key in ipairs(universe()) do
            if maps[0][key] == nil then
                local action = GetBindingAction(key)
                if type(action) == 'string' and action ~= '' then maps[0][key] = action end
            end
        end
    end
    return maps
end
local function bind(key, command, ctx)
    if ctx == 0 then return api('SetBinding')(key, command) end
    return api('SetBinding')(key, command, ctx)
end
local function setKeys(target, direct, manageContexts)
    local existing = currentBindings(direct)
    for ctx, map in pairs(existing) do
        if ctx == 0 or manageContexts then
            local want = target[ctx] or {}
            for key in pairs(map) do
                if not want[key] then assert(bind(key, nil, ctx) ~= false, T('ERR_CLEAR_KEY',key)) end
            end
        end
    end
    for ctx, map in pairs(target) do
        local have = existing[ctx] or {}
        for key, command in pairs(map) do
            if have[key] ~= command then assert(bind(key, command, ctx) ~= false, T('ERR_BIND_KEY',key)) end
        end
    end
end
local function mapsFor(data, set)
    local maps = {[0] = data.sets[set]}
    local contexts = data.contexts and data.contexts[set]
    if contexts then for ctx, map in pairs(contexts) do maps[ctx] = map end end
    return maps
end
local function snapshot(direct)
    NS.OutOfCombat()
    local active = api('GetCurrentBindingSet')()
    assert(active == 1 or active == 2, L.ERR_BINDING_SET)
    local data = { active = active, sets = {}, contexts = {}, direct = direct or nil }
    local function store(set, maps)
        data.sets[set] = maps[0]
        for ctx, map in pairs(maps) do
            if ctx ~= 0 and next(map) then
                data.contexts[set] = data.contexts[set] or {}
                data.contexts[set][ctx] = map
            end
        end
    end
    local original = currentBindings(direct)
    store(active, original)
    local other = active == 1 and 2 or 1
    local ok, err = pcall(function()
        assert(api('LoadBindings')(other) ~= false, L.ERR_READ_SET)
        store(other, currentBindings(direct))
    end)
    -- Preserve even unsaved edits to the originally active binding set.
    local recovered, recoveryError = pcall(function() api('LoadBindings')(active); setKeys(original, direct, true) end)
    assert(recovered, T('ERR_RECOVER_BINDINGS',tostring(recoveryError)))
    assert(ok, err)
    if not next(data.contexts) then data.contexts = nil end
    return data
end
P.bindings = {}
function P.bindings.capture() return snapshot(true) end
function P.bindings.restore(data)
    NS.OutOfCombat()
    for i = 1,2 do
        assert(api('LoadBindings')(i) ~= false, L.ERR_LOAD_SET)
        setKeys(mapsFor(data, i), data.direct, data.contexts ~= nil)
        assert(api('SaveBindings')(i) ~= false, L.ERR_SAVE_SET)
    end
    assert(api('LoadBindings')(data.active) ~= false, L.ERR_ACTIVATE_SET)
    assert(api('SaveBindings')(data.active) ~= false, L.ERR_PERSIST_SET)
end
local function differing(a, b)
    local n = 0
    for k, v in pairs(a) do if b[k] ~= v then n = n+1 end end
    for k in pairs(b) do if a[k] == nil then n = n+1 end end
    return n
end
function P.bindings.verify(data,audit)
    -- Compare like with like: older profiles did not capture direct bindings or contexts.
    local current = snapshot(data.direct)
    for set = 1,2 do
        local want, have = mapsFor(data, set), mapsFor(current, set)
        local n = differing(want[0], have[0])
        if data.contexts then
            local seen = {}
            for ctx, map in pairs(want) do if ctx ~= 0 then seen[ctx] = true; n = n + differing(map, have[ctx] or {}) end end
            for ctx, map in pairs(have) do if ctx ~= 0 and not seen[ctx] then n = n + differing({}, map) end end
        end
        if n > 0 then issue(audit,T('VERIFY_BINDINGS',set==1 and L.ACCOUNT or L.CHARACTER,n)) end
    end
    if current.active~=data.active then issue(audit,L.VERIFY_ACTIVE_BINDINGS) end
end

-- Macros --------------------------------------------------------------------
-- A macro whose body uses #show/#showtooltip normally carries the "?" icon, and
-- GetMacroInfo then reports whatever spell icon is showing. Writing that icon
-- back would freeze it, so such macros keep their icon on update and are
-- created with the "?" icon. Only other macros have their icon restored.
local DYNAMIC_ICON = 134400
function NS.DynamicMacro(body)
    return type(body) == 'string' and (body:find('^%s*#show') or body:find('\n%s*#show')) and true or false
end
P.macros = {}
function P.macros.capture()
    local account, character = NS.MacroLimits()
    local data = {}
    for scope, limit in ipairs({account, character}) do
        local base = scope == 1 and 0 or account
        for slot = 1,limit do
            local name, icon, body = api('GetMacroInfo')(base+slot)
            if name then data[#data+1] = { name = name, icon = icon, body = body or '', character = scope == 2 } end
        end
    end
    return data
end
local function findMacro(m)
    local account, character = NS.MacroLimits()
    local base, limit = m.character and account or 0, m.character and character or account
    local found, count = nil,0
    for i = 1,limit do
        local name, _, body = GetMacroInfo(base+i)
        if name == m.name then
            count = count+1; found = base+i
            if body == m.body then return base+i, true end
        end
    end
    return count == 1 and found or nil, false, count
end
local function iconMatches(index, m)
    if NS.DynamicMacro(m.body) then return true end
    local _, icon = GetMacroInfo(index or 0)
    return icon == m.icon
end
-- Pair the profile's macros of one scope with the macros that exist: first the ones equal in
-- name and text, then one of the same name to be rewritten. What is left over on the profile's
-- side has to be created, on the client's side deleted. Several macros may share a name.
local function pairMacros(data, scope)
    local account, character = NS.MacroLimits()
    local base, limit = scope == 1 and 0 or account, scope == 1 and account or character
    local wanted, have = {}, {}
    for _,m in ipairs(data) do if (m.character and 2 or 1) == scope then wanted[#wanted+1] = {macro = m} end end
    for i = 1,limit do
        local name, _, body = GetMacroInfo(base+i)
        if name then have[#have+1] = {index = base+i, name = name, body = body or ''} end
    end
    for pass = 1,2 do
        for _,w in ipairs(wanted) do
            if not w.have then
                for _,h in ipairs(have) do
                    if not h.wanted and h.name == w.macro.name and (pass == 2 or h.body == w.macro.body) then
                        h.wanted, w.have, h.rewrite = w, h, pass == 2; break
                    end
                end
            end
        end
    end
    return wanted, have, limit
end
function P.macros.restore(data, report)
    -- The macro list becomes the profile's: matching macros stay, same-named ones are rewritten,
    -- the rest are deleted and the missing ones created. The recovery snapshot holds every macro.
    local removed = 0
    for scope = 1,2 do
        local wanted, have, limit = pairMacros(data, scope)
        assert(#wanted <= limit, L.ERR_MACRO_SLOTS)
        for _,h in ipairs(have) do
            local m = h.wanted and h.wanted.macro
            if m then
                -- nil arguments keep the current value, exactly as Blizzard's macro window does.
                local icon = (not NS.DynamicMacro(m.body) and not iconMatches(h.index, m)) and m.icon or nil
                if h.rewrite or icon then
                    assert(api('EditMacro')(h.index, nil, icon, h.rewrite and m.body or nil), T('ERR_MACRO_UPDATE',m.name))
                end
            end
        end
        -- From the highest index down: deleting a macro moves the ones after it up.
        for i = #have,1,-1 do
            if not have[i].wanted then api('DeleteMacro')(have[i].index); removed = removed+1 end
        end
        for _,w in ipairs(wanted) do
            local m = w.macro
            if not w.have then
                assert(api('CreateMacro')(m.name, NS.DynamicMacro(m.body) and DYNAMIC_ICON or m.icon, m.body, m.character), T('ERR_MACRO_CREATE',m.name))
            end
        end
    end
    if removed > 0 then report[#report+1] = T('MACROS_REMOVED',removed) end
    for _,m in ipairs(data) do
        local index, exact = findMacro(m)
        assert(exact and iconMatches(index, m), T('ERR_MACRO_EXACT',m.name))
    end
end
function P.macros.verify(data,audit)
    for scope = 1,2 do
        local wanted, have = pairMacros(data, scope)
        local where = scope == 2 and L.CHARACTER or L.ACCOUNT
        for _,w in ipairs(wanted) do
            if not w.have or w.have.rewrite or not iconMatches(w.have.index, w.macro) then
                issue(audit,T('VERIFY_MACRO',where,w.macro.name))
            end
        end
        for _,h in ipairs(have) do
            if not h.wanted then issue(audit,T('VERIFY_MACRO_EXTRA',where,h.name)) end
        end
    end
end

-- Game settings -------------------------------------------------------------
P.cvars = {}
function P.cvars.capture(_, report)
    local data, get = {}, C_CVar and C_CVar.GetCVar or GetCVar
    assert(get, L.ERR_CVAR_API)
    local absent = 0
    for _,key in ipairs(NS.CVars) do
        local ok, value = pcall(get, key)
        if ok and value ~= nil then data[key] = value else absent = absent+1 end
    end
    if absent > 0 then report[#report+1] = T('CVARS_ABSENT',absent) end
    return data
end
function P.cvars.restore(data, report)
    local set, get = C_CVar and C_CVar.SetCVar or SetCVar, C_CVar and C_CVar.GetCVar or GetCVar
    assert(set and get, L.ERR_CVAR_API)
    for key, value in pairs(data) do
        local exists, current = pcall(get, key)
        local ok, err = false, L.UNAVAILABLE_ON_CLIENT
        if exists and current ~= nil then ok, err = pcall(set, key, value) end
        if not ok or err == false then report[#report+1] = T('CVAR_SKIPPED',key,tostring(err)) end
    end
end
function P.cvars.verify(data,audit)
    local get=C_CVar and C_CVar.GetCVar or GetCVar
    for key,expected in pairs(data) do
        local ok,actual=pcall(get,key)
        if not ok or actual==nil or tostring(actual)~=tostring(expected) then
            issue(audit,T('VERIFY_CVAR',key,tostring(expected),ok and actual~=nil and tostring(actual) or L.UNAVAILABLE))
        end
    end
end

-- Edit Mode HUD layouts -------------------------------------------------------
-- C_EditMode.GetLayouts() lists the player's own layouts. Its activeLayout index also counts
-- the presets, which come first, and SaveLayouts takes the presets followed by the player's
-- layouts with account layouts before character ones (EditModeManager.lua: UpdateLayoutInfo,
-- MakeNewLayout, SaveLayouts). Each layout is kept as the client's own export text.
-- Blizzard's Edit Mode frames pick the new layouts up through an event that runs inside this
-- addon's call, so the report asks for a reload before the HUD is used in combat.
P.editmode = {}
local function editAPI()
    local e = C_EditMode
    assert(e and e.GetLayouts and e.SaveLayouts and e.ConvertLayoutInfoToString and e.ConvertStringToLayoutInfo
        and EditModePresetLayoutManager and EditModePresetLayoutManager.GetCopyOfPresetLayouts, L.ERR_EDITMODE_API)
    return e, EditModePresetLayoutManager:GetCopyOfPresetLayouts()
end
local function layoutScope(layout) return layout.layoutType == 2 and 'character' or 'account' end
local function scopeType(scope) return scope == 'character' and 2 or 1 end
local function findLayout(list, name, scope)
    for index, layout in ipairs(list) do
        if layout.layoutName == name and layout.layoutType == scopeType(scope) then return index, layout end
    end
end
local function activeLayout(info, presets)
    if info.activeLayout <= #presets then return {preset = info.activeLayout} end
    local layout = info.layouts[info.activeLayout-#presets]
    return layout and {name = layout.layoutName, type = layoutScope(layout)} or nil
end
function P.editmode.capture()
    local e, presets = editAPI()
    local info = e.GetLayouts()
    local data = {layouts = {}, active = activeLayout(info, presets)}
    for _, layout in ipairs(info.layouts) do
        if layout.layoutType == 1 or layout.layoutType == 2 then
            local text = e.ConvertLayoutInfoToString(layout)
            assert(type(text) == 'string' and #text > 0, T('ERR_EDITMODE_EXPORT',tostring(layout.layoutName)))
            data.layouts[#data.layouts+1] = {name = layout.layoutName, type = layoutScope(layout), layout = text}
        end
    end
    return data
end
function P.editmode.restore(data, report)
    -- Merge by name and scope: same-named layouts are replaced, missing ones added, others kept.
    local e, presets = editAPI()
    local info = e.GetLayouts()
    local own = {}
    for index, layout in ipairs(info.layouts) do own[index] = layout end
    local current = info.activeLayout > #presets and own[info.activeLayout-#presets] or nil
    local limit = Constants and Constants.EditModeConsts and Constants.EditModeConsts.EditModeMaxLayoutsPerType or 5
    for _, item in ipairs(data.layouts) do
        local layout = e.ConvertStringToLayoutInfo(item.layout)
        assert(type(layout) == 'table' and type(layout.systems) == 'table', T('ERR_EDITMODE_IMPORT',item.name))
        layout.layoutName, layout.layoutType = item.name, scopeType(item.type)
        local index = findLayout(own, item.name, item.type)
        if index then
            if own[index] == current then current = layout end
            own[index] = layout
        else
            local used, after = 0, 0
            for i, other in ipairs(own) do
                if other.layoutType == layout.layoutType then used = used+1 end
                if other.layoutType <= layout.layoutType then after = i end
            end
            if used >= limit then report[#report+1] = T('EDITMODE_FULL',item.name,limit)
            else table.insert(own, after+1, layout) end
        end
    end
    local active = info.activeLayout
    for index, layout in ipairs(own) do if layout == current then active = #presets+index end end
    if data.active then
        if data.active.preset then
            if data.active.preset <= #presets then active = data.active.preset end
        else
            local index = findLayout(own, data.active.name, data.active.type)
            if index then active = #presets+index end
        end
    end
    local all = presets
    for _, layout in ipairs(own) do all[#all+1] = layout end
    e.SaveLayouts({layouts = all, activeLayout = active})
    if e.SetActiveLayout and e.GetLayouts().activeLayout ~= active then e.SetActiveLayout(active) end
    report[#report+1] = L.EDITMODE_RELOAD
end
function P.editmode.verify(data, audit)
    local e, presets = editAPI()
    local info = e.GetLayouts()
    -- Compare in the client's own normal form, in case it writes a layout differently than saved.
    local function normal(text)
        local ok, layout = pcall(e.ConvertStringToLayoutInfo, text)
        if ok and type(layout) == 'table' then
            local done, again = pcall(e.ConvertLayoutInfoToString, layout)
            if done and type(again) == 'string' then return again end
        end
        return text
    end
    for _, item in ipairs(data.layouts) do
        local _, layout = findLayout(info.layouts, item.name, item.type)
        if not layout or e.ConvertLayoutInfoToString(layout) ~= normal(item.layout) then
            issue(audit, T('VERIFY_LAYOUT',item.name))
        end
    end
    local now = activeLayout(info, presets)
    if data.active and not (now and now.preset == data.active.preset and now.name == data.active.name
        and now.type == data.active.type) then
        issue(audit, L.VERIFY_LAYOUT_ACTIVE)
    end
end

-- Chat windows ------------------------------------------------------------------
-- Each chat window's saved settings as the client stores them: name, font size, background,
-- shown/locked/docked, saved position and size, message groups and channels (FloatingChatFrame.lua,
-- ChatFrameOverrides.lua). Restore writes the stored settings only; Blizzard's chat frames
-- rebuild from them on reload, so no Blizzard frame is touched from addon code.
P.chat = {}
local CHAT_API = {'GetChatWindowInfo','GetChatWindowMessages','GetChatWindowChannels','GetChatWindowSavedPosition',
    'GetChatWindowSavedDimensions','SetChatWindowName','SetChatWindowSize','SetChatWindowColor','SetChatWindowAlpha',
    'SetChatWindowShown','SetChatWindowLocked','SetChatWindowDocked','SetChatWindowUninteractable',
    'SetChatWindowSavedPosition','SetChatWindowSavedDimensions','AddChatWindowMessages','RemoveChatWindowMessages',
    'AddChatWindowChannel','RemoveChatWindowChannel'}
local function chatCount()
    for _,name in ipairs(CHAT_API) do api(name) end
    local n = Constants and Constants.ChatFrameConstants and Constants.ChatFrameConstants.MaxChatWindows or NUM_CHAT_WINDOWS or 10
    return math.min(type(n) == 'number' and n or 10, 16)
end
local function clamp(v, low, high) v = tonumber(v) or 0; if v ~= v then v = 0 end; return math.max(low, math.min(high, v)) end
local function chatWindow(index)
    local name,size,r,g,b,a,shown,locked,docked,uninteractable = GetChatWindowInfo(index)
    local point,x,y = GetChatWindowSavedPosition(index)
    local width,height = GetChatWindowSavedDimensions(index)
    local w = {name = type(name) == 'string' and name:gsub('[%c|]',''):sub(1,64) or '', size = clamp(size,0,64),
        r = clamp(r,0,1), g = clamp(g,0,1), b = clamp(b,0,1), a = clamp(a,0,100),
        shown = shown and true or false, locked = locked and true or false, uninteractable = uninteractable and true or false,
        docked = type(docked) == 'number' and docked >= 1 and docked <= 16 and math.floor(docked) or false,
        point = type(point) == 'string' and point or false, x = clamp(x,-10,10), y = clamp(y,-10,10),
        width = clamp(width,0,10000), height = clamp(height,0,10000), messages = {}, channels = {}}
    for _,group in ipairs({GetChatWindowMessages(index)}) do
        if type(group) == 'string' and group:match('^[%w_]+$') and #w.messages < 128 then w.messages[#w.messages+1] = group end
    end
    local channels = {GetChatWindowChannels(index)}
    for i = 1,#channels,2 do
        local channel = channels[i]
        if type(channel) == 'string' and #channel > 0 and #channel <= 128 and not channel:find('[%c|]') and #w.channels < 64 then
            w.channels[#w.channels+1] = channel
        end
    end
    return w
end
function P.chat.capture()
    local data = {windows = {}}
    for index = 1,chatCount() do data.windows[index] = chatWindow(index) end
    return data
end
local function syncNames(index, saved, current, add, remove)
    local want, have = {}, {}
    for _,name in ipairs(saved) do want[name] = true end
    for _,name in ipairs(current) do have[name] = true; if not want[name] then remove(index, name) end end
    for _,name in ipairs(saved) do if not have[name] then add(index, name) end end
end
function P.chat.restore(data, report)
    local limit = chatCount()
    for index, w in ipairs(data.windows) do
        if index > limit then break end
        local now = chatWindow(index)
        SetChatWindowName(index, w.name); SetChatWindowSize(index, w.size)
        SetChatWindowColor(index, w.r, w.g, w.b); SetChatWindowAlpha(index, w.a)
        SetChatWindowShown(index, w.shown); SetChatWindowLocked(index, w.locked)
        SetChatWindowUninteractable(index, w.uninteractable); SetChatWindowDocked(index, w.docked or nil)
        if w.point then SetChatWindowSavedPosition(index, w.point, w.x, w.y) end
        if w.width > 0 and w.height > 0 then SetChatWindowSavedDimensions(index, w.width, w.height) end
        syncNames(index, w.messages, now.messages, AddChatWindowMessages, RemoveChatWindowMessages)
        syncNames(index, w.channels, now.channels, AddChatWindowChannel, RemoveChatWindowChannel)
    end
    report[#report+1] = L.CHAT_RELOAD
end
local function sameSet(a, b)
    if #a ~= #b then return false end
    local seen = {}; for _,name in ipairs(a) do seen[name] = true end
    for _,name in ipairs(b) do if not seen[name] then return false end end
    return true
end
function P.chat.verify(data, audit)
    local limit = chatCount()
    local function near(a, b, tolerance) return math.abs(a-b) <= tolerance end
    for index, w in ipairs(data.windows) do
        if index > limit then break end
        local now = chatWindow(index)
        local same = now.name == w.name and near(now.size,w.size,0.01) and near(now.r,w.r,0.01) and near(now.g,w.g,0.01)
            and near(now.b,w.b,0.01) and near(now.a,w.a,0.01) and now.shown == w.shown and now.locked == w.locked
            and now.uninteractable == w.uninteractable and now.docked == w.docked
            and (not w.point or (now.point == w.point and near(now.x,w.x,0.0005) and near(now.y,w.y,0.0005)))
            and (w.width <= 0 or w.height <= 0 or (near(now.width,w.width,0.5) and near(now.height,w.height,0.5)))
            and sameSet(now.messages,w.messages) and sameSet(now.channels,w.channels)
        if not same then issue(audit, T('VERIFY_CHAT',index,w.name ~= '' and w.name or '-')) end
    end
end

-- Addon saved variables -----------------------------------------------------
P.addons = {}
function NS.AddonOff(addon) return NS.db and NS.db.ui.addonsOff and NS.db.ui.addonsOff[addon] == true or false end
-- One entry per installed or registered addon, for the checklist in the window.
function NS.AddonCoverageList()
    local list,known={},{}
    for addon, variables in pairs(NS.Registry) do
        known[addon] = true
        local n,caches = 0,0
        for name in pairs(variables) do n = n+1; if NS.IsCache(addon,name) then caches = caches+1 end end
        list[#list+1] = {name=addon,registered=true,loaded=NS.Loaded(addon) and true or false,variables=n,caches=caches}
    end
    local count = C_AddOns and C_AddOns.GetNumAddOns or GetNumAddOns
    local info = C_AddOns and C_AddOns.GetAddOnInfo or GetAddOnInfo
    if count and info then
        for i = 1,count() do
            local name = info(i)
            if name ~= 'ForeverSaveMyConfig' and not known[name] and not name:match('^Blizzard_') then
                list[#list+1] = {name=name,registered=false,loaded=NS.Loaded(name) and true or false,variables=0,caches=0}
            end
        end
    end
    table.sort(list,function(a,b) return a.name:lower() < b.name:lower() end)
    return list
end
function NS.AddonCoverage()
    local rows,known,unregistered={},{},{}
    for addon, variables in pairs(NS.Registry) do
        known[addon] = true
        local n,caches = 0,0
        for name in pairs(variables) do n = n+1; if NS.IsCache(addon,name) then caches = caches+1 end end
        local row = addon..': '..(NS.Loaded(addon) and T('COVERAGE_DECLARED',n) or L.COVERAGE_UNLOADED)
        if caches > 0 then row = row..T(NS.IncludeCaches() and 'COVERAGE_CACHES_IN' or 'COVERAGE_CACHES_OUT',caches) end
        rows[#rows+1]=row
    end
    local count = C_AddOns and C_AddOns.GetNumAddOns or GetNumAddOns
    local info = C_AddOns and C_AddOns.GetAddOnInfo or GetAddOnInfo
    if count and info then
        for i = 1,count() do
            local name = info(i)
            if name ~= 'ForeverSaveMyConfig' and not known[name] and not name:match('^Blizzard_') then
                rows[#rows+1]=name..': '..L.COVERAGE_UNREGISTERED
                unregistered[#unregistered+1]=name
            end
        end
    end
    table.sort(rows);table.sort(unregistered);return rows,unregistered
end
-- Share notes between addon names: one note each would exceed the profile's
-- note limit for players with hundreds of addons.
local function noteAddons(report, key, names)
    table.sort(names)
    local line
    for _,name in ipairs(names) do
        if line and #line+#name+2 > 300 then report[#report+1] = T(key,line); line = nil end
        line = line and line..', '..name or name
    end
    if line then report[#report+1] = T(key,line) end
end
-- One step per saved variable, so a large save can be spread over many frames. sizes records
-- how big each copied value is, keyed "addon\0name".
function P.addons.captureSteps(report, sizes)
    local data, unloaded, excluded, steps = {}, {}, {}, {}
    for addon, variables in pairs(NS.Registry) do
        if NS.AddonOff(addon) then excluded[#excluded+1] = addon
        elseif NS.Loaded(addon) then
            local entries, skipped = {}, 0
            for name, scope in pairs(variables) do
                if NS.SkipCache(addon, name) then skipped = skipped+1
                else
                    steps[#steps+1] = {label = addon, fn = function()
                        local ok, value, nodes, bytes = pcall(C.Copy, _G[name])
                        if ok then
                            entries[name] = { scope = scope, present = value ~= nil, value = value }
                            sizes[addon..'\0'..name] = {nodes, bytes}
                        else report[#report+1] = T('ADDON_VAR_SKIPPED',addon,name,tostring(value)) end
                    end}
                end
            end
            if skipped > 0 then report[#report+1] = T('CACHE_SKIPPED',addon,skipped) end
            data[addon] = { variables = entries }
        else unloaded[#unloaded+1] = addon end
    end
    return steps, function()
        local _,unregistered=NS.AddonCoverage()
        noteAddons(report, 'ADDONS_EXCLUDED', excluded)
        noteAddons(report, 'ADDONS_UNLOADED', unloaded)
        noteAddons(report, 'ADDONS_UNREGISTERED', unregistered)
        return data
    end
end
function P.addons.capture(_, report)
    local steps, finish = P.addons.captureSteps(report, {})
    for _,step in ipairs(steps) do step.fn() end
    return finish()
end
local function replace(target, source)
    -- Preserve nested table references held by AceDB and other loaded addons.
    for key in pairs(target) do if source[key] == nil then target[key] = nil end end
    for key, value in pairs(source) do
        if type(value) == 'table' and type(target[key]) == 'table' then replace(target[key], value)
        else target[key] = (C.Copy(value)) end
    end
end
-- AceDB lays an addon's default settings over its saved table when the addon loads. Writing saved
-- data over that table removes every default the saved data never held (an option a newer addon
-- version added, for one), and the addon then fails on the missing setting until the next reload.
-- AceDB's own RegisterDefaults puts the defaults back over the restored data.
local function refreshDefaults(sv)
    if type(sv) ~= 'table' or type(LibStub) ~= 'table' then return end
    local ok, lib = pcall(LibStub.GetLibrary, LibStub, 'AceDB-3.0', true)
    if not ok or type(lib) ~= 'table' or type(lib.db_registry) ~= 'table' then return end
    local function refresh(db, depth)
        if type(db.RegisterDefaults) == 'function' then pcall(db.RegisterDefaults, db, db.defaults) end
        local children = rawget(db, 'children')
        if type(children) == 'table' and depth < 3 then
            for _,child in pairs(children) do if type(child) == 'table' then refresh(child, depth+1) end end
        end
    end
    for db in pairs(lib.db_registry) do
        if type(db) == 'table' and rawget(db, 'sv') == sv then refresh(db, 1) end
    end
end
local function applyVariable(name, v)
    if v.present and type(v.value) == 'table' and type(_G[name]) == 'table' then replace(_G[name], v.value)
    else
        _G[name] = v.present and (C.Copy(v.value)) or nil
        if v.present and v.value == false then _G[name] = false end
    end
    refreshDefaults(_G[name])
end
-- Write one addon's staged values. Used again during load, before that addon initializes.
function NS.ApplyAddonEntry(addon, entry)
    for name, v in pairs(entry.variables) do
        if NS.Registry[addon] and NS.Registry[addon][name] == v.scope then applyVariable(name, v) end
    end
end
-- One step per variable, so a large restore can be spread over many frames.
function P.addons.restoreSteps(data, report)
    local applied, steps = {}, {}
    for addon, entry in pairs(data) do
        if NS.Loaded(addon) then
            local selected = {variables = {}}
            for name, v in pairs(entry.variables) do
                if NS.SkipCache(addon, name) then report[#report+1] = T('CACHE_NOT_RESTORED',addon,name)
                elseif NS.Registry[addon] and NS.Registry[addon][name] == v.scope then
                    steps[#steps+1] = {label = addon, fn = function()
                        applyVariable(name, v)
                        selected.variables[name] = (C.Copy(v))
                    end}
                else report[#report+1] = T('ADDON_UNREGISTERED_SKIPPED',addon,name) end
            end
            applied[addon] = selected
        else report[#report+1] = T('ADDON_UNLOADED_SKIPPED',addon) end
    end
    return steps, function() return applied end
end
function P.addons.restore(data, report)
    local steps, finish = P.addons.restoreSteps(data, report)
    for _,step in ipairs(steps) do step.fn() end
    return finish()
end
function P.addons.verify(data,audit)
    for addon,entry in pairs(data) do
        if not NS.Loaded(addon) then issue(audit,T('VERIFY_ADDON_UNLOADED',addon))
        else
            for name,saved in pairs(entry.variables) do
                if NS.SkipCache(addon,name) then
                    -- Excluded caches are neither restored nor compared.
                elseif NS.Registry[addon] and NS.Registry[addon][name]==saved.scope then
                    local matches=(not saved.present and _G[name]==nil) or
                        (saved.present and _G[name]~=nil and same(_G[name],saved.value))
                    if not matches then issue(audit,T('VERIFY_ADDON_VALUE',addon,name)) end
                else issue(audit,T('VERIFY_ADDON_UNREGISTERED',addon,name)) end
            end
        end
    end
end

-- Action bars ---------------------------------------------------------------
-- Pages 1-10 (slots 1-120) are the main bar's pages, the four classic extra bars and the
-- stance pages. Pages 13-15 (slots 145-180) are MultiBar5-7 (MultiActionBars.lua). Slots
-- 121-144 belong to temporary override and possess bars and are not saved; nor is the pet bar.
NS.ActionSlots = {{1,120},{145,180}}
-- On Forever's engine GetActionInfo reports a macro slot as ("macro", spellID, "spell") or
-- ("macro", itemID, "item") when the macro currently resolves to a spell or item, as
-- ActionButton.lua's spell-alert handling shows. The id is the macro index only without a
-- sub type. The slot's text is the macro's name, so the macro is found without touching the bar.
local function spellForm(name, id)
    local fn = C_Spell and C_Spell[name]
    if not fn then return nil end
    local ok, other = pcall(fn, id)
    return ok and type(other) == 'number' and other or nil
end
-- A talent can replace a spell; the slot then reports the replacement's id.
local function sameSpell(a, b)
    if a == b then return true end
    if type(a) ~= 'number' or type(b) ~= 'number' then return false end
    return (spellForm('GetBaseSpell',a) or a) == (spellForm('GetBaseSpell',b) or b)
        or spellForm('GetOverrideSpell',b) == a or spellForm('GetOverrideSpell',a) == b
end
-- Which macro is in a slot. The client does not say, so every clue it does give is used, each
-- one narrowing the candidates only when at least one macro fits it: the slot's text (the macro's
-- name, missing for a blank name), the spell or item the slot reports, the icon it draws and the
-- spell's name in the macro's text. proven is false when no clue fitted any macro.
local function keepFitting(list, fits)
    local out = {}
    for _,index in ipairs(list) do if fits(index) then out[#out+1] = index end end
    if #out > 0 then return out, true end
    return list, false
end
local function slotTexture(slot)
    local getTexture = C_ActionBar and C_ActionBar.GetActionTexture or GetActionTexture
    local ok, texture = pcall(getTexture, slot)
    return ok and texture or nil
end
local function spellName(id)
    local ok, name = pcall(function()
        if C_Spell and C_Spell.GetSpellName then return C_Spell.GetSpellName(id) end
        return (GetSpellInfo(id))
    end)
    return ok and type(name) == 'string' and name ~= '' and name:lower() or nil
end
local function macroCandidates(slot, id, subType)
    local account, character = NS.MacroLimits()
    local total = account + character
    local getText = C_ActionBar and C_ActionBar.GetActionText or GetActionText
    local ok, label = pcall(getText, slot)
    if not ok or type(label) ~= 'string' or label == '' then label = nil end
    local resolved = subType == 'spell' or subType == 'item'
    if not resolved and type(id) == 'number' and id >= 1 and id <= total then
        local name = GetMacroInfo(id)
        if name and (not label or name == label) then return {id}, true end
    end
    local found, proven, fitted = {}, false, false
    for index = 1,total do if GetMacroInfo(index) then found[#found+1] = index end end
    if label then
        found, fitted = keepFitting(found, function(index) return (GetMacroInfo(index)) == label end)
        proven = proven or fitted
    end
    if subType == 'spell' and GetMacroSpell then
        -- The id alone on this engine; name, rank, id on older ones. A rank or a talent's
        -- replacement of the same spell counts.
        found, fitted = keepFitting(found, function(index)
            local first, _, third = GetMacroSpell(index)
            return sameSpell(first, id) or sameSpell(third, id)
        end)
        proven = proven or fitted
    elseif subType == 'item' and GetMacroItem then
        found, fitted = keepFitting(found, function(index)
            local _, link = GetMacroItem(index)
            return type(link) == 'string' and tonumber(link:match('item:(%d+)')) == id
        end)
        proven = proven or fitted
    end
    local texture = slotTexture(slot)
    if texture and (#found > 1 or not proven) then
        found, fitted = keepFitting(found, function(index) local _, icon = GetMacroInfo(index); return icon == texture end)
        proven = proven or fitted
    end
    local casts = subType == 'spell' and (#found > 1 or not proven) and spellName(id)
    if casts then
        found, fitted = keepFitting(found, function(index)
            local _, _, body = GetMacroInfo(index)
            return type(body) == 'string' and body:lower():find(casts, 1, true) ~= nil
        end)
        proven = proven or fitted
    end
    return found, proven
end
local function slotMacros(slot, id, subType)
    local found, proven = macroCandidates(slot, id, subType)
    return proven and found or {}
end
-- The one macro a slot holds, for saving. Macros identical in every saved field are interchangeable.
local function slotMacro(slot, id, subType)
    local found = slotMacros(slot, id, subType)
    if #found > 1 then
        local account = NS.MacroLimits()
        local name, icon, body = GetMacroInfo(found[1])
        for i = 2,#found do
            local n, c, b = GetMacroInfo(found[i])
            if n ~= name or c ~= icon or b ~= body or (found[i] > account) ~= (found[1] > account) then return nil end
        end
    end
    return found[1]
end
-- Last resort for a slot no clue identifies: lift the macro, read which one the cursor holds and
-- put it straight back, as dragging it off and on again would. Never in combat or with something
-- already on the cursor. If the slot does not take it back the macro is placed again by its index.
local function macroByPickup(slot)
    if not (PickupAction and PlaceAction and GetCursorInfo and PickupMacro) then return nil end
    if (InCombatLockdown and InCombatLockdown()) or GetCursorInfo() then return nil end
    local ok, index = pcall(function()
        PickupAction(slot)
        local kind, id = GetCursorInfo()
        if kind then PlaceAction(slot) end
        if kind ~= 'macro' or type(id) ~= 'number' then return nil end
        if GetActionInfo(slot) ~= 'macro' then
            if GetCursorInfo() then ClearCursor() end
            PickupMacro(id); PlaceAction(slot)
        end
        return id
    end)
    local account, character = NS.MacroLimits()
    if ok and type(index) == 'number' and index >= 1 and index <= account+character and GetMacroInfo(index) then return index end
    return nil
end
local function slotHolds(slot, action, macroIndex)
    local kind, id, subType = GetActionInfo(slot)
    if action.kind == 'empty' then return kind == nil end
    if action.kind == 'summonmount' and kind == 'spell' and C_MountJournal and C_MountJournal.GetMountInfoByID then
        -- A mount placed through its spell, when the journal's list could not supply it.
        local _, spellID = C_MountJournal.GetMountInfoByID(action.id)
        return spellID ~= nil and id == spellID
    end
    if kind ~= action.kind then return false end
    if kind == 'macro' then
        local found, proven = macroCandidates(slot, id, subType)
        -- With no clue to go by, a comparison cannot tell macros apart: do not report a difference.
        if not proven then return true end
        for _,index in ipairs(found) do if index == macroIndex then return true end end
        return false
    end
    if kind == 'spell' then return id == action.id or sameSpell(id, action.id) end
    if kind == 'summonpet' then return id == action.guid end
    if kind == 'equipmentset' then return id == action.name end
    if kind == 'outfit' then return id == action.id or action.name ~= nil end
    return id == action.id
end
-- Slot types beyond spells, items and macros, as GetActionInfo names them: summonmount (mount id,
-- or RANDOM_MOUNT for the random favourite), companion (spell id), summonpet (pet GUID), flyout
-- (flyout id), equipmentset (set name) and outfit (outfit id). Each is picked up through the
-- journal or spellbook that owns it; a client without that API reports the slot and moves on.
local RANDOM_MOUNT = 268435455
local ID_KINDS = {spell=true,item=true,summonmount=true,companion=true,flyout=true}
local function validID(id) return type(id) == 'number' and id == math.floor(id) and id >= 1 and id <= 2147483647 end
local function validLabel(text, max) return type(text) == 'string' and #text > 0 and #text <= max and not text:find('[%c|]') end
local function pickupSpell(id)
    local fn = C_Spell and C_Spell.PickupSpell or PickupSpell
    assert(fn, L.ERR_SPELL_API); fn(id)
end
local function pickupMount(id)
    local m = C_MountJournal
    assert(m and m.Pickup, T('ERR_ACTION_API','summonmount'))
    if id == RANDOM_MOUNT then m.Pickup(0); return end
    local shown = m.GetNumDisplayedMounts and m.GetDisplayedMountInfo and m.GetNumDisplayedMounts() or 0
    for index = 1,shown do
        local _,_,_,_,_,_,_,_,_,_,collected,mountID = m.GetDisplayedMountInfo(index)
        if mountID == id then if collected then m.Pickup(index) end; break end
    end
    -- The journal lists only what its filters show; a collected mount can still be placed by spell.
    if not GetCursorInfo() and m.GetMountInfoByID then
        local _,spellID,_,_,_,_,_,_,_,_,collected = m.GetMountInfoByID(id)
        if spellID and collected then pickupSpell(spellID) end
    end
end
local function pickupFlyout(id)
    local b, e = C_SpellBook, Enum
    assert(b and b.GetNumSpellBookSkillLines and b.GetSpellBookSkillLineInfo and b.GetSpellBookItemType and b.PickupSpellBookItem
        and e and e.SpellBookSpellBank and e.SpellBookItemType, T('ERR_ACTION_API','flyout'))
    local bank = e.SpellBookSpellBank.Player
    for line = 1,b.GetNumSpellBookSkillLines() do
        local info = b.GetSpellBookSkillLineInfo(line)
        for i = 1,info and info.numSpellBookItems or 0 do
            local index = info.itemIndexOffset+i
            local itemType, actionID = b.GetSpellBookItemType(index, bank)
            if itemType == e.SpellBookItemType.Flyout and actionID == id then b.PickupSpellBookItem(index, bank); return end
        end
    end
end
local function pickupOther(action)
    local kind = action.kind
    if kind == 'companion' then pickupSpell(action.id)
    elseif kind == 'summonmount' then pickupMount(action.id)
    elseif kind == 'flyout' then pickupFlyout(action.id)
    elseif kind == 'summonpet' then
        assert(C_PetJournal and C_PetJournal.PickupPet, T('ERR_ACTION_API',kind)); C_PetJournal.PickupPet(action.guid)
    elseif kind == 'equipmentset' then
        local e = C_EquipmentSet
        assert(e and e.GetEquipmentSetID and e.PickupEquipmentSet, T('ERR_ACTION_API',kind))
        local setID = e.GetEquipmentSetID(action.name)
        if setID then e.PickupEquipmentSet(setID) end
    elseif kind == 'outfit' then
        local o = C_TransmogOutfitInfo
        assert(o and o.PickupOutfit, T('ERR_ACTION_API',kind)); o.PickupOutfit(action.id)
        -- The id belongs to the account that saved it; fall back to the outfit's name.
        if not GetCursorInfo() and action.name and o.GetOutfitInfoByName then
            local info = o.GetOutfitInfoByName(action.name)
            if info and info.outfitID then o.PickupOutfit(info.outfitID) end
        end
    end
end
-- Pet action bar. A slot holds a command (a token such as PET_ACTION_ATTACK), a pet spell, or
-- nothing. PickupPetAction lifts a slot onto an empty cursor and swaps when the cursor is full,
-- so a wanted action already on the bar is moved rather than duplicated; otherwise it comes from
-- the pet's spellbook. Only read and written while a pet with an action bar is out.
local function petSlots() return math.min(type(NUM_PET_ACTION_SLOTS) == 'number' and NUM_PET_ACTION_SLOTS or 10, 12) end
local function petReady()
    if type(GetPetActionInfo) ~= 'function' or type(PickupPetAction) ~= 'function' then return false end
    if type(PetHasActionBar) == 'function' then return PetHasActionBar() and true or false end
    return type(IsPetActive) == 'function' and IsPetActive() and true or false
end
local function petKey(slot)
    local name, _, isToken, _, _, _, spellID = GetPetActionInfo(slot)
    if isToken and type(name) == 'string' and name:match('^[%w_]+$') and #name <= 64 then return 't:'..name end
    if validID(spellID) then return 's:'..spellID end
    if name then return '?' end
    return nil
end
-- Whether the pet spell in a slot can autocast, and whether it does.
local function petAutocast(slot)
    local _, _, _, _, allowed, enabled = GetPetActionInfo(slot)
    return allowed and true or false, enabled and true or false
end
local function petWanted(entry)
    if entry.token then return 't:'..entry.token elseif entry.spell then return 's:'..entry.spell end
end
local function capturePet()
    if not petReady() then return nil end
    local pet = {}
    for slot = 1,petSlots() do
        local key = petKey(slot)
        if not key then pet[slot] = {empty = true}
        elseif key == '?' then pet[slot] = {keep = true}
        elseif key:sub(1,2) == 't:' then pet[slot] = {token = key:sub(3)}
        else
            pet[slot] = {spell = tonumber(key:sub(3))}
            local allowed, enabled = petAutocast(slot)
            if allowed then pet[slot].auto = enabled end
        end
    end
    return pet
end
local function pickupPetCommand(token)
    local label, b, e = _G[token], C_SpellBook, Enum
    if type(label) ~= 'string' or not (b and b.HasPetSpells and b.GetSpellBookItemInfo and b.PickupSpellBookItem
        and e and e.SpellBookSpellBank and e.SpellBookItemType) then return end
    local bank = e.SpellBookSpellBank.Pet
    for index = 1,b.HasPetSpells() or 0 do
        local info = b.GetSpellBookItemInfo(index, bank)
        if info and info.itemType == e.SpellBookItemType.PetAction and info.name == label then
            b.PickupSpellBookItem(index, bank); return
        end
    end
end
local function restorePet(pet, report)
    if not petReady() then report[#report+1] = L.PET_BAR_NO_PET; return end
    local slots, done = math.min(#pet, petSlots()), {}
    local function onBar(key, except)
        for slot = 1,slots do if slot ~= except and not done[slot] and petKey(slot) == key then return slot end end
    end
    for slot = 1,slots do
        local key = petWanted(pet[slot])
        if key then
            if petKey(slot) ~= key then
                local from = onBar(key, slot)
                if from then
                    PickupPetAction(from)
                    if GetCursorInfo() then PickupPetAction(slot) end
                    if GetCursorInfo() then PickupPetAction(from) end
                else
                    -- Dropping what the cursor picks up in exchange would delete it; a command
                    -- cannot always be added back, so a slot holding one is left as it is.
                    local current = petKey(slot)
                    if not (current and current:sub(1,2) == 't:') then
                        if pet[slot].token then pickupPetCommand(pet[slot].token)
                        elseif type(PickupPetSpell) == 'function' then PickupPetSpell(pet[slot].spell) end
                        if GetCursorInfo() then PickupPetAction(slot) end
                    end
                end
                ClearCursor()
            end
            done[slot] = petKey(slot) == key
            if not done[slot] then report[#report+1] = T('PET_SLOT_FAILED',slot) end
        end
    end
    -- Autocast, for spells that ended up where the profile has them.
    for slot = 1,slots do
        local want = pet[slot].auto
        if want ~= nil and done[slot] then
            local allowed, enabled = petAutocast(slot)
            if allowed and enabled ~= want then
                if type(TogglePetAutocast) == 'function' then pcall(TogglePetAutocast, slot) end
                local _, after = petAutocast(slot)
                if after ~= want then report[#report+1] = T('PET_AUTOCAST_FAILED',slot) end
            end
        end
    end
    -- Saved-empty slots are cleared last, once everything wanted elsewhere has been moved out.
    for slot = 1,slots do
        local current = pet[slot].empty and petKey(slot)
        if current and current:sub(1,2) == 's:' then PickupPetAction(slot); ClearCursor() end
    end
end
local function verifyPet(pet, audit)
    if not petReady() then return end
    for slot = 1,math.min(#pet, petSlots()) do
        local key, current = petWanted(pet[slot]), petKey(slot)
        if (key and current ~= key) or (pet[slot].empty and current and current:sub(1,2) == 's:') then
            issue(audit, T('VERIFY_PET',slot))
        elseif key and pet[slot].auto ~= nil then
            local allowed, enabled = petAutocast(slot)
            if allowed and enabled ~= pet[slot].auto then issue(audit, T('VERIFY_PET_AUTO',slot)) end
        end
    end
end
-- Which of bars 2 to 8 are shown: GetActionBarToggles returns one flag per bar, in order
-- (Blizzard_SettingsDefinitions_Frame ActionBars.lua). The server mirrors a new mask back with a
-- delay, so what was just written is trusted for a few seconds, as Blizzard's own panel does.
local barsWritten, barsWrittenAt
local function barToggles()
    if type(GetActionBarToggles) ~= 'function' or type(SetActionBarToggles) ~= 'function' then return nil end
    if C_GameRules and C_GameRules.IsMultiActionBarVisibilityForced and C_GameRules.IsMultiActionBarVisibilityForced() then return nil end
    if barsWritten and GetTime and GetTime()-barsWrittenAt < 10 then return barsWritten end
    local list = {GetActionBarToggles()}
    for index = 1,#list do list[index] = list[index] and true or false end
    while #list > 7 do list[#list] = nil end
    return list[1] ~= nil and list or nil
end
-- Which addons are switched on for this character. Changes need a reload to take effect.
P.addonlist = {}
local function addonApi()
    local a = C_AddOns
    assert(a and a.GetNumAddOns and a.GetAddOnInfo and a.GetAddOnEnableState and a.EnableAddOn and a.DisableAddOn
        and type(UnitGUID) == 'function', L.ERR_ADDONLIST_API)
    local guid = UnitGUID('player')
    assert(type(guid) == 'string', L.ERR_ADDONLIST_API)
    return a, guid
end
-- This addon is never listed: a profile must not be able to switch off the tool that restores it.
local function installedAddons(a, guid)
    local list = {}
    for index = 1,math.min(tonumber(a.GetNumAddOns()) or 0, 1000) do
        local name = a.GetAddOnInfo(index)
        if NS.ValidAddonName(name) then list[name] = (tonumber(a.GetAddOnEnableState(name, guid)) or 0) > 0 end
    end
    return list
end
function P.addonlist.capture()
    return installedAddons(addonApi())
end
function P.addonlist.restore(data, report)
    local a, guid = addonApi()
    local now, missing = installedAddons(a, guid), 0
    for name, enabled in pairs(data) do
        if now[name] == nil then missing = missing+1
        elseif now[name] ~= enabled then
            if enabled then a.EnableAddOn(name, guid) else a.DisableAddOn(name, guid) end
        end
    end
    if a.SaveAddOns then a.SaveAddOns() end
    if missing > 0 then report[#report+1] = T('ADDONLIST_MISSING',missing) end
    report[#report+1] = L.ADDONLIST_RELOAD
end
function P.addonlist.verify(data, audit)
    local now = installedAddons(addonApi())
    for name, enabled in pairs(data) do
        if now[name] ~= nil and now[name] ~= enabled then issue(audit, T('VERIFY_ADDONLIST',name,enabled and L.ON or L.OFF)) end
    end
end
-- Talents are saved to look at and compare. They are never applied: spending points cannot be
-- undone from a recovery snapshot, so reference = true keeps the section out of every restore.
P.talents = {reference = true}
function P.talents.capture()
    local trees, code = NS.TalentTrees()
    assert(trees and #trees > 0, L.ERR_TALENT_API)
    return {trees = trees, code = code}
end
function P.talents.restore() end
function P.talents.verify(data, audit)
    local trees, code = NS.TalentTrees()
    if not trees then return end
    local same = true
    for index, saved in ipairs(data.trees) do
        local points = trees[index] and trees[index].points or 0
        if points ~= saved.points then same = false; issue(audit, T('VERIFY_TALENT',saved.name,saved.points,points)) end
    end
    if same and data.code and code and data.code ~= code then issue(audit, L.VERIFY_TALENT_CODE) end
end
P.actions = {}
function P.actions.capture(_, report)
    local data = {bars = barToggles(), pet = capturePet()}
    local account = NS.MacroLimits()
    NS.unknownMacroSlots = 0
    local read = api('GetActionInfo')
    for _,range in ipairs(NS.ActionSlots) do
        for slot = range[1],range[2] do
            local kind, id, subType = read(slot)
            if not kind then data[slot] = { kind = 'empty' }
            elseif ID_KINDS[kind] then
                -- The one-button rotation slot reports no fixed spell: save the spell it stands for.
                if kind == 'spell' and subType == 'assistedcombat' and C_AssistedCombat and C_AssistedCombat.GetActionSpell then
                    id = C_AssistedCombat.GetActionSpell()
                end
                -- Some slots report no usable id (0, nil or text). One such slot must not make
                -- the whole save fail validation: note it and move on.
                if validID(id) then data[slot] = {kind = kind, id = id}
                else report[#report+1] = T('ACTION_UNSUPPORTED',slot,kind..' '..tostring(id)) end
            elseif kind == 'summonpet' then
                if validLabel(id, 64) then data[slot] = {kind = kind, guid = id}
                else report[#report+1] = T('ACTION_UNSUPPORTED',slot,kind..' '..tostring(id)) end
            elseif kind == 'equipmentset' then
                if validLabel(id, 64) then data[slot] = {kind = kind, name = id}
                else report[#report+1] = T('ACTION_UNSUPPORTED',slot,kind..' '..tostring(id)) end
            elseif kind == 'outfit' then
                local o = C_TransmogOutfitInfo
                local info = validID(id) and o and o.GetOutfitInfo and o.GetOutfitInfo(id)
                if validID(id) then
                    data[slot] = {kind = kind, id = id, name = info and validLabel(info.name, 64) and info.name or nil}
                else report[#report+1] = T('ACTION_UNSUPPORTED',slot,kind..' '..tostring(id)) end
            elseif kind == 'macro' then
                local found = {slotMacro(slot, id, subType) or macroByPickup(slot)}
                local name, icon, body
                if found[1] then name, icon, body = api('GetMacroInfo')(found[1]) end
                local iconOK = (type(icon) == 'string' and #icon <= 512)
                    or (type(icon) == 'number' and icon == math.floor(icon) and icon >= 1 and icon <= 2147483647)
                if type(name) == 'string' and #name > 0 and #name <= 64 and iconOK and (body == nil or (type(body) == 'string' and #body <= 1024)) then
                    data[slot] = {kind = kind, macro = {name = name, icon = icon, body = body or '', character = found[1] > account}}
                else
                    -- Say what the client reported, so the cause can be found from the note alone.
                    report[#report+1] = T('ACTION_MACRO_UNKNOWN',slot,tostring(subType or 'macro')..' '..tostring(id))
                    NS.unknownMacroSlots = (NS.unknownMacroSlots or 0)+1
                end
            else report[#report+1] = T('ACTION_UNSUPPORTED',slot,tostring(kind)) end
        end
    end
    return data
end
function P.actions.restore(data, report)
    assert(not api('GetCursorInfo')(), L.ERR_CURSOR)
    local now = data.bars and barToggles()
    if now then
        local wanted, changed = {}, false
        for index = 1,#now do
            wanted[index] = now[index]
            if data.bars[index] ~= nil then wanted[index] = data.bars[index] end
            if wanted[index] ~= now[index] then changed = true end
        end
        if changed then
            SetActionBarToggles(unpack(wanted,1,#wanted))
            barsWritten, barsWrittenAt = wanted, GetTime and GetTime() or 0
            report[#report+1] = L.BARS_RELOAD
        end
    end
    for slot, action in pairs(data) do
        if type(slot) == 'number' then
        local ok, err = pcall(function()
            local macroIndex
            if action.kind == 'empty' then
                api('PickupAction')(slot); api('ClearCursor')()
                assert(not GetActionInfo(slot), L.ERR_SLOT_CLEAR); return
            elseif action.kind == 'spell' then
                pickupSpell(action.id)
                if not GetCursorInfo() then
                    -- Saved as a talent's replacement spell: the base spell is what can be picked up.
                    local base = spellForm('GetBaseSpell', action.id)
                    if base and base ~= action.id then pickupSpell(base) end
                end
            elseif action.kind == 'item' then api('PickupItem')(action.id)
            elseif action.kind == 'macro' then
                local index, exact = findMacro(action.macro)
                assert(index, L.ERR_MACRO_MISSING); macroIndex = index; api('PickupMacro')(index)
                if not exact then report[#report+1] = T('ACTION_MACRO_CHANGED',slot,action.macro.name) end
            else pickupOther(action) end
            assert(GetCursorInfo(), L.ERR_ACTION_UNAVAILABLE)
            api('PlaceAction')(slot); api('ClearCursor')()
            assert(slotHolds(slot, action, macroIndex), L.ERR_ACTION_PLACE)
        end)
        if not ok then
            if ClearCursor then ClearCursor() end
            report[#report+1] = T('ACTION_FAILED',slot,tostring(err))
        end
        end
    end
    if data.pet then
        local ok, err = pcall(restorePet, data.pet, report)
        if not ok then
            if ClearCursor then ClearCursor() end
            report[#report+1] = T('PET_BAR_FAILED',tostring(err))
        end
    end
end
function P.actions.verify(data,audit)
    local now = data.bars and barToggles()
    if now then
        for index,shown in ipairs(data.bars) do
            if now[index] ~= nil and now[index] ~= shown then issue(audit,T('VERIFY_BAR',index+1)) end
        end
    end
    if data.pet then verifyPet(data.pet, audit) end
    for slot,action in pairs(data) do
        local matches
        if type(slot) ~= 'number' then matches = true
        elseif action.kind=='macro' then
            local expected=findMacro(action.macro)
            matches=expected and slotHolds(slot,action,expected)
        else matches=slotHolds(slot,action) end
        if not matches then issue(audit,T('VERIFY_ACTION',slot)) end
    end
end
