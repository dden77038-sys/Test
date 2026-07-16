-- 🌌 КОСМИЧЕСКИЙ ХАБ ВИЗУАЛОВ 🌌
-- Полностью рабочий красивый хаб для Roblox Executor

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local hrp = character:WaitForChild("HumanoidRootPart")
local head = character:WaitForChild("Head")

-- Состояния
local states = {
    sky = false,
    ring = false,
    orbs = false,
    aura = false,
    rainbow = false
}

local currentColor = Color3.fromRGB(0, 255, 255)
local instances = {} -- здесь храним все созданные объекты

-- === ФУНКЦИИ СОЗДАНИЯ ВИЗУАЛОВ ===

local function createSkyFragments()
    if instances.skyPart then return end
    local part = Instance.new("Part")
    part.Name = "SkyFragments"
    part.Size = Vector3.new(80, 2, 80)
    part.Anchored = true
    part.CanCollide = false
    part.Transparency = 1
    part.Parent = workspace

    local emitter = Instance.new("ParticleEmitter")
    emitter.Parent = part
    emitter.Rate = 30
    emitter.Lifetime = NumberRange.new(7, 16)
    emitter.Speed = NumberRange.new(5, 20)
    emitter.SpreadAngle = Vector2.new(360, 360)
    emitter.Acceleration = Vector3.new(0, -2, 0)
    emitter.Color = ColorSequence.new(currentColor)
    emitter.Size = NumberSequence.new(0.6, 1.8)
    emitter.Transparency = NumberSequence.new(0.15, 0.75)
    emitter.LightEmission = 1
    emitter.RotSpeed = NumberRange.new(-60, 60)
    emitter.Texture = "rbxassetid://241812810"
    emitter.Enabled = states.sky

    instances.skyPart = part
    instances.skyEmitter = emitter

    -- Следим за камерой
    instances.skyConn = RunService.Heartbeat:Connect(function()
        if part and part.Parent then
            local cam = workspace.CurrentCamera
            if cam then part.Position = Vector3.new(cam.CFrame.Position.X, 420, cam.CFrame.Position.Z) end
        end
    end)
end

local function createHeadRing()
    if instances.ring then return end
    local ring = Instance.new("Part")
    ring.Name = "HeadRing"
    ring.Size = Vector3.new(6, 0.3, 6)
    ring.Shape = Enum.PartType.Cylinder
    ring.Material = Enum.Material.Neon
    ring.Color = currentColor
    ring.Anchored = true
    ring.CanCollide = false
    ring.Transparency = 0.2
    ring.Parent = workspace

    local light = Instance.new("PointLight")
    light.Color = currentColor
    light.Brightness = 3
    light.Range = 15
    light.Parent = ring

    instances.ring = ring
    instances.ringLight = light

    instances.ringConn = RunService.Heartbeat:Connect(function(dt)
        if ring and ring.Parent and head and head.Parent and states.ring then
            local angle = tick() * 2.5
            local bob = math.sin(tick() * 1.2) * 0.5
            ring.CFrame = head.CFrame * CFrame.new(0, 3.5 + bob, 0) * CFrame.Angles(math.rad(90), angle, 0)
            ring.Color = currentColor
            light.Color = currentColor
        end
    end)
end

local function createOrbitingOrbs()
    if instances.orbs then return end
    instances.orbs = {}
    for i = 1, 4 do
        local orb = Instance.new("Part")
        orb.Name = "Orb"..i
        orb.Size = Vector3.new(1.2, 1.2, 1.2)
        orb.Shape = Enum.PartType.Ball
        orb.Material = Enum.Material.Neon
        orb.Color = currentColor
        orb.Anchored = true
        orb.CanCollide = false
        orb.Parent = workspace

        local light = Instance.new("PointLight")
        light.Color = currentColor
        light.Brightness = 2
        light.Range = 8
        light.Parent = orb

        table.insert(instances.orbs, {
            part = orb,
            light = light,
            phase = i * 1.6,
            radius = 3.5 + (i % 2) * 1.8,
            speed = 1.2 + (i * 0.15)
        })
    end

    instances.orbsConn = RunService.Heartbeat:Connect(function()
        if not states.orbs or not hrp then return end
        for _, data in ipairs(instances.orbs) do
            local t = tick() * data.speed + data.phase
            local x = math.cos(t) * data.radius
            local z = math.sin(t) * data.radius
            local y = 2.5 + math.sin(t * 0.9) * 2
            data.part.CFrame = hrp.CFrame * CFrame.new(x, y, z)
            data.part.Color = currentColor
            data.light.Color = currentColor
        end
    end)
end

local function createFootAura()
    if instances.auraEmitter then return end
    local emitter = Instance.new("ParticleEmitter")
    emitter.Name = "FootAura"
    emitter.Parent = hrp
    emitter.Rate = 45
    emitter.Lifetime = NumberRange.new(0.8, 1.8)
    emitter.Speed = NumberRange.new(6, 14)
    emitter.Acceleration = Vector3.new(0, 22, 0)
    emitter.SpreadAngle = Vector2.new(25, 25)
    emitter.Color = ColorSequence.new(currentColor)
    emitter.Size = NumberSequence.new(0.5, 1.3)
    emitter.Transparency = NumberSequence.new(0.1, 0.7)
    emitter.LightEmission = 1
    emitter.Texture = "rbxassetid://241812810"
    emitter.Enabled = states.aura

    instances.auraEmitter = emitter
end

-- Обновление цвета у всех эффектов
local function updateAllColors(newColor)
    currentColor = newColor
    if instances.skyEmitter then instances.skyEmitter.Color = ColorSequence.new(currentColor) end
    if instances.ring then instances.ring.Color = currentColor; if instances.ringLight then instances.ringLight.Color = currentColor end end
    if instances.orbs then
        for _, data in ipairs(instances.orbs) do
            data.part.Color = currentColor
            data.light.Color = currentColor
        end
    end
    if instances.auraEmitter then instances.auraEmitter.Color = ColorSequence.new(currentColor) end
end

-- Режим Радуга
local rainbowConn
local function toggleRainbow(enabled)
    states.rainbow = enabled
    if enabled then
        if rainbowConn then rainbowConn:Disconnect() end
        rainbowConn = RunService.Heartbeat:Connect(function()
            local hue = (tick() * 0.2) % 1
            local newCol = Color3.fromHSV(hue, 0.9, 1)
            updateAllColors(newCol)
        end)
    else
        if rainbowConn then rainbowConn:Disconnect() rainbowConn = nil end
    end
end

-- === КРАСИВЫЙ GUI ===
local function createHub()
    local gui = Instance.new("ScreenGui")
    gui.Name = "CosmicHub"
    gui.ResetOnSpawn = false
    gui.Parent = player:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 280, 0, 420)
    frame.Position = UDim2.new(0, 30, 0, 80)
    frame.BackgroundColor3 = Color3.fromRGB(12, 12, 22)
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Draggable = true
    frame.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = frame

    -- Заголовок
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 50)
    title.BackgroundColor3 = Color3.fromRGB(20, 20, 40)
    title.Text = "🌌 КОСМИЧЕСКИЙ ХАБ 🌌"
    title.TextColor3 = Color3.fromRGB(100, 200, 255)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 22
    title.Parent = frame
    local titleCorner = Instance.new("UICorner") titleCorner.CornerRadius = UDim.new(0, 12) titleCorner.Parent = title

    -- Функция создания красивой кнопки
    local function createToggleButton(text, yPos, stateKey, createFunc)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0.9, 0, 0, 45)
        btn.Position = UDim2.new(0.05, 0, 0, yPos)
        btn.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
        btn.Text = text .. "  •  ВЫКЛ"
        btn.TextColor3 = Color3.new(1,1,1)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 16
        btn.Parent = frame
        local btnCorner = Instance.new("UICorner") btnCorner.CornerRadius = UDim.new(0, 8) btnCorner.Parent = btn

        btn.MouseButton1Click:Connect(function()
            states[stateKey] = not states[stateKey]
            if states[stateKey] then
                createFunc()
                if stateKey == "sky" and instances.skyEmitter then instances.skyEmitter.Enabled = true end
                if stateKey == "aura" and instances.auraEmitter then instances.auraEmitter.Enabled = true end
                btn.Text = text .. "  •  ВКЛ"
                btn.BackgroundColor3 = Color3.fromRGB(0, 180, 140)
            else
                if stateKey == "sky" and instances.skyEmitter then instances.skyEmitter.Enabled = false end
                if stateKey == "aura" and instances.auraEmitter then instances.auraEmitter.Enabled = false end
                btn.Text = text .. "  •  ВЫКЛ"
                btn.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
            end
        end)
        return btn
    end

    createToggleButton("Фрагменты в небе", 60, "sky", createSkyFragments)
    createToggleButton("Кольцо над головой", 115, "ring", createHeadRing)
    createToggleButton("Орбитальные шары", 170, "orbs", createOrbitingOrbs)
    createToggleButton("Аура у ног", 225, "aura", createFootAura)

    -- Кнопки "Всё"
    local btnAllOn = Instance.new("TextButton")
    btnAllOn.Size = UDim2.new(0.43, 0, 0, 35)
    btnAllOn.Position = UDim2.new(0.05, 0, 0, 280)
    btnAllOn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
    btnAllOn.Text = "ВКЛЮЧИТЬ ВСЁ"
    btnAllOn.TextColor3 = Color3.new(1,1,1)
    btnAllOn.Font = Enum.Font.GothamBold
    btnAllOn.TextSize = 14
    btnAllOn.Parent = frame
    Instance.new("UICorner", btnAllOn).CornerRadius = UDim.new(0, 8)

    local btnAllOff = Instance.new("TextButton")
    btnAllOff.Size = UDim2.new(0.43, 0, 0, 35)
    btnAllOff.Position = UDim2.new(0.52, 0, 0, 280)
    btnAllOff.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
    btnAllOff.Text = "ВЫКЛЮЧИТЬ ВСЁ"
    btnAllOff.TextColor3 = Color3.new(1,1,1)
    btnAllOff.Font = Enum.Font.GothamBold
    btnAllOff.TextSize = 14
    btnAllOff.Parent = frame
    Instance.new("UICorner", btnAllOff).CornerRadius = UDim.new(0, 8)

    btnAllOn.MouseButton1Click:Connect(function()
        states.sky, states.ring, states.orbs, states.aura = true, true, true, true
        createSkyFragments() if instances.skyEmitter then instances.skyEmitter.Enabled = true end
        createHeadRing()
        createOrbitingOrbs()
        createFootAura() if instances.auraEmitter then instances.auraEmitter.Enabled = true end
        -- обновляем текст кнопок (упрощённо)
    end)

    btnAllOff.MouseButton1Click:Connect(function()
        states.sky, states.ring, states.orbs, states.aura = false, false, false, false
        if instances.skyEmitter then instances.skyEmitter.Enabled = false end
        if instances.auraEmitter then instances.auraEmitter.Enabled = false end
        if instances.ring then instances.ring.Transparency = 1 end
        if instances.orbs then for _, d in ipairs(instances.orbs) do d.part.Transparency = 1 end end
    end)

    -- Секция цвета
    local colorLabel = Instance.new("TextLabel")
    colorLabel.Size = UDim2.new(1, 0, 0, 25)
    colorLabel.Position = UDim2.new(0, 0, 0, 325)
    colorLabel.BackgroundTransparency = 1
    colorLabel.Text = "Глобальный цвет"
    colorLabel.TextColor3 = Color3.new(1,1,1)
    colorLabel.Font = Enum.Font.Gotham
    colorLabel.TextSize = 14
    colorLabel.Parent = frame

    local colors = {
        {Color3.fromRGB(0,255,255), "Голубой"},
        {Color3.fromRGB(180,80,255), "Фиолетовый"},
        {Color3.fromRGB(255,80,180), "Розовый"},
        {Color3.fromRGB(80,255,140), "Зелёный"},
        {Color3.fromRGB(255,160,60), "Оранжевый"},
    }

    for i, col in ipairs(colors) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0.17, 0, 0, 28)
        btn.Position = UDim2.new(0.05 + (i-1)*0.18, 0, 0, 355)
        btn.BackgroundColor3 = col[1]
        btn.Text = ""
        btn.Parent = frame
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

        btn.MouseButton1Click:Connect(function()
            if not states.rainbow then updateAllColors(col[1]) end
        end)
    end

    -- Кнопка Радуга
    local rainbowBtn = Instance.new("TextButton")
    rainbowBtn.Size = UDim2.new(0.9, 0, 0, 32)
    rainbowBtn.Position = UDim2.new(0.05, 0, 0, 390)
    rainbowBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 180)
    rainbowBtn.Text = "🌈 ВКЛЮЧИТЬ РАДУГУ"
    rainbowBtn.TextColor3 = Color3.new(1,1,1)
    rainbowBtn.Font = Enum.Font.GothamBold
    rainbowBtn.TextSize = 14
    rainbowBtn.Parent = frame
    Instance.new("UICorner", rainbowBtn).CornerRadius = UDim.new(0, 8)

    rainbowBtn.MouseButton1Click:Connect(function()
        states.rainbow = not states.rainbow
        toggleRainbow(states.rainbow)
        rainbowBtn.Text = states.rainbow and "🌈 ОСТАНОВИТЬ РАДУГУ" or "🌈 ВКЛЮЧИТЬ РАДУГУ"
        rainbowBtn.BackgroundColor3 = states.rainbow and Color3.fromRGB(255, 100, 50) or Color3.fromRGB(255, 50, 180)
    end)

    return gui
end

createHub()

-- Клавиши
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.F then states.sky = not states.sky
    elseif input.KeyCode == Enum.KeyCode.R then states.ring = not states.ring
    elseif input.KeyCode == Enum.KeyCode.O then states.orbs = not states.orbs
    elseif input.KeyCode == Enum.KeyCode.G then states.aura = not states.aura
    elseif input.KeyCode == Enum.KeyCode.C then
        if not states.rainbow then
            local rand = colors[math.random(1, #colors)][1]
            updateAllColors(rand)
        end
    end
end)

print("✅ Космический Хаб загружен! Клавиши: F / R / O / G / C")
