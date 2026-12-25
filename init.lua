local storage = minetest.get_mod_storage()

-- Privileges

minetest.register_privilege("cct_set", {
    description = "Can set and change chat tags"
})

minetest.register_privilege("cct_remove", {
    description = "Can remove chat tags"
})

minetest.register_privilege("cct_admin", {
    description = "Full access to Colorful Chat Tags"
})

local function has_access(name, privilege)
    return minetest.check_player_privs(name, {
        cct_admin = true
    }) or minetest.check_player_privs(name, {
        [privilege] = true
    })
end

-- Tag storage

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

local function format_name(name)
    local data = get_tag(name)

    if not data then
        return name
    end

    local colored_tag = minetest.colorize(
        data.color,
        "[" .. data.tag .. "]"
    )

    return colored_tag .. " " .. name
end

colorful_chat_tags = colorful_chat_tags or {}

colorful_chat_tags.format_name = format_name

-- Set tag

minetest.register_chatcommand("tagset", {
    params = "<player> <#RRGGBB> <tag>",
    description = "Set a player's colored chat tag",

    func = function(name, param)
        if not has_access(name, "cct_set") then
            return false, "You don't have permission to use this command."
        end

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

        minetest.log(
            "action",
            "[colorful_chat_tags] " .. name ..
            " set a tag for " .. target .. "."
        )

        return true, "Chat tag for " .. target .. " has been set: " .. tag
    end,
})

-- Remove tag

minetest.register_chatcommand("tagremove", {
    params = "<player>",
    description = "Remove a player's chat tag",

    func = function(name, param)
        if not has_access(name, "cct_remove") then
            return false, "You don't have permission to use this command."
        end

        local target = param:match("^%s*(%S+)%s*$")

        if not target then
            return false, "Usage: /tagremove <player>"
        end

        storage:set_string("tag:" .. target, "")

        minetest.log(
            "action",
            "[colorful_chat_tags] " .. name ..
            " removed the tag of " .. target .. "."
        )

        return true, "Chat tag for " .. target .. " has been removed."
    end,
})

-- Tag information

minetest.register_chatcommand("taginfo", {
    params = "<player>",
    description = "Show information about a player's chat tag",

    func = function(name, param)
        if not has_access(name, "cct_admin") then
            return false, "You don't have permission to use this command."
        end

        local target = param:match("^%s*(%S+)%s*$")

        if not target then
            return false, "Usage: /taginfo <player>"
        end

        local data = get_tag(target)

        if not data then
            return true, "Player " .. target .. " has no chat tag."
        end

        return true,
            "Tag: " .. data.tag .. " | Color: " .. data.color
    end,
})

-- Direct messages

local function send_dm(name, param)
    if not minetest.check_player_privs(name, { shout = true }) then
        return false, "You don't have permission to use chat."
    end

    local target, message =
        param:match("^%s*(%S+)%s+(.+)$")

    if not target or not message then
        return false, "Usage: /msg <player> <message>"
    end

    message = message:match("^%s*(.-)%s*$")

    if message == "" then
        return false, "Message cannot be empty."
    end

    local player = minetest.get_player_by_name(target)

    if not player then
        return false, "Player " .. target .. " is not online."
    end

    minetest.chat_send_player(
        target,
        "DM from " .. format_name(name) .. ": " .. message
    )

    minetest.chat_send_player(
        name,
        "DM sent to " .. format_name(target) .. ": " .. message
    )

    return true
end

-- Intercept the built-in /msg command

minetest.register_on_chatcommand(function(name, command, param)
    if command ~= "msg" then
        return false
    end

    local ok, err = send_dm(name, param)

    if not ok then
        minetest.chat_send_player(name, err)
    end

    return true
end)

-- Additional /tell command

minetest.register_chatcommand("tell", {
    params = "<player> <message>",
    description = "Send a direct message to a player",
    privs = { shout = true },

    func = function(name, param)
        return send_dm(name, param)
    end,
})

-- Public chat

if not minetest.get_modpath("localchat") then
    minetest.register_on_chat_message(function(name, message)
        -- Do not intercept chat commands.
        if message:sub(1, 1) == "/" then
            return false
        end

        -- Enforce the shout privilege.
        if not minetest.check_player_privs(name, { shout = true }) then
            minetest.chat_send_player(
                name,
                "You don't have permission to use chat."
            )
            return true
        end

        local data = get_tag(name)

        -- Let the default handler process messages without tags.
        if not data then
            return false
        end

        local colored_tag = minetest.colorize(
            data.color,
            "[" .. data.tag .. "]"
        )

        local formatted_message =
            colored_tag .. " " .. name .. ": " .. message

        -- Log tagged public messages.
        minetest.log(
            "action",
            "<" .. name .. "> " .. message
        )

        minetest.chat_send_all(formatted_message)

        return true
    end)
end
-- LocalChat compatibility

if minetest.get_modpath("localchat") then
    minetest.register_on_mods_loaded(function()
        for index, callback in ipairs(core.registered_on_chat_messages) do
            local origin = core.callback_origins[callback]

            if origin and origin.mod == "localchat" then
                local original_callback = callback

                local wrapped_callback = function(name, message)
                    local original_send = minetest.chat_send_player

                    minetest.chat_send_player = function(recipient, text, ...)
                        if type(text) == "string" and get_tag(name) then
                            local plain = text:gsub("\27%(c@.-%)", "")

                            local local_prefix = "(L) <" .. name .. "> "
                            local global_prefix = "(G) <" .. name .. "> "

                            if plain:sub(1, #local_prefix) == local_prefix
                                or plain:sub(1, #global_prefix) == global_prefix then
                                local position = text:find(name, 1, true)

                                if position then
                                    text = text:sub(1, position - 1)
                                        .. format_name(name)
                                        .. text:sub(position + #name)
                                end
                            end
                        end

                        return original_send(recipient, text, ...)
                    end

                    local success, result = pcall(original_callback, name, message)

                    minetest.chat_send_player = original_send

                    if not success then
                        error(result, 0)
                    end

                    return result
                end

                core.registered_on_chat_messages[index] = wrapped_callback
                core.callback_origins[wrapped_callback] = origin

                minetest.log("action", "[CCT] LocalChat compatibility enabled.")
                break
            end
        end
    end)
end
minetest.log(
    "action",
    "[colorful_chat_tags] Loaded Colorful Chat Tags v1.2.0."
)
