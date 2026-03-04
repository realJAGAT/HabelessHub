--!strict

export type Route = {
    MinLevel: number,
    MaxLevel: number,
    Zone: string,
    QuestName: string,
}

export type SeaName = "FirstSea" | "SecondSea" | "ThirdSea"

export type SeaRoutes = {
    FirstSea: {Route},
    SecondSea: {Route},
    ThirdSea: {Route},
}

local GuideModule = {}

GuideModule.Routes = {
    FirstSea = {
        { MinLevel = 1, MaxLevel = 9, Zone = "Starter Island", QuestName = "BanditQuest1" },
        { MinLevel = 10, MaxLevel = 29, Zone = "Jungle", QuestName = "JungleQuest" },
        { MinLevel = 30, MaxLevel = 59, Zone = "Pirate Village", QuestName = "BuggyQuest1" },
        { MinLevel = 60, MaxLevel = 89, Zone = "Desert", QuestName = "DesertQuest" },
        { MinLevel = 90, MaxLevel = 119, Zone = "Snow Island", QuestName = "SnowQuest" },
        { MinLevel = 120, MaxLevel = 149, Zone = "Marine Fortress", QuestName = "MarineQuest2" },
        { MinLevel = 150, MaxLevel = 189, Zone = "Skylands", QuestName = "SkyQuest" },
        { MinLevel = 190, MaxLevel = 249, Zone = "Prison", QuestName = "PrisonerQuest" },
        { MinLevel = 250, MaxLevel = 299, Zone = "Colosseum", QuestName = "ColosseumQuest" },
        { MinLevel = 300, MaxLevel = 374, Zone = "Magma Village", QuestName = "MagmaQuest" },
        { MinLevel = 375, MaxLevel = 449, Zone = "Underwater City", QuestName = "FishmanQuest" },
        { MinLevel = 450, MaxLevel = 524, Zone = "Upper Skylands", QuestName = "SkyExp1Quest" },
        { MinLevel = 525, MaxLevel = 624, Zone = "Upper Skylands 2", QuestName = "SkyExp2Quest" },
        { MinLevel = 625, MaxLevel = 699, Zone = "Fountain City", QuestName = "FountainQuest" },
    },
    SecondSea = {
        { MinLevel = 700, MaxLevel = 774, Zone = "Kingdom of Rose", QuestName = "Area1Quest" },
        { MinLevel = 775, MaxLevel = 874, Zone = "Kingdom of Rose 2", QuestName = "Area2Quest" },
        { MinLevel = 875, MaxLevel = 949, Zone = "Green Zone", QuestName = "MarineQuest3" },
        { MinLevel = 950, MaxLevel = 999, Zone = "Graveyard", QuestName = "ZombieQuest" },
        { MinLevel = 1000, MaxLevel = 1099, Zone = "Snow Mountain", QuestName = "SnowMountainQuest" },
        { MinLevel = 1100, MaxLevel = 1174, Zone = "Ice Castle", QuestName = "IceSideQuest" },
        { MinLevel = 1175, MaxLevel = 1249, Zone = "Hot and Cold", QuestName = "FireSideQuest" },
        { MinLevel = 1250, MaxLevel = 1299, Zone = "Cursed Ship", QuestName = "ShipQuest1" },
        { MinLevel = 1300, MaxLevel = 1349, Zone = "Cursed Ship 2", QuestName = "ShipQuest2" },
        { MinLevel = 1350, MaxLevel = 1424, Zone = "Ice Castle 2", QuestName = "FrostQuest" },
        { MinLevel = 1425, MaxLevel = 1499, Zone = "Forgotten Island", QuestName = "ForgottenQuest" },
    },
    ThirdSea = {
        { MinLevel = 1500, MaxLevel = 1574, Zone = "Port Town", QuestName = "PiratePortQuest" },
        { MinLevel = 1575, MaxLevel = 1624, Zone = "Hydra Island", QuestName = "DragonCrewQuest" },
        { MinLevel = 1625, MaxLevel = 1699, Zone = "Hydra Island 2", QuestName = "VenomCrewQuest" },
        { MinLevel = 1700, MaxLevel = 1774, Zone = "Great Tree", QuestName = "MarineTreeIsland" },
        { MinLevel = 1775, MaxLevel = 1824, Zone = "Floating Turtle", QuestName = "DeepForestIsland3" },
        { MinLevel = 1825, MaxLevel = 1899, Zone = "Floating Turtle Forest", QuestName = "DeepForestIsland" },
        { MinLevel = 1900, MaxLevel = 1974, Zone = "Floating Turtle Musketeer", QuestName = "DeepForestIsland2" },
        { MinLevel = 1975, MaxLevel = 2024, Zone = "Haunted Castle", QuestName = "HauntedQuest1" },
        { MinLevel = 2025, MaxLevel = 2074, Zone = "Haunted Castle 2", QuestName = "HauntedQuest2" },
        { MinLevel = 2075, MaxLevel = 2124, Zone = "Peanut Land", QuestName = "NutsIslandQuest" },
        { MinLevel = 2125, MaxLevel = 2199, Zone = "Ice Cream Land", QuestName = "IceCreamIslandQuest" },
        { MinLevel = 2200, MaxLevel = 2249, Zone = "Cake Land", QuestName = "CakeQuest1" },
        { MinLevel = 2250, MaxLevel = 2299, Zone = "Cake Land 2", QuestName = "CakeQuest2" },
        { MinLevel = 2300, MaxLevel = 2349, Zone = "Chocolate Land", QuestName = "ChocQuest1" },
        { MinLevel = 2350, MaxLevel = 2399, Zone = "Chocolate Land 2", QuestName = "ChocQuest2" },
        { MinLevel = 2400, MaxLevel = 2449, Zone = "Candy Island", QuestName = "CandyQuest1" },
        { MinLevel = 2450, MaxLevel = 2499, Zone = "Tiki Outpost", QuestName = "TikiQuest1" },
        { MinLevel = 2500, MaxLevel = 2549, Zone = "Tiki Outpost 2", QuestName = "TikiQuest2" },
        { MinLevel = 2550, MaxLevel = 2600, Zone = "Tiki Outpost 3", QuestName = "TikiQuest3" },
    },
} :: SeaRoutes

local cache: {[SeaName]: {LastLevel: number?, LastRoute: Route?}} = {
    FirstSea = { LastLevel = nil, LastRoute = nil },
    SecondSea = { LastLevel = nil, LastRoute = nil },
    ThirdSea = { LastLevel = nil, LastRoute = nil },
}

local function sortRoutes(routes: {Route})
    table.sort(routes, function(a, b)
        return a.MinLevel < b.MinLevel
    end)
end

local function validateRoutes(routes: {Route}, seaName: SeaName)
    if #routes == 0 then
        error(string.format("GuideModule routes for %s cannot be empty", seaName))
    end

    for i, route in ipairs(routes) do
        if route.MinLevel > route.MaxLevel then
            error(string.format("Invalid level range in %s route %d", seaName, i))
        end

        if route.QuestName == "" then
            error(string.format("Missing QuestName in %s route %d", seaName, i))
        end
    end
end

local function validateContinuityAndOverlap(routes: {Route}, seaName: SeaName)
    for i = 2, #routes do
        local previous = routes[i - 1]
        local current = routes[i]

        if current.MinLevel <= previous.MaxLevel then
            error(string.format("Overlap detected in %s between routes %d and %d", seaName, i - 1, i))
        end

        if current.MinLevel > previous.MaxLevel + 1 then
            warn(string.format("Gap detected in %s between %d and %d", seaName, previous.MaxLevel, current.MinLevel))
        end
    end
end

for seaName, routes in pairs(GuideModule.Routes) do
    local typedSea = seaName :: SeaName
    sortRoutes(routes)
    validateRoutes(routes, typedSea)
    validateContinuityAndOverlap(routes, typedSea)

    for _, route in ipairs(routes) do
        table.freeze(route)
    end
    table.freeze(routes)
end
table.freeze(GuideModule.Routes)

local function binarySearch(routes: {Route}, level: number): Route
    if level < routes[1].MinLevel then
        return routes[1]
    end

    if level > routes[#routes].MaxLevel then
        return routes[#routes]
    end

    local low, high = 1, #routes
    while low <= high do
        local mid = math.floor((low + high) / 2)
        local route = routes[mid]

        if level < route.MinLevel then
            high = mid - 1
        elseif level > route.MaxLevel then
            low = mid + 1
        else
            return route
        end
    end

    return routes[#routes]
end

function GuideModule:GetSeaForLevel(level: number): SeaName
    if level < 700 then
        return "FirstSea"
    elseif level < 1500 then
        return "SecondSea"
    else
        return "ThirdSea"
    end
end

function GuideModule:GetRoute(sea: SeaName, level: number): Route
    local selectedSea = self.Routes[sea]
    local seaCache = cache[sea]

    if seaCache and seaCache.LastRoute then
        local cachedRoute = seaCache.LastRoute
        if level >= cachedRoute.MinLevel and level <= cachedRoute.MaxLevel then
            seaCache.LastLevel = level
            return cachedRoute
        end
    end

    local route = binarySearch(selectedSea, level)

    seaCache.LastLevel = level
    seaCache.LastRoute = route

    return route
end

function GuideModule:GetRouteAuto(level: number): Route
    local sea = self:GetSeaForLevel(level)
    return self:GetRoute(sea, level)
end

-- Backward compatibility with existing backend call sites.
function GuideModule:GetRouteForLevel(level: number): Route
    return self:GetRouteAuto(level)
end

return GuideModule
