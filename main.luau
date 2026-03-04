--!strict

local _ENV = (getgenv or getrenv or getfenv)()
local BETA_VERSION = BETA_VERSION or _ENV.BETA_VERSION

local Scripts = {
    {
        GameId = 994732206,
        UrlPath = if BETA_VERSION then "BLOX-FRUITS-BETA.lua" else "BloxFruits.luau",
    },
    {
        PlacesIds = { 10260193230 },
        UrlPath = "MemeSea.luau",
    },
}

local fetcher, urls = {}, {}

do
    local lastExec = _ENV.hh_execute_debounce
    if lastExec and (tick() - lastExec) <= 5 then
        return nil
    end

    _ENV.hh_execute_debounce = tick()
end

-- Update these URL constants if your repo owner/name/branch changes.
urls.Owner = "https://raw.githubusercontent.com/realJAGAT/"
urls.Repository = urls.Owner .. "HabelessHub/refs/heads/main/"
urls.Translator = urls.Repository .. "Translator/"
urls.Utils = urls.Repository .. "Utils/"

do
    -- Common exploit injectors (Synapse/Fluxus/Delta/Xeno/Solara) and queue fallback.
    local executor =
        syn
        or fluxus
        or (_ENV.Delta and _ENV.Delta.Executor)
        or _ENV.Xeno
        or _ENV.Solara

    local queueTeleport =
        queue_on_teleport
        or queueonteleport
        or (executor and (executor.queue_on_teleport or executor.queueonteleport))
        or (_ENV.Delta and _ENV.Delta.queue_on_teleport)
        or (_ENV.Xeno and _ENV.Xeno.queue_on_teleport)
        or (_ENV.Solara and _ENV.Solara.queue_on_teleport)

    if not _ENV.hh_added_teleport_queue and type(queueTeleport) == "function" then
        local scriptSettings = { ... }
        local settingsCode = ""

        _ENV.hh_added_teleport_queue = true

        local success, encodedSettings = pcall(function()
            return game:GetService("HttpService"):JSONEncode(scriptSettings)
        end)

        if success and encodedSettings then
            settingsCode = "unpack(game:GetService('HttpService'):JSONDecode('" .. encodedSettings .. "'))"
        end

        local sourceCode = ("loadstring(game:HttpGet('%smain.luau'))(%s)"):format(urls.Repository, settingsCode)

        if BETA_VERSION then
            sourceCode = "getgenv().BETA_VERSION=true;" .. sourceCode
        end

        pcall(queueTeleport, sourceCode)
    end
end

do
    if _ENV.hh_error_message then
        _ENV.hh_error_message:Destroy()
    end

    local identifyExecutor = identifyexecutor or (function()
        return "Unknown"
    end)

    local function createMessageError(text)
        _ENV.loadedFarm = nil
        _ENV.OnFarm = false

        local message = Instance.new("Message", workspace)
        message.Text = string.gsub(text, urls.Owner, "")
        _ENV.hh_error_message = message

        error("[Habeless Hub] " .. text, 2)
    end

    local function formatUrl(url)
        for key, path in urls do
            if url:find("{" .. key .. "}") then
                return url:gsub("{" .. key .. "}", path)
            end
        end

        return url
    end

    function fetcher.get(url)
        local success, response = pcall(function()
            return game:HttpGet(formatUrl(url))
        end)

        if success then
            return response
        end

        createMessageError(`[1] [{identifyExecutor()}] failed to get http/url/raw: {url}\n>>{response}<<`)
    end

    function fetcher.load(url: string, concat: string?)
        local raw = fetcher.get(url) .. (if concat then concat else "")
        local runFunction, errorText = loadstring(raw)

        if type(runFunction) ~= "function" then
            createMessageError(`[2] [{identifyExecutor()}] syntax error: {url}\n>>{errorText}<<`)
            return nil
        end

        return runFunction
    end
end

local function isPlace(scriptEntry)
    if scriptEntry.PlacesIds and table.find(scriptEntry.PlacesIds, game.PlaceId) then
        return true
    end

    if scriptEntry.GameId and scriptEntry.GameId == game.GameId then
        return true
    end

    return false
end

for _, scriptEntry in Scripts do
    if isPlace(scriptEntry) then
        local runner = fetcher.load("{Repository}Games/" .. scriptEntry.UrlPath)
        if runner then
            return runner(fetcher, ...)
        end
        return nil
    end
end

warn("[Habeless Hub] Unsupported game/place.")
