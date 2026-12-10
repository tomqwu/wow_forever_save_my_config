local NS = {}
local function load(name) assert(loadfile('addons/ForeverSaveMyConfig/'..name..'.lua'))('ForeverSaveMyConfig', NS) end
local tests = 0
local function test(name, fn)
    local ok, err = pcall(fn)
    if not ok then error(name..': '..tostring(err),0) end
    tests = tests+1; print('PASS '..name)
end
local function throws(fn) assert(not pcall(fn), 'Expected rejection') end
local function equal(a,b) assert(NS.Codec.Pack(a) == NS.Codec.Pack(b), 'Values differ') end
GetLocale=function() return 'enUS' end
load('Locales');load('Registry');local bundledRegistry=NS.Registry;load('Caches');load('Codec')
local C = NS.Codec
local constants = {MAX_ACCOUNT_MACROS = 120, MAX_CHARACTER_MACROS = 30}
Constants = {MacroConsts = constants}
local combat = false
InCombatLockdown = function() return combat end
UnitClass = function() return 'Hunter','HUNTER' end
UnitName = function() return 'Tester' end
GetRealmName = function() return 'Forever' end
GetBuildInfo = function() return '1.60.1','69893' end
time = function() return 1790000000 end
date = os.date
local active, loaded, live, sets
local function copy(v) return C.Copy(v) end
local failBinding
GetCurrentBindingSet = function() return active end
GetNumBindings = function() return 4 end
local commands = {'JUMP','MOVEFORWARD','SPELL Aimed Shot','CLICK TestButton:LeftButton'}
GetBinding = function(i, ...)
    assert(select('#', ...) == 0, 'Forever GetBinding accepts only the binding index.')
    local keys = {}; for key,command in pairs(live) do if command == commands[i] then keys[#keys+1] = key end end
    table.sort(keys)
    return commands[i], 'CATEGORY', unpack(keys)
end
SetBinding = function(key, command)
    if failBinding and command == failBinding then failBinding = nil; return false end
    live[key] = command; return true
end
LoadBindings = function(which) loaded = which; live = copy(sets[which]); return true end
SaveBindings = function(which) active = which; sets[which] = copy(live); return true end
local macros
GetMacroInfo = function(index) local m = macros[index]; if m then return m.name,m.icon,m.body end end
GetNumMacros = function()
    local a,b = 0,0; for index in pairs(macros) do if index <= 120 then a=a+1 else b=b+1 end end; return a,b
end
DeleteMacro = function(index) macros[index] = nil end
CreateMacro = function(name,icon,body,character)
    local start,stop = character and 121 or 1,character and 150 or 120
    for i=start,stop do if not macros[i] then macros[i] = {name=name,icon=icon,body=body}; return i end end
end
-- Like the client, nil arguments keep the macro's current name, icon or body.
local editCalls=0
EditMacro = function(index,name,icon,body) local m=macros[index] or {}; editCalls=editCalls+1
    macros[index] = {name=name or m.name,icon=icon or m.icon,body=body or m.body}; return index end
local cvars = {autoLootDefault='1',Sound_MasterVolume='0.5'}
GetCVar = function(key) return cvars[key] end
SetCVar = function(key,value) cvars[key] = value; return true end
local loadedAddons = {Example = true}
-- Chat windows and action bar toggles, stored the way the client hands them back.
local chat, bars, barWrites, clock
local function chatDefaults()
    chat={}
    for i=1,10 do chat[i]={name='',size=0,r=0,g=0,b=0,a=0,shown=false,locked=false,docked=false,unint=false,messages={},channels={}} end
    chat[1]={name='General',size=14,r=0,g=0,b=0,a=0.25,shown=true,locked=true,docked=1,unint=false,
        messages={'SAY','GUILD','WHISPER'},channels={'General','Trade'}}
    chat[3]={name='Loot',size=12,r=0.1,g=0.2,b=0.3,a=0.5,shown=true,locked=false,docked=false,unint=false,
        point='BOTTOMLEFT',x=0.25,y=0.125,width=430,height=120,messages={'LOOT','MONEY'},channels={}}
    bars={true,false,true,false,false,false,false}; barWrites=0; clock=100
end
chatDefaults()
GetTime=function() return clock end
GetActionBarToggles=function() return unpack(bars,1,7) end
SetActionBarToggles=function(...) bars={...}; barWrites=barWrites+1 end
GetChatWindowInfo=function(i) local w=chat[i]; return w.name,w.size,w.r,w.g,w.b,w.a,w.shown,w.locked,w.docked or nil,w.unint end
GetChatWindowSavedPosition=function(i) local w=chat[i]; if w.point then return w.point,w.x,w.y end end
GetChatWindowSavedDimensions=function(i) local w=chat[i]; if w.width then return w.width,w.height end end
GetChatWindowMessages=function(i) return unpack(chat[i].messages) end
GetChatWindowChannels=function(i) local out={}; for _,name in ipairs(chat[i].channels) do out[#out+1]=name; out[#out+1]=0 end; return unpack(out) end
SetChatWindowName=function(i,v) chat[i].name=v end
SetChatWindowSize=function(i,v) chat[i].size=v end
SetChatWindowColor=function(i,r,g,b) chat[i].r,chat[i].g,chat[i].b=r,g,b end
SetChatWindowAlpha=function(i,v) chat[i].a=v end
SetChatWindowShown=function(i,v) chat[i].shown=v end
SetChatWindowLocked=function(i,v) chat[i].locked=v end
SetChatWindowDocked=function(i,v) chat[i].docked=v or false end
SetChatWindowUninteractable=function(i,v) chat[i].unint=v end
SetChatWindowSavedPosition=function(i,point,x,y) chat[i].point,chat[i].x,chat[i].y=point,x,y end
SetChatWindowSavedDimensions=function(i,w,h) chat[i].width,chat[i].height=w,h end
local function listAdd(list,v) list[#list+1]=v end
local function listRemove(list,v) for i=#list,1,-1 do if list[i]==v then table.remove(list,i) end end end
local unjoined={}
AddChatWindowMessages=function(i,v) listAdd(chat[i].messages,v) end
RemoveChatWindowMessages=function(i,v) listRemove(chat[i].messages,v) end
AddChatWindowChannel=function(i,v) if not unjoined[v] then listAdd(chat[i].channels,v) end end
RemoveChatWindowChannel=function(i,v) listRemove(chat[i].channels,v) end
C_AddOns = {IsAddOnLoaded = function(name) return loadedAddons[name] end,
    GetNumAddOns = function() return 2 end, GetAddOnInfo = function(i) return i==1 and 'Example' or 'UnknownAddon' end}
-- Per-character on/off state, as the addon list keeps it.
addonNames,addonState={'Example','UnknownAddon','ForeverSaveMyConfig','Bad|Name'},{Example=2,UnknownAddon=0,ForeverSaveMyConfig=2,['Bad|Name']=2}
UnitGUID=function() return 'Player-1-0000ABCD' end
local function addonListMock()
    local a=C_AddOns; local old={a.GetNumAddOns,a.GetAddOnInfo}
    a.GetNumAddOns=function() return #addonNames end
    a.GetAddOnInfo=function(i) return type(i)=='number' and addonNames[i] or i end
    a.GetAddOnEnableState=function(name,guid) assert(guid=='Player-1-0000ABCD'); return addonState[name] or 0 end
    a.EnableAddOn=function(name,guid) assert(guid=='Player-1-0000ABCD'); addonState[name]=2 end
    a.DisableAddOn=function(name,guid) assert(guid=='Player-1-0000ABCD'); addonState[name]=0 end
    a.SaveAddOns=function() addonSaves=(addonSaves or 0)+1 end
    return function() a.GetNumAddOns,a.GetAddOnInfo=old[1],old[2]; a.GetAddOnEnableState,a.EnableAddOn,a.DisableAddOn,a.SaveAddOns=nil,nil,nil,nil end
end
_G.addonListMock=addonListMock
local actions,cursor
GetActionInfo = function(slot) local a=actions[slot]; if a then return a.kind,a.id end end
GetCursorInfo = function() if cursor then return cursor.kind, cursor.id end end
ClearCursor = function() cursor=nil end
PickupAction = function(slot) cursor=actions[slot]; actions[slot]=nil end
PickupItem = function(id) if id ~= 999 then cursor={kind='item',id=id} end end
C_Spell = {PickupSpell = function(id) if id ~= 999 then cursor={kind='spell',id=id} end end}
PickupMacro = function(id) cursor={kind='macro',id=id} end
PlaceAction = function(slot) local prev=actions[slot]; actions[slot]=cursor; cursor=prev end
-- Journals, spellbook and pet bar, enough to pick each slot type up the way the client does.
Enum=Enum or {}
Enum.SpellBookSpellBank={Player=0,Pet=1}; Enum.SpellBookItemType={Spell=1,Flyout=4,PetAction=6}
local mountList={{id=77,collected=true},{id=88,collected=false}}
local mountSpells={[77]={7700,true},[88]={8800,false},[99]={9900,true}}
C_MountJournal={GetNumDisplayedMounts=function() return #mountList end,
    GetDisplayedMountInfo=function(i) local m=mountList[i]; return 'Mount',mountSpells[m.id][1],1,false,true,0,false,false,nil,false,m.collected,m.id end,
    GetMountInfoByID=function(id) local m=mountSpells[id]; if m then return 'Mount',m[1],1,false,true,0,false,false,nil,false,m[2],id end end,
    Pickup=function(i) if i==0 then cursor={kind='summonmount',id=268435455} elseif mountList[i] then cursor={kind='summonmount',id=mountList[i].id} end end}
C_PetJournal={PickupPet=function(guid) if guid=='BattlePet-0-1' then cursor={kind='summonpet',id=guid} end end}
C_EquipmentSet={GetEquipmentSetID=function(name) return name=='Tank' and 3 or nil end,
    PickupEquipmentSet=function(id) if id==3 then cursor={kind='equipmentset',id='Tank'} end end}
local petBar,petSpells,petOut
local function petDefaults()
    petBar={[1]={token='PET_ACTION_ATTACK'},[2]={token='PET_ACTION_FOLLOW'},[4]={spell=100},[5]={spell=200}}
    petSpells={[100]=true,[200]=true,[300]=true}; petOut=true
end
petDefaults(); NUM_PET_ACTION_SLOTS=10; PET_ACTION_ATTACK='Attack'; PET_ACTION_FOLLOW='Follow'; PET_ACTION_WAIT='Stay'
PetHasActionBar=function() return petOut end
GetPetActionInfo=function(slot) local a=petBar[slot]; if a then return a.token or 'Spell',nil,a.token~=nil,nil,a.allowed,a.auto,a.spell end end
TogglePetAutocast=function(slot) local a=petBar[slot]; if a and a.allowed and not a.locked then a.auto=not a.auto end end
PickupPetAction=function(slot)
    local held=cursor and cursor.pet; local prev=petBar[slot]
    petBar[slot]=held; cursor=prev and {kind='petaction',pet=prev} or nil
end
PickupPetSpell=function(id) if petSpells[id] then cursor={kind='petaction',pet={spell=id}} end end
C_SpellBook={GetNumSpellBookSkillLines=function() return 1 end,
    GetSpellBookSkillLineInfo=function() return {numSpellBookItems=2,itemIndexOffset=0} end,
    GetSpellBookItemType=function(i) if i==2 then return Enum.SpellBookItemType.Flyout,55 end; return Enum.SpellBookItemType.Spell,1 end,
    HasPetSpells=function() return 2 end,
    GetSpellBookItemInfo=function(i,bank) if bank==Enum.SpellBookSpellBank.Pet and i==2 then return {itemType=Enum.SpellBookItemType.PetAction,name='Stay'} end; return {itemType=Enum.SpellBookItemType.Spell,name='x'} end,
    PickupSpellBookItem=function(i,bank)
        if bank==Enum.SpellBookSpellBank.Pet then if i==2 then cursor={kind='petaction',pet={token='PET_ACTION_WAIT'}} end
        elseif i==2 then cursor={kind='flyout',id=55} end
    end}
load('Providers'); load('Shared'); load('Profiles')
local all = {bindings=true,macros=true,addons=true,cvars=true,actions=true}
local function reset()
    combat=false; active=1; loaded=1; chatDefaults(); unjoined={}; petDefaults()
    loadedAddons={Example=true}
    sets = {{SPACE='JUMP',A='JUMP',B='JUMP',W='MOVEFORWARD',F='SPELL Aimed Shot',G='CLICK TestButton:LeftButton'},{X='JUMP'}}
    live=copy(sets[1]); failBinding=nil
    macros = {[1]={name='Pet',icon=1,body='/petattack'},[121]={name='Local',icon=2,body='/say hi'}}
    actions = {[1]={kind='spell',id=123},[2]={kind='macro',id=121},[3]={kind='item',id=42}}
    cursor=nil
    NS.Registry = {Example = {ExampleDB='account',ExampleChar='character'}, Disabled={DisabledDB='account'}}
    ExampleDB={nested={enabled=true,scale=1.5},[false]='boolean key'}; ExampleChar=false
    NS.pendingAddons=nil; NS.Initialize({})
end
reset()
test('bundled registry includes the active Forever addons',function()
    assert(bundledRegistry.ForeverUtilities.ForeverUtilitiesDB=='account')
    assert(bundledRegistry.Questie.QuestieConfig=='account')
    assert(bundledRegistry.Questie.QuestieConfigCharacter=='character')
    assert(bundledRegistry.Questie.QuestieProfilerEnabled=='account')
end)
test('locale tables translate Chinese and fall back completely to English',function()
    assert(NS.Locale=='enUS' and NS.L.EXPORT=='Export')
    assert(NS.Text('UNKNOWN_LOCALE_KEY')=='UNKNOWN_LOCALE_KEY')
    assert(NS.Locales.zhCN.EXPORT=='导出' and NS.Locales.zhTW.EXPORT=='匯出')
    assert(NS.Locales.zhCN.EXPORT_TITLE=='导出 - %s')
    assert(NS.Text('PAGE',1,2,3)=='1 / 2  |  3 of 20 profiles')
    local function formats(value)
        local found={};for token in value:gmatch('%%[sd]') do found[#found+1]=token end
        return table.concat(found,',')
    end
    for key in pairs(NS.Locales.enUS) do
        assert(NS.Locales.zhCN[key],key..' missing in zhCN')
        assert(NS.Locales.zhTW[key],key..' missing in zhTW')
        assert(formats(NS.Locales.enUS[key])==formats(NS.Locales.zhCN[key]),key..' format differs in zhCN')
        assert(formats(NS.Locales.enUS[key])==formats(NS.Locales.zhTW[key]),key..' format differs in zhTW')
    end
    local cn={};GetLocale=function() return 'zhCN' end
    assert(loadfile('addons/ForeverSaveMyConfig/Locales.lua'))('ForeverSaveMyConfig',cn)
    assert(cn.Locale=='zhCN' and cn.L.INSPECT_TITLE=='查看已保存数据')
    local fallback={};GetLocale=function() return 'deDE' end
    assert(loadfile('addons/ForeverSaveMyConfig/Locales.lua'))('ForeverSaveMyConfig',fallback)
    assert(fallback.Locale=='deDE' and fallback.L.INSPECT_TITLE=='Inspect saved data')
    GetLocale=function() return 'enUS' end
end)
test('codec binary / Unicode / booleans / sparse numeric keys round trip',function()
    local v = {unicode='中文 ☃',body='/say "hi"\n\000\255',yes=true,no=false,[false]='key',[78]=12.345,empty={}}
    local exported,sum=C.Export(v);local imported,verified=C.Import(exported)
    equal(v,imported);equal(v,C.Copy(v));assert(exported==C.Export(copy(v)))
    assert(sum==verified and C.Checksum('Wikipedia')=='11e60398')
end)
test('codec rejects executable text, truncated, tampered and duplicate data',function()
    throws(function() C.Import('return os.execute("bad")') end)
    local s = C.Export({test='abc'}); throws(function() C.Import(s:sub(1,-3)) end)
    throws(function() C.Import(s:gsub('FSMC1:%x+','FSMC1:00000000')) end)
    throws(function() C.Unpack('m2:s1:ats1:af') end)
    throws(function() C.Unpack('s9:a') end)
    throws(function() C.Unpack('zjunk') end)
    throws(function() C.Unpack('n3:nan') end)
    local packed='s1:a';local valid='FSMC1:'..C.Checksum(packed)..':czE6YQ=='
    assert(C.Import(valid)=='a');throws(function() C.Import(valid:gsub('YQ==','YR==')) end)
end)
test('codec bounded cycles, depth, functions, protected values',function()
    local v={};v.self=v; throws(function() C.Pack(v) end)
    local t={};v=t; for _=1,70 do v.child={};v=v.child end; throws(function() C.Pack(t) end)
    throws(function() C.Pack({f=function() end}) end)
    issecretvalue=function(v) return v=='SECRET' end; throws(function() C.Pack('SECRET') end); issecretvalue=nil
end)
test('capture both binding sets retains unsaved active bindings and all keys',function()
    live.Z='JUMP'
    local before=copy(live); local p=NS.Capture('Full',all)
    equal(live,before); equal(sets[1],{SPACE='JUMP',A='JUMP',B='JUMP',W='MOVEFORWARD',F='SPELL Aimed Shot',G='CLICK TestButton:LeftButton'})
    equal(p.data.bindings.sets[1],before); equal(p.data.bindings.sets[2],{X='JUMP'})
    assert(p.data.macros[2].character and p.data.addons.Example.variables.ExampleChar.value == false)
    assert(not p.data.addons.Disabled); assert(#p.warnings>0)
end)
test('save/import collision preserves old profile and import never applies settings',function()
    local p=NS.Save('Profile',all); local saved=copy(p); local before=copy(live)
    local exported,sum=NS.Export(p);local imported,verified=NS.Import(exported)
    assert(imported.name=='Profile (2)' and sum==verified and #imported.warnings>#saved.warnings)
    equal(NS.db.profiles.Profile,saved); equal(live,before)
    throws(function() NS.Save('Profile',all) end)
    equal(NS.db.profiles.Profile,saved)
end)
test('save overwrites a profile only when asked, even at the profile limit',function()
    reset(); for i=1,20 do NS.Save('P'..i,{cvars=true}) end
    local old=NS.db.profiles.P1; cvars.autoLootDefault='0'
    throws(function() NS.Save('P1',{cvars=true}) end); assert(NS.db.profiles.P1==old)
    local new=NS.Save(' P1 ',{cvars=true},true)
    assert(NS.db.profiles.P1==new and new~=old and new.data.cvars.autoLootDefault=='0' and NS.Count(NS.db.profiles)==20)
    combat=true; throws(function() NS.Save('P1',{cvars=true},true) end); combat=false
    assert(NS.db.profiles.P1==new,'a failed capture keeps the old profile')
    cvars.autoLootDefault='1'
end)
test('suggested name is the character and the talent tree with the most points',function()
    assert(NS.TalentSpecName()==nil and NS.SuggestedName()=='Tester')
    local points={[11]=5,[12]=31,[13]=15}
    C_SpecializationInfo={GetActiveSpecGroup=function() return 2 end,
        GetCombatConfigIDForSpecGroup=function(group) return group==2 and 77 or nil end}
    C_Traits={GetConfigInfo=function(id) assert(id==77); return {treeIDs={1485}} end,
        GetGroupDisplayInfoByTreeID=function(tree) assert(tree==1485)
            return {{groupID=11,displayName='Beast Mastery'},{groupID=12,displayName='Marksmanship'},{groupID=13,displayName='Survival'}} end,
        GetGroupCurrencyInfo=function(id,ids) assert(id==77)
            local out={}; for i,g in ipairs(ids) do out[i]={traitNodeGroupID=g,currencyInfos={{spent=points[g]}}} end; return out end}
    assert(NS.SuggestedName()=='Tester - Marksmanship - DPS','a hunter is DPS even when the client names no role')
    -- The client lists each tree with its role and points; the tree is matched by name.
    local trees={{'Holy','HEALER',5},{'Marksmanship','TANK',0},{'Retribution','DAMAGER',40}}
    C_SpecializationInfo.GetSpecializationInfo=function(i) local t=trees[i]; if t then return i,t[1],'',1,t[2],1,t[3] end end
    assert(NS.SuggestedName()=='Tester - Marksmanship - Tank')
    trees[2][1]='Other name'; assert(NS.SuggestedName()=='Tester - Marksmanship - DPS','else the tree with most points')
    trees[3][2]='NONE'; assert(NS.SuggestedName()=='Tester - Marksmanship - DPS','an unknown role falls back to the class')
    local class=UnitClass; UnitClass=function() return 'Paladin','PALADIN' end
    assert(NS.SuggestedName()=='Tester - Marksmanship','a hybrid class is never given a guessed role')
    trees[3][2]='HEALER'; assert(NS.SuggestedName()=='Tester - Marksmanship - Healer')
    UnitClass=class; C_SpecializationInfo.GetSpecializationInfo=nil
    points={[11]=0,[12]=0,[13]=0}; assert(NS.SuggestedName()=='Tester')
    points={[11]=3}; C_Traits.GetGroupDisplayInfoByTreeID=function() return {{groupID=11,displayName='Bad|c\nName'}} end
    assert(NS.SuggestedName()=='Tester - BadcName - DPS')
    C_Traits.GetConfigInfo=function() return nil end; assert(NS.SuggestedName()=='Tester')
    C_SpecializationInfo,C_Traits=nil,nil
end)
test('save keeps supported sections when one client API is unavailable',function()
    reset()
    local getNumBindings = GetNumBindings
    GetNumBindings = nil
    local p = NS.Save('Partial',all)
    assert(NS.db.profiles.Partial == p and not p.data.bindings)
    assert(p.data.macros and p.data.addons and p.data.cvars and p.data.actions)
    assert(table.concat(p.warnings,'\n'):find('Skipped Keybindings',1,true))
    local ok,err=pcall(NS.Capture,'Recovery',{bindings=true},true)
    assert(not ok and tostring(err):find('Cannot capture Keybindings',1,true))
    GetNumBindings = getNumBindings
end)
test('hundreds of unregistered or unloaded addons stay within the profile note limit',function()
    local count,info=C_AddOns.GetNumAddOns,C_AddOns.GetAddOnInfo
    local function label(i) return string.format('UnregisteredAddonWithALongName%03d',i) end
    reset()
    C_AddOns.GetNumAddOns=function() return 450 end
    C_AddOns.GetAddOnInfo=label
    for i=1,450 do NS.Registry[string.format('UnloadedAddon%03d',i)]={['UnloadedDB'..i]='account'} end
    local p=NS.Save('Many addons',{addons=true})
    local notes=table.concat(p.warnings,'\n')
    for i=1,450 do
        assert(notes:find(label(i),1,true) and notes:find(string.format('UnloadedAddon%03d',i),1,true),'missing addon '..i)
    end
    assert(#p.warnings<=199)
    NS.Export(NS.Import(NS.Export(p)))
    NS.Restore(p,{addons=true}); assert(NS.LatestRecovery())
    C_AddOns.GetNumAddOns,C_AddOns.GetAddOnInfo=count,info
end)
test('excess capture notes are bounded, say so, and keep section failures',function()
    reset()
    for i=1,250 do NS.Registry.Example['BadDB'..i]='account';_G['BadDB'..i]=function() end end
    local original=GetActionInfo;GetActionInfo=nil
    local p=NS.Save('Many failures',{addons=true,actions=true});GetActionInfo=original
    assert(#p.warnings==199 and p.warnings[199]==NS.L.NOTES_OMITTED)
    assert(p.warnings[1]:find('Skipped Action bars',1,true),p.warnings[1])
    NS.Export(NS.Import(NS.Export(p)))
    for i=1,250 do _G['BadDB'..i]=nil end
end)
test('importing a profile already at the note limit leaves it usable',function()
    reset();local p=NS.Capture('Full notes',{cvars=true});p.warnings={}
    for i=1,200 do p.warnings[i]='note '..i end
    local imported=NS.Import(NS.Export(p))
    assert(imported.warnings[1]==NS.L.IMPORT_NOTE and imported.warnings[2]=='note 1')
    assert(#imported.warnings==200 and imported.warnings[200]==NS.L.NOTES_OMITTED)
    NS.Export(imported);NS.Inspect(imported);NS.Restore(imported,{cvars=true})
    p.warnings[201]='over';throws(function() NS.Validate(p) end)
end)
test('newest profile from the current character becomes the default',function()
    reset();local originalTime=time
    time=function() return 100 end;NS.Save('Older local',{cvars=true})
    time=function() return 300 end;NS.Save('Newest local',{cvars=true})
    local originalUnitName=UnitName;UnitName=function() return 'SomeoneElse' end
    time=function() return 900 end;NS.Save('Newer other character',{cvars=true})
    UnitName=originalUnitName;time=originalTime
    assert(NS.DefaultProfileName()=='Newest local')
    NS.db.profiles['Newest local']=nil
    assert(NS.DefaultProfileName()=='Older local')
end)
test('inspect exposes readable saved bindings, macros, addon values, CVars and actions',function()
    reset();local p=NS.Capture('Readable',all);local shown=NS.Inspect(p)
    for _,expected in ipairs({'KEYBINDINGS','"SPACE" = "JUMP"','MACROS','"/petattack"',
        'ADDON SETTINGS','ExampleDB [Account]','["scale"] = 1.5','GAME SETTINGS',
        'Sound_MasterVolume = "0.5"','ACTION BARS','Slot 1 = {'}) do
        assert(shown:find(expected,1,true),expected..' missing from inspection')
    end
end)
test('schema refuses malformed actions, unknown CVars and self-targeting globals',function()
    local p=NS.Capture('Test',all)
    p.data.actions[121]={kind='empty'}; throws(function() NS.Validate(p) end); p.data.actions[121]=nil
    p.data.cvars.accountName='bad'; throws(function() NS.Validate(p) end); p.data.cvars.accountName=nil
    p.data.addons.Example.variables.ForeverSaveMyConfigDB={scope='account',present=false}
    throws(function() NS.Validate(p) end)
    p.data.addons.Example.variables.ForeverSaveMyConfigDB=nil;p.source.character='|Tbad'
    throws(function() NS.Validate(p) end)
    p.source.character='Test-Realm'
    -- Client folder names such as !BugGrabber are valid; quotes are not.
    p.data.addons['!BugGrabber']={variables={BugGrabberDB={scope='account',present=false}}}
    NS.Validate(p)
    p.data.addons['Bad"Name']={variables={}}; throws(function() NS.Validate(p) end); p.data.addons['Bad"Name']=nil
    p.data.addons['!BugGrabber']=nil
    p.data.addons['LFG - How It Should Be']={variables={}}; NS.Validate(p); p.data.addons['LFG - How It Should Be']=nil
    for _,bad in ipairs({' Lead','Trail ','Two  spaces'}) do
        p.data.addons[bad]={variables={}}; throws(function() NS.Validate(p) end); p.data.addons[bad]=nil
    end
    p.schema=2; throws(function() NS.Validate(p) end)
end)
test('restore creates independent recovery, replaces bindings, keeps active set',function()
    reset(); local p=NS.Capture('Before',all)
    live.K='JUMP'; SaveBindings(1); sets[2]={Y='MOVEFORWARD'}
    NS.Restore(p,{bindings=true})
    equal(sets,p.data.bindings.sets); assert(active==p.data.bindings.active)
    assert(NS.LatestRecovery().data.bindings.sets[1].K=='JUMP' and NS.db.lastReport:find('Post-load validation passed',1,true))
    live.SPACE=nil; assert(NS.LatestRecovery().data.bindings.sets[1].SPACE=='JUMP')
end)
test('restore reports unloaded addons before and after processing',function()
    reset();local p=NS.Capture('Test',all);loadedAddons.Example=false
    local report=NS.Restore(p,{addons=true})
    assert(report:find('Pre-load: Example is not loaded',1,true))
    assert(report:find('Addon Example is not loaded; its saved variables were not verified.',1,true))
    assert(report:find('Post-load validation found 1 item',1,true))
end)
test('restore reports saved addon variables no longer registered locally',function()
    reset();local p=NS.Capture('Test',all);NS.Registry.Example.ExampleDB=nil
    local report=NS.Restore(p,{addons=true})
    assert(report:find('Pre-load: Example / ExampleDB is no longer registered',1,true))
    assert(report:find('Example / ExampleDB was skipped because it is no longer registered',1,true))
end)
test('post-load validation detects a setting the client did not apply',function()
    reset();local p=NS.Capture('Test',{cvars=true});cvars.autoLootDefault='0'
    local original=SetCVar
    SetCVar=function(key,value) if key=='autoLootDefault' then return true end return original(key,value) end
    local report=NS.Restore(p,{cvars=true});SetCVar=original
    assert(report:find('Game setting autoLootDefault: profile 1, current 0.',1,true))
end)
test('binding API failure rolls back both sets and stops subsequent sections',function()
    reset(); local p=NS.Capture('Test',all); live.K='JUMP'; live.W='JUMP'; SaveBindings(1)
    local old=copy(sets); failBinding='MOVEFORWARD'
    local report=NS.Restore(p,{bindings=true,cvars=true})
    equal(sets,old); assert(report:find('Keybindings (both sets) rolled back',1,true))
end)
test('combat prevents saves and restores before mutation',function()
    reset(); local p=NS.Capture('Test',all); combat=true
    throws(function() NS.Save('No',all) end); throws(function() NS.Restore(p,all) end)
    assert(not NS.LatestRecovery() and next(NS.db.profiles)==nil); combat=false
end)
test('addon restore retains nested references and false/nil, blocks arbitrary globals',function()
    reset(); local p=NS.Capture('Test',all); local nested=ExampleDB.nested
    p.data.addons.Example.variables.Unregistered={scope='account',present=true,value='bad'}
    ExampleDB.nested.scale=99; ExampleDB.extra=true; ExampleChar=true
    local report=NS.Restore(p,{addons=true})
    assert(ExampleDB.nested==nested and nested.scale==1.5 and ExampleDB.extra==nil and ExampleChar==false)
    assert(Unregistered==nil and report:find('Skipped unregistered variable',1,true))
    assert(NS.LatestRecovery().data.addons.Example.variables.ExampleDB.value.nested.scale==99)
    throws(function() NS.Restore(p,{addons=true}) end)
end)
test('unserializable addon variable is reported; unsafe recovery aborts restore',function()
    reset(); local p=NS.Capture('Test',all); ExampleDB.fn=function() end
    local captured=NS.Capture('Partial',{addons=true}); assert(not captured.data.addons.Example.variables.ExampleDB)
    throws(function() NS.Restore(p,{addons=true}) end); assert(not NS.LatestRecovery())
end)
test('macro restore replaces the list: same names are rewritten, the rest deleted, recovery brings them back',function()
    reset(); local p=NS.Capture('Test',all)
    macros[1].body='/old'; macros[2]={name='Unrelated',icon=2,body='/dance'}
    assert(NS.PreviewText(p,{macros=true}):find('Unrelated is not in the profile',1,true),'the preview names what a restore deletes')
    local report=NS.Restore(p,{macros=true})
    assert(macros[1].body=='/petattack' and macros[2]==nil and macros[121].name=='Local')
    assert(report:find('Deleted 1 macro(s) that are not in the profile',1,true),report)
    -- Two macros of one name where the profile has one: one is rewritten, the other deleted.
    macros[3]={name='Pet',icon=1,body='/other'}; macros[1].body='/old'
    NS.Restore(p,{macros=true})
    local pets=0; for _,m in pairs(macros) do if m.name=='Pet' then pets=pets+1; assert(m.body=='/petattack') end end
    assert(pets==1 and NS.Preview(p,{macros=true}).count==0)
    -- The recovery snapshot holds every macro, so undoing a restore brings a deleted one back.
    macros[2]={name='Unrelated',icon=2,body='/dance'}
    NS.Restore(p,{macros=true}); assert(macros[2]==nil)
    NS.Restore(NS.LatestRecovery(),{macros=true})
    local back; for _,m in pairs(macros) do if m.name=='Unrelated' and m.body=='/dance' then back=true end end
    assert(back,'the deleted macro is restored from the snapshot')
end)
test('macro icon changes restore even when the body matches',function()
    reset(); local p=NS.Capture('Test',all); macros[1].icon=999
    NS.Restore(p,{macros=true}); assert(macros[1].icon==1)
end)
test('macro capacity is checked before changes',function()
    reset(); local p=NS.Capture('Test',all)
    -- A full macro list is no obstacle: it is replaced by the profile's.
    for i=1,120 do macros[i]={name='M'..i,icon=1,body='/say old'} end
    NS.Restore(p,{macros=true})
    local account=GetNumMacros(); assert(account==1 and macros[1].name=='Pet' and NS.Preview(p,{macros=true}).count==0)
    -- A profile with more macros than this client allows changes nothing.
    macros[2]={name='Keep',icon=1,body='/say'}; local old=copy(macros)
    constants.MAX_ACCOUNT_MACROS=0; local report=NS.Restore(p,{macros=true}); constants.MAX_ACCOUNT_MACROS=120
    equal(old,macros); assert(report:find('Not enough free macro slots',1,true),report)
end)
test('a slot with an unusable spell, item or macro is noted instead of failing the save',function()
    reset(); actions[5]={kind='spell',id=0}; actions[6]={kind='item'}; actions[7]={kind='spell',id='Fireball'}
    macros[2]={name='NoIcon',body='/dance'}; actions[8]={kind='macro',id=2}
    local p=NS.Save('Odd slots',{actions=true}); local notes=table.concat(p.warnings,'\n')
    assert(p.data.actions[1].id==123 and not p.data.actions[5] and not p.data.actions[6] and not p.data.actions[7] and not p.data.actions[8])
    assert(notes:find('Action slot 5 (spell 0) is not supported',1,true) and notes:find('Action slot 6 (item nil)',1,true)
        and notes:find('Action slot 7 (spell Fireball)',1,true) and notes:find('Action slot 8 holds a macro that could not be identified',1,true))
    NS.Restore(p,{actions=true}); assert(actions[5].id==0,'unsaved slots are left alone')
end)
test('mounts, pets, flyouts, equipment sets and companions on action bars are saved and placed',function()
    reset()
    local pick=C_Spell.PickupSpell
    C_Spell.PickupSpell=function(id) if id==6001 then cursor={kind='companion',id=id} else pick(id) end end
    local placed={[10]={kind='summonmount',id=77},[11]={kind='summonmount',id=268435455},[12]={kind='summonpet',id='BattlePet-0-1'},
        [13]={kind='equipmentset',id='Tank'},[14]={kind='flyout',id=55},[15]={kind='companion',id=6001},
        [16]={kind='summonmount',id=99},[17]={kind='summonmount',id=88},[18]={kind='petaction',id=1},[19]={kind='summonpet',id='a|b'}}
    for slot,action in pairs(placed) do actions[slot]=action end
    local p=NS.Save('Slots',{actions=true}); local d,notes=p.data.actions,table.concat(p.warnings,'\n')
    assert(d[10].kind=='summonmount' and d[10].id==77 and d[11].id==268435455 and d[12].guid=='BattlePet-0-1')
    assert(d[13].name=='Tank' and d[14].kind=='flyout' and d[14].id==55 and d[15].kind=='companion' and d[16].id==99)
    assert(not d[18] and not d[19] and notes:find('Action slot 18 (petaction) is not supported',1,true)
        and notes:find('Action slot 19 (summonpet',1,true) and not notes:find('|',1,true))
    NS.Export(NS.Import(NS.Export(p)))
    assert(NS.PreviewText(p,{actions=true})==NS.L.PREVIEW_SAME)
    for slot=10,17 do actions[slot]=nil end
    local report=NS.Restore(p,{actions=true})
    for slot=10,15 do assert(actions[slot].kind==placed[slot].kind and actions[slot].id==placed[slot].id,slot) end
    assert(actions[16].kind=='spell' and actions[16].id==9900,'a mount the journal list hides is placed through its spell')
    assert(not report:find('Action slot 16',1,true) and actions[17]==nil
        and report:find('Action slot 17: ',1,true) and report:find('Not available on this character; original slot preserved.',1,true))
    local journal=C_PetJournal; C_PetJournal=nil; actions[12]=nil
    assert(NS.Restore(p,{actions=true}):find('This client cannot place summonpet actions.',1,true))
    C_PetJournal=journal; C_Spell.PickupSpell=pick
    for _,bad in ipairs({function(a) a[10]={kind='petaction',id=1} end,function(a) a[12].guid='a|b' end,
        function(a) a[13].name='' end,function(a) a[14].id=0 end,function(a) a[10]={kind='outfit',id=4,name=5} end}) do
        local broken=copy(p); bad(broken.data.actions); throws(function() NS.Validate(broken) end)
    end
    local outfit=copy(p); outfit.data.actions[10]={kind='outfit',id=4,name='Raid look'}; NS.Validate(outfit)
end)
test('pet action bar: saved with a pet out, moved rather than duplicated, cleared and refilled',function()
    reset(); local p=NS.Save('Pet',{actions=true}); local pet=p.data.actions.pet
    assert(#pet==10 and pet[1].token=='PET_ACTION_ATTACK' and pet[3].empty and pet[4].spell==100 and pet[5].spell==200)
    assert(NS.Summary(p):find('Pet bar: 10 slots',1,true) and NS.Summary(p):find('Action bars: 156 slots',1,true))
    assert(NS.PreviewText(p,{actions=true})==NS.L.PREVIEW_SAME)
    petBar={[1]={token='PET_ACTION_ATTACK'},[2]={token='PET_ACTION_FOLLOW'},[4]={spell=200},[5]={spell=100},[7]={spell=300}}
    local preview=NS.PreviewText(p,{actions=true})
    assert(preview:find('Pet bar slot 4 differs',1,true) and preview:find('Pet bar slot 7 differs',1,true))
    local report=NS.Restore(p,{actions=true})
    assert(petBar[4].spell==100 and petBar[5].spell==200 and petBar[7]==nil and report:find('Post-load validation passed',1,true))
    petBar[5]=nil; NS.Restore(p,{actions=true}); assert(petBar[5].spell==200,'a missing spell comes from the pet spellbook')
    petBar[2]=nil; NS.Restore(p,{actions=true}); assert(petBar[2]==nil,'Follow is not in this mocked spellbook, so the slot stays')
    p.data.actions.pet[3]={token='PET_ACTION_WAIT'}; NS.Restore(p,{actions=true}); assert(petBar[3].token=='PET_ACTION_WAIT')
    petBar[2]={token='PET_ACTION_FOLLOW'}; petBar[4]={token='PET_ACTION_WAIT'}
    assert(NS.Restore(p,{actions=true}):find('Pet bar slot 4: this pet cannot provide the saved action, or a command is in the way',1,true))
    assert(petBar[4].token=='PET_ACTION_WAIT','a command is never dropped to make room')
    petOut=false
    assert(NS.Restore(p,{actions=true}):find('no pet with an action bar is out',1,true))
    assert(NS.Capture('NoPet',{actions=true}).data.actions.pet==nil)
    for _,bad in ipairs({function(t) t[1]={token='A',spell=1} end,function(t) t[1]={token='A B'} end,
        function(t) t[1]={} end,function(t) t[13]={empty=true} end,function(t) t[2]={spell=0} end}) do
        local broken=copy(p); bad(broken.data.actions.pet); throws(function() NS.Validate(broken) end)
    end
end)
test('action restore resolves macro identity, clears empty, skips missing spells',function()
    reset(); local p=NS.Capture('Test',all)
    macros[122]=macros[121]; macros[121]=nil
    actions[4]={kind='spell',id=456}; p.data.actions[1]={kind='spell',id=999}
    local report=NS.Restore(p,{actions=true})
    assert(actions[2].id==122 and actions[4]==nil and actions[1].id==123)
    assert(report:find('original slot preserved',1,true))
end)
test('action placement rejection is reported even if the previous slot has the same type',function()
    reset(); local p=NS.Capture('Test',all); p.data.actions[1].id=456
    local original=PlaceAction; PlaceAction=function() end
    local report=NS.Restore(p,{actions=true}); PlaceAction=original
    assert(report:find('Client did not place the requested action',1,true) and actions[1].id==123)
end)
test('restore requires empty cursor and at least one selected section',function()
    reset(); local p=NS.Capture('Test',all); cursor={kind='item',id=4}
    throws(function() NS.Restore(p,{actions=true}) end); assert(cursor.id==4 and not NS.LatestRecovery())
    cursor=nil; throws(function() NS.Restore(p,{}) end)
end)
test('profile limit, names and future database version reject safely',function()
    reset(); for i=1,20 do NS.Save('P'..i,{cvars=true}) end
    throws(function() NS.Save('Overflow',{cvars=true}) end)
    throws(function() NS.CleanName('|Tbad') end)
    throws(function() NS.Initialize({schema=2}) end)
    throws(function() NS.Initialize({profiles='broken'}) end)
end)
test('UI preferences migrate safely and preserve explicit section choices',function()
    local db={ui={sections={bindings=false},positions='broken',minimapAngle=725}}
    NS.Initialize(db)
    assert(db.ui.sections.bindings==false and db.ui.sections.macros==true)
    assert(type(db.ui.positions)=='table' and db.ui.minimapAngle==5)
    db.ui.minimapAngle='broken';NS.Initialize(db);assert(db.ui.minimapAngle==220)
end)
test('addon caches are skipped on save and restore unless the player opts in',function()
    reset(); NS.Registry.Example.ExampleCache='account'; NS.Caches.Example={ExampleCache=true}
    ExampleCache={prices={1,2,3}}
    local p=NS.Capture('NoCache',{addons=true})
    assert(p.data.addons.Example.variables.ExampleDB and not p.data.addons.Example.variables.ExampleCache)
    assert(table.concat(p.warnings,'\n'):find('1 cache variable(s) not saved',1,true))
    NS.db.ui.addonCaches=true
    local withCache=NS.Capture('WithCache',{addons=true})
    assert(withCache.data.addons.Example.variables.ExampleCache.value.prices[3]==3)
    NS.db.ui.addonCaches=false; ExampleCache={prices={9}}
    local report=NS.Restore(withCache,{addons=true})
    assert(ExampleCache.prices[1]==9 and report:find('Pre-load: Example / ExampleCache is an addon cache',1,true))
    assert(report:find('Kept current cache Example / ExampleCache',1,true) and report:find('Post-load validation passed',1,true))
    assert(not NS.LatestRecovery().data.addons.Example.variables.ExampleCache)
    NS.pendingAddons=nil; NS.db.ui.addonCaches=true
    NS.Restore(withCache,{addons=true}); assert(ExampleCache.prices[3]==3)
    assert(table.concat(NS.AddonCoverage(),'\n'):find('Example: 3 declared variables (1 cache variables included)',1,true))
    NS.Caches.Example=nil; ExampleCache=nil
end)
test('addons unticked in Addon coverage are left out of saves, previews and restores',function()
    reset(); local full=NS.Capture('Full',{addons=true,cvars=true})
    NS.db.ui.addonsOff.Example=true
    local p=NS.Capture('Without',{addons=true,cvars=true})
    assert(not p.data.addons.Example and table.concat(p.warnings,'\n'):find('Unticked in Addon coverage, not saved: Example',1,true))
    ExampleDB.nested.scale=9
    assert(NS.PreviewText(full,{addons=true})==NS.L.PREVIEW_SAME,'an unticked addon is not previewed')
    local report=NS.Restore(full,{addons=true})
    assert(ExampleDB.nested.scale==9 and report:find('Pre-load: Example is unticked in Addon coverage',1,true))
    assert(full.data.addons.Example and not NS.LatestRecovery().data.addons.Example)
    NS.pendingAddons=nil; NS.db.ui.addonsOff.Example=nil
    assert(NS.PreviewText(full,{addons=true})~=NS.L.PREVIEW_SAME)
    NS.Restore(full,{addons=true}); assert(ExampleDB.nested.scale==1.5)
    NS.Initialize({ui={addonsOff={Example=true,Other='yes',[5]=true}}})
    assert(NS.db.ui.addonsOff.Example==true and NS.db.ui.addonsOff.Other==nil and NS.db.ui.addonsOff[5]==nil)
end)
test('chat windows: capture, restore, preview, rollback data and validation',function()
    reset(); local p=NS.Capture('Chat',{chat=true})
    local w=p.data.chat.windows
    assert(#w==10 and w[1].name=='General' and w[1].docked==1 and w[1].point==false and w[1].channels[2]=='Trade')
    assert(w[3].point=='BOTTOMLEFT' and w[3].x==0.25 and w[3].width==430 and w[3].messages[2]=='MONEY' and w[2].shown==false)
    assert(NS.Summary(p):find('Chat windows: 2 in use',1,true) and NS.Inspect(p):find('CHAT WINDOWS',1,true))
    assert(NS.PreviewText(p,{chat=true})==NS.L.PREVIEW_SAME)
    chat[1].size=18; chat[1].messages={'SAY','YELL'}; chat[1].channels={'General','LookingForGroup'}
    chat[3].shown=false; chat[3].x=0.5; chat[4].name='Extra'; chat[4].shown=true; chat[4].docked=2
    local preview=NS.PreviewText(p,{chat=true})
    assert(preview:find('Chat window 1 (General) differs',1,true) and preview:find('Chat window 3 (Loot) differs',1,true)
        and preview:find('Chat window 4 (-) differs',1,true) and chat[1].size==18,'preview changes nothing')
    local report=NS.Restore(p,{chat=true})
    assert(report:find('Chat window settings were written',1,true) and report:find('Post-load validation passed',1,true))
    assert(chat[1].size==14 and chat[3].shown and chat[3].x==0.25 and chat[4].name=='' and not chat[4].shown and chat[4].docked==false)
    table.sort(chat[1].messages); table.sort(chat[1].channels)
    equal(chat[1].messages,{'GUILD','SAY','WHISPER'}); equal(chat[1].channels,{'General','Trade'})
    local before=NS.LatestRecovery().data.chat.windows
    assert(before[1].size==18 and before[4].name=='Extra' and before[4].docked==2,'the snapshot holds the previous chat windows')
    -- A channel the character has not joined cannot be added; the report says the window differs.
    chat[1].channels={'General'}; unjoined.Trade=true
    assert(NS.Restore(p,{chat=true}):find('Chat window 1 (General) differs',1,true))
    chat[2].name='Bad|cff'..string.char(10)..'name'; assert(NS.Capture('Clean',{chat=true}).data.chat.windows[2].name=='Badcffname')
    for _,bad in ipairs({function(d) d.windows[1].name='a|b' end,function(d) d.windows[1].point='MIDDLE' end,
        function(d) d.windows[1].messages[1]='SAY;x' end,function(d) d.windows[1].docked=0 end,
        function(d) d.windows[1].x=0/0 end,function(d) d.windows[12]=d.windows[1] end,function(d) d.windows[1].shown=nil end}) do
        local broken=copy(p); bad(broken.data.chat); throws(function() NS.Validate(broken) end)
    end
    local kept=GetChatWindowInfo; GetChatWindowInfo=nil
    assert(table.concat(NS.Capture('NoChat',{chat=true,cvars=true}).warnings,'\n'):find('Skipped Chat windows',1,true))
    GetChatWindowInfo=kept
end)
test('action bar visibility is saved with the bars and restored only when it differs',function()
    reset(); local p=NS.Capture('Bars',{actions=true})
    equal(p.data.actions.bars,{true,false,true,false,false,false,false})
    assert(NS.Summary(p):find('Action bars: 156 slots',1,true) and NS.Summary(p):find('Extra action bars shown: 2, 4',1,true))
    NS.Restore(p,{actions=true}); assert(barWrites==0,'unchanged toggles are not written')
    bars={false,false,false,true,false,false,false}
    assert(NS.PreviewText(p,{actions=true}):find('Action bar 2 is shown or hidden differently',1,true))
    local stale=copy(bars); local set=SetActionBarToggles
    SetActionBarToggles=function(...) set(...); bars=copy(stale) end -- the server has not mirrored the mask back yet
    local report=NS.Restore(p,{actions=true})
    assert(barWrites==1 and report:find('Action bar visibility was written',1,true) and report:find('Post-load validation passed',1,true))
    SetActionBarToggles=set; clock=clock+60
    assert(NS.PreviewText(p,{actions=true}):find('Action bar 5',1,true),'after the grace period the client is asked again')
    equal(NS.LatestRecovery().data.actions.bars,{false,false,false,true,false,false,false})
    local broken=copy(p); broken.data.actions.bars[2]='yes'; throws(function() NS.Validate(broken) end)
    broken=copy(p); broken.data.actions.bars[8]=true; throws(function() NS.Validate(broken) end)
    local kept=GetActionBarToggles; GetActionBarToggles=nil
    assert(NS.Capture('NoBars',{actions=true}).data.actions.bars==nil); GetActionBarToggles=kept
    p.data.actions.bars=nil; NS.Validate(p); NS.Restore(p,{actions=true})
end)
test('recovery keeps five snapshots and never evicts the one being restored',function()
    reset(); local p=NS.Capture('Test',{cvars=true})
    for i=1,6 do cvars.autoLootDefault=tostring(i); NS.Restore(p,{cvars=true}) end
    assert(#NS.db.recoveries==5 and NS.db.recoveries[1].recovery and NS.db.recoveries[1].data.cvars.autoLootDefault=='6')
    local oldest=NS.db.recoveries[5]; NS.Restore(oldest,{cvars=true})
    assert(#NS.db.recoveries==5 and NS.db.recoveries[5]==oldest and cvars.autoLootDefault==oldest.data.cvars.autoLootDefault)
    local db={recovery=NS.Capture('Legacy',{cvars=true})}; NS.Initialize(db)
    assert(db.recovery==nil and db.recoveries[1].name=='Legacy')
end)
test('a failed section rolls back every section already changed',function()
    reset(); local p=NS.Capture('Test',all)
    macros[1].body='/changed'; live.K='JUMP'; SaveBindings(1)
    local oldSets,oldMacro=copy(sets),macros[1].body
    local set=SetCVar; SetCVar=nil
    local report=NS.Restore(p,{macros=true,bindings=true,cvars=true}); SetCVar=set
    assert(report:find('FAILED Game, camera & sound',1,true))
    assert(report:find('Macros (replace all) rolled back',1,true) and report:find('Keybindings (both sets) rolled back',1,true))
    equal(sets,oldSets); assert(macros[1].body==oldMacro and report:find('validation skipped',1,true))
end)
test('direct key bindings are captured and only cleared by profiles that captured them',function()
    reset(); live.Q='MACRO Burst'; SaveBindings(1)
    GetBindingAction=function(key) return live[key] end
    local p=NS.Capture('Direct',{bindings=true})
    assert(p.data.bindings.direct and p.data.bindings.sets[1].Q=='MACRO Burst')
    local legacy=copy(p); legacy.data.bindings.direct=nil; legacy.data.bindings.sets[1].Q=nil
    NS.Restore(legacy,{bindings=true}); assert(sets[1].Q=='MACRO Burst')
    local without=copy(p); without.data.bindings.sets[1].Q=nil
    NS.Restore(without,{bindings=true}); assert(sets[1].Q==nil)
    GetBindingAction=nil
end)
test('binding contexts are captured separately and restored with their context',function()
    reset(); local calls={}
    C_KeyBindings={GetBindingContextForAction=function(command) return command=='MOVEFORWARD' and 3 or 0 end}
    local set=SetBinding
    SetBinding=function(key,command,ctx) if ctx then calls[#calls+1]=key..'@'..ctx end; return set(key,command) end
    local p=NS.Capture('Contexts',{bindings=true})
    assert(p.data.bindings.contexts[1][3].W=='MOVEFORWARD' and p.data.bindings.sets[1].W==nil)
    NS.Validate(p); live.W=nil; SaveBindings(1)
    NS.Restore(p,{bindings=true})
    assert(sets[1].W=='MOVEFORWARD' and table.concat(calls,','):find('W@3',1,true))
    local bad=copy(p); bad.data.bindings.contexts[1][99]={W='X'}; throws(function() NS.Validate(bad) end)
    C_KeyBindings=nil; SetBinding=set
end)
test('dynamic #showtooltip macros keep their live icon and are created with the question mark',function()
    reset(); macros[2]={name='Tip',icon=555,body='#showtooltip\n/cast Aimed Shot'}
    local p=NS.Capture('Dynamic',{macros=true})
    macros[2].icon=777; editCalls=0
    local report=NS.Restore(p,{macros=true})
    assert(macros[2].icon==777 and editCalls==0 and report:find('Post-load validation passed',1,true))
    macros[2]=nil; NS.Restore(p,{macros=true})
    local found; for _,m in pairs(macros) do if m.name=='Tip' then found=m end end
    assert(found and found.icon==134400)
end)
test('preview lists differences without changing anything',function()
    reset(); cvars.autoLootDefault='1'; local p=NS.Capture('Test',all); cvars.autoLootDefault='0'; macros[1].body='/other'
    local before=copy(cvars); local text=NS.PreviewText(p,all)
    assert(text:find('item(s) will change',1,true) and text:find('autoLootDefault: profile 1, current 0',1,true))
    equal(cvars,before); assert(macros[1].body=='/other' and not NS.LatestRecovery())
    cvars.autoLootDefault='1'; macros[1].body='/petattack'
    assert(NS.PreviewText(p,{cvars=true,macros=true}):find('Nothing differs',1,true))
end)
-- Exercise frame construction, callbacks, slash commands and logout without a real renderer.
local objects={}
local methods={}
local noop=function() end
for name in ('SetNormalFontObject SetHighlightFontObject SetPushedTextOffset SetVertexColor SetAlpha SetTextColor SetWordWrap SetFontObject SetAutoFocus SetMultiLine SetTextInsets SetMaxLetters SetJustifyH SetWidth SetHeight SetJustifyV ClearFocus SetFocus HighlightText SetFrameStrata SetClampedToScreen EnableMouse SetMovable RegisterForDrag StopMovingOrSizing StartMoving SetColorTexture SetAllPoints SetScale SetScrollChild SetVerticalScroll SetFrameLevel RegisterEvent UpdateScrollChildRect SetTexCoord AddMaskTexture'):gmatch('%S+') do methods[name]=noop end
local function widget(kind)
    local w=setmetatable({kind=kind,scripts={},shown=true,width=960,height=684,content=''}, {__index=methods})
    objects[#objects+1]=w; return w
end
function methods:SetScript(name,fn) self.scripts[name]=fn end
function methods:SetPoint(point,relative,relativePoint,x,y)
    if type(relative)=='number' then
        local ox,oy=relative,relativePoint
        relative,relativePoint,x,y=UIParent,point,ox,oy
    end
    self.point={point,relative or UIParent,relativePoint or point,x or 0,y or 0}
end
function methods:GetPoint() return unpack(self.point or {'CENTER',UIParent,'CENTER',0,0}) end
function methods:ClearAllPoints() self.point=nil end
function methods:SetStatusBarTexture() end
function methods:SetStatusBarColor() end
function methods:SetMinMaxValues(_,max) self.max=max end
function methods:SetValue(v) self.value=v end
function methods:GetName() return self.name end
function methods:SetTexture(value) self.texture=value end
function methods:SetText(t) self.content=t; if self.scripts.OnTextChanged then self.scripts.OnTextChanged(self) end end
function methods:GetText() return self.content end
function methods:SetSize(w,h) self.width=w;self.height=h end
function methods:GetWidth() return self.width end
function methods:GetHeight() return self.height end
function methods:GetStringHeight() assert(self.kind=='FontString'); return 100 end
function methods:GetNumLines() assert(self.kind=='EditBox'); return 8 end
function methods:GetFont() return 'font',12 end
function methods:GetSpacing() return 0 end
function methods:GetVerticalScroll() return 0 end
function methods:GetFrameLevel() return 1 end
function methods:GetCenter() return self.centerX or 0,self.centerY or 0 end
function methods:GetEffectiveScale() return self.effectiveScale or 1 end
function methods:SetChecked(v) self.checked=v end
function methods:SetEnabled(v) self.enabled=v and true or false end
function methods:GetChecked() return self.checked end
function methods:SetShown(v) self.shown=v end
function methods:IsShown() return self.shown end
function methods:Show() self.shown=true end
function methods:Hide() self.shown=false end
function methods:CreateFontString() return widget('FontString') end
function methods:CreateTexture() return widget('Texture') end
function methods:CreateMaskTexture() return widget('Mask') end
function methods:HookScript(name,fn) self.hooks=self.hooks or {};self.hooks[name]=fn end
CreateFrame=function(kind,name) local w=widget(kind);w.name=name;if name then _G[name]=w end; return w end
UIParent=widget('Root');Minimap=widget('Root');Minimap:SetSize(200,200)
UISpecialFrames={};SlashCmdList={};local chatMessages={}
DEFAULT_CHAT_FRAME={AddMessage=function(_,message) chatMessages[#chatMessages+1]=message end}
local tooltipLines={}
GameTooltip={Hide=noop,SetOwner=noop,Show=noop,
    SetText=function(_,value) tooltipLines={value} end,
    AddLine=function(_,value) tooltipLines[#tooltipLines+1]=value end}
local cursorX,cursorY=0,0
GetCursorPosition=function() return cursorX,cursorY end
ReloadUI=noop
load('UI');load('Core')
-- A save runs a few steps per frame; play the frames until its progress bar goes away.
function playFrames()
    local busy=ForeverConfigWindow and ForeverConfigWindow.busy
    local frames=0
    while busy and busy.driver.scripts.OnUpdate do busy.driver.scripts.OnUpdate(busy.driver,0.01); frames=frames+1 end
    return frames
end
local function click(label)
    for i=#objects,1,-1 do local w=objects[i]; if w.kind=='Button' and w.content==label and w.shown then
        w.scripts.OnClick(w); playFrames()
        return
    end end
    error('Missing button '..label)
end
function panelText()
    local w,parts=ForeverConfigWindow,{}
    parts[1]=w.alert.shown and w.alert.content or ''
    for _,cell in ipairs(w.cells) do if cell.title.shown then parts[#parts+1]=cell.title.content..': '..cell.value.content end end
    return table.concat(parts,'\n')
end
test('GUI smoke: save, select, export, import, coverage, review, cancel, recovery',function()
    reset();NS.db.ui.positions.main={point='INVALID',relativePoint='CENTER',x=0,y=0}
    NS.Save('Default local',{cvars=true})
    ForeverSaveMyConfigDB=NS.db
    for _,w in ipairs(objects) do
        if w.scripts.OnEvent then w.scripts.OnEvent(w,'ADDON_LOADED','ForeverSaveMyConfig');break end
    end
    local mini=ForeverSaveMyConfigMinimap
    assert(mini and mini.shown and mini.width==30 and mini.height==30)
    local mx,my=mini.point[4],mini.point[5]
    assert(math.abs(math.sqrt(mx*mx+my*my)-104)<0.01)
    mini.scripts.OnMouseDown();mini.scripts.OnClick();assert(ForeverConfigWindow.shown)
    assert(ForeverConfigWindow.detailName.content:find('Default local',1,true))
    -- The middle box is a short overview: no addon names, and the notes are one line pointing to Inspect.
    do local shown,p=panelText(),NS.db.profiles['Default local']
        assert(not shown:find('Default local',1,true) and not shown:find('Capture notes',1,true))
        assert(shown:find('KEY BINDINGS',1,true) and shown:find('MACROS',1,true) and shown:find('LEFT OUT',1,true))
        assert(not ForeverConfigWindow.help.shown and not NS.Summary(p,true):find('variables)',1,true))
        local rows=NS.Overview(p); assert(#rows==10 and rows[1].key=='bindings' and rows[8].key=='addonlist' and rows[9].key=='talents' and rows[10].key=='notes')
        local had=p.data.macros; p.data.macros=nil; assert(NS.Overview(p)[2].value==nil); p.data.macros=had
        table.insert(p.warnings,'Skipped something long'); assert(NS.Summary(p,true):find('note(s) on what was left out. Click Inspect',1,true))
        assert(NS.Summary(p):find('Skipped something long',1,true) and NS.Inspect(p):find('Skipped something long',1,true))
        table.remove(p.warnings)
    end
    ForeverConfigWindow:Hide();cursorX,cursorY=0,104
    mini.scripts.OnMouseDown();mini.scripts.OnDragStart(mini)
    assert(math.abs(NS.db.ui.minimapAngle-90)<0.01 and mini.scripts.OnUpdate)
    mini.scripts.OnDragStop(mini);mini.scripts.OnClick();assert(not ForeverConfigWindow.shown)
    mini.scripts.OnMouseDown();mini.scripts.OnClick();assert(ForeverConfigWindow.shown)
    local iconFound=false
    for _,w in ipairs(objects) do if w.texture and w.texture:find('SaveMyConfig',1,true) then iconFound=true end end
    assert(iconFound and NS.db.ui.sections.bindings and NS.db.ui.positions.main==nil)
    local crestFound=false
    for _,w in ipairs(objects) do if w.texture and w.texture:find('Crests\\HUNTER',1,true) then crestFound=true end end
    assert(crestFound,'header and rows show the class crest')
    ForeverConfigWindow:ClearAllPoints();ForeverConfigWindow:SetPoint('TOPLEFT',UIParent,'TOPLEFT',123,-45)
    ForeverConfigWindow.scripts.OnDragStop(ForeverConfigWindow)
    assert(NS.db.ui.positions.main.x==123 and NS.db.ui.positions.main.y==-45)
    assert(ForeverConfigWindow.name:GetText()=='Default local','the name box follows the selected profile')
    assert(NS.db.ui.current[NS.CurrentCharacter()]=='Default local')
    ForeverConfigWindow.name:SetText('Tester')
    click('Save current setup'); assert(NS.Count(NS.db.profiles)==2 and NS.db.profiles.Tester)
    local first=NS.db.profiles.Tester
    click('Save current setup'); assert(ForeverConfigDialog.shown and ForeverConfigDialog.title.content=='Overwrite profile')
    assert(NS.db.profiles.Tester==first,'nothing is replaced before confirming')
    click('Overwrite profile'); assert(not ForeverConfigDialog.shown)
    assert(NS.Count(NS.db.profiles)==2 and NS.db.profiles.Tester~=first)
    click('Export'); assert(ForeverConfigDialog.shown);click('Close')
    click('Addon coverage'); assert(ForeverConfigCoverage.shown)
    local function coverRow(name)
        for _,check in ipairs(ForeverConfigCoverage.rows) do if check.shown and check.item.name==name then return check end end
    end
    local example,unknown=coverRow('Example'),coverRow('UnknownAddon')
    assert(example.checked and example.enabled and example.label.content:find('2 declared variables',1,true))
    assert(not unknown.checked and not unknown.enabled and unknown.label.content:find('not registered',1,true))
    unknown.scripts.OnClick(unknown); assert(not next(NS.db.ui.addonsOff),'an unregistered addon cannot be ticked')
    example.checked=false; example.scripts.OnClick(example)
    assert(NS.db.ui.addonsOff.Example and not coverRow('Example').checked)
    click('Tick all'); assert(not next(NS.db.ui.addonsOff) and coverRow('Example').checked)
    click('Untick all'); assert(NS.db.ui.addonsOff.Example and NS.db.ui.addonsOff.Disabled)
    click('Tick all'); click('Next'); click('Previous'); click('Done'); assert(not ForeverConfigCoverage.shown)
    click('Review & restore'); assert(ForeverConfigDialog.shown)
    assert(ForeverConfigDialog.box:GetText():find('PREVIEW',1,true))
    -- The sections are ticked in the review itself and the preview follows.
    local picks=ForeverConfigDialog.checks
    assert(picks.macros.shown and picks.macros.enabled and picks.macros.checked and not ForeverConfigDialog.selectAll.shown)
    local label='  '..NS.Labels.macros..'\n'
    assert(ForeverConfigDialog.box:GetText():find(label,1,true))
    picks.macros.checked=false; picks.macros.scripts.OnClick(picks.macros)
    assert(NS.db.ui.sections.macros==false and not ForeverConfigDialog.box:GetText():find(label,1,true))
    picks.macros.checked=true; picks.macros.scripts.OnClick(picks.macros)
    assert(NS.db.ui.sections.macros==true and ForeverConfigDialog.box:GetText():find(label,1,true))
    click('Apply selected');assert(NS.LatestRecovery())
    -- The result opens by itself, with the reload one click away.
    assert(ForeverConfigDialog.shown and ForeverConfigDialog.title.content=='Restore result - Tester')
    assert(ForeverConfigDialog.box:GetText()==NS.db.lastReport and ForeverConfigDialog.hint.content:find('Snapshots',1,true))
    local reloads,realReload=0,ReloadUI; ReloadUI=function() reloads=reloads+1 end
    InCombatLockdown=function() return true end; click('Reload UI now')
    assert(reloads==0 and ForeverConfigDialog.shown and ForeverConfigDialog.error.content:find('Leave combat',1,true))
    InCombatLockdown=function() return false end; click('Reload UI now'); assert(reloads==1)
    ReloadUI=realReload
    local chat=table.concat(chatMessages,'\n')
    assert(chat:find('Restore validation report:',1,true) and chat:find('Post-load validation passed',1,true))
    click('Last restore report');click('Close'); click('Snapshots')
    assert(ForeverConfigWindow.detailName:GetText():find('Before restoring',1,true))
    click('Inspect');assert(ForeverConfigDialog.content=='')
    assert(ForeverConfigDialog.shown and ForeverConfigDialog.title.content=='Inspect saved data')
    assert(ForeverConfigDialog.box:GetText():find('KEYBINDINGS',1,true));click('Close')
    SlashCmdList.FOREVERSAVEMYCONFIG()
    ForeverConfigDialog:SetPoint('BOTTOMRIGHT',UIParent,'BOTTOMRIGHT',-20,20)
    ForeverConfigDialog.scripts.OnDragStop(ForeverConfigDialog)
    assert(NS.db.ui.positions.dialog.x==-20)
    for _,w in ipairs(objects) do
        if w.kind=='CheckButton' and w.scripts.OnClick then
            w:SetChecked(false);w.scripts.OnClick(w);break
        end
    end
    assert(NS.db.ui.sections.bindings==false)
    click('None');for _,key in ipairs(NS.Sections) do assert(NS.db.ui.sections[key]==false) end
    click('All');for _,key in ipairs(NS.Sections) do assert(NS.db.ui.sections[key]==true) end
    click('Reset layout');assert(not next(NS.db.ui.positions) and NS.db.ui.minimapAngle==220)
end)
test('unload keeps the profile database global and reapplies staged addon values',function()
    assert(NS.pendingAddons); ExampleDB.nested.scale=42
    ForeverSaveMyConfigDB = nil
    for _,w in ipairs(objects) do if w.scripts.OnEvent then w.scripts.OnEvent(w,'ADDONS_UNLOADING') end end
    assert(ForeverSaveMyConfigDB == NS.db and NS.Count(ForeverSaveMyConfigDB.profiles) > 0)
    assert(ExampleDB.nested.scale==1.5)
end)
test('staged addon data is re-applied when the addon loads after a reload',function()
    reset(); local p=NS.Capture('Test',{addons=true}); ExampleDB.nested.scale=7
    NS.Restore(p,{addons=true}); assert(NS.db.staged and NS.db.staged.addons.Example)
    ExampleDB.nested.scale=8
    local handler; for _,w in ipairs(objects) do if w.scripts.OnEvent then handler=w end end
    handler.scripts.OnEvent(handler,'ADDON_LOADED','Example')
    assert(ExampleDB.nested.scale==1.5 and NS.db.lastReport:find('re-applied to Example',1,true))
    NS.db.staged.addons.Late={variables={}}
    handler.scripts.OnEvent(handler,'PLAYER_LOGIN')
    assert(NS.db.staged==nil and NS.db.lastReport:find('Late loaded before Save My Config',1,true))
end)
test('minimap button can be hidden from the window, slash command, and addon menu',function()
    SlashCmdList.FOREVERSAVEMYCONFIG('minimap')
    assert(NS.db.ui.minimapHidden and not ForeverSaveMyConfigMinimap.shown)
    SlashCmdList.FOREVERSAVEMYCONFIG('minimap')
    assert(not NS.db.ui.minimapHidden and ForeverSaveMyConfigMinimap.shown)
    ForeverConfigWindow:Hide(); ForeverSaveMyConfig_OnCompartmentClick(); assert(ForeverConfigWindow.shown)
    ForeverSaveMyConfig_OnCompartmentClick(); assert(not ForeverConfigWindow.shown)
end)
test('GUI save: Enter saves, the list turns to the saved profile, overwrite names dropped sections',function()
    for name in pairs(NS.db.profiles) do NS.db.profiles[name]=nil end
    for i=1,9 do NS.Save('A'..i,{cvars=true}) end
    ForeverConfigWindow:Hide(); NS.OpenUI(); click('All')
    local box=ForeverConfigWindow.name
    box:SetText('Zed'); box.scripts.OnEnterPressed(box)
    -- Nothing is stored until the steps have run; the cover and its bar are up meanwhile.
    local busy=ForeverConfigWindow.busy
    assert(busy.shown and not NS.db.profiles.Zed and busy.title.content=='Saving Zed' and busy.label.content:find('step 1 of',1,true))
    assert(playFrames()>=2 and not busy.shown and busy.bar.max>=2,'without a clock one step runs per frame')
    assert(NS.db.profiles.Zed and ForeverConfigWindow.detailName:GetText()=='Zed')
    assert(ForeverConfigWindow.page:GetText():find('2 / 2',1,true),'the list shows the page with the saved profile')
    click('None'); click('Save current setup')
    assert(ForeverConfigDialog.shown and ForeverConfigDialog.box:GetText():find('will not contain',1,true))
    assert(ForeverConfigDialog.box:GetText():find(NS.Labels.cvars,1,true))
    click('Close'); click('All'); click('Save current setup')
    assert(not ForeverConfigDialog.box:GetText():find('will not contain',1,true)); click('Close')
    -- A blank box is refilled with the selected profile; the suggested name is for a character with none.
    local chosen=NS.DefaultProfileName()
    box:SetText('  '); ForeverConfigWindow:Hide(); NS.OpenUI(); assert(chosen and box:GetText()==chosen)
    do local kept=NS.db.profiles; NS.db.profiles={}
        ForeverConfigWindow:Hide(); NS.OpenUI(); assert(box:GetText()=='Tester')
        NS.db.profiles=kept; ForeverConfigWindow:Hide(); NS.OpenUI(); assert(box:GetText()==chosen)
    end
    box:SetText('Mine'); ForeverConfigWindow:Hide(); NS.OpenUI(); assert(box:GetText()=='Mine')
end)
test('rename keeps the saved data and never replaces another profile',function()
    for name in pairs(NS.db.profiles) do NS.db.profiles[name]=nil end
    local p=NS.Save('Old',{cvars=true}); local data=p.data; NS.Save('Taken',{cvars=true})
    throws(function() NS.Rename('Old','Taken') end); throws(function() NS.Rename('Old','bad|name') end)
    throws(function() NS.Rename('Missing','New') end); assert(NS.db.profiles.Old==p and p.name=='Old')
    assert(NS.Rename('Old',' Old ')==p and NS.db.profiles.Old==p)
    local renamed=NS.Rename('Old',' New name\n')
    assert(renamed==p and p.name=='New name' and p.data==data and not NS.db.profiles.Old and NS.db.profiles['New name']==p)
    NS.Validate(p); assert(NS.Count(NS.db.profiles)==2)
end)
test('GUI: rename dialog renames the selected profile, quick start opens, snapshots are not renamed',function()
    ForeverConfigWindow:Hide(); NS.OpenUI(); click('Profiles')
    local old=ForeverConfigWindow.detailName:GetText(); assert(old=='Taken' or old=='New name')
    local other=old=='Taken' and 'New name' or 'Taken'
    click('Rename'); assert(ForeverConfigDialog.shown and ForeverConfigDialog.input:GetText()==old)
    assert(ForeverConfigDialog.input.shown and not ForeverConfigDialog.scroll.shown,'rename uses the one-line box')
    ForeverConfigDialog.input:SetText(other); click('Rename profile')
    assert(ForeverConfigDialog.shown and NS.db.profiles[old],'a taken name keeps the dialog open and renames nothing')
    ForeverConfigDialog.input:SetText('Renamed in GUI'); ForeverConfigDialog.input.scripts.OnEnterPressed(ForeverConfigDialog.input)
    assert(not ForeverConfigDialog.shown and NS.db.profiles['Renamed in GUI'] and not NS.db.profiles[old])
    assert(ForeverConfigWindow.detailName:GetText()=='Renamed in GUI')
    assert(ForeverConfigWindow.name:GetText()=='Renamed in GUI','the name box follows the rename')
    click('Save current setup'); assert(ForeverConfigDialog.title.content=='Overwrite profile'); click('Close')
    for _,w in ipairs(objects) do
        if w.kind=='Button' and w.shown and w.key==other then w.scripts.OnClick(w) end
    end
    assert(ForeverConfigWindow.detailName:GetText()==other and ForeverConfigWindow.name:GetText()==other,'clicking a profile fills the name box')
    click('Quick start'); assert(ForeverConfigGuide.shown); click('All details'); assert(not ForeverConfigGuide.shown and ForeverConfigDialog.shown and ForeverConfigDialog.box:GetText():find('SAVE YOUR SETUP',1,true))
    click('Close'); click('Snapshots'); click('Rename')
    assert(not ForeverConfigDialog.shown and ForeverConfigWindow.status:GetText():find('Snapshots cannot be renamed',1,true))
    click('Profiles')
end)
test('GUI guide: three steps, button hints and what a restore does',function()
    reset(); NS.Save('Guide',{cvars=true}); ForeverConfigWindow:Hide(); NS.OpenUI()
    local shown={}
    for _,w in ipairs(objects) do if w.kind=='FontString' then shown[w.content]=true end end
    for i=1,3 do assert(shown[NS.L['GUIDE_'..i..'_TITLE']] and shown[NS.L['GUIDE_'..i]],'step '..i) end
    assert(NS.L.GUIDE_2:find(NS.L.REVIEW,1,true) and NS.L.GUIDE_3:find(NS.L.RELOAD,1,true))
    local hints={}
    for _,w in ipairs(objects) do
        if w.kind=='Button' and w.scripts.OnEnter and w.scripts.OnLeave and w.content~='' then
            tooltipLines={}; w.scripts.OnEnter(w); w.scripts.OnLeave(w)
            assert(tooltipLines[1]==w.content and type(tooltipLines[2])=='string' and #tooltipLines[2]>10,w.content)
            hints[w.content]=tooltipLines[2]
        end
    end
    for _,label in ipairs({'Save current setup','Review & restore','Export','Import','Inspect','Rename','Delete',
        'Reload UI','Addon coverage','Last restore report','Snapshots','Quick start'}) do assert(hints[label],label) end
    assert(hints['Reload UI']:find('does not apply a profile',1,true))
    click('Profiles'); click('Review & restore')
    local review=ForeverConfigDialog.box:GetText()
    assert(review:find('WHAT HAPPENS WHEN YOU CLICK APPLY SELECTED',1,true)==1 and review:find('PREVIEW',1,true))
    click('Close'); click('Quick start'); assert(ForeverConfigGuide.shown); click('Got it'); assert(not ForeverConfigGuide.shown)
    click('Quick start'); click('All details')
    assert(not ForeverConfigDialog.checks.macros.shown and ForeverConfigDialog.selectAll.shown,'only the review shows section checkboxes')
    assert(ForeverConfigDialog.box:GetText():find('WHAT TO EXPECT',1,true)); click('Close')
end)
test('game settings cover the nameplate display options and list each setting once',function()
    local seen={}
    for _,key in ipairs(NS.CVars) do assert(not seen[key:lower()],key..' listed twice'); seen[key:lower()]=true end
    for _,key in ipairs({'nameplateCastBarDisplay','nameplateThreatDisplay','nameplateInfoDisplay','nameplateStackingTypes',
        'nameplateEnemyNpcAuraDisplay','floatingCombatTextCombatDamage_v2','Sound_EnableErrorSpeech','CAAEnabled','gamepadInvertPitch'}) do
        assert(seen[key:lower()],key..' missing')
    end
    assert(not seen.gxmonitor and not seen.graphicsquality and not seen.sound_outputdriverindex,'machine settings stay out')
    reset(); cvars.nameplateCastBarDisplay='5'; cvars.nameplateThreatDisplay='3'
    local p=NS.Capture('Plates',{cvars=true}); assert(p.data.cvars.nameplateCastBarDisplay=='5')
    cvars.nameplateCastBarDisplay='0'; cvars.nameplateThreatDisplay='0'
    NS.Restore(p,{cvars=true}); assert(cvars.nameplateCastBarDisplay=='5' and cvars.nameplateThreatDisplay=='3')
    cvars.nameplateCastBarDisplay=nil; cvars.nameplateThreatDisplay=nil
end)
test('action bars: macro slots that report a spell, bars 6-8 and replaced spells',function()
    reset()
    -- Like Forever's engine: a macro slot reports the spell it casts, not the macro index.
    local macroSpell={[1]=8001,[121]=8002}
    local realInfo=GetActionInfo
    GetActionInfo=function(slot)
        local a=actions[slot]; if not a then return end
        if a.kind=='macro' and macroSpell[a.id] then return 'macro',macroSpell[a.id],'spell' end
        return a.kind,a.id
    end
    C_ActionBar={GetActionText=function(slot) local a=actions[slot]; return a and a.kind=='macro' and macros[a.id].name or nil end}
    GetMacroSpell=function(index) return macroSpell[index] end
    actions[150]={kind='macro',id=1}; actions[180]={kind='spell',id=77}; actions[130]={kind='spell',id=5}
    local p=NS.Capture('Bars',{actions=true})
    assert(p.data.actions[2].macro.name=='Local' and p.data.actions[2].macro.character,'slot 2 is the character macro')
    assert(p.data.actions[150].macro.name=='Pet' and p.data.actions[180].id==77 and p.data.actions[145].kind=='empty')
    assert(p.data.actions[130]==nil and p.data.actions[121]==nil,'override and possess slots are not saved')
    NS.Validate(p); p.data.actions[130]={kind='empty'}; throws(function() NS.Validate(p) end); p.data.actions[130]=nil
    actions[2]=nil; actions[150]={kind='spell',id=9}; actions[180]=nil
    local report=NS.Restore(p,{actions=true})
    assert(actions[2].id==121 and actions[150].id==1 and actions[180].id==77)
    assert(not report:find('Action slot',1,true),report)
    -- Two macros share a name: the one casting the slot's spell is saved.
    macros[5]={name='Pet',icon=3,body='/cast Other'}; macroSpell[5]=8005; actions[150]={kind='macro',id=5}
    assert(NS.Capture('Twins',{actions=true}).data.actions[150].macro.body=='/cast Other')
    -- Both cast the same spell: no clue separates them, so the macro is lifted and put back to see which it is.
    macroSpell[5]=8001; local twins=NS.Capture('Lifted',{actions=true})
    assert(twins.data.actions[150].macro.body=='/cast Other' and actions[150].kind=='macro' and actions[150].id==5 and not GetCursorInfo())
    -- With something already on the cursor the bar is not touched and the slot is left out with a note.
    cursor={kind='item',id=4}; twins=NS.Capture('Unknown',{actions=true}); cursor=nil
    assert(twins.data.actions[150]==nil and table.concat(twins.warnings,'\n'):find('slot 150 holds a macro that could not be identified',1,true))
    macros[5]=nil; macroSpell[5]=nil; actions[150]={kind='macro',id=1}
    -- A talent replaced spell 77 with 78: only the base can be picked up, and the slot reports 78.
    local pickup=C_Spell.PickupSpell
    C_Spell.PickupSpell=function(id) if id==77 then cursor={kind='spell',id=78} elseif id~=78 then pickup(id) end end
    C_Spell.GetBaseSpell=function(id) return id==78 and 77 or id end
    C_Spell.GetOverrideSpell=function(id) return id==77 and 78 or id end
    p.data.actions[180]={kind='spell',id=78}; actions[180]=nil
    report=NS.Restore(p,{actions=true})
    assert(actions[180].id==78 and not report:find('Action slot',1,true),report)
    C_Spell.PickupSpell=pickup; C_Spell.GetBaseSpell=nil; C_Spell.GetOverrideSpell=nil
    GetActionInfo=realInfo; C_ActionBar=nil; GetMacroSpell=nil
end)
test('macros that share or hide their name keep their bar slots; an edited macro is still placed',function()
    reset()
    -- Two macros named with a space, both casting the same spell: only their icons differ.
    macros[5]={name=' ',icon=10,body='/cast A'}; macros[6]={name=' ',icon=11,body='/cast B'}
    actions[5]={kind='macro',id=5}; actions[6]={kind='macro',id=6}; actions[7]={kind='macro',id=1}
    local realInfo=GetActionInfo
    local function casts(index) local m=macros[index]; return m and m.name==' ' and 9000 or nil end
    GetActionInfo=function(slot)
        local a=actions[slot]; if not a then return end
        if a.kind=='macro' and casts(a.id) then return 'macro',9000,'spell' end
        return a.kind,a.id
    end
    -- The bar shows no text for a blank name.
    C_ActionBar={GetActionText=function() return nil end,
        GetActionTexture=function(slot) local a=actions[slot]; return a and a.kind=='macro' and macros[a.id].icon or nil end}
    GetMacroSpell=casts
    local p=NS.Capture('Blank',{macros=true,actions=true})
    assert(p.data.actions[5].macro.body=='/cast A' and p.data.actions[6].macro.body=='/cast B',table.concat(p.warnings,'\n'))
    -- Another character: neither macro exists. Both are created, neither overwrites the other.
    macros[5]=nil; macros[6]=nil; actions[5]=nil; actions[6]=nil
    local report=NS.Restore(p,{macros=true,actions=true})
    local bodies={}
    for index,m in pairs(macros) do if m.name==' ' then bodies[m.body]=index end end
    assert(bodies['/cast A'] and bodies['/cast B'],'both blank-named macros exist')
    assert(actions[5].id==bodies['/cast A'] and actions[6].id==bodies['/cast B'],report)
    -- The macro's text was edited after the save and macros are not part of this restore.
    macros[1].body='/petattack\n/say edited'; actions[7]=nil
    report=NS.Restore(p,{actions=true})
    assert(actions[7] and actions[7].id==1 and report:find('no longer the saved text',1,true),report)
    GetActionInfo=realInfo; C_ActionBar=nil; GetMacroSpell=nil
end)
test('a macro slot is identified by any clue the client gives, and a save that misses one says so',function()
    reset()
    -- One macro with a blank name and its own icon, casting spell 9000; no text on the bar.
    macros[7]={name=' ',icon=77,body='#showtooltip\n/cast [mod] Other; Searing Pain'}; actions[9]={kind='macro',id=7}
    local realInfo=GetActionInfo
    GetActionInfo=function(slot)
        local a=actions[slot]; if not a then return end
        if a.kind=='macro' and a.id==7 then return 'macro',9000,'spell' end
        return a.kind,a.id
    end
    C_ActionBar={GetActionText=function() return nil end}
    local function saved() return NS.Capture('Clue',{actions=true}).data.actions[9] end
    -- Lifting the macro is the last resort; with that unavailable too the slot is left out and counted.
    local realPickup=PickupAction; PickupAction=function() end
    assert(saved()==nil and NS.unknownMacroSlots==1 and actions[9].id==7,'no clue fits: the slot is left out and counted')
    -- An older engine's GetMacroSpell: name, rank, id.
    GetMacroSpell=function(index) if index==7 then return 'Searing Pain','Rank 6',9000 end end
    assert(saved().macro.body:find('Searing Pain',1,true) and NS.unknownMacroSlots==0); GetMacroSpell=nil
    -- Only the icon the slot draws.
    C_ActionBar.GetActionTexture=function(slot) return slot==9 and 77 or nil end
    assert(saved().macro.icon==77); C_ActionBar.GetActionTexture=nil
    -- Only the spell's name in the macro's text.
    C_Spell.GetSpellName=function(id) return id==9000 and 'Searing Pain' or nil end
    assert(saved().macro.name==' '); C_Spell.GetSpellName=nil
    -- The window says so when a slot is missing from the save.
    NS.OpenUI(); local w=ForeverConfigWindow; w.name:SetText('Clue'); click('Save current setup')
    assert(w.status.content:find('1 macro slot(s) on the action bars could not be identified',1,true),w.status.content)
    assert(table.concat(NS.db.profiles.Clue.warnings,'\n'):find('could not be identified (spell 9000)',1,true))
    PickupAction=realPickup
    assert(saved().macro.icon==77 and NS.unknownMacroSlots==0 and actions[9].id==7 and not GetCursorInfo(),'lifted, read and put back')
    -- The slot refuses the macro back: it is placed again by its index.
    local realPlace,refused=PlaceAction,true
    PlaceAction=function(slot) if refused then refused=false; return end; realPlace(slot) end
    assert(saved().macro.icon==77 and actions[9] and actions[9].id==7 and not GetCursorInfo()); PlaceAction=realPlace
    w.name:SetText(''); w:Hide(); GetActionInfo=realInfo; C_ActionBar=nil
end)
test('addon data: AceDB defaults are laid back over restored data',function()
    reset(); local p=NS.Capture('Test',all)
    local calls=0
    local db={sv=ExampleDB,defaults={profile={showIDs={tooltip=false}}}}
    db.RegisterDefaults=function(self,defaults) calls=calls+1; self.sv.showIDs=self.sv.showIDs or {tooltip=defaults.profile.showIDs.tooltip} end
    local other={sv={},RegisterDefaults=function() error('not this one') end}
    LibStub={GetLibrary=function(_,name) return name=='AceDB-3.0' and {db_registry={[db]=true,[other]=true}} or nil end}
    ExampleDB.showIDs={tooltip=true}
    NS.Restore(p,{addons=true})
    assert(calls>=1 and ExampleDB.showIDs and ExampleDB.showIDs.tooltip==false,'the default came back after the saved data removed it')
    LibStub=nil
end)
test('HUD layouts: capture, merge restore, active layout, limits, preview and rollback data',function()
    reset()
    local function L(name,kind,x) return {layoutName=name,layoutType=kind,systems={{x=x}}} end
    local state={layouts={L('Raid',1,10),L('Solo',2,20)},activeLayout=4}   -- 2 presets, so 4 = Solo
    local saves=0
    C_EditMode={
        GetLayouts=function() local out={layouts={},activeLayout=state.activeLayout}
            for i,l in ipairs(state.layouts) do out.layouts[i]=L(l.layoutName,l.layoutType,l.systems[1].x) end; return out end,
        ConvertLayoutInfoToString=function(l) return 'X'..l.systems[1].x end,
        ConvertStringToLayoutInfo=function(text) local x=tonumber(text:match('^ ?X(%d+)$')); return x and {systems={{x=x}}} or nil end,
        SaveLayouts=function(info) saves=saves+1
            assert(info.layouts[1].layoutType==0 and info.layouts[2].layoutType==0,'presets come first')
            local seenCharacter=false; state.layouts={}
            for i=3,#info.layouts do local l=info.layouts[i]
                assert(l.layoutType==1 or l.layoutType==2); if l.layoutType==2 then seenCharacter=true end
                assert(not (seenCharacter and l.layoutType==1),'account layouts precede character layouts')
                state.layouts[#state.layouts+1]=L(l.layoutName,l.layoutType,l.systems[1].x) end
            state.activeLayout=info.activeLayout end,
        SetActiveLayout=function(index) state.activeLayout=index end}
    EditModePresetLayoutManager={GetCopyOfPresetLayouts=function() return {L('Modern',0,1),L('Classic',0,2)} end}
    Constants.EditModeConsts={EditModeMaxLayoutsPerType=2}
    local p=NS.Capture('HUD',{editmode=true}); local d=p.data.editmode
    assert(#d.layouts==2 and d.layouts[1].name=='Raid' and d.layouts[1].type=='account' and d.layouts[1].layout=='X10')
    assert(d.layouts[2].type=='character' and d.active.name=='Solo' and d.active.type=='character')
    assert(NS.Summary(p):find('HUD layouts: 2',1,true) and NS.Inspect(p):find('Active layout: "Solo"',1,true))
    equal(NS.Import(NS.Export(p)).data.editmode,d)
    assert(NS.PreviewText(p,{editmode=true})==NS.L.PREVIEW_SAME)
    -- The player changes Raid, deletes Solo, adds Mine and Extra, and switches to a preset.
    state={layouts={L('Raid',1,99),L('Mine',1,30),L('Extra',2,40)},activeLayout=1}
    local preview=NS.PreviewText(p,{editmode=true})
    assert(preview:find('differs or is missing: Raid',1,true) and preview:find('differs or is missing: Solo',1,true)
        and preview:find('different HUD layout is active',1,true))
    local report=NS.Restore(p,{editmode=true})
    assert(saves==1 and #state.layouts==4 and report:find('Reload before combat',1,true),report)
    assert(state.layouts[1].layoutName=='Raid' and state.layouts[1].systems[1].x==10,'same-named layout replaced')
    assert(state.layouts[2].layoutName=='Mine' and state.layouts[3].layoutName=='Extra' and state.layouts[4].layoutName=='Solo')
    assert(state.activeLayout==6 and report:find('Post-load validation passed',1,true),report)
    local snap=NS.LatestRecovery().data.editmode
    assert(#snap.layouts==3 and snap.layouts[1].layout=='X99' and snap.active.preset==1,'recovery holds the previous layouts')
    -- A full scope skips the extra layout and says so; nothing else is lost.
    p.data.editmode.layouts[3]={name='Third',type='account',layout='X50'}
    report=NS.Restore(p,{editmode=true})
    assert(#state.layouts==4 and report:find('Third was not added',1,true) and report:find('differs or is missing: Third',1,true),report)
    p.data.editmode.layouts[3]=nil
    -- Unreadable layout text fails the section before the profile's layouts are written.
    local before=saves; p.data.editmode.layouts[1].layout='garbage'
    report=NS.Restore(p,{editmode=true}); assert(report:find('could not read saved HUD layout Raid',1,true),report)
    assert(saves==before+1 and report:find('rolled back',1,true) and #state.layouts==4 and state.layouts[1].systems[1].x==10,'only the rollback wrote')
    p.data.editmode.layouts[1].layout='X10'
    -- A preset as the active layout round-trips; normal form differences are not reported.
    p.data.editmode.active={preset=2}; p.data.editmode.layouts[1].layout=' X10'
    report=NS.Restore(p,{editmode=true}); assert(state.activeLayout==2 and report:find('Post-load validation passed',1,true),report)
    for _,bad in ipairs({{layouts={{name='A|b',type='account',layout='X1'}}},{layouts={{name='A',type='guild',layout='X1'}}},
        {layouts={},active={preset=1,name='A'}},{layouts={{name='A',type='account',layout=''}}}}) do
        p.data.editmode=bad; throws(function() NS.Validate(p) end)
    end
    C_EditMode=nil; EditModePresetLayoutManager=nil; Constants.EditModeConsts=nil
    local none=NS.Capture('No HUD',{editmode=true,cvars=true})
    assert(not none.data.editmode and table.concat(none.warnings,'\n'):find('Edit Mode layouts are unavailable',1,true))
end)
test('difference alert: yellow for a few unsaved changes, red for many, none for other characters',function()
    reset(); cvars.autoLootDefault='1'; local p=NS.Save('Drift',{cvars=true})
    p=NS.db.profiles.Drift; assert(NS.Drift(p)==0,'a fresh save has no gap')
    ForeverConfigWindow:Hide(); NS.OpenUI(); click('Profiles')
    local w=ForeverConfigWindow
    assert(w.detailName.content=='Drift' and not panelText():find('not backed up',1,true) and panelText():find('Matches your current setup',1,true)
        and panelText():find('GAME SETTINGS: ',1,true) and panelText():find('MACROS: not in this profile',1,true))
    cvars.autoLootDefault='0'
    local count,large=NS.Drift(p); assert(count==1 and large==false)
    w:Hide(); NS.OpenUI()
    assert(w.detailName.content:find('Alert',1,true) and w.detailName.content:find('Drift',1,true))
    assert(panelText():find('1 setting(s) changed since this save',1,true))
    local limit=NS.DriftLarge; NS.DriftLarge=1
    count,large=NS.Drift(p); assert(count==1 and large==true)
    w:Hide(); NS.OpenUI()
    assert(panelText():find('Another profile may be applied',1,true))
    NS.DriftLarge=limit
    local who=p.source.character; p.source.character='Someone-Else'
    assert(NS.Drift(p)==nil,'profiles of other characters are not compared'); p.source.character=who
    cvars.autoLootDefault='1'; w:Hide(); NS.OpenUI()
    assert(w.detailName.content=='Drift' and NS.Drift(p)==0)
    click('Snapshots'); assert(w.help.shown and not w.alert.shown and not w.cells[1].title.shown); click('Profiles')
end)
test('other accounts: listed after a header check, validated when opened, read-only in the window',function()
    reset(); local mine=NS.Save('Mine',all)
    local other=copy(mine); other.name='Theirs'; other.created=mine.created+5; other.source.character='Alt-Realm'
    local bad=copy(other); bad.name='Broken'; bad.created=other.created+1; bad.data.bogus={}
    -- The file holds this account's own profile, a duplicate, junk and one profile that will not validate.
    NS.SharedRaw={copy(mine),other,bad,{name='junk'},'text',copy(other)}
    NS.LoadShared()
    assert(#NS.shared==2 and NS.SharedRaw==nil and NS.SharedHeader(1).name=='Broken' and NS.SharedHeader(2).name=='Theirs')
    local p,err=NS.SharedProfile(1); assert(p==nil and err and #NS.shared==1,'an invalid profile leaves the list')
    p=NS.SharedProfile(1); assert(p.name=='Theirs' and p~=other and NS.SharedProfile(1)==p,'validated once, as a copy')
    assert(NS.db.profiles.Theirs==nil,'never stored in this account')
    NS.OpenUI(); local w=ForeverConfigWindow
    click('Accounts'); assert(w.detailName.content=='Theirs' and w.page.content:find('1 from other accounts',1,true))
    click('Delete'); assert(w.status.content=='Profiles from other accounts cannot be changed here.' and #NS.shared==1)
    click('Rename'); assert(not ForeverConfigDialog.shown)
    cvars.autoLootDefault='0'; click('Review & restore'); click('Apply selected')
    assert(cvars.autoLootDefault=='1' and NS.db.profiles.Theirs==nil,'a profile from another account restores like any other')
    click('Close'); click('Profiles')
    NS.shared={}; click('Accounts'); assert(w.empty.shown and w.empty.content:find('No profiles from other accounts yet',1,true)); click('Profiles')
    w:Hide()
end)
test('oversized addon data: the largest values are left out with a note instead of failing the save',function()
    reset(); local C=NS.Codec; local limit=C.maxNodes
    local _,base=C.Pack(NS.Capture('Base',all)); local _,addonBase=C.Pack(NS.Capture('Base',{addons=true}))
    NS.Registry.Example.BigA='account'; NS.Registry.Example.BigB='account'
    BigA={}; for i=1,300 do BigA[i]={i} end; BigB={}; for i=1,200 do BigB[i]=i end
    C.maxNodes=base+1400 -- Each value fits alone (about 900 and 400 nodes with keys); both together do not.
    local ok,p=pcall(NS.Save,'Fit',all); C.maxNodes=limit; assert(ok,tostring(p))
    local vars=p.data.addons.Example.variables
    assert(not vars.BigA and vars.BigB and vars.ExampleDB and p.data.bindings,'only the largest value is dropped')
    assert(table.concat(p.warnings,'\n'):find('NOT saved: Example / BigA. All addon data together is too large',1,true))
    -- A recovery snapshot keeps what the restore will overwrite and drops other values first.
    local only=NS.Capture('Only A',{addons=true}); only.data.addons.Example.variables.BigB=nil
    only.data.addons.Example.variables.ExampleDB=nil; only.data.addons.Example.variables.ExampleChar=nil
    BigA[1]={99}; C.maxNodes=addonBase+1400
    local done,err=pcall(NS.Restore,only,{addons=true}); C.maxNodes=limit; assert(done,tostring(err))
    local kept=NS.LatestRecovery().data.addons.Example.variables
    assert(kept.BigA and kept.BigA.value[1][1]==99 and not kept.BigB,'the value being overwritten is the one backed up')
    -- With no addon data to leave out, the limit still refuses the save.
    C.maxNodes=5; local refused=not pcall(NS.Capture,'None',{cvars=true}); C.maxNodes=limit; assert(refused)
    BigA=nil; BigB=nil
end)
test('current profile: remembered per character, follows a rename, falls back when deleted',function()
    reset(); NS.db.profiles={}; NS.db.ui.current={}
    local old=NS.Save('Older',{cvars=true}); old.created=100
    local new=NS.Save('Newer',{cvars=true}); new.created=200
    assert(NS.DefaultProfileName()=='Newer','with nothing remembered the newest profile is chosen')
    NS.SetCurrentProfile('Older'); assert(NS.DefaultProfileName()=='Older')
    NS.SetCurrentProfile('Missing'); assert(NS.DefaultProfileName()=='Older','an unknown name is not remembered')
    NS.Rename('Older','Raid'); assert(NS.DefaultProfileName()=='Raid' and NS.db.ui.current[NS.CurrentCharacter()]=='Raid')
    ForeverConfigWindow:Hide(); NS.LoadDefaultProfile(); NS.OpenUI()
    assert(ForeverConfigWindow.detailName.content:find('Raid',1,true) and ForeverConfigWindow.name:GetText()=='Raid')
    NS.db.profiles.Raid=nil; assert(NS.DefaultProfileName()=='Newer')
    NS.db.ui.current={[1]='x',Someone={},Other='Fine'}; NS.Initialize(NS.db)
    assert(NS.db.ui.current.Other=='Fine' and NS.Count(NS.db.ui.current)==1,'stored names are sanitized')
end)
test('save in steps: progress, frame budget, combat stops it, name limit is rechecked',function()
    reset(); NS.db.profiles={}; InCombatLockdown=function() return combat end
    local job=NS.SaveJob('Steps',all)
    assert(job.total>=6 and job.done==0 and job.label==NS.Labels.bindings and not NS.db.profiles.Steps)
    local seen={}
    while not job.step() do seen[job.label]=true; assert(not NS.db.profiles.Steps) end
    assert(seen.Example and seen['Checking the size'] and job.done==job.total and NS.db.profiles.Steps==job.profile)
    assert(job.step() and NS.Codec.Pack(job.profile),'a finished job stays finished and its profile can be exported')
    equal(job.profile.data,NS.Capture('Steps',all).data)
    -- Entering combat stops the save and stores nothing.
    local stopped=NS.SaveJob('Fight',all); stopped.step(); combat=true
    assert(not pcall(stopped.step),'A'); combat=false; assert(not NS.db.profiles.Fight)
    assert(not pcall(NS.SaveJob,'Steps',all),'B'); assert(NS.SaveJob('Steps',all,true))
    -- With a clock, several steps share one frame until the budget is spent.
    ForeverConfigWindow:Hide(); NS.OpenUI()
    local now=0; debugprofilestop=function() now=now+1; return now end
    ForeverConfigWindow.name:SetText('Timed'); ForeverConfigWindow.name.scripts.OnEnterPressed(ForeverConfigWindow.name)
    local frames=playFrames(); debugprofilestop=nil
    assert(NS.db.profiles.Timed and frames>=1 and frames<NS.SaveJob('Other',all).total,'steps are batched per frame')
    -- A failure while saving is reported and the cover goes away.
    ForeverConfigWindow.name:SetText('Broken'); ForeverConfigWindow.name.scripts.OnEnterPressed(ForeverConfigWindow.name)
    combat=true; playFrames(); combat=false
    assert(not ForeverConfigWindow.busy.shown and not NS.db.profiles.Broken)
end)
test('restore in steps: nothing changes before the snapshot is complete, combat stops it cleanly',function()
    reset(); InCombatLockdown=function() return combat end
    NS.db.recoveries={}; NS.pendingAddons=nil; NS.db.staged=nil
    cvars.autoLootDefault='1'; local p=NS.Capture('Steps',all)
    cvars.autoLootDefault='0'; ExampleDB.nested.scale=7
    local job=NS.RestoreJob(p,all)
    assert(job.total>=8 and job.label:find('Recovery snapshot: ',1,true)==1)
    -- Walk the snapshot steps: the live values stay as they are and no snapshot is listed yet.
    while job.label~='Applying settings' do
        assert(not job.step() and cvars.autoLootDefault=='0' and ExampleDB.nested.scale==7 and not NS.LatestRecovery())
    end
    assert(not job.step() and cvars.autoLootDefault=='1' and NS.LatestRecovery(),'settings are written in one step, after the snapshot')
    assert(ExampleDB.nested.scale==7 and job.label=='Example','addon data follows, one value per step')
    local seen={}
    while not job.step() do seen[job.label]=true end
    assert(ExampleDB.nested.scale==1.5 and seen['Writing the report'] and job.report==NS.db.lastReport and job.step())
    assert(job.report:find('Post-check',1,true) or job.report:find(NS.L.POSTCHECK_OK,1,true))
    assert(NS.LatestRecovery().data.addons.Example.variables.ExampleDB.value.nested.scale==7)
    -- Combat during the snapshot stops the restore with nothing changed.
    NS.pendingAddons=nil; NS.db.staged=nil; cvars.autoLootDefault='0'; local before=#NS.db.recoveries
    local stopped=NS.RestoreJob(p,all); stopped.step(); combat=true
    assert(not pcall(stopped.step)); combat=false
    assert(cvars.autoLootDefault=='0' and #NS.db.recoveries==before and not NS.pendingAddons)
    assert(NS.Restore(p,{cvars=true})==NS.db.lastReport and cvars.autoLootDefault=='1')
end)
test('language: the saved choice replaces the client language, labels follow, bad values fall back',function()
    assert(NS.Language=='auto' and NS.L.EXPORT=='Export' and NS.Labels.macros==NS.Locales.enUS.SECTION_MACROS)
    local labels=NS.Labels
    NS.db.ui.language='zhCN'; NS.Initialize(NS.db)
    assert(NS.Language=='zhCN' and NS.L.EXPORT=='导出' and NS.Text('EXPORT_TITLE','x')=='导出 - x')
    assert(NS.Labels==labels and labels.macros==NS.Locales.zhCN.SECTION_MACROS,'labels are refilled in place')
    assert(NS.L.NO_SUCH_KEY==nil and NS.Text('NO_SUCH_KEY')=='NO_SUCH_KEY')
    NS.db.ui.language='zhTW'; NS.Initialize(NS.db); assert(NS.L.EXPORT=='匯出')
    NS.db.ui.language='deDE'; NS.Initialize(NS.db)
    assert(NS.db.ui.language==nil and NS.Language=='auto' and NS.L.EXPORT=='Export')
    -- The header button steps through the choices and rebuilds the window in the new language.
    ForeverConfigWindow:Hide(); NS.OpenUI()
    local first=ForeverConfigWindow; local b=first.language; assert(b.content=='Language: Auto')
    first.name:SetText('Typed by me')
    b.scripts.OnClick(b)
    local second=ForeverConfigWindow
    assert(second~=first and not first.shown and second.shown and NS.db.ui.language=='enUS' and second.language.content=='Language: English')
    assert(second.name:GetText()=='Typed by me' and second.status.content=='Language set to English.')
    b=second.language; b.scripts.OnClick(b)
    local third=ForeverConfigWindow
    assert(NS.db.ui.language=='zhCN' and NS.L.EXPORT=='导出' and third.language.content:find('简体中文',1,true))
    assert(NS.L.QUICK_START~='Quick start'); click(NS.L.QUICK_START); assert(ForeverConfigGuide.shown); click('知道了'); assert(not ForeverConfigGuide.shown)
    assert(next(NS.db.profiles)==nil or ForeverConfigWindow.cells[1].title.content==NS.Locales.zhCN.OV_T_BINDINGS)
    b=third.language; b.scripts.OnClick(b); assert(NS.db.ui.language=='zhTW' and NS.L.EXPORT=='匯出')
    b=ForeverConfigWindow.language; b.scripts.OnClick(b)
    assert(NS.db.ui.language==nil and NS.L.EXPORT=='Export' and ForeverConfigWindow.language.content=='Language: Auto')
    click('Quick start'); assert(ForeverConfigGuide.shown); click('Got it')
end)
test('addons on/off: saved per character, restored with a rollback, never touches this addon',function()
    reset(); NS.db.recoveries={}; NS.pendingAddons=nil; NS.db.staged=nil
    throws(function() NS.Capture('None',{addonlist=true}) end) -- no addon list API on this mock yet
    local undo=addonListMock(); addonState.Example=2; addonState.UnknownAddon=0
    local p=NS.Capture('List',{addonlist=true,cvars=true})
    equal(p.data.addonlist,{Example=true,UnknownAddon=false})
    assert(NS.Summary(p):find('Addon list: 1 on, 1 off',1,true) and NS.Inspect(p):find('  UnknownAddon: off',1,true))
    NS.Export(NS.Import(NS.Export(p))); NS.db.profiles[p.name]=nil
    addonState.Example=0; addonState.UnknownAddon=2
    assert(NS.PreviewText(p,{addonlist=true}):find('Addon Example should be on',1,true))
    p.data.addonlist.Gone=true
    local report=NS.Restore(p,{addonlist=true})
    assert(addonState.Example==2 and addonState.UnknownAddon==0 and addonState.ForeverSaveMyConfig==2 and addonSaves>=1)
    assert(report:find('1 addon(s) in the profile are not installed',1,true) and report:find('after Reload UI',1,true))
    equal(NS.LatestRecovery().data.addonlist,{Example=false,UnknownAddon=true})
    assert(NS.PreviewText(p,{addonlist=true})==NS.L.PREVIEW_SAME)
    p.data.addonlist.Gone=nil
    for _,bad in ipairs({'ForeverSaveMyConfig','Bad|Name',' x'}) do
        p.data.addonlist[bad]=true; throws(function() NS.Validate(p) end); p.data.addonlist[bad]=nil
    end
    p.data.addonlist.Example='yes'; throws(function() NS.Validate(p) end); p.data.addonlist.Example=true
    undo()
end)
test('talents: saved for reference, compared in the preview, never part of a restore',function()
    reset(); NS.db.recoveries={}; NS.pendingAddons=nil; NS.db.staged=nil
    throws(function() NS.Capture('None',{talents=true}) end)
    local points={[11]=30,[12]=21,[13]=0}
    C_SpecializationInfo={GetActiveSpecGroup=function() return 1 end,GetCombatConfigIDForSpecGroup=function() return 77 end}
    C_Traits={GetConfigInfo=function() return {treeIDs={1485}} end,
        GetGroupDisplayInfoByTreeID=function() return {{groupID=11,displayName='Affliction'},{groupID=12,displayName='Demonology'},{groupID=13,displayName='Destruction'}} end,
        GetGroupCurrencyInfo=function(_,ids) local out={} for i,id in ipairs(ids) do out[i]={traitNodeGroupID=id,currencyInfos={{spent=points[id]}}} end return out end,
        GenerateImportString=function(id) return 'CODE-'..id..'-'..points[11] end}
    local p=NS.Capture('Build',{talents=true,cvars=true})
    equal(p.data.talents,{trees={{name='Affliction',points=30},{name='Demonology',points=21},{name='Destruction',points=0}},code='CODE-77-30'})
    assert(NS.Summary(p):find('Talents (reference): Affliction 30 / Demonology 21 / Destruction 0',1,true))
    assert(NS.Inspect(p):find('Import code: CODE-77-30',1,true) and NS.Overview(p)[9].value=='30 / 21 / 0')
    NS.Export(NS.Import(NS.Export(p))); NS.db.profiles[p.name]=nil
    assert(NS.PreviewText(p,{talents=true})==NS.L.PREVIEW_SAME)
    points[11]=20; points[13]=10
    local preview=NS.PreviewText(p,{talents=true})
    assert(preview:find('Talents Affliction: profile 30 points, current 20',1,true) and preview:find('Destruction',1,true))
    -- Ticking talents alone restores nothing; with another section the report says they are not applied.
    throws(function() NS.Restore(p,{talents=true}) end); assert(not NS.LatestRecovery())
    local report=NS.Restore(p,{talents=true,cvars=true})
    assert(report:find('Talents are not applied',1,true) and report:find(NS.L.POSTCHECK_OK,1,true))
    assert(not NS.LatestRecovery().data.talents and points[11]==20,'talents are neither backed up nor changed')
    p.data.talents.code='bad|code'; throws(function() NS.Validate(p) end); p.data.talents.code=nil
    p.data.talents.trees[1].points=-1; throws(function() NS.Validate(p) end); p.data.talents.trees[1].points=30
    p.data.talents.extra=1; throws(function() NS.Validate(p) end)
    C_SpecializationInfo,C_Traits=nil,nil
end)
test('pet autocast: saved with the pet spell, set back on restore, reported when refused',function()
    reset(); NS.db.recoveries={}; NS.pendingAddons=nil; NS.db.staged=nil
    petBar[4].allowed=true; petBar[4].auto=true; petBar[5].allowed=true; petBar[5].auto=false
    local p=NS.Capture('Pet',{actions=true})
    assert(p.data.actions.pet[4].auto==true and p.data.actions.pet[5].auto==false and p.data.actions.pet[1].auto==nil)
    NS.Export(NS.Import(NS.Export(p))); NS.db.profiles[p.name]=nil
    petBar[4].auto=false; petBar[5].auto=true
    assert(NS.PreviewText(p,{actions=true}):find('Pet bar slot 4 autocast differs',1,true))
    local report=NS.Restore(p,{actions=true})
    assert(petBar[4].auto==true and petBar[5].auto==false and not report:find('autocast could not',1,true))
    assert(NS.PreviewText(p,{actions=true})==NS.L.PREVIEW_SAME)
    petBar[4].auto=false; petBar[4].locked=true; NS.pendingAddons=nil
    assert(NS.Restore(p,{actions=true}):find('Pet bar slot 4: autocast could not be changed',1,true))
    p.data.actions.pet[1].auto=true; throws(function() NS.Validate(p) end); p.data.actions.pet[1].auto=nil
    p.data.actions.pet[4].auto='yes'; throws(function() NS.Validate(p) end)
end)
test('review fixes: one job at a time, hidden window keeps going, unload finishes a writing restore',function()
    reset(); InCombatLockdown=function() return combat end
    NS.db.profiles={}; NS.db.recoveries={}; NS.pendingAddons=nil; NS.db.staged=nil
    assert(rawget(_G,'driftProfile')==nil,'no leaked global')
    ForeverConfigWindow:Hide(); NS.OpenUI(); click('All')
    local w=ForeverConfigWindow; local box=w.name
    -- A second save while one is running is refused; the first still completes, window hidden or not.
    box:SetText('First'); box.scripts.OnEnterPressed(box); assert(NS.activeJob and w.busy.shown)
    local running=NS.activeJob
    box:SetText('Second'); box.scripts.OnEnterPressed(box)
    assert(NS.activeJob==running and w.status.content:find('Still working',1,true))
    w:Hide(); assert(playFrames()>=1 and NS.db.profiles.First and not NS.db.profiles.Second and not NS.activeJob)
    -- Unloading drops a job that has not written anything.
    NS.OpenUI(); box:SetText('Dropped'); box.scripts.OnEnterPressed(box); assert(NS.activeJob)
    NS.FinishActiveJob(); assert(not NS.activeJob and not NS.db.profiles.Dropped)
    assert(playFrames()>=1 and not w.busy.shown and not NS.db.profiles.Dropped,'the dropped job does not resume')
    -- Unloading in the middle of a restore finishes it, so addon data is staged and complete.
    local p=NS.db.profiles.First; cvars.autoLootDefault='0'; ExampleDB.nested.scale=7
    local job=NS.RestoreJob(p,{cvars=true,addons=true}); NS.activeJob=job
    while not job.writing do assert(not job.step()) end
    assert(cvars.autoLootDefault=='1' and ExampleDB.nested.scale==7 and not NS.pendingAddons)
    for _,o in ipairs(objects) do if o.scripts.OnEvent then o.scripts.OnEvent(o,'ADDONS_UNLOADING') end end
    assert(ExampleDB.nested.scale==1.5 and NS.pendingAddons and NS.db.staged and job.report and not NS.activeJob)
    NS.pendingAddons=nil; NS.db.staged=nil
end)
print(tests..' Lua tests passed (mocked client; no live-game validation).')
