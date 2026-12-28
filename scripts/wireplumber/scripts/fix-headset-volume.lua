local mixer = Plugin.find("mixer-api")

local sinks = ObjectManager {
    Interest {
        type = "node",
        Constraint { "media.class", "=", "Audio/Sink" },
        Constraint { "node.name", "matches", "*MCHOSE_V9_PRO*" }
    }
}

sinks:connect("object-added", function (_, node)
    local id = node["bound-id"]

    Core.timeout_add(400, function ()
        local state = mixer:call("get-volume", id)

        if state and state.volume then
            mixer:call("set-volume", id, {
                volume = state.volume
            })
        end

        return false
    end)
end)

sinks:activate()
