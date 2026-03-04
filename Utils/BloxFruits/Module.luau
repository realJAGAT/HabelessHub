--!strict
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Backend = {}

type Importer = {
    Import: (self: any, moduleName: string) -> any,
}

type ServiceBundle = {
    Players: Players,
    Workspace: Workspace,
    ReplicatedStorage: ReplicatedStorage,
    Remotes: Instance?,
}

local function resolveServiceBundle(services: any): ServiceBundle
    local players = game:GetService("Players")
    local workspace = game:GetService("Workspace")
    local replicatedStorage = ReplicatedStorage

    local remotes = replicatedStorage:FindFirstChild("Remotes")

    if type(services) == "table" then
        local importer = services :: Importer
        if type(importer.Import) == "function" then
            local ok, importedRemotes = pcall(function()
                return importer:Import("Remotes")
            end)
            if ok and importedRemotes ~= nil then
                remotes = importedRemotes
            end
        end

        players = services.Players or players
        workspace = services.Workspace or workspace
        replicatedStorage = services.ReplicatedStorage or replicatedStorage
        remotes = services.Remotes or remotes
    end

    return {
        Players = players,
        Workspace = workspace,
        ReplicatedStorage = replicatedStorage,
        Remotes = remotes,
    }
end

local function normalizeCode(raw: string): string
    return string.upper((raw:gsub("^%s+", ""):gsub("%s+$", "")))
end

local function inferCategory(code: string): string
    if string.find(code, "_RESET", 1, true) then
        return "Reset"
    end
    if string.find(code, "_EXP", 1, true) then
        return "Exp"
    end
    if string.find(code, "ADMIN", 1, true) then
        return "Admin"
    end
    return "Creator"
end

local function makeCategoryBuckets()
    return {
        Admin = {} :: {[string]: boolean},
        Reset = {} :: {[string]: boolean},
        Exp = {} :: {[string]: boolean},
        Creator = {} :: {[string]: boolean},
    }
end

local function readCodes()
    if not readfile then
        warn("[Habeless Hub] readfile unavailable; cannot read Codes.json")
        return {}, makeCategoryBuckets()
    end

    local okRead, raw = pcall(readfile, "Utils/BloxFruits/Codes.json")
    if not okRead or type(raw) ~= "string" then
        warn("[Habeless Hub] Unable to read Codes.json")
        return {}, makeCategoryBuckets()
    end

    local ok, decoded = pcall(function()
        return HttpService:JSONDecode(raw)
    end)

    if not ok or type(decoded) ~= "table" then
        warn("[Habeless Hub] Failed decoding codes JSON")
        return {}, makeCategoryBuckets()
    end

    local codeSet: {[string]: boolean} = {}
    local categories = makeCategoryBuckets()

    -- Preferred v2 shape: { "Codes": { CODE = { Category = "...", Active = true } } }
    if type(decoded.Codes) == "table" then
        for codeName, payload in pairs(decoded.Codes) do
            if type(codeName) == "string" then
                local normalized = normalizeCode(codeName)
                if normalized ~= "" then
                    local active = true
                    local category = inferCategory(normalized)

                    if type(payload) == "table" then
                        if type(payload.Active) == "boolean" then
                            active = payload.Active
                        end
                        if type(payload.Category) == "string" and payload.Category ~= "" then
                            category = payload.Category
                        end
                    end

                    if active then
                        codeSet[normalized] = true
                        if categories[category] == nil then
                            categories[category] = {}
                        end
                        categories[category][normalized] = true
                    end
                end
            end
        end

        return codeSet, categories
    end

    -- Backward-compatible legacy shape: ["CODE1", "CODE2", ...]
    for _, value in ipairs(decoded) do
        if type(value) == "string" then
            local normalized = normalizeCode(value)
            if normalized ~= "" then
                codeSet[normalized] = true
                local category = inferCategory(normalized)
                categories[category][normalized] = true
            end
        end
    end

    return codeSet, categories
end

local function autoRedeemCodes(codeSet: {[string]: boolean}, state)
    for code in pairs(codeSet) do
        if not state.RedeemedCodes[code] then
            -- Placeholder for remote invoke to redeem code.
            state.RedeemedCodes[code] = true
            print(string.format("[Habeless Hub] Redeemed code: %s", code))
        end
    end
end

local function loadGameModules(moduleRoot: Instance)
    local gm = moduleRoot:FindFirstChild("GameModules")
    if not gm then
        error("[Habeless Hub] Missing GameModules folder")
    end

    local questsScript = gm:FindFirstChild("Quests")
    local guideScript = gm:FindFirstChild("GuideModule")
    if not questsScript or not guideScript then
        error("[Habeless Hub] Missing Quests or GuideModule")
    end

    return require(questsScript), require(guideScript)
end

local function startAutomation(questsModule, guideModule, state)
    local route = guideModule:GetRouteForLevel(state.Level)
    local npc = questsModule:GetNPCFromQuest(route.QuestName)
    questsModule:SetLastClosestNPC(npc)

    local questStep = questsModule.GetQuestStepForLevel and questsModule:GetQuestStepForLevel(route.QuestName, state.Level) or nil
    local targetName = questStep and questStep.Name or "Unknown Target"

    print(string.format("[Habeless Hub] Route: %s | NPC: %s | Target: %s", route.Zone, npc, targetName))
    -- Placeholders for enemy targeting, combat, movement, and farming loops.
end

function Backend.Start(services)
    local root = script.Parent
    local webhooks = require(root:WaitForChild("Webhooks"))
    local questsModule, guideModule = loadGameModules(root)

    local state = {
        RedeemedCodes = {},
        Level = 1,
        Services = resolveServiceBundle(services),
    }

    local codeSet, categories = readCodes()
    autoRedeemCodes(codeSet, state)

    local totalCodes = 0
    for _ in pairs(codeSet) do
        totalCodes += 1
    end

    print(string.format("[Habeless Hub] Codes loaded: %d | Admin: %d | Reset: %d | Exp: %d | Creator: %d",
        totalCodes,
        (function() local n=0 for _ in pairs(categories.Admin) do n+=1 end return n end)(),
        (function() local n=0 for _ in pairs(categories.Reset) do n+=1 end return n end)(),
        (function() local n=0 for _ in pairs(categories.Exp) do n+=1 end return n end)(),
        (function() local n=0 for _ in pairs(categories.Creator) do n+=1 end return n end)()
    ))
    startAutomation(questsModule, guideModule, state)

    webhooks.Log("Automation started for Blox Fruits")
end

return Backend
