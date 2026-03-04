local Webhooks = {}

Webhooks.Config = {
    Enabled = false,
    Url = "",
}

function Webhooks.Log(message: string)
    if not Webhooks.Config.Enabled then
        return
    end

    -- Placeholder for HttpService:PostAsync webhook call.
    print("[Habeless Hub Webhook] " .. message)
end

return Webhooks
