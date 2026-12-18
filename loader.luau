local KEY = tostring(getgenv().Key or "")
local URL = "https://ctd-loader.okyfjtr.workers.dev/load"

if KEY == "" then
	warn("[CTD] put a line  getgenv().Key = \"KEY-....\"  ABOVE the loadstring line")
	return
end

local req = request or http_request or (syn and syn.request) or (http and http.request)
if not req then warn("[CTD] executor has no HTTP request function") return end

local HWID
pcall(function() HWID = game:GetService("RbxAnalyticsService"):GetClientId() end)
HWID = HWID or (gethwid and gethwid()) or "unknown"

local res = req({
	Url = URL,
	Method = "POST",
	Headers = { ["Content-Type"] = "application/json" },
	Body = game:GetService("HttpService"):JSONEncode({
		key = KEY, hwid = HWID,
		place = tostring(game.PlaceId), universe = tostring(game.GameId),
	}),
})

if not res or res.StatusCode ~= 200 then
	warn("[CTD] " .. tostring(res and res.Body or "no response"))
	return
end

local fn, err = loadstring(res.Body)
if not fn then warn("[CTD] load error: " .. tostring(err)) return end
fn()
