local HttpService = game:GetService("HttpService")

local SaveManager = {
    Folder = "AnubisUI",
    SubFolder = nil,
    Ignore = {},
    Library = nil,
}

local hasFiles = (writefile and readfile and isfile and isfolder and makefolder and listfiles) and true or false

local function notify(self, title, text)
    local lib = self.Library
    if lib and lib.Notify then lib:Notify({ Title = title, Description = text, Time = 3 }) else print("[SaveManager] " .. title .. ": " .. text) end
end

function SaveManager:SetLibrary(lib)
    self.Library = lib
    lib._settingsHook = function(cat) self:BuildConfigSection(cat) end
    for _, cat in ipairs(lib.SettingsCategories or {}) do
        self:BuildConfigSection(cat)
    end
    return self
end

function SaveManager:SetSubFolder(sub)
    self.SubFolder = sub
    self:_ensureFolders()
    if self._refreshList then self._refreshList() end
    return self
end

function SaveManager:_base()
    if self.SubFolder and self.SubFolder ~= "" then return self.Folder .. "/" .. self.SubFolder end
    return self.Folder
end

function SaveManager:SetFolder(folder)
    self.Folder = folder
    self:_ensureFolders()
    if self._refreshList then self._refreshList() end
    return self
end

function SaveManager:SetIgnoreIndexes(list)
    self.Ignore = {}
    for _, k in ipairs(list or {}) do self.Ignore[k] = true end
    return self
end

function SaveManager:IgnoreThemeSettings() self.IgnoreTheme = true return self end

function SaveManager:_ensureFolders()
    if not hasFiles then return end
    pcall(function()
        if not isfolder(self.Folder) then makefolder(self.Folder) end
        local base = self:_base()
        if not isfolder(base) then makefolder(base) end
        local cfg = base .. "/configs"
        if not isfolder(cfg) then makefolder(cfg) end
    end)
end

local function path(self, name) return self:_base() .. "/configs/" .. name .. ".json" end

local function encodeSetting(st)
    if st.Type == "Color" then
        local c = st.Value
        return { r = c.R, g = c.G, b = c.B, a = st.Alpha or 1 }
    elseif st.Type == "Keybind" then
        return st.Value or false
    end
    return st.Value
end

function SaveManager:_each(fn)
    local lib = self.Library
    for wi, win in ipairs(lib.Windows) do
        for _, cat in ipairs(win.UI.Categories) do
            if not cat._noSave then fn(wi, win, cat) end
        end
    end
end

function SaveManager:_snapshot()
    local data = { version = 1, modules = {}, panels = {}, accent = nil }
    local acc = self.Library.Theme.Accent
    data.accent = { r = acc.R, g = acc.G, b = acc.B }
    self:_each(function(wi, win, cat)
        local p = cat.panel
        if p then
            data.panels[wi .. ":" .. cat.Name] = { x = p.pos.X, y = p.pos.Y, collapsed = p.collapsed, moved = p.moved }
        end
        for _, mod in ipairs(cat.Modules) do
            local key = cat.Name .. "/" .. mod.Name
            if not self.Ignore[key] and not mod._noSave then
                local entry = { enabled = mod.Enabled, key = mod.Key or false, hold = mod.HoldMode, settings = {} }
                for _, st in ipairs(mod.Settings) do
                    if st.Type ~= "Button" and not self.Ignore[key .. "/" .. st.Name] then
                        entry.settings[st.Name] = encodeSetting(st)
                    end
                end
                data.modules[key] = entry
            end
        end
    end)
    return data
end

function SaveManager:_apply(data)
    local lib = self.Library
    if data.accent then
        lib:SetAccent(Color3.new(data.accent.r, data.accent.g, data.accent.b))
    end
    self:_each(function(wi, win, cat)
        local p = cat.panel
        local pd = data.panels and data.panels[wi .. ":" .. cat.Name]
        if p and pd then
            p.collapsed = pd.collapsed and true or false
            if pd.moved then
                p.moved = true
                p.pos = Vector2.new(pd.x, pd.y)
                p.holder.Position = UDim2.fromOffset(pd.x, pd.y)
            end
        end
        for _, mod in ipairs(cat.Modules) do
            local key = cat.Name .. "/" .. mod.Name
            local entry = data.modules and data.modules[key]
            if entry and not self.Ignore[key] and not mod._noSave then
                mod.HoldMode = entry.hold and true or false
                if entry.key ~= nil then mod.Key = entry.key or nil end
                for _, st in ipairs(mod.Settings) do
                    local v = entry.settings and entry.settings[st.Name]
                    if v ~= nil and st.Type ~= "Button" and not self.Ignore[key .. "/" .. st.Name] then
                        local ok, err = pcall(function()
                            if st.Type == "Color" then
                                st:Set(Color3.new(v.r, v.g, v.b), v.a)
                            elseif st.Type == "Keybind" then
                                st:Set(v or nil)
                            elseif st.Type == "Dropdown" then
                                if table.find(st.Options, v) then st:Set(v) end
                            else
                                st:Set(v)
                            end
                        end)
                        if not ok then warn("[SaveManager] " .. key .. "/" .. st.Name .. ": " .. tostring(err)) end
                    end
                end

                mod:SetEnabled(entry.enabled and true or false)
            end
        end
    end)
end

function SaveManager:GetConfigs()
    local out = {}
    if not hasFiles then return out end
    self:_ensureFolders()
    local ok, files = pcall(listfiles, self:_base() .. "/configs")
    if ok then
        for _, f in ipairs(files) do
            local name = f:match("([^/\\]+)%.json$")
            if name then out[#out + 1] = name end
        end
    end
    table.sort(out)
    return out
end

function SaveManager:Save(name)
    if not hasFiles then return false, "executor has no file functions" end
    if not name or name:gsub("%s", "") == "" then return false, "empty config name" end
    if name:find("[^%w _%-]") then return false, "use letters, numbers, space, - and _ only" end
    self:_ensureFolders()
    local ok, err = pcall(function() writefile(path(self, name), HttpService:JSONEncode(self:_snapshot())) end)
    if not ok then return false, tostring(err) end
    return true
end

function SaveManager:Load(name)
    if not hasFiles then return false, "executor has no file functions" end
    local p = path(self, name)
    if not isfile(p) then return false, "config does not exist" end
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(p)) end)
    if not ok then return false, "config is corrupted" end
    self:_apply(data)
    return true
end

function SaveManager:Delete(name)
    if not hasFiles or not delfile then return false, "executor cannot delete files" end
    local p = path(self, name)
    if not isfile(p) then return false, "config does not exist" end
    local ok, err = pcall(delfile, p)
    if not ok then return false, tostring(err) end
    if self:GetAutoload() == name then self:SetAutoload(nil) end
    return true
end

function SaveManager:GetAutoload()
    if not hasFiles then return nil end
    local p = self:_base() .. "/autoload.txt"
    if isfile(p) then
        local ok, v = pcall(readfile, p)
        if ok and v ~= "" then return v end
    end
    return nil
end

function SaveManager:SetAutoload(name)
    if not hasFiles then return false end
    self:_ensureFolders()
    local p = self:_base() .. "/autoload.txt"
    if name then
        writefile(p, name)
    elseif isfile(p) and delfile then
        delfile(p)
    end
    return true
end

function SaveManager:LoadAutoloadConfig()
    if self._refreshList then self._refreshList() end
    local name = self:GetAutoload()
    if name then
        local ok, err = self:Load(name)
        notify(self, ok and "Config" or "Config error", ok and ("auto loaded " .. name) or ("failed to auto load " .. name .. ": " .. tostring(err)))
    end
end

function SaveManager:BuildConfigSection(window, categoryName)
    assert(self.Library, "call SaveManager:SetLibrary(Library) first")
    local cat
    if window.AddModule then
        cat = window
    else
        cat = window:AddCategory(categoryName or "Config", "papyrus")
    end

    if cat._configBuilt then return cat end
    cat._configBuilt = true

    local name = cat:AddModule({ Name = "Config", Description = "Save and load your module settings.", Default = false })
    name._noSave = true
    local nameBox = name:AddTextbox({ Name = "Config name", Placeholder = "my config" })
    local list = name:AddDropdown({ Name = "Config list", Options = self:GetConfigs(), Default = nil })

    local function refresh()
        local configs = self:GetConfigs()
        list.Options = configs
        if not table.find(configs, list.Value) then
            local auto = self:GetAutoload()
            list.Value = (auto and table.find(configs, auto)) and auto or configs[1]
        end
        if list.refresh then list.refresh() end
    end
    self._refreshList = refresh
    refresh()

    local function result(ok, okText, err)
        notify(self, ok and "Config" or "Config error", ok and okText or tostring(err))
    end

    name:AddButton({ Name = "Create config", Callback = function()
        local ok, err = self:Save(nameBox.Value)
        result(ok, "created " .. tostring(nameBox.Value), err)
        if ok then refresh() list.Value = nameBox.Value if list.refresh then list.refresh() end end
    end })
    name:AddButton({ Name = "Load config", Callback = function()
        if not list.Value then return result(false, nil, "pick a config first") end
        local ok, err = self:Load(list.Value)
        result(ok, "loaded " .. list.Value, err)
    end })
    name:AddButton({ Name = "Overwrite config", Callback = function()
        if not list.Value then return result(false, nil, "pick a config first") end
        local ok, err = self:Save(list.Value)
        result(ok, "overwrote " .. list.Value, err)
    end })
    name:AddButton({ Name = "Delete config", Callback = function()
        if not list.Value then return result(false, nil, "pick a config first") end
        local gone = list.Value
        local ok, err = self:Delete(gone)
        result(ok, "deleted " .. gone, err)
        if ok then refresh() end
    end })
    name:AddButton({ Name = "Refresh list", Callback = refresh })
    name:AddButton({ Name = "Set as autoload", Callback = function()
        if not list.Value then return result(false, nil, "pick a config first") end
        self:SetAutoload(list.Value)
        result(true, "autoload set to " .. list.Value)
    end })
    name:AddButton({ Name = "Reset autoload", Callback = function()
        self:SetAutoload(nil)
        result(true, "autoload cleared")
    end })

    self.ConfigModule = name
    return cat
end

return SaveManager
