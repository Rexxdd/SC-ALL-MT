------------------------------------------------
-- ALL MT
-- By RezzCrazy6 (razennn04)
------------------------------------------------

local success, Rayfield = pcall(function()
    return loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
end)

if not success or not Rayfield then
    warn("Rayfield gagal di-load.")
    return
end

------------------------------------------------
-- Window
------------------------------------------------
local Window = Rayfield:CreateWindow({
    Name = "🌋 SC ALL MT 🌋",
    LoadingTitle = "Booting the Library",
    LoadingSubtitle = "By razennn04",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "BootingHubConfigs",
        FileName = "Config"
    },
    KeySystem = false
})

------------------------------------------------
-- Pesan untuk Pengguna
------------------------------------------------
Rayfield:Notify({
    Title = "📢 Catatan Penting",
    Content = "Halo pengguna 👋\n\n⚠ Script ini masih tahap percobaan, jadi mohon maaf kalau ada bug atau error.\n\n✨ Terima kasih sudah mencoba, semoga bermanfaat!\n\nSalam hangat dari pembuat ❤",
    Duration = 10
})

------------------------------------------------
-- Services
------------------------------------------------
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local LocalPlayer = Players.LocalPlayer
local vu = game:GetService("VirtualUser")

------------------------------------------------
-- MAIN TAB
------------------------------------------------
local MainTab = Window:CreateTab("🔥 Main 🔥")

-- Infinite Jump
local infiniteJump = false
MainTab:CreateToggle({
    Name = "🐸 Infinite Jump 🐸",
    CurrentValue = false,
    Callback = function(val)
        infiniteJump = val
        Rayfield:Notify({
            Title = "🐸 Infinite Jump",
            Content = val and "Infinite Jump Activated ✅" or "Infinite Jump Disabled ⏹",
            Duration = 3
        })
    end
})
UserInputService.JumpRequest:Connect(function()
    if infiniteJump and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
        LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):ChangeState("Jumping")
    end
end)

-- Fly
local flyEnabled = false
local flySpeed = 60
local bv, bg
local function startFly()
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(9e4, 9e4, 9e4)
    bv.Parent = hrp
    bg = Instance.new("BodyGyro")
    bg.MaxTorque = Vector3.new(9e4, 9e4, 9e4)
    bg.Parent = hrp
    RunService.Heartbeat:Connect(function()
        if flyEnabled and hrp and bv and bg then
            local cam = workspace.CurrentCamera.CFrame
            local move = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0,1,0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then move -= Vector3.new(0,1,0) end
            bv.Velocity = move * flySpeed
            bg.CFrame = cam
        end
    end)
end
local function stopFly()
    if bv then bv:Destroy() bv=nil end
    if bg then bg:Destroy() bg=nil end
end
MainTab:CreateToggle({
    Name = "🕊 Fly 🕊",
    CurrentValue = false,
    Callback = function(val)
        flyEnabled = val
        if val then
            startFly()
            Rayfield:Notify({Title="🕊 Fly", Content="Fly Mode ON ✅", Duration=3})
        else
            stopFly()
            Rayfield:Notify({Title="🕊 Fly", Content="Fly Mode OFF ⏹", Duration=3})
        end
    end
})

-- NoClip
local noClip = false
RunService.Stepped:Connect(function()
    if noClip and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end
end)
MainTab:CreateToggle({
    Name = "👻 NoClip 👻",
    CurrentValue = false,
    Callback = function(val)
        noClip = val
        Rayfield:Notify({
            Title = "👻 NoClip",
            Content = val and "NoClip Activated ✅" or "NoClip Disabled ⏹",
            Duration = 3
        })
    end
})

-- WalkSpeed
local savedWalk = 16
MainTab:CreateSlider({
    Name = "🏃 WalkSpeed 💨",
    Range = {16, 200},
    Increment = 1,
    CurrentValue = 16,
    Callback = function(val)
        savedWalk = val
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
            LocalPlayer.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = val
        end
        Rayfield:Notify({
            Title = "🏃 WalkSpeed",
            Content = "Speed set to " .. val .. " 💨",
            Duration = 3
        })
    end
})
LocalPlayer.CharacterAdded:Connect(function(char)
    char:WaitForChild("Humanoid").WalkSpeed = savedWalk
end)

------------------------------------------------
-- TELEPORT TAB
------------------------------------------------
local TeleportTab = Window:CreateTab("🎯 Teleport 🎯")
local cps = {}
local cpCount = 0
local currentIndex = 0
local autoTP = false
local delayTime = 2

local function createCPButton(index, cframe)
    TeleportTab:CreateButton({
        Name = "📍 Teleport to CP" .. index,
        Callback = function()
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                LocalPlayer.Character.HumanoidRootPart.CFrame = cframe + Vector3.new(0, 2, 0)
                Rayfield:Notify({
                    Title = "📍 Teleport",
                    Content = "Teleported to CP" .. index .. " ✅",
                    Duration = 3
                })
            end
        end
    })
end

TeleportTab:CreateButton({
    Name = "💾 Save Checkpoint 💾",
    Callback = function()
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            cpCount += 1
            cps[cpCount] = LocalPlayer.Character.HumanoidRootPart.CFrame
            createCPButton(cpCount, cps[cpCount])
            Rayfield:Notify({
                Title = "💾 Checkpoint Saved",
                Content = "CP" .. cpCount .. " created 🎯",
                Duration = 3
            })
        end
    end
})

TeleportTab:CreateToggle({
    Name = "♻ Auto Teleport Loop ♻",
    CurrentValue = false,
    Callback = function(val)
        autoTP = val
        if val then
            Rayfield:Notify({Title="♻ Auto TP", Content="Started ✅", Duration=3})
            task.spawn(function()
                while autoTP do
                    if cpCount > 0 then
                        currentIndex += 1
                        if currentIndex > cpCount then currentIndex = 1 end
                        local targetCP = cps[currentIndex]
                        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and targetCP then
                            LocalPlayer.Character.HumanoidRootPart.CFrame = targetCP + Vector3.new(0,2,0)
                        end
                    end
                    task.wait(delayTime)
                end
            end)
        else
            Rayfield:Notify({Title="♻ Auto TP", Content="Stopped ⏹", Duration=3})
        end
    end
})

TeleportTab:CreateSlider({
    Name = "⏳ Delay (seconds) ⏳",
    Range = {1 , 10},
    Increment = 1,
    CurrentValue = 2,
    Callback = function(val)
        delayTime = val
        Rayfield:Notify({
            Title = "⏳ Auto TP Delay",
            Content = "Delay set to " .. val .. "s ⏱",
            Duration = 3
        })
    end
})

------------------------------------------------
-- UTILITY TAB
------------------------------------------------
local UtilityTab = Window:CreateTab("🛠 Utility 🛠")

-- ESP Player
local esp = false
local function toggleESP(val)
    esp = val
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then
            if val then
                if not p.Character.Head:FindFirstChild("ESP") then
                    local billboard = Instance.new("BillboardGui", p.Character.Head)
                    billboard.Name = "ESP"
                    billboard.AlwaysOnTop = true
                    billboard.Size = UDim2.new(0, 100, 0, 50)
                    local label = Instance.new("TextLabel", billboard)
                    label.Size = UDim2.new(1, 0, 1, 0)
                    label.BackgroundTransparency = 1
                    label.Text = p.Name
                    label.TextColor3 = Color3.new(1, 0, 0)
                end
            else
                if p.Character.Head:FindFirstChild("ESP") then
                    p.Character.Head.ESP:Destroy()
                end
            end
        end
    end
    Rayfield:Notify({
        Title = "👀 ESP Player",
        Content = val and "ESP Activated ✅" or "ESP Disabled ⏹",
        Duration = 3
    })
end
UtilityTab:CreateToggle({
    Name = "👀 ESP Player 👀",
    CurrentValue = false,
    Callback = toggleESP
})

-- FullBright
UtilityTab:CreateToggle({
    Name = "🌚 FullBright 🌝",
    CurrentValue = false,
    Callback = function(val)
        if val then
            game.Lighting.Ambient = Color3.new(1, 1, 1)
            game.Lighting.Brightness = 2
        else
            game.Lighting.Ambient = Color3.new(0.5, 0.5, 0.5)
            game.Lighting.Brightness = 1
        end
        Rayfield:Notify({
            Title = "🌚 FullBright",
            Content = val and "FullBright ON ✅" or "FullBright OFF ⏹",
            Duration = 3
        })
    end
})

-- Anti AFK
local antiAFK = false
UtilityTab:CreateToggle({
    Name = "⚡ Anti AFK 🛡",
    CurrentValue = false,
    Callback = function(val)
        antiAFK = val
        if val then
            Rayfield:Notify({
                Title = "⚡ Anti AFK",
                Content = "Anti AFK Activated ✅",
                Duration = 4
            })
            task.spawn(function()
                while antiAFK do
                    LocalPlayer.Idled:Wait()
                    vu:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
                    task.wait(1)
                    vu:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
                    Rayfield:Notify({
                        Title = "⚡ Anti AFK",
                        Content = "AFK prevented! 💤👌",
                        Duration = 2
                    })
                end
            end)
        else
            Rayfield:Notify({
                Title = "⚡ Anti AFK",
                Content = "Anti AFK Deactivated ⏹",
                Duration = 4
            })
        end
    end
})

-- Infinite Yield
UtilityTab:CreateButton({
    Name = "🧾 Infinite Yield 🧾",
    Callback = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))()
        Rayfield:Notify({
            Title = "🧾 Infinite Yield",
            Content = "Infinite Yield Loaded ✅",
            Duration = 4
        })
    end
})

-- Rejoin
UtilityTab:CreateButton({
    Name = "🔄 Rejoin 🔄",
    Callback = function()
        Rayfield:Notify({
            Title = "🔄 Rejoin",
            Content = "Rejoining server... 🔃",
            Duration = 3
        })
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
    end
})

------------------------------------------------
-- Hide UI (Key: N)
------------------------------------------------
UserInputService.InputBegan:Connect(function(input, gpe)
    if not gpe and input.KeyCode == Enum.KeyCode.N then
        Window:Toggle()
        Rayfield:Notify({
            Title = "🖥 UI",
            Content = "UI Toggled with N 🔘",
            Duration = 3
        })
    end
end)