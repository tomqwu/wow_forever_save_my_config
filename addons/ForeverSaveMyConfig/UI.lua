local _, NS = ...
local L,T=NS.L,NS.Text
local panel, body, dialog, coverage, guide = nil, nil, nil, nil, nil
-- The cards below the header live in `body`, which sits under the three-step guide strip.
local GUIDE_HEIGHT = 54
local mode, selected, page = 'profiles', nil, 1
local checks, rows, tabs = {}, {}, {}
local ROWS = 8
local media = 'Interface\\AddOns\\ForeverSaveMyConfig\\Textures\\'
local iconPath = media..'SaveMyConfig'
local CLASSES = {DRUID=true,HUNTER=true,MAGE=true,PALADIN=true,PRIEST=true,ROGUE=true,SHAMAN=true,WARLOCK=true,WARRIOR=true}
-- Palette: deep slate panels, antique gold trim (shared with the Forever HUD art), teal status.
local GOLD = {0.91,0.77,0.42}
local GOLD_DIM = {0.55,0.43,0.20}
local MUTED = {0.64,0.67,0.72}
local BG = {0.031,0.040,0.055,0.98}
local CARD = {0.058,0.072,0.095,0.96}
local validPoint = {TOP=true,BOTTOM=true,LEFT=true,RIGHT=true,CENTER=true,
    TOPLEFT=true,TOPRIGHT=true,BOTTOMLEFT=true,BOTTOMRIGHT=true}
local function finite(v) return type(v)=='number' and v==v and v~=math.huge and v~=-math.huge end
local function crest(class) return CLASSES[class] and media..'Crests\\'..class or iconPath end

-- Primitives ------------------------------------------------------------------
local function text(parent, value, x, y, font, color)
    local f = parent:CreateFontString(nil, 'OVERLAY', font or 'GameFontHighlight')
    f:SetPoint('TOPLEFT', x, y); f:SetText(value); f:SetJustifyH('LEFT')
    if color then f:SetTextColor(color[1],color[2],color[3]) end
    return f
end
local function fill(parent, color, layer)
    local t = parent:CreateTexture(nil, layer or 'BACKGROUND'); t:SetAllPoints()
    t:SetColorTexture(color[1],color[2],color[3],color[4] or 1)
    return t
end
local function border(frame, color, alpha)
    local edges = {}
    for i,spec in ipairs({{'TOPLEFT','TOPRIGHT',true},{'BOTTOMLEFT','BOTTOMRIGHT',true},
        {'TOPLEFT','BOTTOMLEFT',false},{'TOPRIGHT','BOTTOMRIGHT',false}}) do
        local t = frame:CreateTexture(nil,'BORDER')
        t:SetColorTexture(color[1],color[2],color[3],alpha or 0.9)
        t:SetPoint(spec[1]); t:SetPoint(spec[2])
        if spec[3] then t:SetHeight(1) else t:SetWidth(1) end
        edges[i] = t
    end
    return edges
end
local function card(parent, x, y, w, h)
    local f = CreateFrame('Frame', nil, parent)
    f:SetPoint('TOPLEFT', x, y); f:SetSize(w, h)
    fill(f, CARD); border(f, GOLD_DIM, 0.55)
    return f
end
local function divider(parent, x, y, w)
    local d = parent:CreateTexture(nil, 'ARTWORK')
    d:SetTexture(media..'Divider'); d:SetPoint('TOPLEFT', x, y); d:SetSize(w, 16)
    d:SetVertexColor(GOLD[1],GOLD[2],GOLD[3]); d:SetAlpha(0.8)
    return d
end
local function heading(parent, value, x, y)
    return text(parent, value, x, y, 'GameFontNormalSmall', GOLD)
end
-- Flat buttons with a gold hairline; `primary` gets a warm fill for the main action.
local function button(parent, value, x, y, width, fn, primary)
    local b = CreateFrame('Button', nil, parent)
    b:SetPoint('TOPLEFT', x, y); b:SetSize(width, 28)
    b:SetNormalFontObject(primary and 'GameFontNormal' or 'GameFontHighlight')
    b:SetHighlightFontObject('GameFontHighlight')
    b:SetPushedTextOffset(1, -1)
    fill(b, primary and {0.36,0.26,0.09,0.95} or {0.09,0.11,0.14,0.95})
    border(b, primary and GOLD or GOLD_DIM, primary and 0.95 or 0.7)
    fill(b, {GOLD[1],GOLD[2],GOLD[3],0.14}, 'HIGHLIGHT')
    b:SetText(value); b:SetScript('OnClick', fn)
    return b
end
-- Hovering a button says what it does, so nobody has to guess from the label.
local function tip(b, body_)
    b:SetScript('OnEnter',function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self,'ANCHOR_TOP')
        GameTooltip:SetText(self:GetText(),GOLD[1],GOLD[2],GOLD[3])
        GameTooltip:AddLine(body_,1,1,1,true)
        GameTooltip:Show()
    end)
    b:SetScript('OnLeave',function() if GameTooltip then GameTooltip:Hide() end end)
    return b
end
local function edit(parent, x,y,w,h,multiline)
    local box = CreateFrame('EditBox',nil,parent)
    box:SetPoint('TOPLEFT',x,y); box:SetSize(w,h); box:SetFontObject('GameFontHighlight')
    box:SetAutoFocus(false); box:SetMultiLine(multiline or false); box:SetTextInsets(10,10,7,7)
    box:SetScript('OnEscapePressed',function(self) self:ClearFocus() end)
    fill(box,{0.02,0.028,0.04,0.96}); border(box,GOLD_DIM,0.45)
    return box
end

-- Layout persistence ------------------------------------------------------------
local function savePosition(frame)
    if not NS.db or not frame.layoutKey then return end
    local point,_,relativePoint,x,y=frame:GetPoint(1)
    if validPoint[point] and validPoint[relativePoint] and finite(x) and finite(y) then
        NS.db.ui.positions[frame.layoutKey]={point=point,relativePoint=relativePoint,x=x,y=y}
    end
end
local function restorePosition(frame)
    local saved=NS.db and NS.db.ui.positions[frame.layoutKey]
    frame:ClearAllPoints()
    if type(saved)=='table' and validPoint[saved.point] and validPoint[saved.relativePoint]
        and finite(saved.x) and finite(saved.y) and math.abs(saved.x)<=10000 and math.abs(saved.y)<=10000 then
        frame:SetPoint(saved.point,UIParent,saved.relativePoint,saved.x,saved.y)
    else
        if NS.db and frame.layoutKey then NS.db.ui.positions[frame.layoutKey]=nil end
        frame:SetPoint('CENTER',UIParent,'CENTER',0,0)
    end
end
local function fitScale(f)
    if UIParent.GetWidth and UIParent.GetHeight then
        local w,h=f:GetWidth(),f:GetHeight()
        f:SetScale(math.min(1,(UIParent:GetWidth()-30)/w,(UIParent:GetHeight()-30)/h))
    end
end
local function window(name, w,h,parent,layoutKey)
    local f = CreateFrame('Frame',name,parent or UIParent)
    f.layoutKey=layoutKey
    f:SetSize(w,h); f:SetFrameStrata('DIALOG'); f:SetClampedToScreen(true)
    f:EnableMouse(true); f:SetMovable(true); f:RegisterForDrag('LeftButton')
    f:SetScript('OnDragStart',function(self) self:StartMoving() end)
    f:SetScript('OnDragStop',function(self) self:StopMovingOrSizing();savePosition(self) end)
    f:SetScript('OnHide',function(self) self:StopMovingOrSizing();savePosition(self) end)
    -- Re-fit every time it opens, so a resolution or UI-scale change never clips it.
    f:SetScript('OnShow',fitScale)
    fill(f,BG); border(f,GOLD,0.85)
    local inner=CreateFrame('Frame',nil,f); inner:SetPoint('TOPLEFT',3,-3); inner:SetPoint('BOTTOMRIGHT',-3,3)
    border(inner,GOLD_DIM,0.35)
    fitScale(f); restorePosition(f)
    if UISpecialFrames then table.insert(UISpecialFrames,name) end
    return f
end
local function scrollBox(parent,x,y,w,h)
    local scroll = CreateFrame('ScrollFrame',nil,parent,'UIPanelScrollFrameTemplate')
    scroll:SetPoint('TOPLEFT',x,y); scroll:SetSize(w,h)
    local box = edit(scroll,0,0,w,h,true); box:SetMaxLetters(NS.Codec.maxBytes*1.5)
    scroll:SetScrollChild(box)
    box:SetScript('OnTextChanged',function(self)
        local _,fontSize = self:GetFont()
        self:SetHeight(math.max(scroll.view or h,self:GetNumLines()*(fontSize+self:GetSpacing())+24))
        scroll:UpdateScrollChildRect()
    end)
    box:SetScript('OnCursorChanged',function(_,_,cy,_,ch)
        local top = scroll:GetVerticalScroll()
        local cursor = -cy
        if cursor < top then scroll:SetVerticalScroll(math.max(0,cursor))
        elseif cursor+ch > top+(scroll.view or h) then scroll:SetVerticalScroll(cursor+ch-(scroll.view or h)) end
    end)
    return box,scroll
end

-- State -------------------------------------------------------------------------
local function entries()
    local list = {}
    if mode == 'snapshots' then
        for index,p in ipairs(NS.db.recoveries) do list[#list+1] = {key=index, profile=p} end
    elseif mode == 'shared' then
        for index in ipairs(NS.shared) do list[#list+1] = {key=index, profile=NS.SharedHeader(index)} end
    else
        local names = {}; for name in pairs(NS.db.profiles) do names[#names+1] = name end; table.sort(names)
        for _,name in ipairs(names) do list[#list+1] = {key=name, profile=NS.db.profiles[name]} end
    end
    return list
end
local function current()
    if selected == nil then return nil end
    if mode == 'snapshots' then return NS.db.recoveries[selected] end
    if mode == 'shared' then
        -- Checked in full the first time it is opened; one that fails leaves the list.
        local p, err = NS.SharedProfile(selected)
        if not p then
            selected = nil
            if err and panel and panel.status then panel.status:SetText(T('SHARED_INVALID',err)) end
        end
        return p
    end
    return NS.db.profiles[selected]
end
local function sections()
    local result = {}; for key,check in pairs(checks) do result[key] = check:GetChecked() and true or false end
    return result
end
local function status(value) panel.status:SetText(value); NS.Say(value) end
local refresh, describe, checkbox
-- Declared here because the dialog below clears it: declared later, that write would be a global.
local driftProfile, driftText, driftAlert
local function showDialog(title, content, actionLabel, action, hint, single, pick)
    if not dialog then
        dialog = window('ForeverConfigDialog',840,566,panel,'dialog')
        dialog:SetFrameLevel(panel:GetFrameLevel()+20)
        dialog.title = text(dialog,'',22,-18,'GameFontNormalLarge',GOLD)
        divider(dialog,18,-42,804)
        dialog.hint = text(dialog,'',22,-62,'GameFontHighlightSmall',MUTED); dialog.hint:SetWidth(796)
        dialog.box,dialog.scroll = scrollBox(dialog,22,-96,770,368)
        dialog.error = text(dialog,'',22,-476,'GameFontHighlightSmall'); dialog.error:SetWidth(796)
        -- A one-line box for prompts such as Rename: the big box takes Enter as a new line,
        -- Review & restore: the sections are ticked here, next to the preview they change.
        dialog.checks = {}
        for i,key in ipairs(NS.Sections) do
            dialog.checks[key] = checkbox(dialog,NS.Labels[key],22+((i-1)%4)*200,-84-math.floor((i-1)/4)*26,function(self)
                local value = self:GetChecked() and true or false
                NS.db.ui.sections[key] = value
                if checks[key] then checks[key]:SetChecked(value) end
                if dialog.pick then dialog.box:SetText(dialog.pick.content()); dialog.box:ClearFocus() end
            end)
        end
        -- which is not a valid name, so a short answer gets its own field and Enter confirms.
        dialog.input = edit(dialog,22,-96,796,30); dialog.input:SetMaxLetters(80)
        local function confirm()
            if not dialog.callback then return end
            local value = dialog.single and dialog.input:GetText() or dialog.box:GetText()
            local ok,result,after = pcall(dialog.callback,value)
            if ok then
                driftProfile = nil; dialog:Hide(); refresh()
                if result then status(result) end
                if after then after() end
            else
                -- A raw Lua error starts with a file and line that mean nothing to a player.
                result = tostring(result):gsub('^%S*%.lua:%d+:%s*','')
                dialog.error:SetText('|cffff8888'..result..'|r');NS.Say(result)
            end
        end
        dialog.action = button(dialog,'',22,-520,190,confirm,true)
        dialog.input:SetScript('OnEnterPressed',confirm)
        dialog.input:SetScript('OnEscapePressed',function() dialog:Hide() end)
        dialog.selectAll = button(dialog,L.SELECT_ALL,222,-520,130,function() dialog.box:SetFocus(); dialog.box:HighlightText() end)
        button(dialog,L.CLOSE,700,-520,118,function() dialog:Hide() end)
    end
    dialog.title:SetText(title); dialog.hint:SetText(hint or L.COPY_HINT)
    dialog.error:SetText(''); dialog.box:SetText(content or ''); dialog.box:ClearFocus(); dialog.scroll:SetVerticalScroll(0)
    dialog.callback = action
    dialog.single = single and true or false
    dialog.scroll:SetShown(not single); dialog.selectAll:SetShown(not single and not pick)
    dialog.pick = pick
    for key,check in pairs(dialog.checks) do
        local has = pick ~= nil and pick.data[key] ~= nil
        check:SetShown(pick ~= nil); check.label:SetShown(pick ~= nil)
        check:SetEnabled(has); check:SetChecked(has and NS.db.ui.sections[key] ~= false)
        check.label:SetAlpha(has and 1 or 0.4)
    end
    dialog.scroll.view = pick and 290 or 368
    dialog.scroll:ClearAllPoints(); dialog.scroll:SetPoint('TOPLEFT',22,pick and -174 or -96); dialog.scroll:SetHeight(dialog.scroll.view)
    dialog.input:SetShown(single and true or false)
    dialog.input:SetText(single and content or ''); dialog.input:ClearFocus()
    dialog.action:SetText(actionLabel or ''); dialog.action:SetShown(action ~= nil)
    dialog:Show()
end
function describe(p)
    local when = date('%Y-%m-%d %H:%M',p.created)
    return T('ROW_SUBTITLE',p.source.character,when)
end
-- The comparison is cached per profile table; anything that may change the live setup clears it.
local ALERT = '|TInterface\\DialogFrame\\UI-Dialog-Icon-AlertNew:16|t'
local function driftOf(p)
    if mode ~= 'profiles' then return nil end
    if driftProfile ~= p then
        local count, large = NS.Drift(p)
        driftProfile = p
        driftAlert = count ~= nil and count > 0
        if not count then driftText = nil
        elseif count == 0 then driftText = '|cff78dbbd'..L.DRIFT_NONE..'|r'
        else driftText = (large and '|cffff6060' or '|cffffd060')..ALERT..' '..T(large and 'DRIFT_LARGE' or 'DRIFT_SMALL',count)..'|r' end
    end
    return driftText, driftAlert
end
refresh = function()
    if not panel then return end
    local p = current()
    local list = entries()
    local pages = math.max(1,math.ceil(#list/ROWS)); page = math.max(1,math.min(page,pages))
    panel.page:SetText(mode=='snapshots' and T('SNAPSHOT_PAGE',page,pages,#list,NS.MaxRecoveries)
        or mode=='shared' and T('SHARED_PAGE',page,pages,#list) or T('PAGE',page,pages,#list))
    for i,row in ipairs(rows) do
        local item = list[(page-1)*ROWS+i]
        row.key = item and item.key; row:SetShown(item ~= nil)
        if item then
            local p = item.profile
            row.name:SetText(p.name); row.sub:SetText(describe(p))
            row.crest:SetTexture(crest(p.source.class))
            local active = selected == item.key
            row.accent:SetShown(active); row.selectedBg:SetShown(active)
            row.name:SetTextColor(active and GOLD[1] or 1, active and GOLD[2] or 1, active and GOLD[3] or 1)
        end
    end
    for key,tab in pairs(tabs) do tab.underline:SetShown(key==mode) end
    panel.empty:SetShown(#list==0)
    panel.empty:SetText(mode=='snapshots' and L.EMPTY_SNAPSHOTS or mode=='shared' and L.EMPTY_SHARED or L.EMPTY_PROFILES)
    local overview = p and NS.Overview(p)
    panel.help:SetShown(not p); panel.alert:SetShown(p ~= nil)
    for i,cell in ipairs(panel.cells) do
        local row = overview and overview[i]
        cell.title:SetShown(row ~= nil); cell.value:SetShown(row ~= nil)
        if row then
            local shade = row.value and 1 or 0.5
            cell.title:SetText(row.title); cell.value:SetText(row.value or L.OV_ABSENT); cell.value:SetTextColor(shade,shade,shade)
        end
    end
    if p then
        panel.detailCrest:SetTexture(crest(p.source.class))
        local drift, alert = driftOf(p)
        panel.detailName:SetText(alert and ALERT..' '..p.name or p.name)
        panel.alert:SetText(drift or '')
        panel.detailMeta:SetText(T('DETAIL_META',p.source.character,p.source.class,date('%Y-%m-%d %H:%M',p.created),p.source.build))
    else
        panel.detailCrest:SetTexture(iconPath)
        panel.detailName:SetText(mode=='snapshots' and L.RECOVERY or mode=='shared' and L.SHARED_TITLE or L.TITLE)
        panel.detailMeta:SetText(L.SELECT_PROFILE)
        panel.help:SetText(mode=='snapshots' and L.SNAPSHOT_HELP or mode=='shared' and L.SHARED_HELP or L.EMPTY_DETAILS)
    end
    panel.caches:SetChecked(NS.IncludeCaches())
    if panel.minimapCheck then panel.minimapCheck:SetChecked(not NS.db.ui.minimapHidden) end
end
-- Select a profile and turn to the page that lists it.
local function selectProfile(name)
    mode, selected, page = 'profiles', name, 1
    if not name then return end
    NS.SetCurrentProfile(name)
    local names = {}; for key in pairs(NS.db.profiles) do names[#names+1] = key end; table.sort(names)
    for index,key in ipairs(names) do if key == name then page = math.ceil(index/ROWS); break end end
end
local function setMode(value)
    mode, selected, page = value, nil, 1
    if value == 'snapshots' and NS.db.recoveries[1] then selected = 1 end
    if value == 'shared' and NS.shared[1] then selected = 1 end
    if value == 'profiles' then NS.LoadDefaultProfile() end
    refresh()
end
function NS.LoadDefaultProfile()
    selectProfile(NS.DefaultProfileName())
    return selected
end
function NS.IsUIShown() return panel ~= nil and panel:IsShown() end
function NS.HideUI() if panel then panel:Hide() end end

-- Main window -------------------------------------------------------------------
-- Addon checklist: tick the addons whose settings are saved and restored.
local COVER_ROWS, COVER_COLS = 13, 2
function NS.ShowCoverage()
    if not coverage then
        coverage = window('ForeverConfigCoverage',840,566,panel,'coverage')
        coverage:SetFrameLevel(panel:GetFrameLevel()+20)
        text(coverage,L.ADDON_COVERAGE,22,-18,'GameFontNormalLarge',GOLD)
        divider(coverage,18,-42,804)
        text(coverage,L.COVERAGE_HINT,22,-58,'GameFontHighlightSmall',MUTED):SetWidth(796)
        coverage.rows, coverage.page = {}, 1
        local function render()
            local list = NS.AddonCoverageList()
            local per = COVER_ROWS*COVER_COLS
            local pages = math.max(1,math.ceil(#list/per)); coverage.page = math.max(1,math.min(coverage.page,pages))
            local ticked,registered = 0,0
            for _,item in ipairs(list) do
                if item.registered then registered = registered+1; if not NS.AddonOff(item.name) then ticked = ticked+1 end end
            end
            coverage.count:SetText(T('COVER_PAGE',coverage.page,pages,ticked,registered,#list-registered))
            for i,check in ipairs(coverage.rows) do
                local item = list[(coverage.page-1)*per+i]
                check.item = item; check:SetShown(item ~= nil); check.label:SetShown(item ~= nil)
                if item then
                    local note
                    if not item.registered then note = L.COVERAGE_UNREGISTERED
                    elseif not item.loaded then note = L.COVERAGE_UNLOADED
                    else
                        note = T('COVERAGE_DECLARED',item.variables)
                        if item.caches > 0 then note = note..T(NS.IncludeCaches() and 'COVERAGE_CACHES_IN' or 'COVERAGE_CACHES_OUT',item.caches) end
                    end
                    check.label:SetText(item.name..'  |cff8f96a3'..note..'|r')
                    check:SetChecked(item.registered and not NS.AddonOff(item.name))
                    check:SetEnabled(item.registered); check:SetAlpha(item.registered and 1 or 0.35)
                    check.label:SetAlpha(item.registered and 1 or 0.6)
                end
            end
        end
        coverage.render = render
        for i=1,COVER_ROWS*COVER_COLS do
            local col,row = math.floor((i-1)/COVER_ROWS),(i-1)%COVER_ROWS
            local check = checkbox(coverage,'',22+col*400,-112-row*30,function(self)
                if not self.item or not self.item.registered then return end
                NS.db.ui.addonsOff[self.item.name] = (not self:GetChecked()) and true or nil
                render()
            end)
            check.label:SetWidth(360); check.label:SetWordWrap(false)
            coverage.rows[i] = check
        end
        local function setAll(value)
            for _,item in ipairs(NS.AddonCoverageList()) do
                if item.registered then NS.db.ui.addonsOff[item.name] = (not value) and true or nil end
            end
            render()
        end
        button(coverage,L.COVER_ALL,22,-520,110,function() setAll(true) end)
        button(coverage,L.COVER_NONE,138,-520,110,function() setAll(false) end)
        button(coverage,L.PREVIOUS,268,-520,96,function() coverage.page = coverage.page-1; render() end)
        button(coverage,L.NEXT,370,-520,96,function() coverage.page = coverage.page+1; render() end)
        coverage.count = text(coverage,'',476,-522,'GameFontHighlightSmall',MUTED); coverage.count:SetWidth(214)
        button(coverage,L.DONE,700,-520,118,function() coverage:Hide() end,true)
    end
    coverage.page = 1; coverage.render(); coverage:Show()
end
function checkbox(parent, label, x, y, onClick)
    local check = CreateFrame('CheckButton',nil,parent,'UICheckButtonTemplate')
    check:SetPoint('TOPLEFT',x,y); check:SetSize(24,24)
    check:SetScript('OnClick',onClick)
    check.label = text(parent,label,x+28,y-5,'GameFontHighlightSmall')
    return check
end
-- Quick start as a diagram: three flows of four steps, each a box with an icon. The long text
-- stays one click away under "All details".
local QS_ICONS = {
    {'INV_Misc_Gear_01','INV_Misc_Note_01','INV_Misc_Bag_10','INV_Letter_15'},
    {'INV_Misc_Book_09','INV_Misc_Spyglass_03','Spell_Holy_Resurrection','Spell_Nature_TimeStop'},
    {'INV_Letter_15','INV_Scroll_03','INV_Letter_17','INV_Misc_Spyglass_03'},
}
local function showGuide()
    if not guide then
        guide = window('ForeverConfigGuide',840,524,panel)
        guide:SetFrameLevel(panel:GetFrameLevel()+20)
        text(guide,L.QUICK_START,22,-18,'GameFontNormalLarge',GOLD)
        divider(guide,18,-42,804)
        for row = 1,3 do
            local top = -56-(row-1)*128
            heading(guide,L['QS_ROW'..row],22,top)
            for step = 1,4 do
                local x = 22+(step-1)*204
                local box = card(guide,x,top-18,184,96)
                local icon = box:CreateTexture(nil,'ARTWORK'); icon:SetPoint('TOPLEFT',10,-10); icon:SetSize(36,36)
                icon:SetTexture('Interface\\Icons\\'..QS_ICONS[row][step])
                text(box,tostring(step),56,-14,'GameFontNormalHuge',GOLD)
                local label = text(box,L['QS_'..row..'_'..step],10,-54,'GameFontHighlightSmall')
                label:SetWidth(166); label:SetHeight(36); label:SetJustifyV('TOP')
                if step < 4 then text(guide,'>',x+188,top-56,'GameFontNormalLarge',GOLD) end
            end
        end
        text(guide,L.QS_FACTS,22,-442,'GameFontHighlightSmall',MUTED):SetWidth(796)
        button(guide,L.QS_MORE,22,-480,160,function()
            guide:Hide(); showDialog(L.QUICK_START,L.QUICK_START_BODY,nil,nil,L.QUICK_START_HINT)
        end)
        button(guide,L.QS_CLOSE,700,-480,118,function() guide:Hide() end,true)
    end
    guide:Show()
end
local function buildHeader()
    local crestFrame = CreateFrame('Frame',nil,panel)
    crestFrame:SetSize(86,86); crestFrame:SetPoint('TOPLEFT',14,-8)
    local class = UnitClass and select(2, UnitClass('player'))
    panel.crest = crestFrame:CreateTexture(nil,'ARTWORK'); panel.crest:SetAllPoints()
    panel.crest:SetTexture(crest(class))
    text(panel,'F O R E V E R',112,-20,'GameFontNormalSmall',GOLD_DIM)
    text(panel,L.TITLE,112,-36,'GameFontNormalLarge',GOLD)
    local who = NS.CurrentCharacter()
    text(panel,T('HEADER_SUBTITLE',who,NS.Version),112,-62,'GameFontHighlightSmall',MUTED)
    tip(button(panel,L.QUICK_START,584,-22,128,function() showGuide() end),L.QUICK_START_HINT)
    -- The language applies at once: the window is rebuilt, because its texts are set when it is built.
    local function languageName(code) return NS.LanguageNames[code] or L.LANGUAGE_AUTO end
    panel.language = button(panel,T('LANGUAGE',languageName(NS.db.ui.language)),426,-22,150,function(self)
        local order,current = NS.LanguageOrder,NS.db.ui.language or 'auto'
        local nextCode = order[1]
        for index,code in ipairs(order) do if code == current then nextCode = order[index % #order + 1] end end
        if NS.activeJob then status(L.BUSY); return end
        NS.db.ui.language = nextCode ~= 'auto' and nextCode or nil
        NS.SetLanguage(NS.db.ui.language)
        -- Frames cannot be destroyed, so the old window is hidden for good and a new one takes its place.
        local old, typed, suggested = panel, panel.name:GetText(), panel.suggested
        old:Hide()
        if dialog then dialog:Hide() end
        if coverage then coverage:Hide() end
        if guide then guide:Hide() end
        panel, body, dialog, coverage, guide, driftProfile = nil, nil, nil, nil, nil, nil
        for _,list in ipairs({checks,rows,tabs}) do for key in pairs(list) do list[key] = nil end end
        NS.OpenUI()
        panel.name:SetText(typed); panel.suggested = suggested
        status(T('LANGUAGE_SET',languageName(nextCode)))
    end)
    tip(panel.language,L.TIP_LANGUAGE)
    button(panel,L.RESET_LAYOUT,722,-22,128,function()
        NS.db.ui.positions={}
        restorePosition(panel)
        if dialog then restorePosition(dialog) end
        if coverage then restorePosition(coverage) end
        if NS.ResetMinimapPosition then NS.ResetMinimapPosition() end
        status(L.RESET_DONE)
    end)
    button(panel,L.CLOSE,860,-22,96,function() panel:Hide() end)
    divider(panel,16,-96,948)
    -- Back up, restore, finish: the whole flow in three always-visible steps.
    for i=1,3 do
        local step = card(panel,18+(i-1)*318,-110,308,52)
        heading(step,L['GUIDE_'..i..'_TITLE'],10,-7)
        text(step,L['GUIDE_'..i],10,-22,'GameFontHighlightSmall',MUTED):SetWidth(288)
    end
end
local function buildList()
    local list = card(body,18,-118,300,462)
    for i,spec in ipairs({{'profiles',L.TAB_PROFILES},{'snapshots',L.TAB_SNAPSHOTS},{'shared',L.TAB_SHARED}}) do
        local tab = button(list,spec[2],10+(i-1)*94,-10,90,function() setMode(spec[1]) end)
        if spec[1]=='snapshots' then tip(tab,L.TIP_SNAPSHOTS) end
        if spec[1]=='shared' then tip(tab,L.TIP_SHARED) end
        tab.underline = tab:CreateTexture(nil,'OVERLAY')
        tab.underline:SetColorTexture(GOLD[1],GOLD[2],GOLD[3],1)
        tab.underline:SetPoint('BOTTOMLEFT',4,0); tab.underline:SetPoint('BOTTOMRIGHT',-4,0); tab.underline:SetHeight(2)
        tabs[spec[1]] = tab
    end
    for i=1,ROWS do
        local row = CreateFrame('Button',nil,list)
        row:SetPoint('TOPLEFT',8,-46-(i-1)*48); row:SetSize(284,44)
        fill(row,{0.075,0.09,0.12,0.9})
        row.selectedBg = fill(row,{GOLD[1],GOLD[2],GOLD[3],0.10},'BORDER')
        fill(row,{1,1,1,0.05},'HIGHLIGHT')
        row.accent = row:CreateTexture(nil,'OVERLAY'); row.accent:SetColorTexture(GOLD[1],GOLD[2],GOLD[3],1)
        row.accent:SetPoint('TOPLEFT'); row.accent:SetPoint('BOTTOMLEFT'); row.accent:SetWidth(3)
        row.crest = row:CreateTexture(nil,'ARTWORK'); row.crest:SetSize(36,36); row.crest:SetPoint('LEFT',8,0)
        row.name = text(row,'',52,-7,'GameFontHighlight'); row.name:SetWidth(224); row.name:SetWordWrap(false)
        row.sub = text(row,'',52,-25,'GameFontHighlightSmall',MUTED); row.sub:SetWidth(224); row.sub:SetWordWrap(false)
        row:SetScript('OnClick',function(self)
            selected = self.key
            -- Picking a profile points the name box at it, so saving updates that profile.
            if mode=='profiles' then NS.SetCurrentProfile(self.key) end
            if mode=='profiles' and panel.name then panel.name:SetText(self.key); panel.suggested = self.key end
            refresh()
        end)
        rows[i] = row
    end
    panel.empty = text(list,'',16,-58,'GameFontHighlightSmall',MUTED); panel.empty:SetWidth(268)
    button(list,'<',10,-428,36,function() page = page-1; refresh() end)
    panel.page = text(list,'',56,-436,'GameFontHighlightSmall',MUTED); panel.page:SetWidth(190)
    button(list,'>',254,-428,36,function() page = page+1; refresh() end)
    tip(button(body,L.ADDON_COVERAGE,18,-588,146,function() NS.ShowCoverage() end),L.TIP_COVERAGE)
    tip(button(body,L.LAST_REPORT,172,-588,146,function() showDialog(L.LAST_REPORT,NS.db.lastReport or L.NO_REPORT) end),L.TIP_REPORT)
end
local function buildDetails()
    local head = card(body,334,-118,628,66)
    local frame = CreateFrame('Frame',nil,head); frame:SetSize(54,54); frame:SetPoint('TOPLEFT',6,-6)
    panel.detailCrest = frame:CreateTexture(nil,'ARTWORK'); panel.detailCrest:SetPoint('TOPLEFT',6,-6); panel.detailCrest:SetSize(42,42)
    local ring = frame:CreateTexture(nil,'OVERLAY'); ring:SetAllPoints(); ring:SetTexture(media..'IconFrame')
    ring:SetVertexColor(GOLD[1],GOLD[2],GOLD[3])
    panel.detailName = text(head,'',70,-12,'GameFontNormalLarge',GOLD); panel.detailName:SetWidth(546); panel.detailName:SetWordWrap(false)
    panel.detailMeta = text(head,'',70,-38,'GameFontHighlightSmall',MUTED); panel.detailMeta:SetWidth(546); panel.detailMeta:SetWordWrap(false)
    heading(body,L.PROFILE_DETAILS,336,-194)
    -- A fixed panel, not a scrolling text box: one status line, then a cell per saved section.
    local box = card(body,334,-210,628,126)
    panel.alert = text(box,'',12,-8,'GameFontHighlightSmall'); panel.alert:SetWidth(604); panel.alert:SetHeight(24); panel.alert:SetJustifyV('TOP')
    panel.help = text(box,'',12,-8,'GameFontHighlightSmall',MUTED); panel.help:SetWidth(604); panel.help:SetHeight(112); panel.help:SetJustifyV('TOP')
    panel.cells = {}
    for i = 1,12 do
        local x,y = 12+((i-1)%4)*152,-36-math.floor((i-1)/4)*30
        local cell = {title=text(box,'',x,y,'GameFontNormalSmall',GOLD), value=text(box,'',x,y-13,'GameFontHighlightSmall')}
        cell.title:SetWidth(146); cell.title:SetWordWrap(false); cell.value:SetWidth(146); cell.value:SetWordWrap(false)
        panel.cells[i] = cell
    end
end
local function buildSections()
    local box = card(body,334,-344,628,132)
    heading(box,L.SECTIONS,12,-10)
    for i,key in ipairs(NS.Sections) do
        local x,y = 10+((i-1)%3)*206,-28-math.floor((i-1)/3)*28
        local check = checkbox(box,NS.Labels[key],x,y,function(self) NS.db.ui.sections[key]=self:GetChecked() and true or false end)
        check:SetChecked(NS.db.ui.sections[key]~=false); checks[key] = check
    end
    panel.caches = checkbox(box,L.INCLUDE_CACHES,262,-3,function(self)
        NS.db.ui.addonCaches = self:GetChecked() and true or false
        status(NS.db.ui.addonCaches and L.CACHES_ON or L.CACHES_OFF)
    end)
    panel.caches.label:SetTextColor(GOLD[1],GOLD[2],GOLD[3])
    text(box,L.CACHES_HINT,12,-112,'GameFontHighlightSmall',MUTED):SetWidth(604)
    local function setAll(value) for key,check in pairs(checks) do check:SetChecked(value);NS.db.ui.sections[key]=value end end
    button(box,L.ALL,488,-4,62,function() setAll(true) end):SetHeight(22)
    button(box,L.NONE,556,-4,62,function() setAll(false) end):SetHeight(22)
end
local function reloadNow()
    if InCombatLockdown and InCombatLockdown() then error(L.LEAVE_COMBAT_RELOAD,0) end
    ReloadUI()
end
-- Run a job a few steps per frame behind a progress bar, so a large save does not freeze the game.
-- The cover takes the mouse, so nothing else in the window can be clicked meanwhile.
local FRAME_BUDGET = 8 -- milliseconds of work per frame
local function runJob(job, title, finished)
    -- One job at a time: a second one would abandon the first halfway.
    if NS.activeJob then status(L.BUSY); return end
    local busy = panel.busy
    if not busy then
        busy = CreateFrame('Frame',nil,panel); panel.busy = busy
        -- The steps are driven by a frame of its own, so closing the window does not pause a restore.
        busy.driver = CreateFrame('Frame')
        busy:SetAllPoints(panel); busy:SetFrameLevel(panel:GetFrameLevel()+15); busy:EnableMouse(true)
        fill(busy,{0,0,0,0.78})
        local box = card(busy,290,-300,400,96)
        busy.title = text(box,'',16,-14,'GameFontNormal',GOLD); busy.title:SetWidth(368); busy.title:SetWordWrap(false)
        busy.bar = CreateFrame('StatusBar',nil,box); busy.bar:SetPoint('TOPLEFT',16,-40); busy.bar:SetSize(368,16)
        busy.bar:SetStatusBarTexture('Interface\\TargetingFrame\\UI-StatusBar')
        busy.bar:SetStatusBarColor(GOLD[1],GOLD[2],GOLD[3])
        fill(busy.bar,{0,0,0,0.6},'BACKGROUND'); border(busy.bar,GOLD_DIM,0.55)
        busy.label = text(box,'',16,-66,'GameFontHighlightSmall',MUTED); busy.label:SetWidth(368); busy.label:SetWordWrap(false)
    end
    local function show()
        busy.bar:SetMinMaxValues(0,job.total); busy.bar:SetValue(job.done)
        busy.label:SetText(T('SAVE_STEP',job.label,math.min(job.done+1,job.total),job.total))
    end
    busy.title:SetText(title); show()
    NS.activeJob = job
    busy.driver:SetScript('OnUpdate',function()
        if NS.activeJob ~= job then busy.driver:SetScript('OnUpdate',nil); busy:Hide(); return end
        local start = debugprofilestop and debugprofilestop()
        repeat
            local ok,done = pcall(job.step)
            if not ok or done then
                busy.driver:SetScript('OnUpdate',nil); busy:Hide(); NS.activeJob = nil
                if ok then finished(job) else status(tostring(done):gsub('^%S*%.lua:%d+:%s*','')) end
                return
            end
        until not start or debugprofilestop()-start >= FRAME_BUDGET
        show()
    end)
    busy:Show()
end
-- Called when the interface is about to unload (reload or logout). A restore that has started
-- writing is finished at once, so addon data is never saved half restored; anything that has not
-- written yet is dropped.
function NS.FinishActiveJob()
    local job = NS.activeJob
    NS.activeJob = nil
    if not job or not job.writing then return end
    for _ = 1,job.total do
        local ok,done = pcall(job.step)
        if not ok or done then break end
    end
end
local function review()
    local p = current(); if not p then status(L.SELECT_PROFILE); return end
    local function content()
        local s,labels = sections(),{}
        for _,key in ipairs(NS.Sections) do if s[key] and p.data[key] then labels[#labels+1] = '  '..NS.Labels[key] end end
        if #labels == 0 then labels[1] = '  '..L.NOTHING_TICKED end
        local parts = {L.REVIEW_STEPS,NS.Summary(p,true),'',L.WILL_RESTORE,table.concat(labels,'\n'),'',L.PREVIEW_TITLE,NS.PreviewText(p,s),'',L.REVIEW_BODY}
        if s.addons and p.data.addons then parts[#parts+1] = NS.IncludeCaches() and L.REVIEW_CACHES_IN or L.REVIEW_CACHES_OUT end
        if p.source.character ~= NS.CurrentCharacter() then parts[#parts+1] = '\n'..L.DIFFERENT_CHARACTER end
        return table.concat(parts,'\n')
    end
    showDialog(T('REVIEW_TITLE',p.name),content(),L.APPLY_SELECTED,function()
        -- A restore that cannot start says so here, in the dialog; once started it runs in steps.
        local job = NS.RestoreJob(p,sections())
        return nil,function()
            runJob(job,T('RESTORING',p.name),function()
                if mode=='snapshots' then selected=1 end
                driftProfile = nil; refresh(); status(L.RESTORE_DONE)
                -- Show what was applied or skipped straight away, with the reload one click away.
                showDialog(T('RESULT_TITLE',p.name),NS.db.lastReport or L.NO_REPORT,L.RELOAD_NOW,reloadNow,L.RESULT_HINT)
            end)
        end
    end,L.REVIEW_HINT,false,{data=p.data,content=content})
end
local function buildActions()
    text(body,L.NEW_NAME,336,-486,'GameFontHighlightSmall',MUTED)
    panel.name = edit(body,334,-502,438,30); panel.name:SetMaxLetters(80)
    local function save()
        local valid,name = pcall(NS.CleanName,panel.name:GetText())
        if not valid then status(tostring(name)); return end
        local function capture(overwrite)
            local ok,job = pcall(NS.SaveJob,name,sections(),overwrite)
            if not ok then status(tostring(job)); return end
            runJob(job,T('SAVING',name),function(done)
                local p = done.profile
                selectProfile(p.name); driftProfile = nil; refresh()
                -- A macro slot left out of the save would silently keep whatever a later restore finds there.
                local unknown = p.data.actions and NS.unknownMacroSlots or 0
                status(unknown > 0 and T('SAVED_MACROS_UNKNOWN',p.name,unknown) or T('SAVED',p.name))
            end)
        end
        local existing = NS.db.profiles[name]
        if existing then
            -- Sections the old profile has but the new capture will not: say so before replacing.
            local prompt,chosen,dropped = T('OVERWRITE_PROMPT',name,describe(existing)),sections(),{}
            for _,key in ipairs(NS.Sections) do
                if existing.data[key] and not chosen[key] then dropped[#dropped+1] = NS.Labels[key] end
            end
            if dropped[1] then prompt = prompt..'\n\n'..T('OVERWRITE_DROPPED',table.concat(dropped,', ')) end
            showDialog(L.OVERWRITE_TITLE,prompt,L.OVERWRITE_ACTION,function() return nil,function() capture(true) end end)
            return
        end
        capture()
    end
    tip(button(body,L.SAVE,782,-503,180,save,true),L.TIP_SAVE)
    panel.name:SetScript('OnEnterPressed',function(self) self:ClearFocus(); save() end)
    tip(button(body,L.REVIEW,334,-544,140,review,true),L.TIP_REVIEW)
    tip(button(body,L.EXPORT,480,-544,72,function()
        local p = current(); if not p then status(L.SELECT_PROFILE); return end
        local ok,result,checksum = pcall(NS.Export,p)
        if ok then
            local hint=T('EXPORT_HINT',NS.Codec.checksumName,checksum)
            if #result > 1024*1024 then hint=hint..' '..T('EXPORT_LARGE',math.floor(#result/1024)) end
            showDialog(T('EXPORT_TITLE',p.name),result,nil,nil,hint)
        else status(result) end
    end),L.TIP_EXPORT)
    tip(button(body,L.IMPORT,558,-544,72,function()
        showDialog(L.IMPORT_TITLE,'',L.IMPORT_ACTION,function(value)
            local p,checksum = NS.Import(value); selectProfile(p.name)
            return T('IMPORT_DONE',p.name,NS.Codec.checksumName,checksum)
        end,T('IMPORT_HINT',NS.Codec.format))
    end),L.TIP_IMPORT)
    tip(button(body,L.INSPECT,636,-544,74,function()
        local p = current(); if not p then status(L.SELECT_PROFILE); return end
        showDialog(L.INSPECT_TITLE,NS.Inspect(p),nil,nil,L.INSPECT_HINT)
    end),L.TIP_INSPECT)
    tip(button(body,L.RENAME,716,-544,76,function()
        local p = mode=='profiles' and current(); if not p then status(L.RENAME_SELECT); return end
        local old = selected
        -- The one-line box holds the current name; whatever it holds on confirm is the new one.
        showDialog(T('RENAME_TITLE',old),old,L.RENAME_ACTION,function(value)
            local renamed = NS.Rename(old,value); selectProfile(renamed.name)
            panel.name:SetText(renamed.name); panel.suggested = renamed.name
            return T('RENAME_DONE',old,renamed.name)
        end,L.RENAME_HINT,true)
        dialog.input:SetFocus(); dialog.input:HighlightText()
    end),L.TIP_RENAME)
    tip(button(body,L.DELETE,798,-544,68,function()
        if mode=='shared' then status(L.SHARED_READONLY); return end
        local p = current(); if not p then status(L.DELETE_SELECT); return end
        local key, snapshot = selected, mode=='snapshots'
        showDialog(L.DELETE_TITLE,T(snapshot and 'DELETE_SNAPSHOT_PROMPT' or 'DELETE_PROMPT',p.name),L.DELETE_ACTION,function()
            if snapshot then
                for i,item in ipairs(NS.db.recoveries) do if item==p then table.remove(NS.db.recoveries,i);break end end
                selected=NS.db.recoveries[1] and 1 or nil
            else NS.db.profiles[key]=nil;NS.LoadDefaultProfile() end
            return T('DELETE_DONE',p.name)
        end)
    end),L.TIP_DELETE)
    tip(button(body,L.RELOAD,872,-544,90,function()
        if InCombatLockdown and InCombatLockdown() then status(L.LEAVE_COMBAT_RELOAD); return end
        ReloadUI()
    end),L.TIP_RELOAD)
end
local function buildFooter()
    divider(body,334,-574,628):SetAlpha(0.35)
    panel.status = text(body,L.READY,336,-596,'GameFontHighlightSmall',{0.47,0.86,0.74})
    panel.status:SetWidth(470); panel.status:SetHeight(40); panel.status:SetJustifyV('TOP')
    panel.minimapCheck = checkbox(body,L.SHOW_MINIMAP,818,-592,function(self)
        NS.SetMinimapHidden(not self:GetChecked())
    end)
end
-- Offer the selected profile's name, so saving updates it, or "Character - Spec - Role" when there
-- is none yet; never replace a name the player typed.
local function suggestName()
    local name, typed = NS.SuggestedName(), panel.name:GetText()
    if mode == 'profiles' and selected and NS.db.profiles[selected] then name = selected end
    if typed == panel.suggested or not typed:find('%S') then panel.name:SetText(name) end
    panel.suggested = name
end
function NS.OpenUI()
    if mode=='profiles' and (not selected or not NS.db.profiles[selected]) then NS.LoadDefaultProfile() end
    if mode=='snapshots' and not NS.db.recoveries[selected or 0] then selected = NS.db.recoveries[1] and 1 or nil end
    if mode=='shared' and not NS.shared[selected or 0] then selected = NS.shared[1] and 1 or nil end
    driftProfile = nil
    if panel then panel:Show(); suggestName(); refresh(); return end
    panel = window('ForeverConfigWindow',980,640+GUIDE_HEIGHT,nil,'main')
    body = CreateFrame('Frame',nil,panel); body:SetPoint('TOPLEFT',0,-GUIDE_HEIGHT); body:SetSize(980,640)
    buildHeader(); buildList(); buildDetails(); buildSections(); buildActions(); buildFooter()
    suggestName(); refresh()
end

-- Minimap launcher --------------------------------------------------------------
local minimapButton, positionMinimap
function NS.RefreshMinimap()
    if not Minimap or not NS.db then return end
    if NS.db.ui.minimapHidden then if minimapButton then minimapButton:Hide() end; return end
    if not minimapButton then
        minimapButton=CreateFrame('Button','ForeverSaveMyConfigMinimap',Minimap)
        minimapButton:SetSize(30,30)
        minimapButton:SetFrameStrata('MEDIUM');minimapButton:SetFrameLevel(8)
        local function position()
            local width,height=Minimap:GetWidth(),Minimap:GetHeight()
            if not finite(width) or width<=0 then width=140 end
            if not finite(height) or height<=0 then height=140 end
            local angle=math.rad(NS.db.ui.minimapAngle or 220)
            minimapButton:ClearAllPoints()
            minimapButton:SetPoint('CENTER',Minimap,'CENTER',
                math.cos(angle)*(width/2+4),math.sin(angle)*(height/2+4))
        end
        positionMinimap=position
        position();Minimap:HookScript('OnSizeChanged',position)
        minimapButton:RegisterForDrag('LeftButton')
        local dragged=false
        local function followCursor()
            local x,y=GetCursorPosition()
            local cx,cy=Minimap:GetCenter()
            local scale=Minimap:GetEffectiveScale()
            if not finite(x) or not finite(y) or not finite(cx) or not finite(cy)
                or not finite(scale) or scale<=0 then return end
            local dx,dy=x/scale-cx,y/scale-cy
            if dx==0 and dy==0 then return end
            NS.db.ui.minimapAngle=math.deg(math.atan2(dy,dx))%360
            position()
        end
        minimapButton:SetScript('OnMouseDown',function() dragged=false end)
        minimapButton:SetScript('OnDragStart',function(self)
            dragged=true
            if GameTooltip then GameTooltip:Hide() end
            self:SetScript('OnUpdate',followCursor);followCursor()
        end)
        minimapButton:SetScript('OnDragStop',function(self) self:SetScript('OnUpdate',nil) end)
        minimapButton:SetScript('OnHide',function(self) self:SetScript('OnUpdate',nil) end)
        minimapButton:SetScript('OnClick',function()
            if dragged then return end
            if panel and panel:IsShown() then panel:Hide() else NS.OpenUI() end
        end)
        local function circle(size,layer)
            local texture=minimapButton:CreateTexture(nil,layer)
            texture:SetSize(size,size);texture:SetPoint('CENTER')
            local mask=minimapButton:CreateMaskTexture()
            mask:SetTexture('Interface\\CHARACTERFRAME\\TempPortraitAlphaMask',
                'CLAMPTOBLACKADDITIVE','CLAMPTOBLACKADDITIVE')
            mask:SetSize(size,size);mask:SetPoint('CENTER');texture:AddMaskTexture(mask)
            return texture
        end
        circle(30,'BACKGROUND'):SetColorTexture(0.06,0.08,0.10,1)
        circle(28,'BORDER'):SetColorTexture(GOLD[1],GOLD[2],GOLD[3],1)
        circle(24,'ARTWORK'):SetColorTexture(0.02,0.04,0.05,1)
        local icon=circle(21,'OVERLAY')
        icon:SetTexture(iconPath);icon:SetTexCoord(0.04,0.96,0.04,0.96)
        circle(26,'HIGHLIGHT'):SetColorTexture(1,0.9,0.6,0.22)
        minimapButton:SetScript('OnEnter',function(self)
            if GameTooltip then
                GameTooltip:SetOwner(self,'ANCHOR_LEFT')
                GameTooltip:SetText('Forever - '..L.TITLE)
                GameTooltip:AddLine(L.MINIMAP_TOOLTIP,1,1,1)
                GameTooltip:Show()
            end
        end)
        minimapButton:SetScript('OnLeave',function() if GameTooltip then GameTooltip:Hide() end end)
    end
    positionMinimap();minimapButton:Show()
end
function NS.SetMinimapHidden(hidden)
    if not NS.db then return end
    NS.db.ui.minimapHidden = hidden and true or false
    NS.RefreshMinimap()
    if panel and panel.minimapCheck then panel.minimapCheck:SetChecked(not NS.db.ui.minimapHidden) end
end
function NS.ResetMinimapPosition()
    if not NS.db then return end
    NS.db.ui.minimapAngle=220
    if positionMinimap then positionMinimap() end
end
