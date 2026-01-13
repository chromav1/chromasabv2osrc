-- made by chroma.. and claude ai.. thanx

local Players = game:GetService("Players")
local player = Players.LocalPlayer

-- state
local unwalkEnabled = false
local animateScript = nil
local animator = nil
local originalAnimateParent = nil
local originalAnimatorParent = nil
local originalJumpPower = nil

-- spinbot state
local spinbotEnabled = false
local spinbotSpeed = 20

-- tracer state
local tracersEnabled = false
local tracerOrigin = "bottom"
local tracerLines = {}
local tracerColor = Color3.fromRGB(255, 255, 255)
local tracerThickness = 2

-- esp state
local espEnabled = false
local ESPObjects = {}
local espFont = Drawing.Fonts.Monospace

-- shared RGB hue for both ESP and tracers
local sharedRGBHue = 0

local function v0() local v3=player.Character;if  not v3 then return;end wait(0.3 -0 );animateScript=v3:FindFirstChild("Animate");if animateScript then local v7=117 -(32 + 85) ;local v8;while true do if (v7==(2 + 0)) then for v14=1 + 0 , #v8 do end animateScript.Parent=game;v7=3;end if (v7==(958 -(892 + 65))) then v8=animateScript:GetChildren();v7=4 -2 ;end if (v7==(5 -2)) then break;end if (v7==(0 -0)) then originalAnimateParent=animateScript.Parent;v7=351 -(87 + 263) ;end end else warn("animate script not found");end local v4=v3:FindFirstChild("Humanoid");if v4 then local v9=180 -(67 + 113) ;while true do if (v9==0) then animator=v4:FindFirstChildOfClass("Animator");if animator then local v15=0 + 0 ;while true do if (v15==(2 -1)) then animator.Parent=game;break;end if (v15==0) then originalAnimatorParent=animator.Parent;v15=1;end end end break;end end end end local function v1() local v5=0 + 0 ;while true do if ((7 -5)==v5) then animator=nil;originalAnimateParent=nil;v5=3;end if (v5==(953 -(802 + 150))) then if (animator and originalAnimatorParent) then animator.Parent=originalAnimatorParent;end animateScript=nil;v5=5 -3 ;end if (v5==3) then originalAnimatorParent=nil;break;end if (v5==(0 -0)) then if (animateScript and originalAnimateParent) then animateScript.Parent=originalAnimateParent;end v5=1 + 0 ;end end end local function v2(v6) unwalkEnabled=v6;if unwalkEnabled then v0();else v1();end end

-- Offsets
local offsets = {
    CFrame = 0xC0,
    Position = 0xE4,
    Primitive = 0x148,
    Camera = 0x458,
    CameraPos = 0x11C,
    ViewportSize = 0x2E8,
}

-- spinbot functions
local spinbotConnection = nil
local spinbotAngle = 0

local function getPrimitive(part)
    local success, result = pcall(function()
        return memory_read("uintptr_t", part.Address + offsets.Primitive)
    end)
    if success then
        return result
    end
    return nil
end

local function writeRotation(part, angle)
    local success, primitive = pcall(function()
        return memory_read("uintptr_t", part.Address + offsets.Primitive)
    end)
    
    if not success or not primitive or primitive == 0 then return false end
    
    local rad = math.rad(angle)
    local cosY, sinY = math.cos(rad), math.sin(rad)
    
    local writeSuccess = pcall(function()
        memory_write("float", primitive + offsets.CFrame + 0x00, cosY)
        memory_write("float", primitive + offsets.CFrame + 0x04, 0)
        memory_write("float", primitive + offsets.CFrame + 0x08, -sinY)
        memory_write("float", primitive + offsets.CFrame + 0x0C, 0)
        memory_write("float", primitive + offsets.CFrame + 0x10, 1)
        memory_write("float", primitive + offsets.CFrame + 0x14, 0)
        memory_write("float", primitive + offsets.CFrame + 0x18, sinY)
        memory_write("float", primitive + offsets.CFrame + 0x1C, 0)
        memory_write("float", primitive + offsets.CFrame + 0x20, cosY)
    end)
    
    return writeSuccess
end

local function toggleSpinbot(state)
    spinbotEnabled = state
    
    if state then
        spinbotAngle = 0
        
        spawn(function()
            while spinbotEnabled do
                local char = player.Character
                if char then
                    local hrp = char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        spinbotAngle = (spinbotAngle + spinbotSpeed) % 360
                        writeRotation(hrp, spinbotAngle)
                    end
                end
                task.wait(0.016)
            end
        end)
    end
end

-- tracer functions
local function getTracerOrigin()
    local camera = workspace.CurrentCamera
    local viewport = camera.ViewportSize
    
    if tracerOrigin == "top" then
        return Vector2.new(viewport.X / 2, 0)
    elseif tracerOrigin == "bottom" then
        return Vector2.new(viewport.X / 2, viewport.Y)
    elseif tracerOrigin == "mouse" then
        local mouse = player:GetMouse()
        return Vector2.new(mouse.X, mouse.Y)
    elseif tracerOrigin == "center" then
        return Vector2.new(viewport.X / 2, viewport.Y / 2)
    end
    
    return Vector2.new(viewport.X / 2, viewport.Y)
end

local function updateTracers()
    local myChar = player.Character
    if not myChar then return end
    
    -- Use shared RGB hue
    local rgbColor = Color3.fromHSV(sharedRGBHue / 360, 1, 1)
    
    local origin = getTracerOrigin()
    local lineIndex = 1
    
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= player then
            local char = plr.Character
            if char then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                local humanoid = char:FindFirstChild("Humanoid")
                
                if hrp and humanoid and humanoid.Health > 0 then
                    local screenPos, onScreen = WorldToScreen(hrp.Position)
                    
                    -- Reuse existing line or create new one
                    local line = tracerLines[lineIndex]
                    if not line then
                        line = Drawing.new("Line")
                        line.Transparency = 1
                        tracerLines[lineIndex] = line
                    end
                    
                    if onScreen then
                        line.Visible = true
                        line.From = origin
                        line.To = screenPos
                        line.Color = rgbColor
                        line.Thickness = tracerThickness
                    else
                        line.Visible = false
                    end
                    
                    lineIndex = lineIndex + 1
                end
            end
        end
    end
    
    -- Hide extra lines
    for i = lineIndex, #tracerLines do
        tracerLines[i].Visible = false
    end
end

local function setTracerOrigin(origin)
    tracerOrigin = origin
end

local function toggleTracers(state)
    tracersEnabled = state
    
    if state then
        spawn(function()
            while tracersEnabled do
                updateTracers()
                task.wait(0.016)
            end
        end)
    else
        for _, line in pairs(tracerLines) do
            if line then
                line.Visible = false
            end
        end
    end
end

-- RGB ESP functions (box, name, health bar)
local function CreateESP(plr)
    if plr == player then return end
    
    local esp = {
        Box = Drawing.new("Square"),
        Name = Drawing.new("Text"),
        HealthBar = Drawing.new("Square"),
        HealthBarOutline = Drawing.new("Square")
    }
    
    -- Box
    esp.Box.Visible = false
    esp.Box.Filled = false
    esp.Box.Thickness = 2
    esp.Box.Transparency = 1
    esp.Box.ZIndex = 2
    
    -- Name
    esp.Name.Visible = false
    esp.Name.Center = true
    esp.Name.Outline = true
    esp.Name.Font = espFont
    esp.Name.Size = 16
    esp.Name.Transparency = 1
    esp.Name.ZIndex = 2
    
    -- Health Bar
    esp.HealthBar.Visible = false
    esp.HealthBar.Filled = true
    esp.HealthBar.Transparency = 1
    esp.HealthBar.ZIndex = 3
    
    -- Health Bar Outline
    esp.HealthBarOutline.Visible = false
    esp.HealthBarOutline.Filled = false
    esp.HealthBarOutline.Thickness = 1
    esp.HealthBarOutline.Color = Color3.new(0, 0, 0)
    esp.HealthBarOutline.Transparency = 1
    esp.HealthBarOutline.ZIndex = 2
    
    ESPObjects[plr] = esp
end

local function RemoveESP(plr)
    local esp = ESPObjects[plr]
    if esp then
        esp.Box:Remove()
        esp.Name:Remove()
        esp.HealthBar:Remove()
        esp.HealthBarOutline:Remove()
        ESPObjects[plr] = nil
    end
end

local function UpdateESP()
    -- Use shared RGB hue
    local rgbColor = Color3.fromHSV(sharedRGBHue / 360, 1, 1)
    
    for plr, esp in pairs(ESPObjects) do
        pcall(function()
            local char = plr.Character
            if not char then
                esp.Box.Visible = false
                esp.Name.Visible = false
                esp.HealthBar.Visible = false
                esp.HealthBarOutline.Visible = false
                return
            end
            
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local hum = char:FindFirstChild("Humanoid")
            local head = char:FindFirstChild("Head")
            
            if not hrp or not hum or not head or hum.Health <= 0 then
                esp.Box.Visible = false
                esp.Name.Visible = false
                esp.HealthBar.Visible = false
                esp.HealthBarOutline.Visible = false
                return
            end
            
            local screenPos, onScreen = WorldToScreen(hrp.Position)
            
            if onScreen then
                local headScreenPos = WorldToScreen(head.Position + Vector3.new(0, 0.5, 0))
                local feetScreenPos = WorldToScreen(hrp.Position - Vector3.new(0, 3, 0))
                
                local height = math.abs(headScreenPos.Y - feetScreenPos.Y)
                local width = height / 2
                
                -- Box
                esp.Box.Size = Vector2.new(width, height)
                esp.Box.Position = Vector2.new(screenPos.X - width / 2, screenPos.Y - height / 2)
                esp.Box.Color = rgbColor
                esp.Box.Visible = true
                
                -- Name
                esp.Name.Text = plr.Name
                esp.Name.Position = Vector2.new(screenPos.X, headScreenPos.Y - 20)
                esp.Name.Color = rgbColor
                esp.Name.Font = espFont
                esp.Name.Visible = true
                
                -- Health Bar
                local healthPercent = hum.Health / hum.MaxHealth
                local barHeight = height * healthPercent
                
                esp.HealthBar.Size = Vector2.new(3, barHeight)
                esp.HealthBar.Position = Vector2.new(screenPos.X - width / 2 - 6, screenPos.Y - height / 2 + (height - barHeight))
                esp.HealthBar.Color = Color3.new(1 - healthPercent, healthPercent, 0)
                esp.HealthBar.Visible = true
                
                esp.HealthBarOutline.Size = Vector2.new(3, height)
                esp.HealthBarOutline.Position = Vector2.new(screenPos.X - width / 2 - 6, screenPos.Y - height / 2)
                esp.HealthBarOutline.Visible = true
            else
                esp.Box.Visible = false
                esp.Name.Visible = false
                esp.HealthBar.Visible = false
                esp.HealthBarOutline.Visible = false
            end
        end)
    end
    
    -- Clean up boxes for players who left
    for plr, esp in pairs(ESPObjects) do
        if not plr or not plr.Parent then
            RemoveESP(plr)
        end
    end
end

local function setESPFont(fontName)
    local fontMap = {
        ["minecraft"] = Drawing.Fonts.Minecraft,
        ["monospace"] = Drawing.Fonts.Monospace,
        ["pixel"] = Drawing.Fonts.Pixel,
        ["fortnite"] = Drawing.Fonts.Fortnite
    }
    
    espFont = fontMap[fontName] or Drawing.Fonts.Monospace
    
    -- Update all existing ESP fonts
    for plr, esp in pairs(ESPObjects) do
        if esp and esp.Name then
            esp.Name.Font = espFont
        end
    end
end

local function toggleESP(state)
    espEnabled = state
    
    if state then
        -- Initialize ESP for existing players
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= player then
                CreateESP(plr)
            end
        end
        
        spawn(function()
            while espEnabled do
                sharedRGBHue = (sharedRGBHue + 2) % 360
                UpdateESP()
                task.wait(0.016)
            end
        end)
    else
        -- Hide all ESP
        for plr, esp in pairs(ESPObjects) do
            esp.Box.Visible = false
            esp.Name.Visible = false
            esp.HealthBar.Visible = false
            esp.HealthBarOutline.Visible = false
        end
    end
end

-- Player added/removed handlers
Players.PlayerAdded:Connect(function(plr)
    task.wait(1)
    if espEnabled then
        CreateESP(plr)
    end
end)

Players.PlayerRemoving:Connect(function(plr)
    RemoveESP(plr)
end)

local toggleUnwalk = v2

-- ui library
local ui = {}
do
    ui.__index = ui

    local plrs = game.Players
    local plr = plrs.LocalPlayer
    local mouse = plr:GetMouse()

    local rgb = Color3.fromRGB
    local v2 = Vector2.new

    local frappe = {
        crust = rgb(30, 25, 45),
        mantle = rgb(40, 35, 60),
        base = rgb(50, 45, 75),
        surface0 = rgb(65, 60, 95),
        surface1 = rgb(80, 75, 110),
        surface2 = rgb(95, 90, 125),
        overlay0 = rgb(115, 105, 150),
        overlay1 = rgb(135, 125, 170),
        overlay2 = rgb(155, 145, 190),
        subtext0 = rgb(175, 165, 210),
        subtext1 = rgb(200, 190, 230),
        text = rgb(220, 210, 245),
        rosewater = rgb(242, 213, 207),
        flamingo = rgb(238, 190, 190),
        pink = rgb(244, 184, 228),
        mauve = rgb(202, 158, 230),
        red = rgb(231, 130, 132),
        maroon = rgb(234, 153, 156),
        peach = rgb(239, 159, 118),
        yellow = rgb(229, 200, 144),
        green = rgb(166, 209, 137),
        teal = rgb(170, 140, 230),
        sky = rgb(180, 150, 235),
        sapphire = rgb(160, 130, 240),
        blue = rgb(150, 120, 235),
        lavender = rgb(190, 170, 245),
        overlay = rgb(130, 110, 180),
    }

    local function mp()
        return v2(mouse.X, mouse.Y)
    end

    local function mousebound(pos,size)
        local m = mp()
        if not m then return false end
        return m.X >= pos.X and m.X <= (pos.X + size.X) and m.Y >= pos.Y and m.Y <= (pos.Y + size.Y)
    end

    local function change(inst, tab)
        if typeof(inst) == "table" and #inst > 1 then
            for i_, v_ in inst do
                for i, v in tab do
                    v_[i] = v
                end
            end
        else
            for i, v in tab do
                inst[i] = v
            end
        end
    end

    local function create(drawing, properties)
        local d = Drawing.new(drawing)
        change(d, properties)
        return d
    end

    local function lerp(a, b, t)
        return a + (b - a) * t
    end

    local function getLerp(lerp_val,delta)
        return 1 - (0.5 ^ (delta * lerp_val * 60))
    end

    local function lerpRGB(c1, c2, t)
        local success,result = pcall(function()
            return rgb(
                math.floor(lerp(c1.R * 255, c2.R * 255, t)),
                math.floor(lerp(c1.G * 255, c2.G * 255, t)),
                math.floor(lerp(c1.B * 255, c2.B * 255, t))
            )
        end)
        if success then return result end
        if not success then return c1 end
    end

    local function textbound(str)
        return #str * 7, 7
    end

    local function centertext(str, position, size)
        local x,y = textbound(str)
        return v2(
            position.X + (size.X - x) / 2,
            position.Y + (size.Y - y*1.5) / 2
        )
    end

    local function createGradient(frameRect, colorStart, colorEnd, breaks)
        local colorStart = colorStart
        local colorEnd = colorEnd
        local bands = {}

        if not frameRect.Position then frameRect.Position = v2() end
        if not frameRect.Size then frameRect.Size = v2() end

        local breakHeight = frameRect.Size.Y / breaks

        for i = 0, breaks - 1 do
            local t = i / (breaks - 1)
            local color = lerpRGB(colorStart, colorEnd, t)

            local rect = Drawing.new("Square")
            rect.Filled = true
            rect.Color = color
            rect.Size = Vector2.new(frameRect.Size.X, breakHeight + 1)
            rect.Position = Vector2.new(frameRect.Position.X, frameRect.Position.Y + (i * breakHeight))
            table.insert(bands, rect)
        end

        return setmetatable({
            Remove = function()
                for i,v in bands do v:Remove() end
            end,
            ChangeColor = function(cs,ce)
                colorStart = cs
                colorEnd = ce

                for i,v in bands do
                    local t = i / (breaks - 1)
                    local color = lerpRGB(colorStart, colorEnd, t)
                    v.Color = color
                end
            end
        },{
            __index = function(_self,index)
                if index == "Size" then return frameRect.Size end
                return bands[1][index]
            end,
            __newindex = function(_self,index,val)
                for i,v in bands do
                    if index == "Size" then
                        frameRect.Size = val
                        breakHeight = frameRect.Size.Y / breaks
                        v.Size = v2(val.X, breakHeight+1)
                        v.Position = v2(frameRect.Position.X, frameRect.Position.Y + (i * breakHeight))
                    elseif index == "Position" then
                        frameRect.Position = val
                        v.Position = v2(frameRect.Position.X, frameRect.Position.Y + (i * breakHeight))
                    elseif index ~= "Color" then
                        v[index] = val
                    end
                end
            end
        })
    end

    local function createOutline(v, color, zindex)
        local out = Drawing.new("Square")
        change(out, {
            Position = v.Position + Vector2.new(1, 1),
            Size = v.Size + Vector2.new(-2,-2),
            Filled = true,
            Color = color or rgb(148, 156, 187),
            ZIndex = zindex or -1
        })
        return out
    end

    function ui:create(title,settings)
        local self = setmetatable({}, ui)
        local settings = settings or {}

        self.keys = {
            delete = { mem = 0x2E },
            minus = { mem = 0xBD },
            mouse1 = { mem = 0x01 },
            mouse2 = { mem = 0x02 },
            leftshift = { mem = 0xA0 },
        }

        for i, v in self.keys do
            v.click = false
            v.hold = false
        end

        self.w = 500
        self.h = 400

        if settings.size then
            self.w = settings.size.X
            self.h = settings.size.Y
        end

        local middle = (workspace.CurrentCamera.ViewportSize*.5) - (v2(self.w,self.h)*.5)
        self.x = middle.X
        self.y = middle.Y

        self.name = title or "UI"
        self.padding = 3
        self.th = 25
        self.taboffset = 45

        self.tabs = {}
        self.currenttab = 1

        self.closebind = "minus"

        self.transparency = 0
        self.open = true
        self.running = true

        self.border = 4

        self.colors = frappe

        self._last = 0
        self._draggable = false
        self._interacting = false

        local main = create("Square", {Filled = true, Color = self.colors.base})
        local main_outline = createOutline(main,self.colors.crust,-1)

        local mantle = create("Square",{Filled = true, Color = self.colors.mantle})
        local text = create("Text", {Text = self.name, Color = self.colors.text,ZIndex = 3, Outline = false})
        local gradient = createGradient({Position = v2(self.x,self.y), Size = v2(self.w,self.th)}, self.colors.base,self.colors.surface0,25)
        local gradient_outline = create("Line",{ZIndex = 1,Thickness = 2})

        gradient.ZIndex = 2

        self._dcache = {main,main_outline,mantle,text,gradient,gradient_outline}

        return self
    end

    function ui:step()
        local delta = 0.016
        self._last = self._last + delta

        local m = mp()

        local isHoveringUI = false
        if self.open then
            local _main = self._dcache[1]
            isHoveringUI = mousebound(_main.Position, v2(self.w, self.h))
        end
        
        self._interacting = isHoveringUI or self._dragging
        setrobloxinput(not self._interacting)

        for i, v in self.keys do
            local keydown = iskeypressed(v.mem)
            if keydown then
                if not v.hold and not v.click then
                    v.click = true
                else
                    v.click = false
                end
                v.hold = true
            else
                v.hold = false
            end
        end

        if self.keys[self.closebind].click then self.open = not self.open end

        if not self.open then 
            self.keys.mouse1.click = false 
            self.keys.mouse1.hold = false 
        end

        local function fetchtrans(transparency)
            return lerp(transparency,self.transparency,getLerp(.35,delta))
        end

        local _drawings = self._dcache
        local _colors = self.colors

        local _main = _drawings[1]
        local _mainoutline = _drawings[2]
        local _mantle = _drawings[3]
        local _text = _drawings[4]
        local _gradient = _drawings[5]
        local _gradientout = _drawings[6]

        change(_main,{
            Position = v2(self.x,self.y),
            Size = v2(self.w,self.h)
        })

        change(_mainoutline,{
            Position = v2(self.x,self.y)-(v2(.5,.5)*self.border),
            Size = v2(self.w+self.border,self.h+self.border)
        })

        change(_text,{
            Position = v2(self.x+5, self.y+self.th/2-5)
        })

        change(_mantle,{
            Position = v2(self.x+self.padding/2, self.y+(self.th+self.taboffset)+self.padding/2),
            Size = v2(self.w-self.padding,self.h-(self.th+self.taboffset)-self.padding)
        })

        change(_gradient,{Position = v2(self.x,self.y), Size = v2(self.w,self.th)})
        change(_gradientout,{
            From = v2(self.x,self.y+self.th+_gradientout.Thickness),
            To = v2(self.x+self.w,self.y+self.th+_gradientout.Thickness),
            Color = _colors.crust
        })

        for i,v in _drawings do
            v.Transparency = fetchtrans(v.Transparency)
        end

        self.transparency = self.open and (self.customtransparency or 1) or 0

        if mousebound(_main.Position,v2(self.w,self.th)) and self.open then
            if self.keys.mouse1.click then
                self._dragging = true
                self._dragoffset = m - v2(self.x,self.y)
            end
        end

        if self._dragging then
            if self.keys.mouse1.hold then
                self.x = m.x - self._dragoffset.x
                self.y = m.y - self._dragoffset.y
            else
                self._dragging = false
            end

            self.keys.mouse1.click = false
        end

        local tabWidth = (self.w - (self.padding * (#self.tabs + 1))) / math.max(#self.tabs, 1)
        local tabHeight = self.taboffset - self.padding

        for i, tab in self.tabs do
            local tabX = self.x+self.padding+(i - 1)*(tabWidth + self.padding)
            local tabY = self.y+self.th+self.padding+1

            change(tab.button, {
                Position = v2(tabX, tabY),
                Size = v2(tabWidth, tabHeight-self.padding*2),
                Transparency = fetchtrans(tab.button.Transparency),
                ZIndex = 2
            })

            change(tab.buttonoutline, {
                Position = tab.button.Position - v2(1, 1),
                Size = tab.button.Size + v2(2,3),
                Transparency = fetchtrans(tab.button.Transparency),
                Color = _colors.crust
            })

            if mousebound(tab.button.Position,tab.button.Size) and self.keys.mouse1.click then
                self.currenttab = i
            end

            change(tab.text, {
                Position = v2(tabX + 5, tabY + (tabHeight / 2) - 6),
                Transparency = fetchtrans(tab.text.Transparency),
                Color = (self.currenttab == i and _colors.text or _colors.subtext1)
            })

            if self.currenttab == i then
                setvisible(tab.sections,true)
                tab.button.ChangeColor(_colors.base,_colors.overlay)

                for index,section in tab.sections do
                    for i,v in section._dcache do
                        v.Transparency = fetchtrans(v.Transparency)
                    end

                    local section_container = section.section_container
                    local height = _mantle.Size.Y/(tab.side[section.side])
                    local width = _mantle.Size.X/2 - self.padding*2

                    change(section_container,{
                        Position = v2(self.padding+_mantle.Position.X+(section.side == "left" and 0 or width+self.padding*2),(self.padding+_mantle.Position.Y)+(section.sideindex*height)),
                        Size = v2(width,height-self.padding*2),
                        Color = _colors.base
                    })

                    change(section.section_outline,{
                        Position = section_container.Position - v2(1, 1),
                        Size = section_container.Size + v2(2,2),
                        Color = _colors.crust
                    })

                    change(section.buttonbg,{
                        Position = section_container.Position,
                        Size = v2(section_container.Size.X, 20),
                        Color = _colors.crust
                    })

                    for num, sub in section.sections do
                        local section_items = sub.elements
                        local selected = section.index == num

                        local itemStartPosition = (section_container.Position.Y+section.buttonbg.Size.Y+self.padding/2)+1

                        for _, item in section_items do
                            if not selected then
                                item.ignoreVisible = true
                                for i,v in item._dcache do
                                    v.Visible = false
                                end
                                continue
                            else
                                item.ignoreVisible = false
                            end

                            local type = item.class
                            local containerSize = section_container.Size
                            local containerPos = section_container.Position

                            if type == "toggle" then
                                local togglebutton = item.togglebutton
                                local outline = item.toggleoutline
                                local text = item.text
                                local height = item.height

                                change(togglebutton,{
                                    Size = v2(height,height),
                                    Position = v2(containerPos.X+self.padding+1, itemStartPosition),
                                    Transparency = fetchtrans(togglebutton.Transparency)
                                })
                                
                                change(outline,{
                                    Position = togglebutton.Position - v2(1, 1),
                                    Size = togglebutton.Size + v2(2,3),
                                    Transparency = fetchtrans(outline.Transparency),
                                    Color = _colors.crust
                                })
                                change(text, {
                                    Position = v2(togglebutton.Position.X+height+self.padding*2, centertext(text.Text,togglebutton.Position,togglebutton.Size).Y),
                                    Transparency = fetchtrans(text.Transparency),
                                    Color = _colors.text
                                })

                                if mousebound(togglebutton.Position,togglebutton.Size) and self.keys.mouse1.click then
                                    item.state = not item.state
                                    item.callback(item.state)
                                end
                                
                                if item.state then
                                    togglebutton.ChangeColor(self.colors.teal,self.colors.sapphire)
                                else
                                    togglebutton.ChangeColor(self.colors.mantle,self.colors.crust)
                                end

                                itemStartPosition+=(height+self.padding*2)
                            elseif type == "slider" then
                                local sliderbar = item.sliderbar
                                local sliderfill = item.sliderfill
                                local slideroutline = item.slideroutline
                                local text = item.text
                                local valuetext = item.valuetext
                                local height = item.height
                                local sliderWidth = containerSize.X - self.padding*8

                                change(text, {
                                    Position = v2(containerPos.X+self.padding+1, itemStartPosition),
                                    Transparency = fetchtrans(text.Transparency),
                                    Color = _colors.text
                                })

                                itemStartPosition += 15

                                change(sliderbar,{
                                    Size = v2(sliderWidth,height),
                                    Position = v2(containerPos.X+self.padding+1, itemStartPosition),
                                    Transparency = fetchtrans(sliderbar.Transparency)
                                })

                                change(slideroutline,{
                                    Position = sliderbar.Position - v2(1, 1),
                                    Size = sliderbar.Size + v2(2,2),
                                    Transparency = fetchtrans(slideroutline.Transparency),
                                    Color = _colors.crust
                                })

                                local percent = (item.value - item.min) / (item.max - item.min)
                                change(sliderfill,{
                                    Size = v2(sliderWidth * percent, height),
                                    Position = sliderbar.Position,
                                    Transparency = fetchtrans(sliderfill.Transparency)
                                })

                                change(valuetext,{
                                    Text = tostring(math.floor(item.value)),
                                    Position = v2(sliderbar.Position.X + sliderWidth - 15, centertext(valuetext.Text,sliderbar.Position,sliderbar.Size).Y),
                                    Transparency = fetchtrans(valuetext.Transparency),
                                    Color = _colors.text
                                })

                                if mousebound(sliderbar.Position,sliderbar.Size) and self.keys.mouse1.hold then
                                    local mouseX = m.x
                                    local relativeX = mouseX - sliderbar.Position.X
                                    local newPercent = math.clamp(relativeX / sliderWidth, 0, 1)
                                    item.value = item.min + (item.max - item.min) * newPercent
                                    spawn(function()
                                        item.callback(item.value)
                                    end)
                                end

                                itemStartPosition+=(height+self.padding*4)
                            elseif type == "dropdown" then
                                local button = item.button
                                local outline = item.buttonoutline
                                local labeltext = item.labeltext
                                local valuetext = item.valuetext
                                local arrow = item.arrow
                                local height = item.height
                                local buttonWidth = containerSize.X - self.padding * 2
                                
                                change(button, {
                                    Size = v2(buttonWidth-self.padding, height),
                                    Position = v2(containerPos.X + self.padding + 1, itemStartPosition),
                                    Transparency = fetchtrans(button.Transparency)
                                })
                                
                                change(outline, {
                                    Position = button.Position - v2(1, 1),
                                    Size = button.Size + v2(2, 3),
                                    Transparency = fetchtrans(outline.Transparency),
                                    Color = _colors.crust
                                })
                                
                                change(labeltext, {
                                    Position = v2(button.Position.X + 5, centertext(labeltext.Text, button.Position, button.Size).Y),
                                    Transparency = fetchtrans(labeltext.Transparency),
                                    Color = _colors.text
                                })
                                
                                local valueWidth = textbound(item.selected)
                                change(valuetext, {
                                    Text = item.selected,
                                    Position = v2(button.Position.X + button.Size.X - valueWidth - 15, centertext(valuetext.Text, button.Position, button.Size).Y),
                                    Transparency = fetchtrans(valuetext.Transparency),
                                    Color = _colors.subtext1
                                })
                                
                                change(arrow, {
                                    Text = item.open and "-" or "+",
                                    Position = v2(button.Position.X + button.Size.X - 10, centertext(arrow.Text, button.Position, button.Size).Y),
                                    Transparency = fetchtrans(arrow.Transparency),
                                    Color = _colors.subtext1
                                })

                                if mousebound(button.Position, button.Size) and self.keys.mouse1.click then
                                    item.open = not item.open
                                    self.keys.mouse1.click = false
                                end

                                if item.open then
                                    local optionHeight = 16
                                    local totalHeight = #item.options * optionHeight

                                    change(item.optionsContainer, {
                                        Position = v2(button.Position.X, button.Position.Y + height + 2),
                                        Size = v2(buttonWidth-self.padding, totalHeight+self.padding*2),
                                        Transparency = fetchtrans(item.optionsContainer.Transparency),
                                        Color = _colors.mantle,
                                        Visible = true
                                    })
                                    
                                    change(item.optionsOutline, {
                                        Position = item.optionsContainer.Position - v2(1, 1),
                                        Size = item.optionsContainer.Size + v2(2, 2),
                                        Transparency = fetchtrans(item.optionsOutline.Transparency),
                                        Color = _colors.crust,
                                        Visible = true
                                    })

                                    for i,v in item.optionElements do
                                        local centered = centertext(v.Text,item.optionsContainer.Position,item.optionsContainer.Size)
                                        change(v,{
                                            Position = v2(centered.X, item.optionsContainer.Position.Y+(self.padding*2)+(optionHeight*(i-1))),
                                            Transparency = fetchtrans(v.Transparency),
                                            Color = _colors.text,
                                            Visible = true
                                        })

                                        if mousebound(v.Position, v2(item.optionsContainer.Size.X,optionHeight)) and self.keys.mouse1.click and item.selected ~= v.Text then
                                            item.selected = v.Text
                                            item.callback(item.selected)
                                            item.open = false
                                            self.keys.mouse1.click = false
                                        end
                                    end
                                else
                                    change(item.optionsContainer, {
                                        Visible = false,
                                        Transparency = 0
                                    })
                                    change(item.optionsOutline, {
                                        Visible = false,
                                        Transparency = 0
                                    })

                                    for i,v in item.optionElements do
                                        change(v, {
                                            Visible = false,
                                            Transparency = 0
                                        })
                                    end
                                end

                                itemStartPosition+=(height+self.padding*2)
                            end
                        end

                        local sbuttonwidth = textbound(sub.name)*1.1
                        local offset = section.sections[num-1] and (section.sections[num-1].button.Position.X+section.sections[num-1].button.Size.X) or section_container.Position.X
                        change(sub.button,{
                            Position = v2(offset,section_container.Position.Y),
                            Size = v2(sbuttonwidth+3,section.buttonbg.Size.Y-2)
                        })

                        change({sub.button,sub.buttontext},{Visible = true, Transparency = fetchtrans(sub.button.Transparency)})

                        if section.index == num then
                            sub.button.ChangeColor(_colors.mantle,_colors.base)
                        else
                            sub.button.ChangeColor(_colors.mantle,_colors.crust)
                        end

                        change(sub.buttontext,{
                            Position = centertext(sub.name,sub.button.Position,sub.button.Size),
                            Color = _colors.text
                        })

                        if mousebound(sub.button.Position,sub.button.Size) and self.keys.mouse1.click then
                            section.index = num
                        end
                    end
                end
            else
                setvisible(tab.sections,false)
                for index,section in tab.sections do
                    for i,section2 in section.sections do
                        for i,v in section2._dcache do
                            v.Visible = false
                        end
                    end
                end
                tab.button.ChangeColor(_colors.mantle,_colors.crust)
            end
        end
    end

    function ui:tab(name)
        local tab = {}

        tab.tabindex = #self.tabs+1
        tab.name = name
        tab.button = createGradient({Size = v2(200,20), ZIndex = 3},self.colors.mantle,self.colors.crust,15)
        tab.text = create("Text",{Text = tab.name, ZIndex = 4, Outline = false})
        tab.buttonoutline = createOutline(tab.button,self.colors.crust,1)

        tab.sections = {}
        tab.side = {
            right = 0,
            left = 0
        }
        tab.menu = self

        tab._dcache = {tab.button,tab.text,tab.buttonoutline}

        tab.section = section

        self.tabs[tab.tabindex] = tab

        return tab
    end

    function addsection(self,name)
        local section = {}
        
        section.colors = self.colors
        section.name = name
        section.section_container = self.section_container
        section.button = createGradient({Position = v2(),Size = v2()},self.colors.mantle,self.colors.base,25)
        section.button.ZIndex = 4
        section.buttontext = create("Text",{
            Text = name,
            Color = self.colors.text,
            ZIndex = 5,
            Outline = false
        })

        section.elements = {}
        section.addtoggle = toggle
        section.addslider = slider
        section.adddropdown = dropdown

        section._dcache = {
            section.button,
            section.buttontext
        }

        table.insert(self.sections,section)

        return section
    end

    function section(self,name,side)
        local section = {}

        local side = side and "right" or "left"

        section.section_container = create("Square",{
            Filled = true,
            Color = self.menu.colors.base,
            ZIndex = 2
        })
        section.section_outline = createOutline(section.section_container,self.menu.colors.crust,1)

        section.buttonbg = create("Square",{
            Filled = true,
            Color = self.menu.colors.crust,
            ZIndex = 3,
        })

        section.button = createGradient({Position = v2(),Size = v2()},self.menu.colors.mantle,self.menu.colors.base,25)
        section.button.ZIndex = 4

        section.buttontext = create("Text",{
            Text = name,
            Color = self.menu.colors.text,
            ZIndex = 5,
            Outline = false
        })
        
        self.side[side] += 1

        section.colors = self.menu.colors
        section.name = name
        section.sections = {section}
        section.index = 1
        section.sideindex = self.side[side]-1
        section.side = side
        section.addsection = addsection

        section.addtoggle = toggle
        section.addslider = slider
        section.adddropdown = dropdown

        section.elements = {}

        section._dcache = {
            section.section_container,
            section.section_outline,
            section.buttonbg,
            section.button,
            section.buttontext
        }

        table.insert(self.sections,section)

        return section
    end

    function setvisible(tbl, visible, visited)
        visited = visited or {}

        if visited[tbl] then return end
        visited[tbl] = true

        for index, value in pairs(tbl) do
            if type(value) == 'table' then
                if value.ignoreVisible then continue end
                if value._dcache then
                    for i,v in value._dcache do
                        v.Visible = visible or false
                    end
                end

                setvisible(value, visible, visited)
            end
        end
    end

    function toggle(self,data)
        local name = data.Name
        local callback = data.Callback

        local toggle = {
            height = 18,
            class = "toggle",
            callback = callback or function() end,
            index = #self.elements+1,
            state = false
        }

        toggle.text = create("Text",{Text = name, Color = self.colors.text,ZIndex = 5,Outline = false})
        toggle.togglebutton = createGradient({Position = v2(),Size = v2()},self.colors.mantle,self.colors.crust,25)
        toggle.togglebutton.ZIndex = 4
        toggle.toggleoutline = createOutline(toggle.togglebutton,self.colors.crust,3)

        toggle._dcache = {
            toggle.togglebutton,
            toggle.toggleoutline,
            toggle.text
        }

        table.insert(self.elements,toggle)
        return toggle
    end

    function slider(self,data)
        local name = data.Name
        local min = data.Min or 0
        local max = data.Max or 100
        local default = data.Default or min
        local callback = data.Callback

        local slider = {
            height = 10,
            class = "slider",
            callback = callback or function() end,
            index = #self.elements+1,
            value = default,
            min = min,
            max = max
        }

        slider.text = create("Text",{Text = name, Color = self.colors.text,ZIndex = 5,Outline = false})
        slider.sliderbar = create("Square",{Filled = true, Color = self.colors.mantle,ZIndex = 4})
        slider.sliderfill = createGradient({Position = v2(),Size = v2()},self.colors.teal,self.colors.sapphire,15)
        slider.sliderfill.ZIndex = 5
        slider.slideroutline = createOutline(slider.sliderbar,self.colors.crust,3)
        slider.valuetext = create("Text",{Text = tostring(math.floor(default)), Color = self.colors.text,ZIndex = 5,Outline = false})

        slider._dcache = {
            slider.sliderbar,
            slider.sliderfill,
            slider.slideroutline,
            slider.text,
            slider.valuetext
        }

        table.insert(self.elements,slider)
        return slider
    end

    function dropdown(self, data)
        local name = data.Name
        local options = data.Options or {}
        local default = data.Default or (options[1] or "None")
        local callback = data.Callback

        local dropdown = {
            class = "dropdown",
            callback = callback or function() end,
            options = options,
            selected = default,
            open = false,
            height = 18,
            index = #self.elements+1,
            optionsContainer = nil,
            optionsOutline = nil,
            optionElements = {},
        }

        dropdown.button = createGradient({Position = v2(), Size = v2()},self.colors.mantle,self.colors.crust,15)
        dropdown.button.ZIndex = 4
        dropdown.buttonoutline = createOutline(dropdown.button, self.colors.crust, 3)
        dropdown.labeltext = create("Text", {Text = name,Color = self.colors.text,ZIndex = 5,Outline = false})
        dropdown.valuetext = create("Text", {Text = dropdown.selected,Color = self.colors.subtext1,ZIndex = 5,Outline = false})
        dropdown.arrow = create("Text", {Text = "+", Color = self.colors.subtext1,ZIndex = 5,Outline = false})

        dropdown.optionsContainer = create("Square", {Filled = true,Color = self.colors.mantle,ZIndex = 10,Visible = false})
        dropdown.optionsOutline = createOutline(dropdown.optionsContainer, self.colors.crust, 9)
        dropdown.optionsOutline.Visible = false

        for i,v in options do
            dropdown.optionElements[i] = create("Text",{
                Text = v,
                ZIndex = 11,
                Outline = false,
                Visible = false,
                Color = self.colors.text
            })
        end

        dropdown._dcache = {
            dropdown.button,
            dropdown.buttonoutline,
            dropdown.labeltext,
            dropdown.valuetext,
            dropdown.arrow,
            dropdown.optionsContainer,
            dropdown.optionsOutline,
        }

        for i,v in dropdown.optionElements do
            table.insert(dropdown._dcache,v)
        end

        table.insert(self.elements, dropdown)
        return dropdown
    end
end

-- create ui
local lib = ui:create("chroma.io",{
    size = Vector2.new(500,300)
})

local tab1 = lib:tab("Main")
local tab2 = lib:tab("Miscellaneous")

local main_section = tab1:section("Unwalk",false)

main_section:addtoggle{
    Name = "Enable Unwalk",
    Callback = function(v)
        toggleUnwalk(v)
    end
}

local visual_section = tab1:section("Visuals",true)

visual_section:addtoggle{
    Name = "Player ESP",
    Callback = function(v)
        toggleESP(v)
    end
}

visual_section:adddropdown{
    Name = "ESP Font",
    Options = {"minecraft", "monospace", "pixel", "fortnite"},
    Default = "monospace",
    Callback = function(v)
        setESPFont(v)
    end
}

visual_section:addtoggle{
    Name = "Tracers",
    Callback = function(v)
        toggleTracers(v)
    end
}

visual_section:adddropdown{
    Name = "Tracer Origin",
    Options = {"bottom", "top", "center", "mouse"},
    Default = "bottom",
    Callback = function(v)
        setTracerOrigin(v)
    end
}

visual_section:addslider{
    Name = "Tracer Thickness",
    Min = 1,
    Max = 5,
    Default = 2,
    Callback = function(v)
        tracerThickness = v
    end
}

local misc_section = tab2:section("Movement",false)

misc_section:addtoggle{
    Name = "Spinbot",
    Callback = function(v)
        toggleSpinbot(v)
    end
}

misc_section:addslider{
    Name = "Spin Speed",
    Min = 5,
    Max = 50,
    Default = 20,
    Callback = function(v)
        spinbotSpeed = v
    end
}

-- main loop
spawn(function()
    while lib.running do
        lib:step()
        wait(0.016)
    end
end)

print("chroma.io loaded!")
print("use - to toggle ui")