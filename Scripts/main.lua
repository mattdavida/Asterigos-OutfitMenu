local UEHelpers = require("UEHelpers.UEHelpers")
local ModMenu = require("ModMenu.ModMenu")

ModMenu.Init({
    title = "Outfit Cheat",
    instanceId = "OutfitCheatMod",
    key = Key.F6,
    keyHint = "F6",
    dock = "right",
    fontTitle = 22,
    fontSection = 18,
    fontItem = 16,
    fontHint = 14,
})

print("--------------------------------")
print("|  Outfit Cheat Mod Loaded     |")
print("|  F6 = Outfit Cheat menu      |")
print("--------------------------------")

local SECTION_ID = "OutfitCheat"

local OUTFITS = {
    { id = "northwind",  label = "Northwind Attire",         mesh = "hilda_northwind" },
    { id = "maiden",     label = "Battle Maiden Armor",      mesh = "hilda_battle_maiden" },
    { id = "tempest",    label = "Northwind Tempest",        mesh = "hilda_battlegear" },
    { id = "paragon",    label = "Paragon Armor",            mesh = "hilda_paragon" },
    { id = "phantom",    label = "Arcanic Phantom Mantle",   mesh = "hilda_phantom" },
    { id = "meteor",     label = "Armor of the Blue Meteor", mesh = "hilda_bluemeteor" },
    { id = "gladiatrix", label = "Gladiatrix Battlegear",    mesh = "hilda_gladiatrix" },
}

local currentMesh = "hilda_northwind"
--- Last mesh the player picked in this menu. Nil until they click — we do not force on first spawn.
local wantedMesh = nil
local superPlayerActivated = false
local superPlayerHandle = nil
local reapplyHandle = nil

local function IsValid(obj)
    return obj ~= nil and type(obj.IsValid) == "function" and obj:IsValid()
end

local function Log(msg)
    print("[OutfitCheat] " .. tostring(msg))
end

local function OutfitButtonId(outfit)
    return "outfit_" .. outfit.id
end

local function OutfitByMesh(mesh)
    for i = 1, #OUTFITS do
        if OUTFITS[i].mesh == mesh then
            return OUTFITS[i]
        end
    end
    return nil
end

local function RefreshOutfitLabels()
    for i = 1, #OUTFITS do
        local outfit = OUTFITS[i]
        local label = outfit.label
        if outfit.mesh == currentMesh then
            label = label .. "  (equipped)"
        end
        ModMenu.SetButtonLabel(SECTION_ID, OutfitButtonId(outfit), label)
    end
end

local function MeshNameFromFName(name)
    if name == nil then
        return nil
    end
    local ok, text = pcall(function()
        if type(name.ToString) == "function" then
            return name:ToString()
        end
        return tostring(name)
    end)
    if ok and text ~= nil and text ~= "" and text ~= "None" then
        return text
    end
    return nil
end

--- Best-effort current mesh: GetPlayerOutfit, then player Mesh asset name.
local function DetectCurrentMesh()
    local g = StaticFindObject("/Script/Genesis.Default__GameGlobal")
    if IsValid(g) then
        local data = {}
        local ok = pcall(function()
            g:GetPlayerOutfit(data)
        end)
        if ok then
            local mesh = MeshNameFromFName(data.SkeletalMeshName)
            if mesh ~= nil then
                return mesh
            end
        end
    end

    local p = UEHelpers.GetPlayer()
    if not IsValid(p) or not IsValid(p.Mesh) or not IsValid(p.Mesh.SkeletalMesh) then
        return nil
    end
    local assetName = p.Mesh.SkeletalMesh:GetFName():ToString()
    for i = 1, #OUTFITS do
        local mesh = OUTFITS[i].mesh
        if assetName == mesh or assetName:find(mesh, 1, true) then
            return mesh
        end
    end
    return nil
end

local function EquipOutfit(outfit)
    local p = UEHelpers.GetPlayer()
    if not IsValid(p) then
        Log("No player")
        return
    end
    p:ChangeCharacterMesh_BP(FName(outfit.mesh))
    wantedMesh = outfit.mesh
    currentMesh = outfit.mesh
    RefreshOutfitLabels()
    Log("Equipped " .. outfit.label)
end

--- After rest / load / ClientRestart: re-apply last pick. No mesh reads, no menu updates.
--- Early ClientRestart ticks see ChangeCharacterMesh_BP as a TrivialObject stub — skip those.
local function ReapplyWantedMesh()
    if wantedMesh == nil then
        return
    end
    local p = UEHelpers.GetPlayer()
    if not p or not p:IsValid() then
        return
    end
    if type(p.ChangeCharacterMesh_BP) == "TrivialObject" then
        return
    end
    local ok = pcall(function()
        p:ChangeCharacterMesh_BP(FName(wantedMesh))
    end)
    if not ok then
        return
    end
    currentMesh = wantedMesh
    local outfit = OutfitByMesh(wantedMesh)
    Log("Re-applied " .. (outfit and outfit.label or wantedMesh) .. " after restart")
end

--- Keep current pools at the player's real Max* — no inflated numbers, no DebugShow.
local function TopUpPools()
    if not superPlayerActivated then
        return
    end
    local p = UEHelpers.GetPlayer()
    if not p or not p:IsValid() or not p.CharacterAttribute then
        return
    end
    local attr = p.CharacterAttribute
    attr.HP = attr.MaxHP
    attr.Stamina = attr.MaxStamina
    attr.AstralPool = attr.MaxAstralPool
end

local function SuperPlayerOn()
    superPlayerActivated = true
    if superPlayerHandle then
        CancelDelayedAction(superPlayerHandle)
        superPlayerHandle = nil
    end
    TopUpPools()
    superPlayerHandle = LoopInGameThreadWithDelay(2000, TopUpPools)
    Log("Super player ON")
end

local function SuperPlayerOff()
    superPlayerActivated = false
    if superPlayerHandle then
        CancelDelayedAction(superPlayerHandle)
        superPlayerHandle = nil
    end
    Log("Super player OFF")
end

local function SetSuperPlayer(on)
    if on then
        SuperPlayerOn()
    else
        SuperPlayerOff()
    end
end

--- Pause Super player refill so death can stick, then KillCharacter (official BP kill).
local function KillPlayer()
    local p = UEHelpers.GetPlayer()
    if not p or not p:IsValid() then
        Log("No player")
        return
    end

    if superPlayerHandle then
        CancelDelayedAction(superPlayerHandle)
        superPlayerHandle = nil
    end

    local lib = StaticFindObject(
        "/Game/MainContent/Template/BaseBlueprint/GameGlobalBlueprintLibrary.Default__GameGlobalBlueprintLibrary_C")
    if not lib or not lib:IsValid() then
        Log("No GameGlobalBlueprintLibrary")
        return
    end

    local world = p:GetWorld()
    local ok = pcall(function()
        lib:KillCharacter(p, FName("None"), world)
    end)
    if ok then
        Log("Kill player")
    else
        Log("KillCharacter failed")
    end
end

local function GetGameGlobal()
    local g = StaticFindObject("/Script/Genesis.Default__GameGlobal")
    if g and g:IsValid() then
        return g
    end
    return nil
end

local function AddTalentPoints(count)
    local g = GetGameGlobal()
    if not g then
        Log("No GameGlobal")
        return
    end
    local ok = pcall(function()
        g:AddPlayerBonusTalentPoints(count, true)
    end)
    if ok then
        Log("Added " .. tostring(count) .. " talent points (unspent=" .. tostring(g:GetPlayerUnuseTalentPoint()) .. ")")
    else
        Log("AddPlayerBonusTalentPoints failed")
    end
end

local function AddAttributePoints(count)
    local g = GetGameGlobal()
    if not g then
        Log("No GameGlobal")
        return
    end
    local ok = pcall(function()
        g:AddPlayerBonusStatePoints(count, true)
    end)
    if ok then
        Log("Added " .. tostring(count) .. " attribute points (unspent=" .. tostring(g:GetPlayerUnuseStatePoint()) .. ")")
    else
        Log("AddPlayerBonusStatePoints failed")
    end
end

local function AddStarDust(amount)
    local g = GetGameGlobal()
    if not g then
        Log("No GameGlobal")
        return
    end
    local ok = pcall(function()
        g:PlayerAddCurrency(amount)
    end)
    if ok then
        Log("Added " .. tostring(amount) .. " Star Dust (total=" .. tostring(g:GetPlayerCurrency()) .. ")")
    else
        Log("PlayerAddCurrency failed")
    end
end

local detected = DetectCurrentMesh()
if detected ~= nil then
    currentMesh = detected
    Log("Current mesh: " .. currentMesh)
end

local outfitItems = {
    { type = "label", label = "ChangeCharacterMesh_BP — skips the wardrobe gate." },
}

for i = 1, #OUTFITS do
    local outfit = OUTFITS[i]
    local label = outfit.label
    if outfit.mesh == currentMesh then
        label = label .. "  (equipped)"
    end
    outfitItems[#outfitItems + 1] = {
        type = "button",
        id = OutfitButtonId(outfit),
        label = label,
        onClick = function()
            EquipOutfit(outfit)
        end,
    }
end

outfitItems[#outfitItems + 1] = { type = "separator" }
outfitItems[#outfitItems + 1] = {
    type = "checkbox",
    id = "superPlayer",
    label = "Super player",
    default = false,
    onChange = function(on)
        SetSuperPlayer(on)
    end,
}
outfitItems[#outfitItems + 1] = {
    type = "button",
    id = "killPlayer",
    label = "Kill player",
    onClick = function()
        KillPlayer()
    end,
}
outfitItems[#outfitItems + 1] = {
    type = "button",
    id = "addTalentPoints",
    label = "Add 10 talent points",
    onClick = function()
        AddTalentPoints(10)
    end,
}
outfitItems[#outfitItems + 1] = {
    type = "button",
    id = "addAttributePoints",
    label = "Add 10 attribute points",
    onClick = function()
        AddAttributePoints(10)
    end,
}
outfitItems[#outfitItems + 1] = {
    type = "button",
    id = "addStarDust",
    label = "Add 10000 Star Dust",
    onClick = function()
        AddStarDust(10000)
    end,
}

ModMenu.Register({
    id = SECTION_ID,
    title = "Outfits",
    items = outfitItems,
})

RegisterHook("/Script/Engine.PlayerController:ClientRestart", function()
    if wantedMesh ~= nil then
        if reapplyHandle then
            CancelDelayedAction(reapplyHandle)
            reapplyHandle = nil
        end
        reapplyHandle = ExecuteInGameThreadWithDelay(300, function()
            reapplyHandle = nil
            ReapplyWantedMesh()
        end)
    end
    if superPlayerActivated then
        if superPlayerHandle then
            CancelDelayedAction(superPlayerHandle)
            superPlayerHandle = nil
        end
        ExecuteInGameThreadWithDelay(300, function()
            SuperPlayerOn()
        end)
    end
end)
