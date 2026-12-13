
local storage = minetest.get_mod_storage()

local function get_tag(name)
    local raw = storage:get_string("tag:" .. name)
    if raw == "" then
        return nil
    end

    local ok, data = pcall(minetest.parse_json, raw)
    if ok and type(data) == "table"
        and type(data.tag) == "string"
        and type(data.color) == "string"
        and data.color:match("^#%x%x%x%x%x%x$") then
        return data
    end

    return nil
end

minetest.register_chatcommand("tagset", {
    params = "<player> <#RRGGBB> <tag>",
    description = "Set a player's colored chat tag",
    privs = {server = true},
    func = function(name, param)
        local target, color, tag =
            param:match("^(%S+)%s+(#%x%x%x%x%x%x)%s+(.+)$")

        if not target or not tag then
            return false, "Usage: /tagset <player> <#RRGGBB> <tag>"
        end

        tag = tag:match("^%s*(.-)%s*$")
        if tag == "" or #tag > 40 then
            return false, "The tag must contain between 1 and 40 characters."
        end

        color = color:upper()

        storage:set_string("tag:" .. target, minetest.write_json({
            tag = tag,
            color = color
        }))

        return true, "Chat tag for " .. target .. " has been set: " .. tag
    end,
})

minetest.register_chatcommand("tagremove", {
    params = "<player>",
    description = "Remove a player's chat tag",
    privs = {server = true},
    func = function(name, param)
        local target = param:match("^%s*(%S+)%s*$")
        if not target then
            return false, "Usage: /tagremove <player>"
        end

        storage:set_string("tag:" .. target, "")
        return true, "Chat tag for " .. target .. " has been removed."
    end,
})

minetest.register_on_chat_message(function(name, message)
    local data = get_tag(name)
    if not data then
        return false
    end

    local colored_tag = minetest.colorize(
        data.color,
        "[" .. data.tag .. "]"
    )

    minetest.chat_send_all(colored_tag .. " " .. name .. ": " .. message)
    return true
end)

minetest.log("action", "[colorful_chat_tags] Loaded custom chat tags.")
