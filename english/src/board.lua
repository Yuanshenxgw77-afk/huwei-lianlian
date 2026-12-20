-- Each recipe describes a plate and four reusable image layers. Coordinates use a 60px icon.
local matchFoodArt = {
    { -- 生煎：金脆底和芝麻
        {0, -2, 52, 45, {150, 69, 51}, true},
        {0, -4, 37, 26, {190, 112, 58}, true},
        {0, 2, 37, 27, {254, 223, 150}, true},
        {-6, 6, 4, 3, {91, 62, 40}, true, -15},
        {6, 3, 4, 3, {91, 62, 40}, true, 15},
    },
    { -- 南翔小笼：竹笼里收拢的浅色褶纹
        {0, -2, 48, 48, {182, 130, 59}, true},
        {0, -1, 41, 41, {222, 173, 93}, true},
        {0, 0, 32, 30, {255, 244, 210}, true},
        {-4, 7, 2.8, 13, {207, 175, 122}, false, 31},
        {4, 7, 2.8, 13, {207, 175, 122}, false, -31},
    },
    { -- 葱油拌面：蓝绿碗里的金面和葱段
        {0, -2, 54, 42, {32, 110, 107}, true},
        {0, 1, 42, 30, {81, 62, 44}, true},
        {0, -5, 32, 4, {231, 170, 82}, true, 12},
        {0, 3, 34, 4, {245, 193, 111}, true, 10},
        {2, 6, 4, 20, {132, 184, 104}, false, -49},
    },
    { -- 排骨年糕：斜切的排骨和两条年糕
        {0, -2, 53, 43, {110, 69, 86}, true},
        {-6, 4, 34, 22, {190, 97, 64}, true, -24},
        {-8, 7, 20, 3, {239, 145, 89}, true, -23},
        {9, -8, 26, 9, {255, 235, 196}, true, 19},
        {12, -1, 22, 8, {242, 203, 143}, true, 16},
    },
    { -- 粢饭团：芝麻绿底、长饭卷和咸口馅芯
        {0, -2, 51, 45, {91, 115, 70}, true},
        {1, 1, 43, 22, {242, 232, 183}, true, 30},
        {-2, -1, 15, 23, {117, 147, 94}, false, 30},
        {17, 9, 14, 15, {254, 244, 206}, true, 30},
        {18, 9, 6, 7, {195, 124, 62}, true, 30},
    },
    { -- 酒酿圆子：暖红瓷碗，米白小圆子
        {0, -2, 52, 44, {175, 67, 83}, true},
        {0, 1, 43, 34, {223, 130, 128}, true},
        {-10, 5, 13, 13, {255, 241, 220}, true},
        {8, 7, 13, 13, {253, 230, 202}, true},
        {1, -7, 15, 14, {255, 244, 221}, true},
    },
}

local matchWildcardArt = {
    {0, -2, 53, 45, {51, 48, 74}, true},
    {0, 0, 37, 34, {149, 99, 153}, true},
    {0, 0, 27, 8, {255, 211, 127}, true, 45},
    {0, 0, 27, 8, {255, 211, 127}, true, -45},
    {0, 0, 9, 9, {255, 248, 212}, true},
}

local function makeMatchIcon(parent, name, x, y, scale)
    local root = group(parent, name, x, y, 60, 60)
    local layers = {}
    for i = 1, #matchWildcardArt do
        layers[i] = box(root, name .. "_part_" .. i, 0, 0, 1, 1, C.light)
    end
    root:SetLocalScale(scale or 1, scale or 1, 1)
    return {root = root, layers = layers}
end

local function paintMatchIcon(icon, kind)
    if icon.kind == kind then return end
    local recipe = matchFoodArt[kind] or matchWildcardArt
    for i, part in ipairs(recipe) do
        local item = icon.layers[i]
        item:SetAnchoredPosition(part[1], part[2])
        item:SetSizeDelta(part[3], part[4])
        paint(item, part[5])
        item:SetImage(Enum.ImageSource.StaticReference, part[6] and CONFIG.circle or CONFIG.square)
        item:SetLocalRotation(0, 0, part[7] or 0)
    end
    icon.kind = kind
end

local function matchFoodIcon(parent, name, kind, x, y, scale)
    local icon = makeMatchIcon(parent, name, x, y, scale)
    paintMatchIcon(icon, kind)
    return icon.root
end

local function buildBoard(parent, onTile, onSwipe)
    local board = group(parent, "match_board", -235, 0, 992, 660)
    local tileSize, span = 73, 8 * 73
    local trayX, trayY = -6, -6
    local dark, wall = {42, 67, 61}, {31, 54, 48}
    local maple, mapleShade, mapleEdge = {129, 77, 55}, {88, 57, 46}, {169, 113, 77}
    local warm, cool = {239, 221, 175}, {222, 206, 165}
    local amber, hintGold = {247, 206, 112}, {255, 232, 148}
    local selectedColor, invalidColor = {165, 212, 178}, {229, 139, 111}
    local ink, pearl = {54, 69, 58}, {255, 238, 191}
    frame(board, "match_shop_frame", 0, 0, 992, 660, dark, {157, 121, 78})
    box(board, "match_shop_inner_l", -465, 0, 3, 626, {94, 105, 80})
    box(board, "match_shop_inner_r", 465, 0, 3, 626, {94, 105, 80})
    box(board, "match_shop_inner_t", 0, 316, 930, 3, {94, 105, 80})
    box(board, "match_shop_inner_b", 0, -316, 930, 3, {94, 105, 80})

    local shop = group(board, "match_shop_illustration", -395, 4, 139, 510)
    local shopName = label(shop, "match_shop_name", "Shanghai Snack Shop", 0, 205, 137, 35, 22, pearl)
    local shopPlace = label(shop, "match_shop_caption", "Shanghai", 0, 175, 136, 26, 15, {180, 183, 133})
    box(shop, "match_shop_window", 0, 13, 110, 192, mapleShade)
    box(shop, "match_shop_window_paper", 0, 13, 100, 179, {203, 149, 92})
    for x = -33, 33, 22 do box(shop, "match_shop_lattice_x_" .. x, x, 13, 3, 179, maple) end
    for y = -62, 92, 22 do box(shop, "match_shop_lattice_y_" .. y, 0, y, 100, 3, maple) end
    box(shop, "match_shop_cornice", 0, 107, 126, 11, mapleShade)
    box(shop, "match_shop_sill", 0, -83, 126, 9, mapleShade)
    box(shop, "match_shop_lantern_cord", -29, 136, 2, 51, {176, 140, 91})
    box(shop, "match_shop_lantern_outer", -29, 114, 35, 39, C.red, true)
    box(shop, "match_shop_lantern_inner", -29, 114, 26, 36, C.coral, true)
    box(shop, "match_shop_lantern_cap", -29, 134, 18, 4, mapleShade)
    box(shop, "match_shop_lantern_base", -29, 95, 18, 4, mapleShade)
    box(shop, "match_shop_lantern_tassel", -29, 88, 3, 10, pearl)
    local districtArt = {}
    districtArt[1] = group(shop, "wukang_street", 0, 9, 95, 128)
    box(districtArt[1], "wukang_building", 0, -15, 62, 77, {148, 72, 53})
    box(districtArt[1], "wukang_roof", 0, 27, 69, 9, wall)
    for row = 1, 3 do
        for col = 1, 4 do
            box(districtArt[1], "wukang_window_" .. row .. "_" .. col,
                -23 + (col - 1) * 15, 12 - (row - 1) * 18, 7, 10, pearl)
        end
    end
    districtArt[2] = group(shop, "yuyuan_bridge", 0, 9, 95, 128)
    box(districtArt[2], "yuyuan_water", 0, -31, 83, 43, {66, 127, 120})
    for i = 1, 4 do box(districtArt[2], "yuyuan_span_" .. i, -33 + (i - 1) * 22,
        -17 + (i % 2) * 11, 27, 8, pearl) end
    box(districtArt[2], "yuyuan_pavilion", 7, 14, 43, 39, {152, 65, 47})
    box(districtArt[2], "yuyuan_roof", 7, 39, 58, 9, wall)
    districtArt[3] = group(shop, "pujiang_ferry", 0, 9, 95, 128)
    box(districtArt[3], "pujiang_water", 0, -35, 86, 42, {57, 112, 115})
    box(districtArt[3], "pujiang_ship", 0, -24, 76, 16, {102, 57, 48})
    box(districtArt[3], "pujiang_cabin", 0, -8, 49, 22, pearl)
    for i = 1, 3 do box(districtArt[3], "pujiang_window_" .. i, -15 + (i - 1) * 15,
        -7, 8, 9, {57, 112, 115}) end
    box(districtArt[3], "pujiang_tower", 22, 25, 6, 58, wall)
    box(districtArt[3], "pujiang_pearl", 22, 25, 18, 18, C.coral, true)
    for _, art in ipairs(districtArt) do visible(art, false) end
    for i, y in ipairs({-121, -151, -178}) do
        local w = 93 - i * 7
        box(shop, "match_shop_steamer_shadow_" .. i, 0, y - 5, w + 4, 23, mapleShade, true)
        box(shop, "match_shop_steamer_rim_" .. i, 0, y, w, 24, mapleEdge, true)
        box(shop, "match_shop_steamer_center_" .. i, 0, y + 4, w - 8, 13, {208, 153, 98}, true)
    end
    label(shop, "match_shop_hot", "Freshly made", 0, -221, 136, 24, 16, pearl)

    local recipes = group(board, "match_recipe_legend", 385, 0, 137, 508)
    box(recipes, "match_recipe_rule", 0, 180, 112, 2, {149, 143, 96})
    label(recipes, "match_recipe_title", "Special matches", 0, 218, 130, 34, 22, pearl)
    local powers = {
        {y = 109, icon = "—", headline = "Match four", note = "Match: sweep line"},
        {y = -33, icon = "All", headline = "Match five", note = "Swap: clear kind"},
    }
    for i, power in ipairs(powers) do
        box(recipes, "match_recipe_medal_" .. i, 0, power.y, 49, 49, i == 1 and C.teal or {140, 92, 137}, true)
        label(recipes, "match_recipe_icon_" .. i, power.icon, 0, power.y + 1, 47, 45, 28, pearl)
        label(recipes, "match_recipe_combo_" .. i, power.headline, 0, power.y - 41, 126, 27, 20, pearl)
        label(recipes, "match_recipe_note_" .. i, power.note, 0, power.y - 66, 130, 25, 15, {180, 183, 133})
    end
    box(recipes, "match_recipe_foot_rule", 0, -150, 112, 2, {149, 143, 96})
    label(recipes, "match_recipe_hint", "Swap neighbors\nMatch three", 0, -192, 130, 65, 16, pearl)

    local tray = group(board, "match_tray", trayX, trayY, span, span)
    box(tray, "match_tray_shadow", 0, -6, span + 29, span + 29, wall)
    box(tray, "match_tray_wood", 0, 0, span + 22, span + 22, mapleShade)
    box(tray, "match_tray_band", 0, 0, span + 15, span + 15, mapleEdge)
    box(tray, "match_tray_bed", 0, 0, span + 4, span + 4, {87, 68, 53})
    for _, x in ipairs({-span / 2 - 8, span / 2 + 8}) do
        for _, y in ipairs({-span / 2 - 8, span / 2 + 8}) do
            box(tray, "match_tray_corner_" .. x .. "_" .. y, x, y, 7, 7, {214, 160, 91}, true)
        end
    end

    local tiles = {}
    local active, press = false, nil
    local phase, age = "idle", 0
    local frameA, frameB, gridRef, dropRef, markRef

    local function boardPosition(index)
        return (index - 1) % 8 + 1, math.floor((index - 1) / 8) + 1
    end

    local function bindCursor(item, eventName, callback)
        local found, kind = pcall(function() return Enum.CursorEventType[eventName] end)
        if not found or not kind then return end
        local listener = function(event)
            if active and S.phase == "ready" and not S.pending then
                local ok, err = pcall(callback, event)
                if not ok then fail(err, "Snack tray input") end
            end
            return false
        end
        local registered = pcall(function() item:AddCursorEventListener(kind, listener) end)
        if registered then bindings[#bindings + 1] = {item, kind, listener} end
    end

    local function readId(event) return event and event.touchId or false end
    local function readPosition(event) return event:GetUIPos() end
    local function finishPress(event)
        if press and press.id == readId(event) then press = nil end
    end

    local function makeHit(index, x, y)
        local item = control("cursor", tray, "tile_" .. index, x, y, tileSize, tileSize)
        item.raycastTarget = false
        bindCursor(item, "CursorDown", function(event)
            local id = readId(event)
            if press and press.id ~= id then return end
            local valid, px, py = pcall(readPosition, event)
            local threshold = 27
            local hasCanvas, width, height = pcall(game.GetUICanvasSize)
            if hasCanvas and type(width) == "number" and type(height) == "number" and width > 0 and height > 0 then
                threshold = threshold * math.min(width / CONFIG.width, height / CONFIG.height)
            end
            press = {tile = index, id = id, revision = S.revision, threshold = threshold}
            if valid and type(px) == "number" and type(py) == "number" then press.x, press.y = px, py end
        end)
        local function drag(event)
            if not press or press.tile ~= index or press.id ~= readId(event) then return end
            press.dragged = true
            if press.sent or S.inputGuard or press.revision ~= S.revision or not press.x or type(onSwipe) ~= "function" then return end
            local valid, xPos, yPos = pcall(readPosition, event)
            if not valid or type(xPos) ~= "number" or type(yPos) ~= "number" then return end
            local dx, dy = xPos - press.x, yPos - press.y
            local absX, absY = math.abs(dx), math.abs(dy)
            if math.max(absX, absY) < press.threshold then return end
            local col, row = boardPosition(index)
            if absX > absY then col = col + (dx > 0 and 1 or -1)
            else row = row + (dy > 0 and -1 or 1) end
            press.sent = true
            if col < 1 or col > 8 or row < 1 or row > 8 then return end
            S.inputGuard = true
            S.revision = S.revision + 1
            onSwipe(index, (row - 1) * 8 + col)
        end
        bindCursor(item, "CursorBeginDrag", drag)
        bindCursor(item, "CursorDrag", drag)
        bindCursor(item, "CursorUp", function(event)
            if press and press.tile == index and press.dragged then drag(event); finishPress(event) end
        end)
        bindCursor(item, "CursorEndDrag", function(event) drag(event); finishPress(event) end)
        bindCursor(item, "CursorExit", function(event)
            if press and not press.dragged then finishPress(event) end
        end)
        bindCursor(item, "CursorCancel", finishPress)
        bindCursor(item, "CursorClick", function(event)
            if not press or press.tile ~= index or press.id ~= readId(event) then return end
            local valid = not press.dragged and not S.inputGuard and press.revision == S.revision
            press = nil
            if not valid then return end
            S.inputGuard = true
            S.revision = S.revision + 1
            onTile(index)
        end)
        return item
    end

    for index = 1, 64 do
        local col, row = boardPosition(index)
        local x, y = (col - 4.5) * tileSize, (4.5 - row) * tileSize
        local name = "match_tile_" .. index
        local floor = (col + row) % 2 == 0 and warm or cool
        tiles[index] = {x = x, y = y, floor = floor, tint = floor,
            base = box(tray, name .. "_face", x, y, tileSize - 3, tileSize - 3, floor)}
    end
    for index, tile in ipairs(tiles) do
        local name = "match_tile_" .. index
        tile.icon = makeMatchIcon(tray, name .. "_icon", tile.x, tile.y, 1)
        tile.medal = label(tile.icon.root, name .. "_special", "", 18, 16, 22, 18, 17, pearl)
        visible(tile.medal, false)
        tile.hit = makeHit(index, tile.x, tile.y)
    end

    local hint = group(tray, "match_hint_arrow", 0, 0, 39, 39)
    box(hint, "match_hint_arrow_background", 0, 0, 37, 37, {140, 98, 43}, true)
    box(hint, "match_hint_arrow_center", 0, 0, 31, 31, hintGold, true)
    local hintGlyph = label(hint, "match_hint_direction", "", 0, 1, 30, 30, 24, ink)
    visible(hint, false)

    local hintFrom, hintTo, hintClock, hintVisible = nil, nil, 0, false
    local moving = {}

    local function place(tile, x, y, scale)
        tile.icon.root:SetAnchoredPosition(x, y)
        tile.icon.root:SetLocalScale(scale, scale, 1)
    end

    local function setEnabled(enabled)
        if active == enabled then return end
        active = enabled
        press = nil
        for _, tile in ipairs(tiles) do tile.hit.raycastTarget = enabled end
    end

    local function render(view)
        if view.shopTitle and shopName.text ~= view.shopTitle then shopName.text = view.shopTitle end
        if view.shopPlace and shopPlace.text ~= view.shopPlace then shopPlace.text = view.shopPlace end
        for index, art in ipairs(districtArt) do visible(art, view.level == index) end
        local nextPhase = view.phase or "idle"
        local nextA, nextB = view.swapA, view.swapB
        local change = phase ~= nextPhase or frameA ~= nextA or frameB ~= nextB
            or gridRef ~= view.grid or dropRef ~= view.drops or markRef ~= view.marks
        if change then
            phase, age, moving = nextPhase, 0, {}
            frameA, frameB, gridRef, dropRef, markRef = nextA, nextB, view.grid, view.drops, view.marks
        end
        for index, tile in ipairs(tiles) do
            local token = view.grid[index]
            local special = token and Match.special(token)
            local kind = token and Match.kind(token) or 0
            local shown = kind > 0 or special == "wild"
            if tile.shown ~= shown then
                tile.shown = shown
                visible(tile.icon.root, shown)
            end
            if shown then paintMatchIcon(tile.icon, kind) end
            if tile.special ~= special then
                tile.special = special
                visible(tile.medal, special == "row" or special == "col")
                if special == "row" or special == "col" then
                    tile.medal.text = special == "row" and "H" or "V"
                    textColor(tile.medal, ink)
                end
            end
            local marked = view.marks and view.marks[index]
            local dropping = view.drops and view.drops[index]
            local swapping = index == nextA or index == nextB
            local tint = tile.floor
            if view.hintA == index or view.hintB == index then tint = hintGold end
            if view.selected == index then tint = selectedColor end
            if marked then tint = amber end
            if swapping and phase == "invalid" then tint = invalidColor end
            if tint ~= tile.tint then
                tile.tint = tint
                paint(tile.base, tint)
            end
            if change then
                local x, y, scale = tile.x, tile.y, 1
                if swapping and (phase == "swap" or phase == "invalid") then
                    local other = tiles[index == nextA and nextB or nextA]
                    if other then
                        if phase == "swap" then x, y = other.x, other.y end
                        moving[#moving + 1] = {tile = tile, dx = other.x - tile.x, dy = other.y - tile.y}
                    end
                elseif phase == "clear" and marked and shown then
                    moving[#moving + 1] = {tile = tile}
                elseif phase == "fall" and dropping and dropping > 0 and shown then
                    local offset = math.min(dropping * tileSize, math.max(0, span / 2 - 28 - tile.y))
                    y, scale = tile.y + offset, offset < 6 and 0.45 or 0.84
                    moving[#moving + 1] = {tile = tile, dy = offset, startScale = scale}
                elseif phase == "shuffle" and shown then
                    scale = 0.65
                    moving[#moving + 1] = {tile = tile, startScale = scale}
                end
                place(tile, x, y, scale)
            end
        end
        local showHint = phase == "idle" and view.hintA ~= nil and view.hintB ~= nil
        local start, target = tiles[view.hintA or 0], tiles[view.hintB or 0]
        if showHint and not (start and target) then showHint = false end
        if showHint and (hintFrom ~= view.hintA or hintTo ~= view.hintB or not hintVisible) then
            hintFrom, hintTo, hintClock = view.hintA, view.hintB, 0
            hint:SetAnchoredPosition((start.x + target.x) / 2, (start.y + target.y) / 2)
            hintGlyph.text = start.x == target.x and (start.y > target.y and "↓" or "↑")
                or (start.x > target.x and "←" or "→")
        end
        if showHint ~= hintVisible then
            hintVisible = showHint
            visible(hint, showHint)
        end
    end

    local durations = {swap = 0.18, clear = 0.23, fall = 0.23, shuffle = 0.23, invalid = 0.18}
    local function update(dt)
        if hintVisible then
            hintClock = (hintClock + dt) % 1.4
            local scale = 1 + math.sin(hintClock / 1.4 * math.pi * 2) * 0.09
            hint:SetLocalScale(scale, scale, 1)
        end
        local duration = durations[phase]
        if not duration or age >= duration or #moving == 0 then return end
        age = math.min(age + dt, duration)
        local progress = age / duration
        for _, sprite in ipairs(moving) do
            local tile, x, y, scale = sprite.tile, sprite.tile.x, sprite.tile.y, 1
            if phase == "swap" then
                local remain = (1 - progress) ^ 2
                x, y = x + sprite.dx * remain, y + sprite.dy * remain
            elseif phase == "invalid" then
                local nudge = 0.24 * math.sin(progress * math.pi)
                x, y = x + sprite.dx * nudge, y + sprite.dy * nudge
            elseif phase == "clear" then
                scale = progress < 0.25 and 1 + progress * 0.46 or 1.12 - (progress - 0.25) * 1.34
            else
                if sprite.dy then y = y + sprite.dy * (1 - progress ^ 2) end
                scale = sprite.startScale + (1 - sprite.startScale) * progress
            end
            place(tile, x, y, scale)
        end
    end

    return {render = render, update = update, setEnabled = setEnabled, drawFood = matchFoodIcon}
end
