local function complexA()
    local ok1, err1 = pcall(function() return game:GetService("MarketplaceService"):PlayerOwnsAsset(game.Players.LocalPlayer, -5) end)
    if ok1 or not err1:find("is not a valid assetId (supplied assetId was less than 0)",1,true) then return false end
    local ok2, err2 = pcall(function() return game:GetService("MarketplaceService"):PlayerOwnsBundle(game.Players.LocalPlayer, 0) end)
    if ok2 or not err2:find("is not a valid bundleId (supplied bundleId was less than or equal to 0).",1,true) then return false end
    local ok3, err3 = pcall(function() return game:GetService("MarketplaceService"):PlayerOwnsAsset(workspace, 123) end)
    if ok3 or not err3:find("player should be of type Player",1,true) then return false end
    local ok4, err4 = pcall(function() return game:GetService("MarketplaceService"):PlayerOwnsAsset(game.Players.LocalPlayer, 1) end)
    if not ok4 and err4:find("is not a valid assetId",1,true) then return false end
    return true
end
local function complexB()
    if Vector3.new(0.1,0,0).X == 0.1 then return false end
    if Vector3.new(1,2,3).Magnitude ~= Vector3.new(1,2,3).Magnitude then return false end
    local t={a=1,b=2} table.freeze(t)
    if not table.isfrozen(t) then return false end
    local ok,err=pcall(function() t.a=9 end)
    if ok or not err:find("attempt to modify a readonly table",1,true) then return false end
    local b=buffer.create(8) buffer.writef32(b,0,3.14159) buffer.writef32(b,4,2.71828)
    if math.abs(buffer.readf32(b,0)-3.14159) > 0.0001 then return false end
    local cs=game:GetService("CollectionService")
    local tag="COMPLEX_B_"..tostring(math.random(100000))
    local ok1=pcall(function() cs:AddTag(workspace,tag) end) if not ok1 then return false end
    local ok2=pcall(function() cs:AddTag(workspace,tag) end) if not ok2 then return false end
    local tags=cs:GetTags(workspace)
    local count=0 for _,v in tags do if v==tag then count+=1 end end
    if count~=1 then return false end
    cs:RemoveTag(workspace,tag)
    if table.find(cs:GetTags(workspace),tag) ~= nil then return false end
    return true
end
local function complexC()
    local a=pcall(function() return game:GetFastFlag("RCCShouldUseObfuscatedByteCodeInTeamTestSignal") end)
    local b=pcall(function() return game:GetFastInt("ContentProviderPreloadHangHashRepeatCount") end)
    local c=pcall(function() return settings():GetFVariable("TaskSchedulerMaxNumOfArbiters") end)
    if not (a or b or c) then return false end
    local hs=game:GetService("HttpService") local guid=hs:GenerateGUID(false)
    if typeof(guid)~="string" or #guid~=36 then return false end
    if guid:match("^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$")==nil then return false end
    if guid ~= guid:upper() and guid ~= guid:lower() then return false end
    local ps=game:GetService("PathfindingService") local path=ps:CreatePath({AgentRadius=2,AgentHeight=5})
    if typeof(path)~="Instance" then return false end
    if path.Status ~= Enum.PathStatus.NoPath then return false end
    local hum=Instance.new("Humanoid") local r=hum.RigType==Enum.HumanoidRigType.R6 and hum.Health==100 hum:Destroy()
    if not r then return false end
    local mp=Instance.new("MeshPart") local ok=pcall(function() local _=mp.MeshId end) mp:Destroy()
    if not ok then return false end
    return true
end
local function isReal()
    if not complexA() then return false end
    if not complexB() then return false end
    if not complexC() then return false end
    return true
end
print(isReal() and "pass" or "failed")
