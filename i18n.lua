-- Russian localization for SARDOINKY
-- Loads the original localization core and adds the Russian language.
local core = assert(love.filesystem.load("i18n_core.lua"))()

local hasRussian = false
for _, lang in ipairs(core.LANGUAGES) do
    if lang.id == "ru" then hasRussian = true break end
end
if not hasRussian then
    table.insert(core.LANGUAGES, { id = "ru", name = "РУССКИЙ", steam = "russian" })
end

-- The game's decorative fonts (Gochi Hand, Grenze Gotisch) have no Cyrillic
-- glyphs. Give every created font a Pangolin fallback so Russian text always
-- renders, even in headings drawn with those fonts.
if love.graphics and love.graphics.newFont and not love.graphics.__ruFontPatch then
    love.graphics.__ruFontPatch = true
    local newFont = love.graphics.newFont
    local fallbackPath = "assets/fonts/pangolin/pangolin-regular.ttf"
    local insidePatch = false

    love.graphics.newFont = function(a, b, c, d)
        local font = newFont(a, b, c, d)
        if insidePatch or type(font) ~= "userdata" then
            return font
        end

        local size
        if type(a) == "number" then
            size = a
        elseif type(a) == "string" then
            size = b
        elseif type(b) == "number" then
            size = b
        end

        local path = type(a) == "string" and a or ""
        if size and not path:find("pangolin", 1, true) then
            insidePatch = true
            local ok, fallback = pcall(newFont, fallbackPath, size)
            insidePatch = false
            if ok and fallback then
                pcall(function() font:setFallbacks(fallback) end)
            end
        end
        return font
    end
end

-- A couple of time labels are formatted in code rather than in the language
-- files ("6m 26s"). Convert them to Russian units on the fly.
if love.graphics and not love.graphics.__ruTimePatch then
    love.graphics.__ruTimePatch = true
    local function fixTime(text)
        if type(text) == "string" and #text <= 24 then
            text = text:gsub("(%d+)m", "%1м"):gsub("(%d+)s", "%1с")
        end
        return text
    end
    if love.graphics.print then
        local print = love.graphics.print
        love.graphics.print = function(text, ...)
            return print(fixTime(text), ...)
        end
    end
    if love.graphics.printf then
        local printf = love.graphics.printf
        love.graphics.printf = function(text, ...)
            return printf(fixTime(text), ...)
        end
    end
end

return core
