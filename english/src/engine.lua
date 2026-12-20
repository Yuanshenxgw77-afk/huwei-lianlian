-- Pure Lua rules for the Shanghai food orders. Grid keys are row-major, starting at one.
local Match = {
    width = 8, height = 8,
    foods = {"Shengjian buns", "Nanxiang xiaolongbao", "Scallion oil noodles", "Pork chop rice cakes", "Sticky rice roll", "Sweet rice balls"},
    levels = {
        [0] = {name = "Free Play", place = "Shanghai Snack Shop", moves = 0, targets = {},
            tagline = "Unlimited moves. Match Shanghai snacks freely."},
        {name = "Wukang Breakfast", place = "Wukang Road · Morning", moves = 16, targets = {[1] = 5, [5] = 4},
            tagline = "Match buns and rice rolls for the neighbors."},
        {name = "Yu Garden", place = "Yu Garden · Bridge", moves = 21, targets = {[2] = 8, [6] = 7},
            tagline = "Soup dumplings and sweet rice balls are ready."},
        {name = "Night Ferry", place = "Jinling Ferry · Evening", moves = 24, targets = {[1] = 6, [3] = 8, [4] = 8},
            tagline = "The ferry is arriving. Serve one last Shanghai supper."},
    },
}

local BOARD_SIZE = Match.width * Match.height
local TYPES = #Match.foods
local ROW_POWER, COLUMN_POWER, WILD = 10, 20, 30
local MODULUS = 2147483647

function Match.key(x, y)
    return (y - 1) * Match.width + x
end

function Match.position(key)
    return (key - 1) % Match.width + 1, math.floor((key - 1) / Match.width) + 1
end

local function validKey(key)
    return type(key) == "number" and key >= 1 and key <= BOARD_SIZE and key % 1 == 0
end

function Match.neighbor(a, b)
    if not validKey(a) or not validKey(b) then return false end
    local ax, ay = Match.position(a)
    local bx, by = Match.position(b)
    return math.abs(ax - bx) + math.abs(ay - by) == 1
end

function Match.kind(token)
    return (token or 0) % 10
end

function Match.special(token)
    if token == WILD then return "wild" end
    if token and token >= COLUMN_POWER then return "col" end
    if token and token >= ROW_POWER then return "row" end
    return nil
end

local function matchCopy(tableToCopy)
    local copied = {}
    for key, value in pairs(tableToCopy) do copied[key] = value end
    return copied
end

local function matchRandom(state, maximum)
    state.seed = (state.seed * 48271) % MODULUS
    return state.seed % maximum + 1
end

local function matchLength(grid, x, y, dx, dy)
    local kind = Match.kind(grid[Match.key(x, y)])
    if kind == 0 then return 0 end
    local length = 1
    local nextX, nextY = x + dx, y + dy
    while nextX <= Match.width and nextY <= Match.height and Match.kind(grid[Match.key(nextX, nextY)]) == kind do
        length = length + 1
        nextX, nextY = nextX + dx, nextY + dy
    end
    return length
end

local function matchRuns(grid)
    local runs = {}
    for y = 1, Match.height do
        for x = 1, Match.width do
            local key = Match.key(x, y)
            local kind = Match.kind(grid[key])
            if kind ~= 0 then
                if x == 1 or Match.kind(grid[key - 1]) ~= kind then
                    local length = matchLength(grid, x, y, 1, 0)
                    if length >= 3 then runs[#runs + 1] = {first = key, step = 1, length = length, power = ROW_POWER} end
                end
                if y == 1 or Match.kind(grid[key - Match.width]) ~= kind then
                    local length = matchLength(grid, x, y, 0, 1)
                    if length >= 3 then
                        runs[#runs + 1] = {first = key, step = Match.width, length = length, power = COLUMN_POWER}
                    end
                end
            end
        end
    end
    return runs
end

local function matchedThrough(grid, key)
    local kind = Match.kind(grid[key])
    if kind == 0 then return false end
    local x, y = Match.position(key)
    local left, top = x, y
    while left > 1 and Match.kind(grid[Match.key(left - 1, y)]) == kind do left = left - 1 end
    while top > 1 and Match.kind(grid[Match.key(x, top - 1)]) == kind do top = top - 1 end
    return matchLength(grid, left, y, 1, 0) >= 3 or matchLength(grid, x, top, 0, 1) >= 3
end

local function wouldMatch(grid, a, b)
    local first, second = grid[a], grid[b]
    if first == WILD or second == WILD then return true end
    if Match.kind(first) == Match.kind(second) then return false end
    grid[a], grid[b] = second, first
    local valid = matchedThrough(grid, a) or matchedThrough(grid, b)
    grid[a], grid[b] = first, second
    return valid
end

local function addMatchesAt(grid, key, marks)
    local kind = Match.kind(grid[key])
    local x, y = Match.position(key)
    local addedPower = 0
    local left, top = x, y
    while left > 1 and Match.kind(grid[Match.key(left - 1, y)]) == kind do left = left - 1 end
    while top > 1 and Match.kind(grid[Match.key(x, top - 1)]) == kind do top = top - 1 end
    local row = matchLength(grid, left, y, 1, 0)
    local col = matchLength(grid, x, top, 0, 1)
    if row >= 3 then
        for i = left, left + row - 1 do marks[Match.key(i, y)] = true end
        if row >= 4 then addedPower = row end
    end
    if col >= 3 then
        for i = top, top + col - 1 do marks[Match.key(x, i)] = true end
        if col >= 4 then addedPower = math.max(addedPower, col) end
    end
    return addedPower
end

local function rankMove(grid, a, b, goals)
    local first, second = grid[a], grid[b]
    local marks, power = {}, 0
    grid[a], grid[b] = second, first
    if first == WILD or second == WILD then
        local kind = Match.kind(first == WILD and second or first)
        for key = 1, BOARD_SIZE do
            if kind == 0 or Match.kind(grid[key]) == kind then marks[key] = true end
        end
    else
        power = math.max(addMatchesAt(grid, a, marks), addMatchesAt(grid, b, marks))
    end
    local score, counted = power, {}
    for key in pairs(marks) do
        local token = grid[key]
        local kind = Match.kind(token)
        counted[kind] = (counted[kind] or 0) + 1
        score = score + 1
        if counted[kind] <= (goals[kind] or 0) then score = score + 9 end
        if Match.special(token) == "row" or Match.special(token) == "col" then score = score + 5 end
    end
    grid[a], grid[b] = first, second
    return score
end

local function findMove(grid, goals)
    local bestA, bestB, bestScore = nil, nil, -1
    local offsets = {1, Match.width}
    for a = 1, BOARD_SIZE do
        local x, y = Match.position(a)
        for _, distance in ipairs(offsets) do
            local b = a + distance
            if (distance == 1 and x < Match.width) or (distance == Match.width and y < Match.height) then
                if wouldMatch(grid, a, b) then
                    if not goals then return a, b end
                    local score = rankMove(grid, a, b, goals)
                    if score > bestScore then bestA, bestB, bestScore = a, b, score end
                end
            end
        end
    end
    return bestA, bestB
end

local function initialPattern(level)
    local fixed, tutorial = {}, nil
    if level == 1 then
        fixed = {[26] = 2, [27] = 1, [28] = 3, [29] = 1, [30] = 4, [36] = 1}
        tutorial = {36, 28}
    elseif level == 2 then
        fixed = {[25] = 1, [26] = 2, [27] = 2, [28] = 4, [29] = 2, [30] = 3, [36] = 2}
        tutorial = {36, 28}
    end
    return fixed, tutorial
end

local function freshGrid(state, fixed, tutorial)
    while true do
        local grid = matchCopy(fixed)
        for key = 1, BOARD_SIZE do
            if not grid[key] then
                local first = matchRandom(state, TYPES)
                for offset = 0, TYPES - 1 do
                    grid[key] = (first + offset - 1) % TYPES + 1
                    if not matchedThrough(grid, key) then break end
                    grid[key] = nil
                end
                if not grid[key] then break end
            end
        end
        local complete = true
        for key = 1, BOARD_SIZE do
            if not grid[key] then
                complete = false
                break
            end
        end
        if complete and #matchRuns(grid) == 0 then
            if tutorial and wouldMatch(grid, tutorial[1], tutorial[2]) or not tutorial and findMove(grid) then
                return grid
            end
        end
    end
end

function Match.new(levelIndex, seed)
    local level = assert(Match.levels[levelIndex], "unknown food order")
    local state = {
        level = levelIndex, seed = math.floor(tonumber(seed) or 6417 + levelIndex * 97) % (MODULUS - 1) + 1,
        remaining = level.moves, goals = matchCopy(level.targets), score = 0,
        status = "playing", moves = 0, lastCombo = 0,
    }
    local fixed, tutorial = initialPattern(levelIndex)
    state.tutorial = tutorial
    state.grid = freshGrid(state, fixed, tutorial)
    return state
end

function Match.hint(state)
    if state.status ~= "playing" then return nil end
    if state.tutorial then return state.tutorial[1], state.tutorial[2] end
    return findMove(state.grid, state.goals)
end

local function recordFrame(frames, state, kind, combo, properties)
    local frame = properties or {}
    frame.kind, frame.combo = kind, combo
    frame.grid = matchCopy(state.grid)
    frame.goals = matchCopy(state.goals)
    frame.score, frame.remaining = state.score, state.remaining
    frames[#frames + 1] = frame
end

local function normalCell(grid, key)
    return Match.kind(grid[key]) ~= 0 and Match.special(grid[key]) == nil
end

local function runHas(run, key)
    local delta = key - run.first
    return delta >= 0 and delta % run.step == 0 and delta / run.step < run.length
end

local function runAnchor(grid, run, made, a, b)
    if b and runHas(run, b) and not made[b] and normalCell(grid, b) then return b end
    if a and runHas(run, a) and not made[a] and normalCell(grid, a) then return a end
    local middle = math.floor((run.length - 1) / 2)
    for offset = 0, run.length - 1 do
        local key = run.first + (middle + offset) % run.length * run.step
        if not made[key] and normalCell(grid, key) then return key end
    end
    return nil
end

local function runMarks(grid, runs, a, b)
    local marks, made = {}, {}
    table.sort(runs, function(left, right) return left.length > right.length end)
    for _, run in ipairs(runs) do
        for offset = 0, run.length - 1 do marks[run.first + offset * run.step] = true end
        if run.length >= 4 then
            local anchor = runAnchor(grid, run, made, a, b)
            if anchor then made[anchor] = run.length >= 5 and WILD or run.power + Match.kind(grid[anchor]) end
        end
    end
    return marks, made
end

local function blastPowers(grid, marks, made)
    local activated = {}
    local changed = true
    while changed do
        changed = false
        for key = 1, BOARD_SIZE do
            if marks[key] and not made[key] and not activated[key] then
                local power = Match.special(grid[key])
                if power then
                    activated[key] = power
                    if power == "row" or power == "col" then
                        local x, y = Match.position(key)
                        local size = power == "row" and Match.width or Match.height
                        for i = 1, size do
                            local target = power == "row" and Match.key(i, y) or Match.key(x, i)
                            if not marks[target] then
                                marks[target] = true
                                changed = true
                            end
                        end
                    end
                end
            end
        end
    end
    for key in pairs(made) do marks[key] = nil end
    return activated
end

local function clearGrid(state, marks, made, combo)
    local count = 0
    for key in pairs(marks) do
        local kind = Match.kind(state.grid[key])
        if state.goals[kind] and state.goals[kind] > 0 then
            state.goals[kind] = state.goals[kind] - 1
        end
        state.grid[key] = 0
        count = count + 1
    end
    for key, token in pairs(made) do state.grid[key] = token end
    state.score = state.score + count * 100 * combo
end

local function matchGravity(state)
    local drops, grid = {}, state.grid
    for x = 1, Match.width do
        local writeY = Match.height
        for y = Match.height, 1, -1 do
            local token = grid[Match.key(x, y)]
            if token ~= 0 then
                local to = Match.key(x, writeY)
                grid[to] = token
                if y ~= writeY then drops[to] = writeY - y end
                writeY = writeY - 1
            end
        end
        for y = writeY, 1, -1 do
            local key = Match.key(x, y)
            grid[key] = matchRandom(state, TYPES)
            drops[key] = writeY
        end
    end
    return drops
end

local function shuffleGrid(state)
    local grid = matchCopy(state.grid)
    for _ = 1, 80 do
        for i = BOARD_SIZE, 2, -1 do
            local j = matchRandom(state, i)
            grid[i], grid[j] = grid[j], grid[i]
        end
        if #matchRuns(grid) == 0 and findMove(grid) then return grid end
    end
    return freshGrid(state, {})
end

local function wildMarks(grid, a, b)
    local first, second = grid[a], grid[b]
    if first ~= WILD and second ~= WILD then return nil end
    local kind = Match.kind(first == WILD and second or first)
    local marks = {[a] = true, [b] = true}
    for key = 1, BOARD_SIZE do
        if kind == 0 or Match.kind(grid[key]) == kind then marks[key] = true end
    end
    return marks
end

local function completeOrder(goals)
    for _, amount in pairs(goals) do
        if amount > 0 then return false end
    end
    return true
end

function Match.swap(state, a, b)
    if state.status ~= "playing" then return false, "finished" end
    if not Match.neighbor(a, b) then return false, "adjacent" end
    local grid = state.grid
    if not wouldMatch(grid, a, b) then return false, "no_match" end

    local frames, combo = {}, 0
    grid[a], grid[b] = grid[b], grid[a]
    if state.level ~= 0 then state.remaining = state.remaining - 1 end
    state.moves, state.tutorial = state.moves + 1, nil
    recordFrame(frames, state, "swap", 0, {a = a, b = b})

    local wild = wildMarks(grid, a, b)
    local runs = matchRuns(grid)
    while wild or #runs > 0 do
        combo = combo + 1
        local marks, made
        if wild then marks, made = wild, {}
        else marks, made = runMarks(grid, runs, a, b) end
        local activated = blastPowers(grid, marks, made)
        clearGrid(state, marks, made, combo)
        recordFrame(frames, state, "clear", combo, {marks = marks, made = made, activated = activated})
        recordFrame(frames, state, "fall", combo, {drops = matchGravity(state)})
        wild, a, b = nil, nil, nil
        runs = matchRuns(grid)
        if combo >= 32 and #runs > 0 then
            state.grid = shuffleGrid(state)
            recordFrame(frames, state, "shuffle", combo)
            break
        end
    end

    state.lastCombo = combo
    if state.level ~= 0 and completeOrder(state.goals) then state.status = "won"
    elseif state.level ~= 0 and state.remaining == 0 then state.status = "lost"
    elseif not findMove(state.grid) then
        state.grid = shuffleGrid(state)
        recordFrame(frames, state, "shuffle", combo)
    end
    return true, frames
end
