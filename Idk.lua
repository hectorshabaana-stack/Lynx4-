-- Custom skybox for Rivals (client-side, only you see it)
-- 1) Put your image in Delta's "workspace" folder and name it: sky_bk.png
--    (or upload it to Roblox as a Decal and paste the ID in USE_ASSET_ID)
--    (or set IMAGE_URL below so it downloads by itself)
-- 2) Run this script in Delta, or host it and use:
--    loadstring(game:HttpGet("YOUR_RAW_LINK"))()

local USE_ASSET_ID = nil        -- e.g. "rbxassetid://1234567890"  (leave nil to use the file)
local FILE_NAME    = "sky_bk.png"

-- Optional: separate image per face. Leave as nil to reuse the main image on every side.
local FACES = {
    Bk = nil, Ft = nil, Lf = nil, Rt = nil, Up = nil, Dn = nil,
}

local REMOVE_ATMOSPHERE = true  -- removes haze that can wash out the sky
local REMOVE_CLOUDS     = true

local Lighting = game:GetService("Lighting")

-- Optional: direct link to the PNG (e.g. GitHub raw link). If set, the image downloads automatically.
local IMAGE_URL = "https://raw.githubusercontent.com/hectorshabaana-stack/Lynx4-/refs/heads/main/sky_bk.png"

local function getTexture()
    if USE_ASSET_ID then return USE_ASSET_ID end
    if IMAGE_URL and writefile and not isfile(FILE_NAME) then
        local ok, data = pcall(game.HttpGet, game, IMAGE_URL)
        if ok and data then writefile(FILE_NAME, data) end
    end
    if not (isfile and isfile(FILE_NAME)) then
        warn("[Skybox] " .. FILE_NAME .. " not found in Delta workspace folder")
        return nil
    end
    return getcustomasset(FILE_NAME)
end

local mainTex = getTexture()
if not mainTex then return end

local function faceTex(face)
    local f = FACES[face]
    if not f then return mainTex end
    if f:find("rbxassetid://") then return f end
    return getcustomasset(f)
end

local applying = false
local function applySky()
    if applying then return end
    applying = true

    for _, obj in ipairs(Lighting:GetChildren()) do
        if obj:IsA("Sky") and obj.Name ~= "CustomSky"
            or (REMOVE_ATMOSPHERE and obj:IsA("Atmosphere")) then
            obj:Destroy()
        end
    end
    if REMOVE_CLOUDS then
        local terrainClouds = workspace.Terrain:FindFirstChildOfClass("Clouds")
        if terrainClouds then terrainClouds:Destroy() end
    end

    local sky = Lighting:FindFirstChild("CustomSky") or Instance.new("Sky")
    sky.Name = "CustomSky"
    sky.SkyboxBk = faceTex("Bk")
    sky.SkyboxFt = faceTex("Ft")
    sky.SkyboxLf = faceTex("Lf")
    sky.SkyboxRt = faceTex("Rt")
    sky.SkyboxUp = faceTex("Up")
    sky.SkyboxDn = faceTex("Dn")
    sky.CelestialBodiesShown = false
    sky.Parent = Lighting

    applying = false
end

applySky()

-- Re-apply when the game swaps maps / resets lighting
Lighting.ChildAdded:Connect(function(child)
    if child:IsA("Sky") and child.Name ~= "CustomSky"
        or (REMOVE_ATMOSPHERE and child:IsA("Atmosphere")) then
        task.wait()
        applySky()
    end
end)

print("[Skybox] Custom sky applied")
