local _, NS = ...
local C, P = NS.Codec, NS.Providers
NS.Version = '0.28.0'
NS.Sections = {'bindings', 'macros', 'addons', 'cvars', 'actions', 'editmode', 'chat', 'addonlist', 'talents'}
local L,T=NS.L,NS.Text
NS.Labels = {}
-- Refilled in place when the language changes, so tables that hold NS.Labels stay valid.
function NS.RefreshLabels()
    for key,name in pairs({bindings='BINDINGS',macros='MACROS',addons='ADDONS',cvars='CVARS',actions='ACTIONS',
        editmode='EDITMODE',chat='CHAT',addonlist='ADDONLIST',talents='TALENTS'}) do NS.Labels[key] = L['SECTION_'..name] end
end
NS.RefreshLabels()
local function str(v, max) return type(v) == 'string' and #v <= max end
-- An addon folder name this addon will store. Its own name is refused everywhere.
function NS.ValidAddonName(addon)
    return str(addon,128) and addon:match('^[%w_%.!%+%- ]+$') ~= nil and not addon:find('^ ') and not addon:find(' $')
        and not addon:find('  ',1,true) and addon ~= 'ForeverSaveMyConfig'
end
local function safeText(v, max) return str(v,max) and not v:find('[%c|]') end
local function integer(v, low, high) return type(v) == 'number' and v == math.floor(v) and v >= low and v <= high end
local function count(t) local n=0; for _ in pairs(t) do n=n+1 end; return n end
NS.Count = count
local function macro(m)
    if not (type(m) == 'table' and str(m.name,64) and #m.name > 0 and str(m.body,1024) and type(m.character) == 'boolean') then error(L.V_MACRO, 0) end
    if not (str(m.icon,512) or integer(m.icon,1,2147483647)) then error(L.V_MACRO_ICON, 0) end
end
local MAX_NOTES = 200
local function ensure(condition, key) if not condition then error(NS.L[key] or key, 0) end end
local function bindingMap(map)
    ensure(type(map) == 'table' and count(map) <= 10000, 'V_BINDING_SET')
    for key, command in pairs(map) do ensure(str(key,128) and #key > 0 and str(command,512) and #command > 0, 'V_BINDING') end
end
function NS.Validate(profile)
    ensure(type(profile) == 'table' and profile.schema == 1, 'V_VERSION')
    ensure(str(profile.name,80) and #profile.name > 0, 'V_NAME')
    ensure(type(profile.source) == 'table' and safeText(profile.source.character,160) and safeText(profile.source.class,32) and safeText(profile.source.build,64), 'V_SOURCE')
    ensure(integer(profile.created,0,9999999999), 'V_TIME')
    ensure(profile.recovery == nil or type(profile.recovery) == 'boolean', 'V_SOURCE')
    if profile.warnings ~= nil then
        ensure(type(profile.warnings) == 'table' and count(profile.warnings) <= MAX_NOTES, 'V_NOTES')
        for key,warning in pairs(profile.warnings) do
            ensure(integer(key,1,#profile.warnings) and safeText(warning,512), 'V_NOTE')
        end
    end
    local d = profile.data
    ensure(type(d) == 'table' and count(d) > 0, 'V_EMPTY')
    for key in pairs(d) do ensure(P[key], 'V_SECTION') end
    if d.bindings then
        local b = d.bindings
        ensure(type(b) == 'table' and (b.active == 1 or b.active == 2) and type(b.sets) == 'table', 'V_BINDINGS')
        ensure(b.direct == nil or b.direct == true, 'V_BINDINGS')
        for i=1,2 do bindingMap(b.sets[i]) end
        if b.contexts ~= nil then
            ensure(type(b.contexts) == 'table', 'V_BINDINGS')
            for set, contexts in pairs(b.contexts) do
                ensure((set == 1 or set == 2) and type(contexts) == 'table' and count(contexts) <= 64, 'V_BINDINGS')
                for ctx, map in pairs(contexts) do ensure(integer(ctx,1,64), 'V_BINDINGS'); bindingMap(map) end
            end
        end
    end
    if d.macros then
        ensure(type(d.macros) == 'table' and count(d.macros) <= 300, 'V_MACRO_LIST')
        for key,m in pairs(d.macros) do ensure(integer(key,1,#d.macros), 'V_MACRO_INDEX'); macro(m) end
    end
    if d.cvars then
        ensure(type(d.cvars) == 'table', 'V_CVARS')
        local allow = {}; for _,key in ipairs(NS.CVars) do allow[key] = true end
        for key,value in pairs(d.cvars) do ensure(allow[key] and str(value,256), 'V_CVAR') end
    end
    if d.actions then
        ensure(type(d.actions) == 'table', 'V_ACTIONS')
        for slot,a in pairs(d.actions) do
            if slot == 'bars' then
                -- Which extra action bars (2 to 8) are shown.
                ensure(type(a) == 'table' and count(a) <= 7, 'V_ACTIONS')
                for index,shown in pairs(a) do ensure(integer(index,1,#a) and type(shown) == 'boolean', 'V_ACTIONS') end
            elseif slot == 'pet' then
                -- Pet action bar: each slot is a command token, a pet spell, empty, or left as is.
                ensure(type(a) == 'table' and count(a) <= 12 and count(a) == #a, 'V_ACTIONS')
                for index,entry in pairs(a) do
                    ensure(integer(index,1,#a) and type(entry) == 'table', 'V_ACTIONS')
                    -- A pet spell may also say whether it autocasts.
                    ensure(count(entry) == 1 or (count(entry) == 2 and entry.spell ~= nil and type(entry.auto) == 'boolean'), 'V_ACTIONS')
                    ensure(entry.empty == true or entry.keep == true or integer(entry.spell,1,2147483647)
                        or (safeText(entry.token,64) and entry.token:match('^[%w_]+$') ~= nil), 'V_ACTIONS')
                end
            else
                ensure((integer(slot,1,120) or integer(slot,145,180)) and type(a) == 'table', 'V_ACTION_SLOT')
                local k = a.kind
                if k == 'macro' then macro(a.macro)
                elseif k == 'spell' or k == 'item' or k == 'summonmount' or k == 'companion' or k == 'flyout' then
                    ensure(integer(a.id,1,2147483647), 'V_ACTION_ID')
                elseif k == 'summonpet' then ensure(safeText(a.guid,64) and #a.guid > 0, 'V_ACTION_ID')
                elseif k == 'equipmentset' then ensure(safeText(a.name,64) and #a.name > 0, 'V_ACTION_ID')
                elseif k == 'outfit' then
                    ensure(integer(a.id,1,2147483647) and (a.name == nil or (safeText(a.name,64) and #a.name > 0)), 'V_ACTION_ID')
                else ensure(k == 'empty', 'V_ACTION_TYPE') end
            end
        end
    end
    if d.chat then
        local function num(v, low, high) return type(v) == 'number' and v == v and v >= low and v <= high end
        local function names(list, max, pattern)
            ensure(type(list) == 'table' and count(list) <= max, 'V_CHAT')
            for key, name in pairs(list) do
                ensure(integer(key,1,#list) and safeText(name,128) and #name > 0 and (not pattern or name:match(pattern)), 'V_CHAT')
            end
        end
        local points = {TOPLEFT=true,TOPRIGHT=true,BOTTOMLEFT=true,BOTTOMRIGHT=true,TOP=true,BOTTOM=true,LEFT=true,RIGHT=true,CENTER=true}
        ensure(type(d.chat) == 'table' and type(d.chat.windows) == 'table' and count(d.chat.windows) <= 16
            and count(d.chat.windows) == #d.chat.windows, 'V_CHAT')
        for key, w in pairs(d.chat.windows) do
            ensure(integer(key,1,#d.chat.windows) and type(w) == 'table' and safeText(w.name,64), 'V_CHAT')
            ensure(num(w.size,0,64) and num(w.r,0,1) and num(w.g,0,1) and num(w.b,0,1) and num(w.a,0,100), 'V_CHAT')
            ensure(type(w.shown) == 'boolean' and type(w.locked) == 'boolean' and type(w.uninteractable) == 'boolean', 'V_CHAT')
            ensure(w.docked == false or integer(w.docked,1,16), 'V_CHAT')
            ensure(w.point == false or points[w.point] == true, 'V_CHAT')
            ensure(num(w.x,-10,10) and num(w.y,-10,10) and num(w.width,0,10000) and num(w.height,0,10000), 'V_CHAT')
            names(w.messages, 128, '^[%w_]+$'); names(w.channels, 64)
        end
    end
    if d.editmode then
        local e = d.editmode
        local function scope(v) return v == 'account' or v == 'character' end
        ensure(type(e) == 'table' and type(e.layouts) == 'table' and count(e.layouts) <= 32, 'V_EDITMODE')
        for key, item in pairs(e.layouts) do
            ensure(integer(key,1,#e.layouts) and type(item) == 'table' and safeText(item.name,64) and #item.name > 0
                and scope(item.type) and safeText(item.layout,65536) and #item.layout > 0, 'V_EDITMODE')
        end
        if e.active ~= nil then
            ensure(type(e.active) == 'table', 'V_EDITMODE')
            if e.active.preset ~= nil then ensure(integer(e.active.preset,1,64) and e.active.name == nil, 'V_EDITMODE')
            else ensure(safeText(e.active.name,64) and #e.active.name > 0 and scope(e.active.type), 'V_EDITMODE') end
        end
    end
    if d.addonlist then
        ensure(type(d.addonlist) == 'table' and count(d.addonlist) <= 1000, 'V_ADDONLIST')
        for addon, enabled in pairs(d.addonlist) do ensure(NS.ValidAddonName(addon) and type(enabled) == 'boolean', 'V_ADDONLIST') end
    end
    if d.talents then
        local t = d.talents
        ensure(type(t) == 'table' and type(t.trees) == 'table' and #t.trees >= 1 and #t.trees <= 8 and count(t.trees) == #t.trees, 'V_TALENTS')
        for _,tree in ipairs(t.trees) do
            ensure(type(tree) == 'table' and count(tree) == 2 and safeText(tree.name,64) and integer(tree.points,0,999), 'V_TALENTS')
        end
        ensure(t.code == nil or (safeText(t.code,1024) and #t.code > 0), 'V_TALENTS')
        for key in pairs(t) do ensure(key == 'trees' or key == 'code', 'V_TALENTS') end
    end
    if d.addons then
        ensure(type(d.addons) == 'table' and count(d.addons) <= 1000, 'V_ADDON_LIST')
        for addon, entry in pairs(d.addons) do
            ensure(str(addon,128) and addon:match('^[%w_%.!%+%- ]+$') and not addon:find('^ ') and not addon:find(' $')
                and not addon:find('  ',1,true) and addon ~= 'ForeverSaveMyConfig', 'V_ADDON_NAME')
            ensure(type(entry) == 'table' and type(entry.variables) == 'table', 'V_ADDON_VARS')
            for name,v in pairs(entry.variables) do
                ensure(str(name,128) and name:match('^[%a_][%w_]*$') and name ~= 'ForeverSaveMyConfigDB', 'V_VAR_NAME')
                ensure(type(v) == 'table' and (v.scope == 'account' or v.scope == 'character') and type(v.present) == 'boolean', 'V_VAR_ENTRY')
                ensure((v.present and v.value ~= nil) or (not v.present and v.value == nil), 'V_VAR_VALUE')
            end
        end
    end
    return profile
end
NS.MaxRecoveries = 5
function NS.Initialize(db)
    ensure(type(db) == 'table', 'ERR_DB_INVALID')
    ensure(not db.schema or db.schema == 1, 'ERR_DB_NEWER')
    ensure(db.profiles == nil or type(db.profiles) == 'table', 'ERR_DB_PROFILES')
    db.schema, db.profiles = 1, db.profiles or {}
    -- 0.8.0 keeps several recovery snapshots instead of one that every restore replaced.
    if type(db.recoveries) ~= 'table' then db.recoveries = {} end
    if type(db.recovery) == 'table' then table.insert(db.recoveries, 1, db.recovery) end
    db.recovery = nil
    for i = #db.recoveries, 1, -1 do if type(db.recoveries[i]) ~= 'table' then table.remove(db.recoveries, i) end end
    while #db.recoveries > NS.MaxRecoveries do table.remove(db.recoveries) end
    if db.staged ~= nil and (type(db.staged) ~= 'table' or type(db.staged.addons) ~= 'table') then db.staged = nil end
    if type(db.ui) ~= 'table' then db.ui = {} end
    if type(db.ui.positions) ~= 'table' then db.ui.positions = {} end
    if type(db.ui.sections) ~= 'table' then db.ui.sections = {} end
    if type(db.ui.minimapAngle) ~= 'number' or db.ui.minimapAngle ~= db.ui.minimapAngle
        or db.ui.minimapAngle == math.huge or db.ui.minimapAngle == -math.huge then
        db.ui.minimapAngle = 220
    else
        db.ui.minimapAngle = db.ui.minimapAngle % 360
    end
    for _,key in ipairs(NS.Sections) do
        if type(db.ui.sections[key]) ~= 'boolean' then db.ui.sections[key] = true end
    end
    if type(db.ui.addonCaches) ~= 'boolean' then db.ui.addonCaches = false end
    -- The player's language for this addon; anything else means the game's language.
    if not (type(db.ui.language) == 'string' and NS.LanguageNames[db.ui.language]) then db.ui.language = nil end
    NS.SetLanguage(db.ui.language)
    -- The profile each character last picked, saved, renamed or imported: character -> profile name.
    local current, kept = {}, 0
    if type(db.ui.current) == 'table' then
        for character,name in pairs(db.ui.current) do
            if kept < 200 and type(character) == 'string' and #character <= 128 and type(name) == 'string' and #name <= 80 then
                current[character] = name; kept = kept+1
            end
        end
    end
    db.ui.current = current
    -- Addons unticked in Addon coverage: left out of saves and restores.
    local off = {}
    if type(db.ui.addonsOff) == 'table' then
        for name,value in pairs(db.ui.addonsOff) do if type(name) == 'string' and value == true then off[name] = true end end
    end
    db.ui.addonsOff = off
    if type(db.ui.minimapHidden) ~= 'boolean' then db.ui.minimapHidden = false end
    NS.db = db
end
local function cleanCaptureError(value)
    -- Drop the Lua file and line: it means nothing to a player.
    value = tostring(value):gsub('[%c|]', ' '):gsub('%S*%.lua:%d+:%s*', '')
    return value:sub(1, 380)
end
-- Keep generated notes within what NS.Validate accepts; say so when any are dropped.
local function boundNotes(notes, limit)
    if #notes > limit then
        for i = #notes, limit, -1 do notes[i] = nil end
        notes[limit] = L.NOTES_OMITTED
    end
    for i,note in ipairs(notes) do
        if not safeText(note, 512) then notes[i] = cleanCaptureError(note) end
    end
end
local function shortName(name)
    if #name <= 80 then return name end
    -- Cut on a UTF-8 boundary so the stored name stays readable.
    return (name:sub(1, 80):gsub('[\192-\255][\128-\191]*$', ''))
end
-- All addon data together can exceed what one profile may hold. Leave out the largest variables,
-- with a note for each, instead of failing the whole save. keep(addon, name) marks variables that
-- go last: a recovery snapshot needs the ones the restore is about to overwrite.
-- The total is estimated from the sizes measured while copying, always on the high side, so the
-- whole profile is not packed a second and third time just to measure it.
local function fitAddons(profile, keep, sizes)
    local addons = profile.data.addons
    profile.data.addons = nil
    local ok, packed, nodes = pcall(C.Pack, profile)
    profile.data.addons = addons
    if not ok then error(packed, 0) end
    if not addons then return end
    local bytes, list = #packed+64, {}
    nodes = nodes+16
    for addon, entry in pairs(addons) do
        nodes, bytes = nodes+8, bytes+#addon+64
        for name, saved in pairs(entry.variables) do
            local size = sizes and sizes[addon..'\0'..name]
            if not size then local text, n = C.Pack(saved.value); size = {n, #text} end
            local item = {addon=addon, name=name, nodes=size[1]+10, bytes=size[2]+#name+96, keep=keep and keep(addon,name) and true or false}
            list[#list+1] = item
            nodes, bytes = nodes+item.nodes, bytes+item.bytes
        end
    end
    if nodes <= C.maxNodes and bytes <= C.maxBytes then return end
    table.sort(list, function(a, b)
        if a.keep ~= b.keep then return b.keep end
        if a.nodes ~= b.nodes then return a.nodes > b.nodes end
        if a.addon ~= b.addon then return a.addon < b.addon end
        return a.name < b.name
    end)
    local index = 0
    while nodes > C.maxNodes or bytes > C.maxBytes do
        index = index+1
        local item = list[index]
        if not item then error('Data is too complex.', 0) end
        addons[item.addon].variables[item.name] = nil
        bytes, nodes = bytes-item.bytes, nodes-item.nodes
        table.insert(profile.warnings, 1, T('ADDON_VAR_TOO_BIG',item.addon,item.name))
    end
end
-- A capture as a list of small steps. job.step() runs the next one and returns true when
-- job.profile is ready; job.done, job.total and job.label say how far it is. The window runs a few
-- steps per frame; NS.Capture runs them all at once.
function NS.CaptureJob(name, sections, requireAll, keep)
    NS.OutOfCombat()
    local _, class = UnitClass('player')
    local version, build = GetBuildInfo()
    local profile = {schema = 1, name = name, created = time(), source = {
        character = NS.CurrentCharacter(),
        class = class or '?', build = tostring(version)..' / '..tostring(build),
    }, data = {}, warnings = {}}
    local steps, sizes, failed = {}, {}, {}
    local function fail(key, err)
        if requireAll then error(T('ERR_CAPTURE',NS.Labels[key],tostring(err)), 0) end
        failed[key] = true
        table.insert(profile.warnings, 1, T('CAPTURE_SKIPPED',NS.Labels[key],cleanCaptureError(err)))
    end
    for _,key in ipairs(NS.Sections) do
        if sections[key] and key == 'addons' and P.addons.captureSteps then
            local planned, addonSteps, finish = pcall(P.addons.captureSteps, profile.warnings, sizes)
            if not planned then
                local err = addonSteps
                steps[#steps+1] = {label = NS.Labels[key], run = function() fail(key, err) end}
            else
                for _,item in ipairs(addonSteps) do
                    steps[#steps+1] = {label = item.label, run = function()
                        if failed[key] then return end
                        local ok, err = pcall(item.fn)
                        if not ok then fail(key, err) end
                    end}
                end
                steps[#steps+1] = {label = NS.Labels[key], run = function()
                    if failed[key] then return end
                    local ok, result = pcall(finish)
                    if ok then profile.data[key] = result else fail(key, result) end
                end}
            end
        elseif sections[key] then
            steps[#steps+1] = {label = NS.Labels[key], run = function()
                local ok, result = pcall(P[key].capture, sections, profile.warnings)
                if ok then profile.data[key] = result else fail(key, result) end
            end}
        end
    end
    steps[#steps+1] = {label = L.SAVE_FINISH, run = function()
        ensure(next(profile.data), 'ERR_NOTHING_CAPTURED')
        fitAddons(profile, keep, sizes) -- Fails before the saved database changes if the data cannot fit.
        boundNotes(profile.warnings, MAX_NOTES-1) -- Leave room for the note added on import.
        NS.Validate(profile)
    end}
    local job = {done = 0, total = #steps, label = steps[1].label}
    function job.step()
        if job.profile then return true end
        NS.OutOfCombat()
        local step = steps[job.done+1]
        step.run()
        job.done = job.done+1
        if job.done >= job.total then job.profile = profile; return true end
        job.label = steps[job.done+1].label
        return false
    end
    return job
end
function NS.Capture(name, sections, requireAll, keep)
    local job = NS.CaptureJob(name, sections, requireAll, keep)
    while not job.step() do end
    return job.profile
end
function NS.CleanName(name)
    ensure(type(name) == 'string', 'ERR_NAME_TYPE')
    name = name:match('^%s*(.-)%s*$')
    ensure(#name > 0 and #name <= 80 and not name:find('[%c|]'), 'ERR_NAME_RULES')
    return name
end
-- `overwrite` replaces a profile of the same name; the old one stays if the capture fails.
function NS.Save(name, sections, overwrite)
    name = NS.CleanName(name)
    if NS.db.profiles[name] then ensure(overwrite, 'ERR_NAME_EXISTS')
    else ensure(count(NS.db.profiles) < 20, 'ERR_PROFILE_LIMIT') end
    local profile = NS.Capture(name, sections)
    NS.db.profiles[name] = profile
    return profile
end
-- The same save in steps: the profile is stored by the step that finishes the job.
function NS.SaveJob(name, sections, overwrite)
    name = NS.CleanName(name)
    if NS.db.profiles[name] then ensure(overwrite, 'ERR_NAME_EXISTS')
    else ensure(count(NS.db.profiles) < 20, 'ERR_PROFILE_LIMIT') end
    local job = NS.CaptureJob(name, sections)
    local step = job.step
    function job.step()
        if not step() then return false end
        if not job.stored then
            if not NS.db.profiles[name] then ensure(count(NS.db.profiles) < 20, 'ERR_PROFILE_LIMIT') end
            NS.db.profiles[name] = job.profile; job.stored = true
        end
        return true
    end
    return job
end
-- Renaming changes only the name; it never replaces another profile.
function NS.Rename(old, new)
    local profile = NS.db.profiles[old]
    ensure(profile, 'ERR_RENAME_MISSING')
    new = NS.CleanName(new)
    if new == old then return profile end
    ensure(not NS.db.profiles[new], 'ERR_RENAME_EXISTS')
    NS.db.profiles[old] = nil
    profile.name = new
    NS.db.profiles[new] = profile
    for character,name in pairs(NS.db.ui.current) do if name == old then NS.db.ui.current[character] = new end end
    return profile
end
function NS.Import(text, name)
    local unpacked,checksum = C.Import(text)
    local p = NS.Validate(unpacked)
    name = NS.CleanName(name and name:match('%S') and name or p.name)
    local base, suffix = name, 2
    while NS.db.profiles[name] do name = base:sub(1,70)..' ('..suffix..')'; suffix = suffix+1 end
    ensure(count(NS.db.profiles) < 20, 'ERR_PROFILE_LIMIT')
    p.name = name
    p.recovery = nil
    if type(p.warnings) ~= 'table' then p.warnings = {} end
    if p.warnings[1]~=L.IMPORT_NOTE then table.insert(p.warnings,1,L.IMPORT_NOTE) end
    boundNotes(p.warnings, MAX_NOTES)
    NS.db.profiles[name] = p
    return p,checksum
end
function NS.Export(profile) NS.Validate(profile); return C.Export(profile) end
-- Other accounts ---------------------------------------------------------------
-- Shared.lua holds the profiles of every game account on this computer, as copied from their
-- saved files by scripts/sync_accounts.py. They are listed after a check of the few fields the
-- list shows; a profile is copied within the codec's limits and fully validated when it is first
-- opened, exactly like an import, and is never stored in this account's saved data.
NS.shared = {}
NS.MaxShared = 60
local function sharedHeader(p)
    return type(p) == 'table' and p.schema == 1 and str(p.name,80) and #p.name > 0
        and type(p.source) == 'table' and safeText(p.source.character,160) and safeText(p.source.class,32)
        and safeText(p.source.build,64) and integer(p.created,0,9999999999) and type(p.data) == 'table'
end
function NS.LoadShared()
    local raw, list, seen = NS.SharedRaw, {}, {}
    NS.SharedRaw = nil
    -- This account's own profiles are in the file too: leave out anything saved here.
    for _,p in pairs(NS.db.profiles) do
        if type(p) == 'table' and type(p.source) == 'table' then seen[tostring(p.created)..'\0'..tostring(p.source.character)] = true end
    end
    if type(raw) == 'table' then
        for index = 1,math.min(#raw,NS.MaxShared) do
            local p = raw[index]
            if sharedHeader(p) then
                local key = p.created..'\0'..p.source.character
                if not seen[key] then seen[key] = true; list[#list+1] = {raw = p} end
            end
        end
    end
    table.sort(list,function(a,b)
        if a.raw.name:lower() ~= b.raw.name:lower() then return a.raw.name:lower() < b.raw.name:lower() end
        return a.raw.created > b.raw.created
    end)
    NS.shared = list
end
-- What the list shows for an entry: the validated profile once opened, the checked header before.
function NS.SharedHeader(index)
    local entry = NS.shared[index]
    return entry and (entry.profile or entry.raw)
end
function NS.SharedProfile(index)
    local entry = NS.shared[index]
    if not entry then return nil end
    if not entry.profile then
        local ok, result = pcall(function()
            local copy = C.Copy(entry.raw)
            copy.recovery = nil
            return NS.Validate(copy)
        end)
        if not ok then table.remove(NS.shared,index); return nil, tostring(result) end
        entry.profile, entry.raw = result, nil
    end
    return entry.profile
end
function NS.CurrentCharacter()
    return (UnitName and UnitName('player') or '?')..' - '..(GetRealmName and GetRealmName() or '?')
end
-- Forever has one trait tree per class and its node groups are the talent trees shown as
-- headers in Blizzard_PlayerSpells/Camelot/ClassTalents. The group with the most points in
-- the active spec group names the spec; nil when no points are spent or the API is missing.
-- The talent trees with the points spent in each, and the client's import code for the build.
function NS.TalentTrees()
    local ok, trees, code = pcall(function()
        local configID = C_SpecializationInfo.GetCombatConfigIDForSpecGroup(C_SpecializationInfo.GetActiveSpecGroup())
        local treeID = C_Traits.GetConfigInfo(configID).treeIDs[1]
        local groups, ids, spent = C_Traits.GetGroupDisplayInfoByTreeID(treeID), {}, {}
        for i,group in ipairs(groups) do ids[i] = group.groupID end
        for _,info in ipairs(C_Traits.GetGroupCurrencyInfo(configID, ids)) do
            spent[info.traitNodeGroupID] = info.currencyInfos[1] and info.currencyInfos[1].spent
        end
        local list = {}
        for index,group in ipairs(groups) do
            if index > 8 then break end
            local name = type(group.displayName) == 'string' and group.displayName:gsub('[%c|]', ''):match('^%s*(.-)%s*$') or ''
            name = name:sub(1, 64):gsub('[\192-\255][\128-\191]*$', '')
            local points = math.floor(tonumber(spent[group.groupID]) or 0)
            list[index] = {name = name, points = math.max(0, math.min(points, 999))}
        end
        local text
        if C_Traits.GenerateImportString then
            local made, value = pcall(C_Traits.GenerateImportString, configID)
            if made and type(value) == 'string' and #value > 0 and #value <= 1024 and not value:find('[%c|]') then text = value end
        end
        return list, text
    end)
    if not ok or type(trees) ~= 'table' then return nil end
    return trees, code
end
function NS.TalentSpecName()
    local trees = NS.TalentTrees()
    if not trees then return nil end
    local best, most = nil, 0
    for _,tree in ipairs(trees) do if tree.points > most then best, most = tree.name, tree.points end end
    return best and #best > 0 and best or nil
end
-- Tank, Healer or DPS for a talent tree. C_SpecializationInfo.GetSpecializationInfo lists each
-- tree with its role and points spent (SpecializationInfoDocumentation.lua); the tree is matched
-- by name, else by most points. When the client names no role, only classes whose every tree
-- deals damage get one: a hybrid's role is never guessed.
local ROLES = {TANK='ROLE_TANK',HEALER='ROLE_HEALER',DAMAGER='ROLE_DAMAGER'}
local PURE_DAMAGE = {HUNTER=true,MAGE=true,ROGUE=true,WARLOCK=true}
function NS.TalentSpecRole(spec)
    local ok, role = pcall(function()
        local named, top, most = nil, nil, 0
        for index = 1,8 do
            local _, name, _, _, treeRole, _, points = C_SpecializationInfo.GetSpecializationInfo(index)
            if not name then break end
            if name == spec then named = treeRole end
            if (tonumber(points) or 0) > most then top, most = treeRole, tonumber(points) end
        end
        return named or top
    end)
    if not ok or not ROLES[role] then
        local class = UnitClass and select(2, UnitClass('player'))
        role = spec and PURE_DAMAGE[class] and 'DAMAGER' or nil
    end
    return role and L[ROLES[role]] or nil
end
-- "Character - Spec - Role"; the role, then the spec, is dropped when it is unknown.
function NS.SuggestedName()
    local character, spec = UnitName and UnitName('player') or '?', NS.TalentSpecName()
    local role = spec and NS.TalentSpecRole(spec)
    if role then return shortName(T('DEFAULT_NAME_ROLE', character, spec, role)) end
    return shortName(spec and T('DEFAULT_NAME', character, spec) or character)
end
function NS.SetCurrentProfile(name)
    if NS.db and type(name) == 'string' and NS.db.profiles[name] then NS.db.ui.current[NS.CurrentCharacter()] = name end
end
function NS.DefaultProfileName()
    if not NS.db or type(NS.db.profiles)~='table' then return nil end
    local character,bestName,bestCreated=NS.CurrentCharacter(),nil,-1
    -- The profile this character last worked with wins; otherwise its newest one.
    local last = NS.db.ui and NS.db.ui.current and NS.db.ui.current[character]
    if last and type(NS.db.profiles[last]) == 'table' then return last end
    for name,profile in pairs(NS.db.profiles) do
        if type(profile)=='table' and type(profile.source)=='table'
            and profile.source.character==character and type(profile.created)=='number'
            and (profile.created>bestCreated or (profile.created==bestCreated and (not bestName or name>bestName))) then
            bestName,bestCreated=name,profile.created
        end
    end
    return bestName
end
-- One short row per section for the panel in the main window. A section the profile lacks has no value.
function NS.Overview(p)
    local d, rows = p.data, {}
    local function add(key, value) rows[#rows+1] = {key=key, title=L['OV_T_'..key:upper()], value=value or nil} end
    add('bindings', d.bindings and T('OV_BINDINGS',count(d.bindings.sets[1]),count(d.bindings.sets[2])))
    add('macros', d.macros and T('OV_MACROS',#d.macros))
    add('addons', d.addons and T('OV_ADDONS',count(d.addons)))
    add('cvars', d.cvars and T('OV_CVARS',count(d.cvars)))
    local actions
    if d.actions then
        actions = T('OV_ACTIONS',count(d.actions)-(d.actions.bars and 1 or 0)-(d.actions.pet and 1 or 0))
        local shown = {}
        for index,value in ipairs(d.actions.bars or {}) do if value then shown[#shown+1] = tostring(index+1) end end
        if shown[1] then actions = actions..', '..T('OV_BARS',#shown) end
        if d.actions.pet then actions = actions..', '..L.OV_PET end
    end
    add('actions', actions)
    add('editmode', d.editmode and T('OV_EDITMODE',#d.editmode.layouts))
    local used = 0
    for _,w in ipairs(d.chat and d.chat.windows or {}) do if w.shown or w.docked then used = used+1 end end
    add('chat', d.chat and T('OV_CHAT',used))
    local on, off = 0, 0
    for _,enabled in pairs(d.addonlist or {}) do if enabled then on = on+1 else off = off+1 end end
    add('addonlist', d.addonlist and T('OV_ADDONLIST',on,off))
    local spent = {}
    for index,tree in ipairs(d.talents and d.talents.trees or {}) do spent[index] = tostring(tree.points) end
    add('talents', d.talents and table.concat(spent,' / '))
    local notes = type(p.warnings) == 'table' and #p.warnings or 0
    add('notes', notes > 0 and T('OV_NOTES',notes) or L.OV_NOTES_NONE)
    return rows
end
-- brief: one line per section for the main window and the review; names and notes are in Inspect.
function NS.Summary(p, brief)
    local rows = brief and {} or {p.name,T('SUMMARY_FROM',p.source.character,p.source.class),T('SUMMARY_CLIENT',p.source.build),
        T('SUMMARY_SAVED',date('%Y-%m-%d %H:%M',p.created)),''}
    local d = p.data
    if d.bindings then rows[#rows+1]=T('SUMMARY_BINDINGS',count(d.bindings.sets[1]),count(d.bindings.sets[2])) end
    if d.macros then rows[#rows+1]=T('SUMMARY_MACROS',#d.macros) end
    if d.addons then
        rows[#rows+1]=T('SUMMARY_ADDONS',count(d.addons))
        local names = {}; for name in pairs(d.addons) do names[#names+1] = name end; table.sort(names)
        if not brief then for _,name in ipairs(names) do rows[#rows+1]=T('SUMMARY_ADDON_VARS',name,count(d.addons[name].variables)) end end
    end
    if d.cvars then rows[#rows+1]=T('SUMMARY_CVARS',count(d.cvars)) end
    if d.actions then
        rows[#rows+1]=T('SUMMARY_ACTIONS',count(d.actions)-(d.actions.bars and 1 or 0)-(d.actions.pet and 1 or 0))
        if d.actions.pet then rows[#rows+1]=T('SUMMARY_PET',#d.actions.pet) end
        if d.actions.bars then
            local shown = {}
            for index,value in ipairs(d.actions.bars) do if value then shown[#shown+1] = tostring(index+1) end end
            rows[#rows+1]=T('SUMMARY_BARS',shown[1] and table.concat(shown,', ') or L.NONE)
        end
    end
    if d.editmode then rows[#rows+1]=T('SUMMARY_EDITMODE',#d.editmode.layouts) end
    if d.chat then
        local used = 0
        for _,w in ipairs(d.chat.windows) do if w.shown or w.docked then used = used+1 end end
        rows[#rows+1]=T('SUMMARY_CHAT',used)
    end
    if d.addonlist then
        local on, off = 0, 0
        for _,enabled in pairs(d.addonlist) do if enabled then on = on+1 else off = off+1 end end
        rows[#rows+1]=T('SUMMARY_ADDONLIST',on,off)
    end
    if d.talents then
        local spent = {}
        for index,tree in ipairs(d.talents.trees) do spent[index] = tree.name..' '..tree.points end
        rows[#rows+1]=T('SUMMARY_TALENTS',table.concat(spent,' / '))
    end
    if brief and type(p.warnings) == 'table' and #p.warnings > 0 then
        rows[#rows+1]='';rows[#rows+1]=T('SUMMARY_NOTES',#p.warnings)
    elseif type(p.warnings) == 'table' and #p.warnings > 0 then
        rows[#rows+1]='';rows[#rows+1]=L.CAPTURE_NOTES
        for _,warning in ipairs(p.warnings) do if type(warning) == 'string' then rows[#rows+1] = warning end end
    end
    return table.concat(rows,'\n')
end
local function inspectKeys(t)
    local keys={}
    for key in pairs(t) do keys[#keys+1]=key end
    table.sort(keys,function(a,b)
        if type(a)~=type(b) then return type(a)<type(b) end
        if type(a)=='boolean' then return not a and b end
        return a<b
    end)
    return keys
end
local function inspectScalar(value)
    if type(value)~='string' then return tostring(value) end
    return '"'..value:gsub('[%c\\"]',function(char)
        if char=='\n' then return '\\n' end
        if char=='\r' then return '\\r' end
        if char=='\t' then return '\\t' end
        if char=='\\' then return '\\\\' end
        if char=='"' then return '\\"' end
        return string.format('\\%03d',char:byte())
    end)..'"'
end
function NS.Inspect(profile)
    NS.Validate(profile)
    local rows,bytes,truncated={},0,false
    local function add(line)
        if truncated then return false end
        line=tostring(line or '')
        if bytes+#line+1>1024*1024-160 then truncated=true;return false end
        rows[#rows+1]=line;bytes=bytes+#line+1;return true
    end
    local function value(v,indent,label)
        if truncated then return end
        if type(v)~='table' then add(indent..label..inspectScalar(v));return end
        if not add(indent..label..'{') then return end
        for _,key in ipairs(inspectKeys(v)) do
            value(v[key],indent..'  ','['..inspectScalar(key)..'] = ')
            if truncated then break end
        end
        add(indent..'}')
    end
    add(L.INSPECT_PROFILE);add(T('INSPECT_NAME',profile.name))
    add(T('INSPECT_CHARACTER',profile.source.character));add(T('INSPECT_CLASS',profile.source.class))
    add(T('INSPECT_CLIENT',profile.source.build));add(T('INSPECT_SAVED',date('%Y-%m-%d %H:%M',profile.created)))
    local data=profile.data
    if data.bindings then
        add('');add(L.INSPECT_BINDINGS);add(T('INSPECT_ACTIVE',data.bindings.active==1 and L.ACCOUNT or L.CHARACTER))
        for set=1,2 do
            add(T('INSPECT_SET',set==1 and L.ACCOUNT or L.CHARACTER))
            for _,key in ipairs(inspectKeys(data.bindings.sets[set])) do
                add('  '..inspectScalar(key)..' = '..inspectScalar(data.bindings.sets[set][key]))
            end
        end
    end
    if data.macros then
        add('');add(L.INSPECT_MACROS)
        for index,macro in ipairs(data.macros) do
            add(T('INSPECT_MACRO',index,macro.character and L.CHARACTER or L.ACCOUNT,inspectScalar(macro.name)))
            add(T('INSPECT_ICON',inspectScalar(macro.icon)));add(T('INSPECT_BODY',inspectScalar(macro.body)))
        end
    end
    if data.addons then
        add('');add(L.INSPECT_ADDONS)
        for _,addon in ipairs(inspectKeys(data.addons)) do
            add(addon..':')
            for _,name in ipairs(inspectKeys(data.addons[addon].variables)) do
                local entry=data.addons[addon].variables[name]
                local scope=entry.scope=='account' and L.ACCOUNT or L.CHARACTER
                if entry.present then value(entry.value,'  ',T('INSPECT_SCOPE_VALUE',name,scope))
                else add(T('INSPECT_ABSENT',name,scope)) end
            end
        end
    end
    if data.cvars then
        add('');add(L.INSPECT_CVARS)
        for _,key in ipairs(inspectKeys(data.cvars)) do add('  '..key..' = '..inspectScalar(data.cvars[key])) end
    end
    if data.actions then
        add('');add(L.INSPECT_ACTIONS)
        for _,slot in ipairs(inspectKeys(data.actions)) do value(data.actions[slot],'  ',T('INSPECT_SLOT',slot)) end
    end
    if data.editmode then
        add('');add(L.INSPECT_EDITMODE)
        local active=data.editmode.active
        if active then
            add(T('INSPECT_LAYOUT_ACTIVE',active.preset and T('INSPECT_LAYOUT_PRESET',active.preset) or inspectScalar(active.name)))
        end
        for _,item in ipairs(data.editmode.layouts) do
            add(T('INSPECT_LAYOUT',inspectScalar(item.name),item.type=='account' and L.ACCOUNT or L.CHARACTER))
            add('    '..item.layout)
        end
    end
    if data.chat then
        add('');add(L.INSPECT_CHAT)
        for index,w in ipairs(data.chat.windows) do value(w,'  ',T('INSPECT_CHAT_WINDOW',index)) end
    end
    if data.addonlist then
        add('');add(L.INSPECT_ADDONLIST)
        for _,addon in ipairs(inspectKeys(data.addonlist)) do add('  '..addon..': '..(data.addonlist[addon] and L.ON or L.OFF)) end
    end
    if data.talents then
        add('');add(L.INSPECT_TALENTS)
        for _,tree in ipairs(data.talents.trees) do add('  '..tree.name..': '..tree.points) end
        if data.talents.code then add('  '..T('INSPECT_TALENT_CODE',data.talents.code)) end
    end
    if profile.warnings and #profile.warnings>0 then
        add('');add(L.INSPECT_NOTES)
        for _,warning in ipairs(profile.warnings) do add('  '..warning) end
    end
    if truncated then rows[#rows+1]='\n'..L.INSPECT_TRUNCATED end
    return table.concat(rows,'\n')
end
local ORDER = {'macros','bindings','cvars','actions','editmode','chat','addonlist','talents','addons'}
-- Dry run: the same comparisons used after a restore, against the live game.
-- The profile as the player wants it applied: addons unticked in Addon coverage are left out.
local function tickedAddons(profile)
    local addons = profile.data.addons
    if not addons then return profile, {} end
    local kept, dropped = {}, {}
    for addon,entry in pairs(addons) do
        if NS.AddonOff(addon) then dropped[#dropped+1] = addon else kept[addon] = entry end
    end
    if not dropped[1] then return profile, dropped end
    table.sort(dropped)
    local view = {}; for key,value in pairs(profile) do view[key] = value end
    view.data = {}; for key,value in pairs(profile.data) do view.data[key] = value end
    view.data.addons = kept
    return view, dropped
end
function NS.Preview(profile, sections)
    NS.OutOfCombat(); NS.Validate(profile)
    profile = tickedAddons(profile)
    local audit = {count=0,lines={}}
    for _,key in ipairs(ORDER) do
        if sections[key] and profile.data[key] and P[key].verify then
            local ok,err = pcall(P[key].verify,profile.data[key],audit)
            if not ok then NS.AuditIssue(audit,T('VERIFY_ERROR',NS.Labels[key],tostring(err))) end
        end
    end
    return audit
end
-- How far the live setup has moved from a profile of this character. Addon data is left out:
-- addons rewrite their own data all the time, so it would always count as changed.
NS.DriftLarge = 20
function NS.Drift(profile)
    if type(profile) ~= 'table' or type(profile.source) ~= 'table' or profile.source.character ~= NS.CurrentCharacter() then return nil end
    local sections = {}
    for _,key in ipairs(NS.Sections) do sections[key] = key ~= 'addons' end
    local ok, audit = pcall(NS.Preview, profile, sections)
    if not ok then return nil end
    return audit.count, audit.count >= NS.DriftLarge
end
function NS.PreviewText(profile, sections)
    local ok, audit = pcall(NS.Preview, profile, sections)
    if not ok then return T('PREVIEW_UNAVAILABLE',tostring(audit)) end
    if audit.count == 0 then return L.PREVIEW_SAME end
    local rows = {T('PREVIEW_CHANGES',audit.count)}
    for _,line in ipairs(audit.lines) do rows[#rows+1] = line end
    if audit.count > #audit.lines then rows[#rows+1] = T('POSTCHECK_MORE',audit.count-#audit.lines) end
    return table.concat(rows,'\n')
end
local function pushRecovery(snapshot, keep)
    local list = NS.db.recoveries
    table.insert(list, 1, snapshot)
    -- Never evict the snapshot that is being restored.
    while #list > NS.MaxRecoveries do
        local victim = #list
        if list[victim] == keep then victim = victim-1 end
        table.remove(list, victim)
    end
end
function NS.LatestRecovery() return NS.db and NS.db.recoveries[1] end
-- A restore as a list of small steps, like NS.CaptureJob. job.step() returns true when job.report is
-- ready. Nothing is written until the recovery snapshot is complete. Everything the game may block
-- in combat is then written in a single step; only addon data, which is plain Lua, is spread out.
function NS.RestoreJob(profile, sections)
    NS.OutOfCombat(); NS.Validate(profile)
    local original, unticked = profile
    profile, unticked = tickedAddons(profile)
    local selected = {}
    -- Reference-only sections (talents) are never written, backed up or post-checked.
    for _,key in ipairs(NS.Sections) do
        if sections[key] and profile.data[key] and not P[key].reference then selected[key] = true end
    end
    ensure(next(selected), 'ERR_SELECT_SECTION')
    if selected.actions then ensure(GetCursorInfo and not GetCursorInfo(), 'ERR_CURSOR') end
    ensure(not NS.pendingAddons, 'ERR_RELOAD_PENDING')
    local report,preCount,preLines={},0,0
    if sections.talents and profile.data.talents then report[#report+1]=L.TALENTS_REFERENCE end
    local function pre(line) preCount=preCount+1; if preLines<50 then report[#report+1]=line;preLines=preLines+1 end end
    if selected.addons then
        for _,addon in ipairs(unticked) do pre(T('PRECHECK_EXCLUDED',addon)) end
        for _,addon in ipairs(inspectKeys(profile.data.addons)) do
            local entry=profile.data.addons[addon]
            if not NS.Loaded(addon) then pre(T('PRECHECK_ADDON',addon,count(entry.variables)))
            else
                for _,name in ipairs(inspectKeys(entry.variables)) do
                    local saved=entry.variables[name]
                    if NS.SkipCache(addon,name) then pre(T('PRECHECK_CACHE',addon,name))
                    elseif not NS.Registry[addon] or NS.Registry[addon][name]~=saved.scope then pre(T('PRECHECK_VARIABLE',addon,name)) end
                end
            end
        end
    end
    if preCount==0 then report[#report+1]=L.PRECHECK_OK
    elseif preCount>preLines then report[#report+1]=T('PRECHECK_MORE',preCount-preLines) end
    local backupJob = NS.CaptureJob(shortName(T('RECOVERY_NAME',profile.name)), selected, true, function(addon, name)
        local entry = selected.addons and profile.data.addons[addon]
        return entry and entry.variables[name] ~= nil
    end)
    local steps, backup, job = {}, nil, nil
    local processed,attempted,failed={},{},false
    local function fail(key, result)
        failed=true
        report[#report+1] = T('FAILED',NS.Labels[key],tostring(result))
        -- Undo every section already touched, newest first, from the recovery snapshot.
        for i=#attempted,1,-1 do
            local undo=attempted[i]
            local rolled,err=pcall(P[undo].restore,backup.data[undo],{})
            report[#report+1]=rolled and T('ROLLBACK_OK',NS.Labels[undo]) or T('ROLLBACK_FAILED',NS.Labels[undo],tostring(err))
            processed[undo]=nil
        end
        report[#report+1] = L.STOPPED
    end
    for _ = 1,backupJob.total do
        steps[#steps+1] = {label = function() return T('RESTORE_SNAPSHOT',backupJob.label) end, run = backupJob.step}
    end
    steps[#steps+1] = {label = L.RESTORE_APPLY, run = function()
        NS.OutOfCombat()
        backup = backupJob.profile
        backup.recovery = true
        -- Never overwrite addon data unless its current value was safely captured.
        if selected.addons then
            for addon,entry in pairs(profile.data.addons) do
                if NS.Loaded(addon) and NS.Registry[addon] then
                    for name in pairs(entry.variables) do
                        if NS.Registry[addon][name] and not NS.SkipCache(addon,name) then
                            ensure(backup.data.addons[addon] and backup.data.addons[addon].variables[name], T('ERR_BACKUP',name))
                        end
                    end
                end
            end
        end
        pushRecovery(backup, original)
        job.writing = true -- From here on the restore must run to its end, even if the interface unloads.
        report[#report+1]=L.RECOVERY_SAVED
        -- Macro IDs may reorder after edits: restore bars after macros, resolve by identity.
        for _,key in ipairs(ORDER) do
            if selected[key] and key ~= 'addons' and not failed then
                attempted[#attempted+1]=key
                local ok, result = pcall(P[key].restore, profile.data[key], report)
                if ok then processed[key]=true; report[#report+1] = T('PROCESSED',NS.Labels[key])
                else fail(key, result) end
            end
        end
    end}
    if selected.addons then
        local key, notes, began = 'addons', {}, false
        local function begin()
            if began then return end
            began = true; attempted[#attempted+1]=key
            for _,line in ipairs(notes) do report[#report+1] = line end
        end
        local planned, addonSteps, finish = pcall(P.addons.restoreSteps, profile.data.addons, notes)
        if not planned then
            local err = addonSteps
            steps[#steps+1] = {label = NS.Labels[key], run = function() if not failed then begin(); fail(key, err) end end}
        else
            for _,item in ipairs(addonSteps) do
                steps[#steps+1] = {label = item.label, run = function()
                    if failed then return end
                    begin()
                    local ok, err = pcall(item.fn)
                    if not ok then fail(key, err) end
                end}
            end
            steps[#steps+1] = {label = NS.Labels[key], run = function()
                if failed then return end
                begin()
                local ok, result = pcall(finish)
                if not ok then fail(key, result); return end
                processed[key]=true
                NS.pendingAddons = result
                NS.db.staged = {character = NS.CurrentCharacter(), created = time(), addons = result}
                report[#report+1] = L.ADDONS_APPLIED
                report[#report+1] = T('PROCESSED',NS.Labels[key])
            end}
        end
    end
    local audit={count=0,lines={}}
    for _,key in ipairs(ORDER) do
        if selected[key] and P[key].verify then
            steps[#steps+1] = {label = T('RESTORE_VERIFY',NS.Labels[key]), run = function()
                if failed or not processed[key] then return end
                local ok,err=pcall(P[key].verify,profile.data[key],audit)
                if not ok then NS.AuditIssue(audit,T('VERIFY_ERROR',NS.Labels[key],tostring(err))) end
            end}
        end
    end
    steps[#steps+1] = {label = L.RESTORE_REPORT, run = function()
        if failed then report[#report+1]=L.POSTCHECK_SKIPPED
        elseif audit.count==0 then report[#report+1]=L.POSTCHECK_OK
        else
            report[#report+1]=T('POSTCHECK_FAILED',audit.count)
            for _,line in ipairs(audit.lines) do report[#report+1]=line end
            if audit.count>#audit.lines then report[#report+1]=T('POSTCHECK_MORE',audit.count-#audit.lines) end
        end
        NS.db.lastReport = table.concat(report,'\n')
        if NS.ChatRestoreReport then NS.ChatRestoreReport(NS.db.lastReport) end
        job.report = NS.db.lastReport
    end}
    local function label(index) local value = steps[index].label; return type(value) == 'function' and value() or value end
    job = {done = 0, total = #steps, label = label(1)}
    function job.step()
        if job.report then return true end
        steps[job.done+1].run()
        job.done = job.done+1
        if job.done >= job.total then return true end
        job.label = label(job.done+1)
        return false
    end
    return job
end
function NS.Restore(profile, sections)
    local job = NS.RestoreJob(profile, sections)
    while not job.step() do end
    return job.report
end
