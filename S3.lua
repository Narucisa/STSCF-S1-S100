obs = obslua

-- SETTINGS
local source_name = ""
local start_count = 2049
local end_count = 4096
local export_path = ""
local current = 1

--------------------------------------------------

function script_description()
    return "Text Counter Export Script\nText: 1 → 200\nWhite text, black outline\nExports PNG images"
end

function script_properties()
    local props = obs.obs_properties_create()

    obs.obs_properties_add_text(props, "source_name", "Text (GDI+) Source", obs.OBS_TEXT_DEFAULT)
    obs.obs_properties_add_int(props, "start_count", "Start Count", 2049, 4096, 1)
    obs.obs_properties_add_int(props, "end_count", "End Count", 2049, 4096, 1)
    obs.obs_properties_add_path(props, "export_path", "Export Folder",
        obs.OBS_PATH_DIRECTORY, nil, nil)

    obs.obs_properties_add_button(props, "start_btn", "Start Export", start_export)

    return props
end

function script_update(settings)
    source_name = obs.obs_data_get_string(settings, "source_name")
    start_count = obs.obs_data_get_int(settings, "start_count")
    end_count = obs.obs_data_get_int(settings, "end_count")
    export_path = obs.obs_data_get_string(settings, "export_path")
end

--------------------------------------------------

function start_export()
    if source_name == "" or export_path == "" then
        obs.script_log(obs.LOG_WARNING, "Source name or export path missing")
        return
    end

    current = start_count
    obs.timer_add(step, 50)
end

function step()
    if current > end_count then
        obs.timer_remove(step)
        obs.script_log(obs.LOG_INFO, "Export finished")
        return
    end

    local source = obs.obs_get_source_by_name(source_name)
    if source ~= nil then
        local settings = obs.obs_source_get_settings(source)

        -- Set text
        obs.obs_data_set_string(settings, "text", tostring(current))

        -- White text
        obs.obs_data_set_int(settings, "color", 0xFFFFFFFF)

        -- Enable outline
        obs.obs_data_set_bool(settings, "outline", true)
        obs.obs_data_set_int(settings, "outline_color", 0xFF000000)
        obs.obs_data_set_int(settings, "outline_size", 2)

        obs.obs_source_update(source, settings)
        obs.obs_data_release(settings)

        -- Screenshot
        local filename = string.format("%s/%03d.png", export_path, current)
        obs.obs_frontend_take_source_screenshot(source, filename)

        obs.obs_source_release(source)
    end

    current = current + 1
end
