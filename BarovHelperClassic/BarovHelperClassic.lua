local addonName = ...
local f = CreateFrame("Frame")
local modelsShown = false
local settings = {
    posX = 0,
    posY = 0,
    scale = 1
}

-- Load saved settings
f:RegisterEvent("ADDON_LOADED")
f:SetScript("OnEvent", function(self, event, name)
    if name == addonName then
        if not BarovHelperSettings then
            BarovHelperSettings = CopyTable(settings)
        end
        settings = BarovHelperSettings
        CreateUI()
    end
end)

-- Create UI elements
local masterFrame, refModel, targetModel

function CreateUI()
    masterFrame = CreateFrame("Frame", "BarovMasterFrame", UIParent)
    masterFrame:SetSize(300, 300)
    masterFrame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", settings.posX, settings.posY)
    masterFrame:SetMovable(true)
    masterFrame:EnableMouse(true)
    masterFrame:RegisterForDrag("LeftButton")
    masterFrame:SetScript("OnDragStart", masterFrame.StartMoving)
    masterFrame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, _, x, y = self:GetPoint()
        settings.posX, settings.posY = x, y
    end)
    masterFrame:Hide()

    refModel = CreateFrame("PlayerModel", nil, masterFrame)
    refModel:SetPoint("LEFT", masterFrame, "LEFT", 0, 0)

    targetModel = CreateFrame("PlayerModel", nil, masterFrame)
    targetModel:SetPoint("LEFT", refModel, "RIGHT", 0, 0)

    SetModelScale(settings.scale)
end

function SetModelScale(scale)
    local scaleFactor = 1 + 0.2 * (scale - 1)
    local baseSize = 150
    local size = baseSize * scaleFactor
    refModel:SetSize(size, size * 2)
    targetModel:SetSize(size, size * 2)
    masterFrame:SetSize(size * 2, size * 2)
end

function SetModelUnitFrozen(model, unit)
    model:SetUnit(unit)
    model:FreezeAnimation(0, 0, 0)
    model:SetPosition(0, 0, 0)

end

function UpdateModels()
    if not UnitExists("target") then
        print("BarovHelperClassic: You must target a unit first.")
        return
    end
    SetModelUnitFrozen(refModel, "target")
    SetModelUnitFrozen(targetModel, "target")
end

SLASH_BAROVHELPER1 = "/bh"
SlashCmdList["BAROVHELPER"] = function(msg)
    local args = {}
    for word in msg:gmatch("%S+") do table.insert(args, word) end

    if #args == 0 then
        if not masterFrame then return end
        if masterFrame:IsShown() then
            masterFrame:Hide()
            modelsShown = false
        else
            if not UnitExists("target") then
                print("BarovHelperClassic: You must target a unit first.")
                return
            end
            UpdateModels()
            masterFrame:Show()
            modelsShown = true
        end
    elseif args[1] == "scale" then
        local n = tonumber(args[2])
        if not n or n < 1 or n > 10 or n ~= math.floor(n) then
            print("BarovHelperClassic: Scale must be an integer between 1 and 10.")
            return
        end
        settings.scale = n
        SetModelScale(n)
    elseif args[1] == "reset" then
        settings.posX = 0
        settings.posY = 0
        settings.scale = 1
        SetModelScale(1)
        masterFrame:ClearAllPoints()
        masterFrame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", settings.posX, settings.posY)
        print("BarovHelperClassic: Position and scale reset to defaults.")
    elseif args[1] == "help" then
        print("BarovHelperClassic usage:")
        print("  /bh           - Toggle the model comparison frame")
        print("  /bh scale n   - Set model scale (1 to 10)")
        print("  /bh reset     - Reset frame position and scale to default")
        print("  /bh help      - Show this help message")
    else
        print("BarovHelperClassic: Unknown command. Use /bh help for usage.")
    end
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
eventFrame:SetScript("OnEvent", function()
    if modelsShown and masterFrame:IsShown() then
        SetModelUnitFrozen(targetModel, "target")
    end
end)
