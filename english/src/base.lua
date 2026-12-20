-- 沪味连连 · 千星奇域客户端画面与交互
local CONFIG = {
    container = 1073742022, text = 1073742023, image = 1073742024, cursor = 1073742025,
    square = 100001, circle = 100002, width = 1600, height = 900,
    settlementSignal = "SETTLE_REQUEST", exitSeconds = 120,
}

local C = {
    background = {232, 221, 193}, paper = {249, 239, 213}, light = {255, 247, 225},
    edge = {195, 174, 135}, pale = {226, 211, 179}, shadow = {193, 173, 142},
    ink = {30, 54, 51}, muted = {80, 91, 72}, faded = {130, 126, 101},
    dark = {29, 70, 65}, teal = {40, 101, 91}, sea = {89, 143, 128},
    softTeal = {185, 205, 177}, red = {159, 67, 51}, coral = {197, 106, 75},
    softRed = {231, 178, 144}, gold = {180, 127, 46}, honey = {239, 193, 103},
    darkGold = {101, 71, 37}, fadedRoad = {164, 151, 110},
}

local S = {
    phase = "waiting", page = "home", unlocked = 1, records = {}, stamps = {}, attempt = 0,
    taskBoard = nil, freeBoard = nil, freeBest = 0,
    sessionElapsed = 0, pending = false, sound = true, revision = 0,
    inputGuard = true, resizeElapsed = 0, quiet = 0,
}
local UI = { buttons = {} }
local owned, bindings = {}, {}

local function rgb(color) return Color.FromRGB(color[1], color[2], color[3]) end
local function paint(item, color) item.imageColor = rgb(color) end
local function textColor(item, color) item.fontColor = rgb(color) end

local function visible(item, active)
    item:SetActive(active)
    item:SetVisible(active)
end

local function control(kind, parent, name, x, y, w, h)
    local item = game.InstantiateClientUIControl(CONFIG[kind], parent)
    if not item then error("Could not create " .. name .. ". Check template index " .. CONFIG[kind]) end
    owned[#owned + 1] = item
    item.name = name
    item:SetAnchorMin(0.5, 0.5)
    item:SetAnchorMax(0.5, 0.5)
    item:SetPivot(0.5, 0.5)
    item:SetSizeDelta(w, h)
    item:SetAnchoredPosition(x, y)
    item:SetLocalScale(1, 1, 1)
    item:SetLocalRotation(0, 0, 0)
    visible(item, true)
    return item
end

local function group(parent, name, x, y, w, h)
    return control("container", parent, name, x, y, w, h)
end

local function box(parent, name, x, y, w, h, color, circle)
    local item = control("image", parent, name, x, y, w, h)
    item:SetImage(Enum.ImageSource.StaticReference, circle and CONFIG.circle or CONFIG.square)
    item.imageType = Enum.ImageType.Stretch
    paint(item, color)
    item.enableMask = false
    item.enableSoftEdge = false
    pcall(function() if item.raycastTarget ~= nil then item.raycastTarget = false end end)
    item:SetFillUnused()
    return item
end

local function label(parent, name, value, x, y, w, h, size, color, left)
    local item = control("text", parent, name, x, y, w, h)
    -- 千星文本框的字号字段接收整数，印章字号由比例计算。
    size = math.floor(size + 0.5)
    item.text = value
    item.fontSize = size
    item.minimumFontSize = math.min(size, 14)
    item.adaptiveFontSize = true
    textColor(item, color)
    item.enableOutline = false
    pcall(function() if item.raycastTarget ~= nil then item.raycastTarget = false end end)
    item.horizontalAlignment = Enum.TextHorizontalAlignment.Middle
    if left then
        pcall(function()
            local alignment = Enum.TextHorizontalAlignment.Left
            if alignment ~= nil then item.horizontalAlignment = alignment end
        end)
    end
    item.verticalAlignment = Enum.TextVerticalAlignment.Middle
    return item
end

local function segment(parent, name, x1, y1, x2, y2, width, color)
    local dx, dy = x2 - x1, y2 - y1
    local line = box(parent, name, (x1 + x2) / 2, (y1 + y2) / 2,
        math.sqrt(dx * dx + dy * dy), width, color)
    line:SetLocalRotation(0, 0, math.deg(math.atan(dy, dx)))
    return line
end

local function frame(parent, name, x, y, w, h, fill, edge)
    box(parent, name .. "_shadow", x + 5, y - 5, w, h, C.shadow)
    box(parent, name .. "_edge", x, y, w, h, edge or C.edge)
    return box(parent, name .. "_fill", x, y, w - 2, h - 2, fill or C.paper)
end

local function cleanup(controls, listeners)
    for i = #listeners, 1, -1 do
        local b = listeners[i]
        pcall(function() if b[1].alive ~= false then b[1]:RemoveCursorEventListener(b[2], b[3]) end end)
        listeners[i] = nil
    end
    for i = #controls, 1, -1 do
        local item = controls[i]
        pcall(function() if item.alive ~= false then game.DestroyClientUIControl(item) end end)
        controls[i] = nil
    end
end

local function logError(message)
    if type(printerr) == "function" then pcall(printerr, "[Shanghai Snack Match] " .. tostring(message)) end
end

local function fail(message, stage)
    if S.phase == "failed" or S.phase == "destroyed" then return end
    local starting = S.phase == "waiting"
    S.phase = "failed"
    local detail = stage .. "：" .. tostring(message)
    logError(detail)
    pcall(function() script:EnableUpdate(false) end)
    if starting then
        cleanup(owned, bindings)
    end
    pcall(function()
        local host = script.object
        if not host or host.alive == false then return end
        local diagnostic = label(host, "journey_error", "Shanghai Snack Match · Screen failed to load\n" .. detail,
            0, 0, 1060, 180, 24, C.light)
        diagnostic:SetAsLastSibling()
        pcall(function() diagnostic.bgColor = rgb(C.dark) end)
    end)
end

local function playSound()
    if S.sound then pcall(game.PlayAudio2D, 50888) end
end

local function interactive(parent, name, w, h, action, visual, onPress)
    local hit = control("cursor", parent, name, 0, 0, w, h)
    hit.raycastTarget = true
    local item = { hit = hit, enabled = true }
    local function bind(kind, callback)
        local fn = function(event)
            if S.phase == "ready" then
                local ok, err = pcall(callback, event)
                if not ok then fail(err, "Action " .. name) end
            end
            return false
        end
        hit:AddCursorEventListener(kind, fn)
        bindings[#bindings + 1] = {hit, kind, fn}
    end
    local function ready()
        return item.enabled and not S.pending and hit.activeInHierarchy ~= false
    end
    local function pointer(event) return event and event.touchId or false end
    local function reset()
        item.press = nil
        visual:SetLocalScale(1, 1, 1)
    end
    item.reset = reset
    local events = Enum.CursorEventType
    bind(events.CursorDown, function(event)
        if not ready() or item.press or (onPress and S.inputGuard) then return end
        item.press = {pointer = pointer(event), revision = S.revision}
        visual:SetLocalScale(0.96, 0.96, 1)
        if onPress then
            S.inputGuard = true
            S.revision = S.revision + 1
            action()
        end
    end)
    bind(events.CursorUp, function(event)
        if not item.press or item.press.pointer ~= pointer(event) then return end
        if onPress then reset() else visual:SetLocalScale(1, 1, 1) end
    end)
    local function cancel(event)
        if item.press and item.press.pointer ~= pointer(event) then return end
        reset()
    end
    bind(events.CursorBeginDrag, cancel)
    bind(events.CursorExit, cancel)
    bind(events.CursorEnter, function()
        if ready() and not item.press then visual:SetLocalScale(1.025, 1.025, 1) end
    end)
    bind(events.CursorClick, function(event)
        if not item.press or item.press.pointer ~= pointer(event) then return end
        local valid = not onPress and ready() and not S.inputGuard and item.press.revision == S.revision
            and not (event and event.dragging)
        reset()
        if not valid then return end
        S.inputGuard = true
        S.revision = S.revision + 1
        action()
    end)
    return item
end

local function button(parent, name, value, x, y, w, h, action, primary, onPress)
    local host = group(parent, name .. "_group", x, y, w, h)
    local visual = group(host, name .. "_visual", 0, 0, w, h)
    local edge = box(visual, name .. "_edge", 0, -3, w, h, primary and C.ink or C.edge)
    local fill = box(visual, name .. "_fill", 0, 0, w - 2, h - 2, primary and C.dark or C.light)
    local title = label(visual, name .. "_label", value, 0, 0, w - 14, h - 7, primary and 25 or 19,
        primary and C.light or C.ink)
    local item = interactive(host, name, w, h, action, visual, onPress)
    item.group, item.edge, item.fill, item.label, item.primary = host, edge, fill, title, primary
    UI.buttons[name] = item
    return item
end

local function setButton(name, enabled)
    local item = UI.buttons[name]
    if item.enabled ~= enabled then item.reset() end
    item.enabled = enabled
    item.hit.raycastTarget = enabled
    paint(item.edge, enabled and item.primary and C.ink or C.edge)
    paint(item.fill, enabled and (item.primary and C.dark or C.light) or C.pale)
    textColor(item.label, enabled and (item.primary and C.light or C.ink) or C.faded)
end

local function airmail(parent, name, y, count, gap)
    for i = 1, count do
        local x = (i - (count + 1) / 2) * gap
        local stripe = box(parent, name .. i, x, y, gap * 0.56, 5, i % 2 == 0 and C.coral or C.sea)
        stripe:SetLocalRotation(0, 0, 18)
    end
end

local function stamp(parent, name, glyph, x, y, size, tint, fill, rotation)
    local host = group(parent, name, x, y, size, size)
    host:SetLocalRotation(0, 0, rotation or 0)
    box(host, name .. "_outer", 0, 0, size, size, tint, true)
    box(host, name .. "_paper", 0, 0, size - 4, size - 4, fill, true)
    box(host, name .. "_inner", 0, 0, size - 11, size - 11, tint, true)
    box(host, name .. "_face", 0, 0, size - 14, size - 14, fill, true)
    label(host, name .. "_glyph", glyph, 0, 0, size - 15, size - 15, size * 0.44, tint)
    return host
end
