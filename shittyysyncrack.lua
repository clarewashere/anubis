local v1 = 7762702049

if getgenv().__uidSpoofOff then
    pcall(getgenv().__uidSpoofOff)
end

local v2 = game:GetService("Players")
local v3 = v2.LocalPlayer

while not v3 do
    v2.ChildAdded:Wait()
    v3 = v2.LocalPlayer
end

local v4 = true

getgenv().__uidSpoofOff = function()
    v4 = false
end

local function v5(v6, v7)
    return v4 and v6 == v3 and v7 == "UserId"
end

local v8
v8 = hookmetamethod(game, "__index", function(v9, v10)
    if v5(v9, v10) then
        return v1
    end

    return v8(v9, v10)
end)

local v11
v11 = hookmetamethod(game, "__namecall", function(v12, ...)
    if v4 and v12 == v2 and getnamecallmethod() == "GetPlayerByUserId" then
        if (...) == v1 then
            return v3
        end
    end

    return v11(v12, ...)
end)

loadstring(game:HttpGet("https://api.jnkie.com/api/v1/luascripts/public/41bf8158fc125b3d895f332771b5aeaed072c5b8ea16d8002d0878644fa3578f/download"))()
