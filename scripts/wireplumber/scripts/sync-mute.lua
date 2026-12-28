local mixer = Plugin.find("mixer-api")
local defaults = Plugin.find("default-nodes-api")

local sinks = ObjectManager {
    Interest {
        type = "node",
        Constraint { "media.class", "=", "Audio/Sink" },
    }
}

sinks:activate()

local function sync_mute()
    local id = defaults:call("get-default-node", "Audio/Sink")
    local master = mixer:call("get-volume", id)

    if not master or master.mute == nil then
        return true
    end

    for node in sinks:iterate() do
        local sink_id = node["bound-id"]

        if sink_id ~= id then
            local state = mixer:call("get-volume", sink_id)

            if state and state.mute ~= master.mute then
                mixer:call("set-volume", sink_id, {
                    mute = master.mute
                })
            end
        end
    end

    return true
end

Core.timeout_add(250, sync_mute)
