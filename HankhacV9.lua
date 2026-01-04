-- // CHỜ GAME TẢI XONG MỚI CHẠY (FIX LỖI CRASH/KHÔNG HIỆN)
repeat task.wait() until game:IsLoaded()

-- // XÓA UI CŨ NẾU CÓ (TRÁNH BỊ KẸT)
pcall(function()
    if game.CoreGui:FindFirstChild("Rayfield") then
        game.CoreGui.Rayfield:Destroy()
    end
end)

-- // LOAD THƯ VIỆN (CÓ BACKUP LINK)
local Rayfield
local success, result = pcall(function()
    Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
end)

if not success or not Rayfield then
    -- Nếu link trên lỗi, dùng link dự phòng từ GitHub gốc
    Rayfield = loadstring(game:HttpGet('https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/main/source.lua'))()
end

local Window = Rayfield:CreateWindow({
   Name = "Han Khac Hub | Full Feature (Fixed)",
   LoadingTitle = "Đang tải Script...",
   LoadingSubtitle = "by Han Khac",
   ConfigurationSaving = {
      Enabled = false
   },
   KeySystem = false -- Tắt Key System để vào thẳng
})

-- // BIẾN GLOBAL
_G.FastAttack = true
_G.KillTrial = false 
_G.UseSkill = false  
_G.AutoTrial = false 
_G.SelectRace = "Human" 

-- // CÁC TAB
local MainTab = Window:CreateTab("Main Farm", 4483362458) 
local TrialTab = Window:CreateTab("Trial Mode", 4483362458)
local TeleportTab = Window:CreateTab("Teleport", 4483362458)

-------------------------------------------------------------------
-- TAB: MAIN FARM (SUPER FAST ATTACK)
-------------------------------------------------------------------

MainTab:CreateToggle({
   Name = "Super Fast Attack (Tầm xa 300)",
   CurrentValue = true,
   Flag = "FastAttack",
   Callback = function(Value)
      _G.FastAttack = Value
   end,
})

-------------------------------------------------------------------
-- TAB: TRIAL MODE 
-------------------------------------------------------------------

TrialTab:CreateSection("PVP Mode (Săn người)")

TrialTab:CreateToggle({
   Name = "Auto Kill Player Trial (Y > 2000)",
   CurrentValue = false,
   Flag = "KillTrial",
   Callback = function(Value)
      _G.KillTrial = Value
   end,
})

TrialTab:CreateToggle({
   Name = "Spam Skill khi Kill Player",
   CurrentValue = false,
   Flag = "UseSkill",
   Callback = function(Value)
      _G.UseSkill = Value
   end,
})

TrialTab:CreateSection("PvE Mode (Làm ải Tộc)")

TrialTab:CreateDropdown({
   Name = "Chọn Tộc (Race)",
   Options = {"Human", "Ghoul", "Cyborg", "Angel", "Mink", "Fish"},
   CurrentOption = "Human",
   Flag = "RaceSelect",
   Callback = function(Option)
      _G.SelectRace = Option[1]
   end,
})

TrialTab:CreateToggle({
   Name = "Auto Complete Trial (Tự làm ải)",
   CurrentValue = false,
   Flag = "AutoTrial",
   Callback = function(Value)
      _G.AutoTrial = Value
      if Value then
          Rayfield:Notify({Title = "Bắt đầu", Content = "Đang chạy Trial tộc: " .. _G.SelectRace, Duration = 3})
      else
          local char = game.Players.LocalPlayer.Character
          if char and char:FindFirstChild("HumanoidRootPart") then
              char.HumanoidRootPart.Anchored = false
              if char.HumanoidRootPart:FindFirstChild("TrialVelocity") then
                  char.HumanoidRootPart.TrialVelocity:Destroy()
              end
          end
      end
   end,
})

TrialTab:CreateButton({
   Name = "Bay đến Cửa Tộc",
   Callback = function()
      local Player = game.Players.LocalPlayer
      if Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
          Player.Character.HumanoidRootPart.CFrame = CFrame.new(28282, 14891, 102)
      end
   end,
})

-------------------------------------------------------------------
-- TAB: TELEPORT (TWEEN 350)
-------------------------------------------------------------------

TeleportTab:CreateButton({
   Name = "TP Great Tree (Tween Speed 350)",
   Callback = function()
      local Player = game.Players.LocalPlayer
      if Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
          local Root = Player.Character.HumanoidRootPart
          local TargetCFrame = CFrame.new(2655, 2197, -12076)
          
          local Distance = (Root.Position - TargetCFrame.Position).Magnitude
          local Speed = 350 
          local Time = Distance / Speed
          
          local TweenService = game:GetService("TweenService")
          local TweenInfo = TweenInfo.new(Time, Enum.EasingStyle.Linear)
          local Tween = TweenService:Create(Root, TweenInfo, {CFrame = TargetCFrame})
          
          Rayfield:Notify({Title = "Teleport", Content = "Đang bay đến Great Tree...", Duration = 3})
          
          local NoclipConnection
          NoclipConnection = game:GetService("RunService").Stepped:Connect(function()
              if Player.Character then
                  for _, v in pairs(Player.Character:GetDescendants()) do
                      if v:IsA("BasePart") then v.CanCollide = false end
                  end
              end
          end)
          
          Tween:Play()
          
          Tween.Completed:Connect(function()
              if NoclipConnection then NoclipConnection:Disconnect() end
              Rayfield:Notify({Title = "Hoàn tất", Content = "Đã đến Great Tree!", Duration = 3})
          end)
      end
   end,
})

-------------------------------------------------------------------
-- // LOGIC 1: SUPER FAST ATTACK
-------------------------------------------------------------------

task.spawn(function()
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Players = game:GetService("Players")
    local Player = Players.LocalPlayer
    
    local RegisterAttack = ReplicatedStorage.Modules.Net:WaitForChild("RE/RegisterAttack")
    local RegisterHit = ReplicatedStorage.Modules.Net:WaitForChild("RE/RegisterHit")

    local function IsAlive(model)
        return model and model:FindFirstChild("Humanoid") and model.Humanoid.Health > 0
    end

    while task.wait() do 
        if _G.FastAttack then
            pcall(function()
                local Enemies = workspace:FindFirstChild("Enemies")
                local TargetList = {}
                local BasePart = nil

                for _, v in pairs(Enemies:GetChildren()) do
                    if IsAlive(v) and v:FindFirstChild("Head") and (v.Head.Position - Player.Character.Head.Position).Magnitude < 300 then
                        table.insert(TargetList, {v, v.Head})
                        BasePart = v.Head
                    end
                end

                if BasePart and #TargetList > 0 then
                    RegisterAttack:FireServer(0)
                    RegisterHit:FireServer(BasePart, TargetList)
                    RegisterAttack:FireServer(0)
                    RegisterHit:FireServer(BasePart, TargetList)
                end
            end)
        end
    end
end)

-------------------------------------------------------------------
-- // LOGIC 2: KILL PLAYER
-------------------------------------------------------------------

task.spawn(function()
    local Players = game:GetService("Players")
    local Player = Players.LocalPlayer
    local VIM = game:GetService("VirtualInputManager")

    while task.wait(0.2) do
        if _G.KillTrial then
            pcall(function()
                for _, v in pairs(Players:GetPlayers()) do
                    if v ~= Player and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
                        if v.Character.HumanoidRootPart.Position.Y > 2000 and v.Character.Humanoid.Health > 0 then
                            for _, tool in pairs(Player.Backpack:GetChildren()) do
                                if tool:IsA("Tool") and tool.ToolTip == "Melee" then
                                    Player.Character.Humanoid:EquipTool(tool)
                                end
                            end
                            Player.Character.HumanoidRootPart.CFrame = v.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
                            
                            if _G.UseSkill then
                                VIM:SendKeyEvent(true, "Z", false, game)
                                task.wait()
                                VIM:SendKeyEvent(true, "X", false, game)
                                task.wait()
                                VIM:SendKeyEvent(true, "C", false, game) 
                            end
                        end
                    end
                end
            end)
        end
    end
end)

-------------------------------------------------------------------
-- // LOGIC 3: AUTO COMPLETE TRIAL
-------------------------------------------------------------------

local function GetTrialEnemy(name)
    for _, v in pairs(workspace.Enemies:GetChildren()) do
        if v.Name:find(name) and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
            return v
        end
    end
    return nil
end

local function HoldPosition(CFramePos)
    local Player = game.Players.LocalPlayer
    if not Player.Character or not Player.Character:FindFirstChild("HumanoidRootPart") then return end
    local Root = Player.Character.HumanoidRootPart
    Root.CFrame = CFramePos
    if not Root:FindFirstChild("TrialVelocity") then
        local vel = Instance.new("BodyVelocity")
        vel.Name = "TrialVelocity"
        vel.Parent = Root
        vel.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        vel.Velocity = Vector3.new(0, 0, 0)
    end
end

local function SpamAllSkills()
    local VIM = game:GetService("VirtualInputManager")
    local keys = {"Z", "X", "C", "V"}
    for _, key in ipairs(keys) do
        VIM:SendKeyEvent(true, key, false, game)
        task.wait()
        VIM:SendKeyEvent(false, key, false, game)
    end
end

local function CycleTools()
    local Player = game.Players.LocalPlayer
    local toolTypes = {"Melee", "Sword", "Gun"}
    for _, tType in pairs(toolTypes) do
        local tool = nil
        for _, t in pairs(Player.Backpack:GetChildren()) do
            if t.ToolTip == tType then tool = t break end
        end
        if tool then
            Player.Character.Humanoid:EquipTool(tool)
            SpamAllSkills()
        end
    end
end

task.spawn(function()
    local Player = game.Players.LocalPlayer
    while task.wait(0.1) do
        if _G.AutoTrial then
            pcall(function()
                local Root = Player.Character.HumanoidRootPart
                
                -- HUMAN
                if _G.SelectRace == "Human" then
                    local Boss = nil
                    for _, v in pairs(workspace.Enemies:GetChildren()) do
                        if v.Humanoid.MaxHealth > 50000 and v.Humanoid.Health > 0 then 
                            Boss = v break 
                        end
                    end
                    if Boss then Root.CFrame = Boss.HumanoidRootPart.CFrame * CFrame.new(0, 5, 0)
                    else _G.AutoTrial = false end

                -- GHOUL
                elseif _G.SelectRace == "Ghoul" then
                    local found = false
                    for _, v in pairs(workspace.Enemies:GetChildren()) do
                        if v:FindFirstChild("HumanoidRootPart") and v.Humanoid.Health > 0 and (v.HumanoidRootPart.Position - Root.Position).Magnitude < 500 then
                            found = true
                            v.HumanoidRootPart.CFrame = Root.CFrame * CFrame.new(0, 0, -5)
                            v.HumanoidRootPart.CanCollide = false
                            HoldPosition(v.HumanoidRootPart.CFrame * CFrame.new(0, 15, 0))
                        end
                    end
                    if not found then _G.AutoTrial = false end

                -- CYBORG
                elseif _G.SelectRace == "Cyborg" then
                    if not Root:FindFirstChild("TrialVelocity") then
                        HoldPosition(Root.CFrame * CFrame.new(0, 150, 0))
                    end

                -- ANGEL
                elseif _G.SelectRace == "Angel" then
                    local King = workspace:FindFirstChild("King", true) or workspace.Map:FindFirstChild("King", true)
                    if King and King:FindFirstChild("HumanoidRootPart") then
                        Root.CFrame = King.HumanoidRootPart.CFrame
                    end

                -- MINK
                elseif _G.SelectRace == "Mink" then
                    for _, part in pairs(Player.Character:GetDescendants()) do
                        if part:IsA("BasePart") then part.CanCollide = false end
                    end
                    local FinishPoint = workspace:FindFirstChild("FinishPoint", true)
                    if FinishPoint then
                        Root.CFrame = CFrame
