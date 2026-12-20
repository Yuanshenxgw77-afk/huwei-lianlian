local refresh, startLevel, startFree, pickTile, swapTiles, refreshTimer, setHint

local foodNotes = {
    "Golden crispy base", "Delicate soup filling", "Scallion oil noodles", "Saucy rice cakes", "Rice around fried dough", "Sweet fermented rice",
}
local orderGuests = {
    "Buns and rice rolls under Wukang's plane trees.",
    "After the bridge, serve xiaolongbao and sweet rice balls.",
    "The ferry is arriving. Serve the Huangpu supper.",
}
local districtStamps = {"Wukang Breakfast", "Yu Garden Tea", "Huangpu Supper"}
local frameSeconds = { swap = 0.18, clear = 0.23, fall = 0.23, shuffle = 0.26, invalid = 0.25 }

local function buildHome(canvas)
    local home = group(canvas, "home_scene", 0, 0, 1600, 900)
    UI.home = home
    local skyline = group(home, "pudong_skyline", -101, -219, 166, 146)
    for i, building in ipairs({{-68, 70, 28}, {-37, 102, 23}, {-6, 62, 27},
        {37, 97, 29}, {70, 73, 24}}) do
        local x, height, width = building[1], building[2], building[3]
        box(skyline, "skyline_" .. i, x, -48 + height / 2, width, height,
            i % 2 == 0 and {115, 151, 140} or {139, 167, 148})
        for row = 1, math.floor(height / 22) do
            box(skyline, "skyline_window_" .. i .. "_" .. row,
                x, -38 + row * 17, width - 10, 2, C.honey)
        end
    end
    box(skyline, "river_bank", 0, -48, 163, 5, C.teal)
    for i = 1, 5 do box(skyline, "river_reflection_" .. i,
        -69 + i * 27, -60 - (i % 2) * 7, 15, 2, C.sea) end

    local pearl = group(home, "oriental_pearl", -103, 11, 160, 630)
    box(pearl, "tower_base", 0, -283, 113, 8, C.dark)
    segment(pearl, "tower_leg_left", -55, -278, -13, -128, 11, C.dark)
    segment(pearl, "tower_leg_right", 55, -278, 13, -128, 11, C.dark)
    segment(pearl, "tower_inner_leg_left", -32, -274, -5, -128, 4, C.sea)
    segment(pearl, "tower_inner_leg_right", 32, -274, 5, -128, 4, C.sea)
    box(pearl, "tower_lower_column", 0, -185, 15, 91, C.dark)
    box(pearl, "tower_upper_column", 0, 0, 17, 230, C.dark)
    box(pearl, "tower_spire_column", 0, 166, 10, 110, C.dark)
    box(pearl, "lower_orb_shadow", 0, -112, 110, 110, C.dark, true)
    box(pearl, "lower_orb", 0, -112, 99, 99, C.coral, true)
    box(pearl, "lower_orb_light", -23, -84, 27, 27, C.softRed, true)
    box(pearl, "lower_orb_equator", 0, -113, 104, 6, C.dark)
    box(pearl, "lower_orb_band", 0, -128, 91, 3, C.honey)
    box(pearl, "upper_orb_shadow", 0, 85, 72, 72, C.dark, true)
    box(pearl, "upper_orb", 0, 85, 62, 62, C.coral, true)
    box(pearl, "upper_orb_light", -13, 101, 17, 17, C.softRed, true)
    box(pearl, "upper_orb_equator", 0, 84, 68, 4, C.dark)
    box(pearl, "top_orb_shadow", 0, 211, 30, 30, C.dark, true)
    box(pearl, "top_orb", 0, 211, 22, 22, C.honey, true)
    box(pearl, "antenna", 0, 268, 4, 91, C.dark)
    box(pearl, "antenna_tip", 0, 314, 8, 8, C.honey, true)
    label(home, "tower_caption", "Oriental Pearl", -102, -307, 144, 31, 18, C.teal)
    box(home, "home_rule", -683, 264, 112, 3, C.red)
    label(home, "home_series", "Shanghai Snack Match", -425, 215, 630, 48, 29, C.red, true)
    label(home, "home_title", "Shanghai Snack Match", -424, 136, 632, 91, 77, C.ink, true)
    label(home, "home_rule_text", "Swap neighbors. Match three to clear.\nFill orders or play for a high score.", -456, 50, 568, 75, 26, C.muted, true)
    button(home, "start", "Orders · Start  →", -466, -59, 547, 74, function()
        if S.taskBoard and S.taskBoard.status == "playing" then
            S.board, S.page, S.animation, S.selected = S.taskBoard, "game", nil, nil
            setHint(nil, nil)
            refresh(true)
        else startLevel(S.unlocked) end
    end, true)
    button(home, "free", "Free Play · Start  →", -466, -143, 547, 64, function() startFree(false) end)
    box(home, "home_level_rule", -466, -188, 547, 1, C.edge)
    for i, level in ipairs(Match.levels) do
        local index = i
        local x = -652 + (i - 1) * 183
        local item = button(home, "level_" .. i, level.name, x, -238, 169, 52, function() startLevel(index) end)
        item.label.fontSize = 20
        UI["level_note_" .. i] = label(home, "level_note_" .. i, level.place, x, -286, 169, 28, 16, C.muted)
    end
    label(home, "home_input", "Collect three stamps across Shanghai.", -458, -326, 570, 26, 17, C.teal, true)

    local menu = group(home, "home_menu", 355, -3, 746, 658)
    frame(menu, "menu_paper", 0, 0, 746, 658, C.light)
    airmail(menu, "menu_airmail_", 310, 22, 31)
    label(menu, "menu_heading", "Shanghai Snack Menu", -5, 260, 678, 54, 35, C.ink)
    box(menu, "menu_rule", 0, 223, 657, 1, C.edge)
    for i, name in ipairs(Match.foods) do
        local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
        local x, y = -223 + col * 223, 106 - row * 210
        local tint = i % 2 == 0 and C.paper or {242, 225, 189}
        box(menu, "menu_card_border_" .. i, x, y, 209, 190, C.edge)
        box(menu, "menu_card_" .. i, x, y, 207, 188, tint)
        matchFoodIcon(menu, "menu_food_" .. i, i, x, y + 30, 1.62)
        label(menu, "menu_name_" .. i, name, x, y - 33, 191, 39, 24, C.ink)
        label(menu, "menu_note_" .. i, foodNotes[i], x, y - 66, 192, 29, 17, C.muted)
    end
    label(menu, "menu_footer", "Wukang Road  ·  Yu Garden  ·  Huangpu Ferry", 0, -265, 675, 38, 21, C.red)
end

local function showButton(name, shown, enabled)
    visible(UI.buttons[name].group, shown)
    setButton(name, shown and enabled)
end

local function buildGame(canvas)
    local gamePage = group(canvas, "game_scene", 0, 0, 1600, 900)
    visible(gamePage, false)
    UI.game = gamePage
    UI.tiles = buildBoard(gamePage, function(index) pickTile(index) end, function(a, b) swapTiles(a, b) end)
    local ticket = group(gamePage, "order_ticket", 526, -1, 422, 662)
    frame(ticket, "order_paper", 0, 0, 422, 662, C.light)
    airmail(ticket, "order_airmail_", 310, 12, 31)
    UI.orderPlace = label(ticket, "order_place", "", 0, 268, 374, 34, 19, C.red, true)
    UI.orderTitle = label(ticket, "order_title", "", 0, 224, 374, 52, 36, C.ink, true)
    UI.guest = label(ticket, "order_guest", "", 0, 180, 374, 36, 18, C.muted, true)
    box(ticket, "order_first_rule", 0, 151, 373, 1, C.edge)
    UI.stepsTitle = label(ticket, "order_steps_title", "Moves left", -115, 124, 145, 27, 18, C.muted, true)
    UI.scoreTitle = label(ticket, "order_score_title", "Order score", 110, 124, 158, 27, 18, C.muted, true)
    UI.steps = label(ticket, "order_steps", "", -115, 89, 145, 54, 41, C.ink, true)
    UI.score = label(ticket, "order_score", "", 110, 89, 158, 54, 34, C.teal, true)
    box(ticket, "order_second_rule", 0, 51, 373, 1, C.edge)
    UI.targetsHeading = label(ticket, "order_targets_heading", "Still needed", 0, 29, 374, 31, 19, C.red, true)
    UI.freeNote = label(ticket, "free_note", "Unlimited moves. Match at your pace.\nMake special snacks with four or five.", 0, -78, 364, 96, 23, C.teal)

    UI.goals = {}
    for kind, name in ipairs(Match.foods) do
        local row = group(ticket, "goal_" .. kind, 0, 0, 373, 59)
        visible(row, false)
        box(row, "goal_bg_" .. kind, 0, 0, 372, 58, C.paper)
        matchFoodIcon(row, "goal_icon_" .. kind, kind, -149, 0, 0.75)
        label(row, "goal_name_" .. kind, name, -18, 0, 169, 43, 22, C.ink, true)
        local amount = label(row, "goal_remaining_" .. kind, "", 133, 0, 83, 48, 26, C.teal)
        UI.goals[kind] = {group = row, amount = amount}
    end

    box(ticket, "order_third_rule", 0, -177, 373, 1, C.edge)
    UI.callout = label(ticket, "order_callout", "", 0, -205, 374, 44, 28, C.ink)
    UI.instructions = label(ticket, "order_instructions", "", 0, -263, 374, 67, 20, C.muted)
end

setHint = function(a, b)
    S.hintA, S.hintB = a, b
end

local function showHint()
    if not S.board or S.board.status ~= "playing" or S.animation then return end
    local a, b = Match.hint(S.board)
    S.selected, S.message, S.quiet = nil, "", 0
    setHint(a, b)
    refresh(true)
end

local function boardView()
    local frame = S.animation and S.animation.frame
    local level = Match.levels[S.board.level]
    return {
        grid = frame and (frame.kind == "clear" and S.animation.frames[S.animation.index - 1].grid or frame.grid) or S.board.grid,
        shopTitle = level.name,
        shopPlace = ({[0] = "Shanghai", "Wukang Road", "Yu Garden", "Jinling East Ferry"})[S.board.level],
        level = S.board.level,
        selected = S.selected,
        hintA = not frame and S.hintA or nil,
        hintB = not frame and S.hintB or nil,
        marks = frame and frame.marks,
        drops = frame and frame.drops,
        swapA = frame and frame.a,
        swapB = frame and frame.b,
        phase = frame and frame.kind or "idle",
    }
end

local function refreshGame(redraw)
    local board = S.board
    local level = Match.levels[board.level]
    local frame = S.animation and S.animation.frame
    local goals = frame and frame.goals or board.goals
    local terminal = not S.animation and board.status ~= "playing"
    local free = board.level == 0
    UI.orderPlace.text = free and "Free Play · Shanghai" or string.format("Order %d / %d   ·   %s", board.level, #Match.levels, level.place)
    UI.orderTitle.text = level.name
    UI.guest.text = free and "Match freely. Beat your own high score." or orderGuests[board.level]
    UI.stepsTitle.text = free and "Moves made" or "Moves left"
    UI.scoreTitle.text = free and "Total score" or "Order score"
    UI.targetsHeading.text = free and ("Best " .. S.freeBest) or (S.stamps[board.level] and "District stamp collected" or "Collect this district's stamp")
    visible(UI.freeNote, free)
    UI.steps.text = tostring(free and board.moves or (frame and frame.remaining or board.remaining))
    UI.score.text = tostring(frame and frame.score or board.score)
    textColor(UI.steps, not free and (frame and frame.remaining or board.remaining) <= 4 and C.red or C.ink)
    local slot = 0
    for kind, item in ipairs(UI.goals) do
        local requested = level.targets[kind]
        visible(item.group, requested ~= nil)
        if requested then
            slot = slot + 1
            item.group:SetAnchoredPosition(0, -18 - (slot - 1) * 63)
            local remaining = goals[kind] or 0
            item.amount.text = remaining == 0 and "Done" or ("×" .. remaining)
            textColor(item.amount, remaining == 0 and C.teal or C.red)
        end
    end

    local title, detail, color = "Swap neighbors", free and "Match three and keep building your score." or "Match three identical snacks.\nClear what the guest ordered.", C.ink
    if terminal and board.status == "won" then
        title = "Stamp earned: " .. districtStamps[board.level]
        detail = board.level == #Match.levels and "All three Shanghai stamps collected!" or "Stamp collected. Visit the next district."
        color = C.teal
    elseif terminal then
        title, detail, color = "Out of moves", "Tap Retry order to try again.", C.red
    elseif frame then
        if frame.kind == "invalid" then
            title, detail = "No match this time", "Tiles returned. Try another swap."
        elseif frame.kind == "shuffle" then
            title, detail = "Shuffling the tray", "No matches left. The tray reshuffled for free."
        elseif frame.made and next(frame.made) then
            local special
            for _, token in pairs(frame.made) do
                local kind = Match.special(token)
                if special == nil or kind == "wild" then special = kind end
            end
            title, detail, color = special == "wild" and "Five! Rainbow box" or "Four! Golden snack",
                special == "wild" and "Swap it to clear every snack of one kind." or "Match it again to clear a whole row or column.", C.red
        elseif frame.activated and next(frame.activated) then
            title, detail, color = "Special snack activated!", "It cleared several tiles at once.", C.red
        elseif frame.combo and frame.combo > 1 then
            title, detail, color = "Cascade ×" .. frame.combo, "The falling snacks made another match.", C.red
        elseif frame.kind == "clear" or frame.kind == "fall" then
            title, detail, color = "Nice! Order progress", "New snacks are falling into place.", C.teal
        end
    elseif S.selected then
        title, detail = "Tap a neighboring tile", "Swap them to make a match of three."
    elseif S.hintA and board.moves == 0 and board.tutorial then
        title, detail, color = "Swap the gold tiles", "Swipe along the arrow,\nor tap the two gold tiles.", C.red
    elseif S.hintA then
        title, detail, color = "Try the highlighted tiles", "Swipe or tap those two tiles.", C.red
    elseif S.message and S.message ~= "" then
        title, detail = "Ready for your next move", S.message
    end
    UI.callout.text, UI.instructions.text = title, detail
    UI.buttons.restart.label.text = free and "New game" or "Retry order"
    textColor(UI.callout, color)
    if redraw then UI.tiles.render(boardView()) end
    UI.tiles.setEnabled(not S.pending and not S.animation and not terminal)
    showButton("hint", not terminal, not S.animation and not S.pending)
    showButton("next", terminal and board.status == "won", not S.pending)
    UI.buttons.next.label.text = board.level == #Match.levels and "Back to menu  →" or "Next order  →"
end

local function finishTurn()
    S.animation, S.quiet = nil, 0
    local board = S.board
    if board.level == 0 then
        S.freeBest = math.max(S.freeBest, board.score)
    elseif board.status == "won" then
        S.records[board.level] = math.max(S.records[board.level] or 0, board.score)
        S.stamps[board.level] = true
        S.unlocked = math.min(#Match.levels, math.max(S.unlocked, board.level + 1))
        playSound()
    end
    refresh(true)
end

local function nextFrame()
    local active = S.animation
    active.index = active.index + 1
    local frame = active.frames[active.index]
    if not frame then finishTurn(); return end
    active.frame, active.age = frame, 0
    if frame.kind == "clear" then playSound() end
    refresh(true)
end

swapTiles = function(a, b)
    if S.page ~= "game" or S.pending or S.animation or S.board.status ~= "playing" then return end
    if not Match.neighbor(a, b) then return end
    S.selected, S.quiet = nil, 0
    local accepted, frames = Match.swap(S.board, a, b)
    if accepted then
        setHint(nil, nil)
        S.message = S.board.lastCombo > 1 and ("Cascades: " .. S.board.lastCombo .. " this move.") or ""
    else
        frames = { {kind = "invalid", grid = S.board.grid, a = a, b = b} }
        S.message = "Invalid swaps return and cost no move."
    end
    S.animation = { frames = frames, index = 0 }
    nextFrame()
end

pickTile = function(index)
    if S.page ~= "game" or S.pending or S.animation or S.board.status ~= "playing" then return end
    local old = S.selected
    S.quiet, S.message = 0, ""
    if old and Match.neighbor(old, index) then
        swapTiles(old, index)
    else
        if old == index then S.selected = nil else S.selected = index end
        if S.hintA and index ~= S.hintA and index ~= S.hintB then setHint(nil, nil) end
        refresh(true)
    end
end

startLevel = function(index)
    if index > S.unlocked then return end
    if not UI.game then buildGame(UI.canvas) end
    S.attempt = S.attempt + 1
    S.board = Match.new(index, 7231 + S.attempt * 137)
    S.taskBoard = S.board
    S.page, S.animation, S.selected = "game", nil, nil
    S.quiet, S.message = 0, ""
    local tutorial = S.board.tutorial
    setHint(tutorial and tutorial[1], tutorial and tutorial[2])
    refresh(true)
end

startFree = function(newRun)
    if not UI.game then buildGame(UI.canvas) end
    if newRun or not S.freeBoard then
        S.attempt = S.attempt + 1
        S.freeBoard = Match.new(0, 9271 + S.attempt * 137)
    end
    S.board, S.page, S.animation, S.selected = S.freeBoard, "game", nil, nil
    S.message, S.quiet = "", 0
    setHint(nil, nil)
    refresh(true)
end

refresh = function(redraw)
    local inGame = S.page == "game"
    visible(UI.home, not inGame)
    if UI.game then visible(UI.game, inGame) end
    showButton("home", inGame, not S.pending and not S.animation)
    showButton("restart", inGame, not S.pending and not S.animation)
    setButton("sound", not S.pending)
    if inGame then
        refreshGame(redraw)
    else
        if UI.tiles then UI.tiles.setEnabled(false) end
        showButton("hint", false, false)
        showButton("next", false, false)
        local resume = S.taskBoard and S.taskBoard.status == "playing"
        UI.buttons.start.label.text = resume and "Orders · Resume  →" or ("Orders · Stage " .. S.unlocked .. "  →")
        setButton("start", not S.pending)
        UI.buttons.free.label.text = S.freeBoard and "Free Play · Resume  →" or "Free Play · Start  →"
        setButton("free", not S.pending)
        for i, level in ipairs(Match.levels) do
            UI.buttons["level_" .. i].label.text = level.name .. (i > S.unlocked and " · Lock" or "")
            UI["level_note_" .. i].text = S.stamps[i] and ("Stamped · " .. districtStamps[i]) or level.place
            setButton("level_" .. i, i <= S.unlocked and not S.pending)
        end
    end
    refreshTimer()
end

local function settle()
    if S.pending or S.sessionElapsed < CONFIG.exitSeconds then return end
    S.pending, S.settlementError = true, false
    refresh()
    local ok, err = pcall(function() game.ServerSignal(CONFIG.settlementSignal):SendSignal() end)
    if not ok and S.phase == "ready" then
        S.pending, S.settlementError = false, true
        logError(err)
        refresh()
    end
end

refreshTimer = function()
    local seconds = math.max(0, math.ceil(CONFIG.exitSeconds - S.sessionElapsed))
    local key = seconds .. ":" .. tostring(S.pending) .. ":" .. tostring(S.settlementError)
    if key == S.timerKey then return end
    S.timerKey = key
    local ready = seconds == 0
    UI.timerLabel.text = S.pending and "Request sent" or (S.settlementError and "Send failed; retry" or "Settlement")
    UI.timerValue.text = ready and "" or string.format("%02d:%02d", math.floor(seconds / 60), seconds % 60)
    UI.buttons.time_exit.label.text = S.pending and "Settling" or "Finish & exit"
    setButton("time_exit", ready and not S.pending)
end

local function resize()
    local ok, w, h = pcall(game.GetUICanvasSize)
    local scale = 1
    if ok and type(w) == "number" and type(h) == "number" and w > 0 and h > 0 then
        scale = math.min(w / CONFIG.width, h / CONFIG.height)
    end
    UI.canvas:SetLocalScale(scale, scale, 1)
end

local function build(host)
    local root = group(host, "JourneyRoot", 0, 0, 0, 0)
    root:SetActive(false)
    root:SetAnchorMin(0, 0)
    root:SetAnchorMax(1, 1)
    root.showCursor = true
    root.disableCursorEventPassthrough = true
    local backdrop = box(root, "paper_backdrop", 0, 0, 0, 0, C.background)
    backdrop:SetAnchorMin(0, 0)
    backdrop:SetAnchorMax(1, 1)
    local canvas = group(root, "JourneyCanvas", 0, 0, CONFIG.width, CONFIG.height)
    UI.canvas = canvas
    box(canvas, "header_rule", 0, 351, 1480, 1, C.edge)
    box(canvas, "footer_rule", 0, -355, 1480, 1, C.edge)
    stamp(canvas, "header_postmark", "SH", -713, 397, 44, C.red, C.background, -7)
    label(canvas, "brand", "Shanghai Snack Match", -550, 397, 246, 45, 29, C.ink, true)
    UI.timerLabel = label(canvas, "exit_countdown", "", 415, 397, 181, 37, 18, C.muted)
    UI.timerValue = label(canvas, "countdown_value", "", 526, 397, 80, 39, 24, C.red)
    button(canvas, "time_exit", "Finish & exit", 664, 397, 152, 46, settle, true)
    button(canvas, "home", "Menu", -654, -400, 166, 52, function() S.page = "home"; refresh() end)
    button(canvas, "restart", "Retry order", -468, -400, 174, 52, function()
        if S.board.level == 0 then startFree(true) else startLevel(S.board.level) end
    end)
    button(canvas, "hint", "Show hint", 0, -400, 184, 52, showHint)
    button(canvas, "next", "Next order  →", 399, -400, 267, 52, function()
        if S.board.level < #Match.levels then startLevel(S.board.level + 1)
        else S.page = "home"; refresh() end
    end, true)
    button(canvas, "sound", "Sound  On", 677, -400, 126, 52, function()
        S.sound = not S.sound
        UI.buttons.sound.label.text = S.sound and "Sound  On" or "Sound  Off"
    end)
    buildHome(canvas)
    resize()
    refresh()
    root:SetAsLastSibling()
    visible(root, true)
end

local function startIfReady()
    if S.phase ~= "waiting" then return end
    local host = script.object
    if not host or host.alive == false then return end
    local ok, err = pcall(build, host)
    if ok then S.phase, S.inputGuard = "ready", false
    else fail(err, "Opening menu") end
end

function OnInit()
    if S.phase ~= "waiting" then return end
    local ok, err = pcall(function() script:EnableUpdate(true) end)
    if not ok then fail(err, "Enabling updates") end
end

function OnStart()
    OnInit()
    startIfReady()
end

function OnUpdate(dt)
    if S.phase == "waiting" then startIfReady() end
    if S.phase ~= "ready" then return end
    local ok, err = pcall(function()
        if type(dt) ~= "number" or dt ~= dt or dt <= 0 or dt == math.huge then dt = 0 end
        S.inputGuard = false
        S.sessionElapsed = math.min(CONFIG.exitSeconds, S.sessionElapsed + dt)
        refreshTimer()
        S.resizeElapsed = S.resizeElapsed + dt
        if S.resizeElapsed >= 1 then S.resizeElapsed = 0; resize() end
        if S.page ~= "game" then return end
        local step = math.min(dt, 0.1)
        if UI.tiles.update then UI.tiles.update(step) end
        if S.animation then
            S.animation.age = S.animation.age + step
            local frame = S.animation.frame
            local duration = frameSeconds[frame.kind] or 0.2
            if frame.made and next(frame.made) then duration = 0.42 end
            if S.animation.age >= duration then nextFrame() end
        elseif S.board.status == "playing" and not S.pending and not S.selected and not S.hintA then
            S.quiet = S.quiet + step
            if S.quiet >= 7 then showHint() end
        end
    end)
    if not ok then fail(err, "Updating tray") end
end

function OnDestroy()
    S.phase = "destroyed"
    pcall(function() script:EnableUpdate(false) end)
    cleanup(owned, bindings)
end

if __JOURNEY_TEST_MODE then
    __JOURNEY_TEST = {state = S, engine = Match, config = CONFIG}
end
