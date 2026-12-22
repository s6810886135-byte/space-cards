-- เกมจับคู่ดวงดาว (โหลดรูปและข้อความจาก GitHub ไม่ต้องแก้อะไร)
local BASE = "https://raw.githubusercontent.com/s6810886135-byte/space-cards/main/"
local DIR = system.TemporaryDirectory
local W, H, CX = display.contentWidth, display.contentHeight, display.contentCenterX
local CYAN, PINK, GOLD = { 0.37, 0.95, 1 }, { 1, 0.35, 0.8 }, { 1, 0.82, 0.3 }

display.setStatusBar(display.HiddenStatusBar)
math.randomseed(os.time())

local bg = display.newRect(CX, display.contentCenterY, W + 100, H + 200)
bg:setFillColor({ type = "gradient", color1 = { 0.17, 0.07, 0.33 }, color2 = { 0.02, 0.03, 0.11 }, direction = "down" })
for i = 1, 70 do
    local star = display.newCircle(math.random(W), math.random(H), math.random(5, 15) / 10)
    transition.blink(star, { time = math.random(1500, 4000) })
end

local sounds = {}
for _, n in ipairs({ "tap", "match", "wrong", "win" }) do
    sounds[n] = audio.loadSound(n .. ".wav")
end
local function play(n)
    if sounds[n] then audio.play(sounds[n]) end
end

local planets, scene = {}, nil
local showHome, startGame, showWin

local function clear()
    if scene then transition.cancel("scene") end
    display.remove(scene)
    scene = display.newGroup()
end

local function text(str, y, size, color, bold, x, width)
    local t = display.newText({ parent = scene, text = str, x = x or CX, y = y, width = width,
        font = bold and native.systemFontBold or native.systemFont, fontSize = size, align = "center" })
    t:setFillColor(unpack(color or { 1, 1, 1 }))
    return t
end

local function picture(id, x, y, size, parent)
    local p = display.newImageRect(parent or scene, "p" .. id .. ".png", DIR, size, size)
    p.x, p.y = x, y
    return p
end

local function button(label, y, color, onTap)
    local r = display.newRoundedRect(scene, CX, y, 240, 46, 23)
    r:setFillColor(unpack(color))
    text(label, y, 18, { 0.05, 0.03, 0.15 }, true)
    r:addEventListener("tap", function() play("tap") timer.performWithDelay(10, onTap) return true end)
end

function showHome()
    clear()
    text("จับคู่ดวงดาว", 70, 36, GOLD, true)
    text("เปิดการ์ดหาดาวที่เหมือนกันให้ครบ 6 คู่", 112, 14, CYAN)
    local hero = picture(8, CX, 270, 240)
    transition.to(hero, { tag = "scene", y = 282, time = 2000, iterations = -1, transition = easing.continuousLoop })
    button("เริ่มเล่น", 450, CYAN, startGame)
    text("ศิวกร ทิพย์ธัญญา  6810886135", 530, 13, { 0.7, 0.7, 0.9 })
end

function startGame()
    clear()
    local ids, deck = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 }, {}
    for i = 1, 6 do
        local id = table.remove(ids, math.random(#ids))
        deck[#deck + 1], deck[#deck + 2] = id, id
    end
    for i = #deck, 2, -1 do
        local j = math.random(i)
        deck[i], deck[j] = deck[j], deck[i]
    end

    local moves, found, first, busy = 0, 0, nil, false
    local score = text("เปิดไป 0 ครั้ง", 30, 18, CYAN, true)
    local info = text("แตะการ์ดเพื่อเริ่ม", 505, 14, nil, false, CX, W - 30)

    local function flip(card, open)
        transition.to(card, { tag = "scene", xScale = 0.05, time = 110, onComplete = function()
            card.face.isVisible, card.back.isVisible = open, not open
            transition.to(card, { tag = "scene", xScale = 1, time = 110 })
        end })
    end

    local function onTap(event)
        local card = event.target
        if busy or card.open then return true end
        card.open = true
        play("tap")
        flip(card, true)
        if not first then
            first = card
            return true
        end
        moves, busy = moves + 1, true
        score.text = "เปิดไป " .. moves .. " ครั้ง"
        local a, b = first, card
        first = nil
        timer.performWithDelay(700, function()
            if not (a.parent and b.parent) then return end
            if a.id == b.id then
                found = found + 1
                play("match")
                local p = planets[a.id]
                info.text = p.name .. "  (พลัง " .. p.power .. ")\n" .. p.desc
                a.frame:setStrokeColor(unpack(GOLD))
                b.frame:setStrokeColor(unpack(GOLD))
                system.vibrate()
                if found == 6 then
                    timer.performWithDelay(1500, function() showWin(moves, a.id) end)
                end
            else
                play("wrong")
                a.open, b.open = false, false
                flip(a, false)
                flip(b, false)
            end
            busy = false
        end)
        return true
    end

    for i, id in ipairs(deck) do
        local card = display.newGroup()
        scene:insert(card)
        card.x = 60 + ((i - 1) % 3) * 100
        card.y = 110 + math.floor((i - 1) / 3) * 106
        card.id = id
        card.frame = display.newRoundedRect(card, 0, 0, 90, 98, 12)
        card.frame:setFillColor(0.09, 0.08, 0.25)
        card.frame.strokeWidth = 3
        card.frame:setStrokeColor(unpack(PINK))
        card.face = picture(id, 0, 0, 82, card)
        card.face.isVisible = false
        card.back = display.newText(card, "?", 0, 0, native.systemFontBold, 40)
        card.back:setFillColor(unpack(CYAN))
        card:addEventListener("tap", onTap)
    end
end

function showWin(moves, id)
    clear()
    play("win")
    text("ชนะแล้ว!", 70, 40, GOLD, true)
    text("เก็บครบ 6 คู่ใน " .. moves .. " ครั้ง", 118, 18, CYAN, true)
    picture(id, CX, 250, 200)
    local p = planets[id]
    text(p.name .. "\n" .. p.desc, 390, 15, nil, false, CX, W - 40)
    button("เล่นอีกครั้ง", 465, CYAN, startGame)
    button("กลับหน้าหลัก", 522, PINK, showHome)
end

local function load(id)
    if id > 10 then return showHome() end
    clear()
    text("กำลังโหลดดวงดาว " .. id .. "/10", H / 2, 18, CYAN, true)

    local function fail(file, status)
        clear()
        text("โหลด " .. file .. " ไม่ได้ (" .. tostring(status) .. ")\nตรวจอินเทอร์เน็ต", H / 2 - 50, 16, nil, false, CX, W - 40)
        button("ลองใหม่", H / 2 + 30, CYAN, function() load(id) end)
    end

    network.request(BASE .. id .. ".txt", "GET", function(e)
        if e.isError or e.status ~= 200 then return fail(id .. ".txt", e.status) end
        local lines = {}
        for line in e.response:gmatch("[^\r\n]+") do lines[#lines + 1] = line end
        planets[id] = { name = lines[1], power = lines[2], desc = lines[3] or "" }

        network.download(BASE .. id .. ".png", "GET", function(d)
            if not d.isError and d.phase ~= "ended" then return end
            if d.isError or d.status ~= 200 then return fail(id .. ".png", d.status) end
            load(id + 1)
        end, "p" .. id .. ".png", DIR)
    end)
end

load(1)
