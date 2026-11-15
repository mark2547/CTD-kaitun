-- ===== CTD loader (host this on GitHub) =====
-- Put this file in a PUBLIC GitHub repo. Users run:
--
--   getgenv().Key = "CTD-XXXX-XXXX-XXXX"
--   loadstring(game:HttpGet("https://raw.githubusercontent.com/<user>/<repo>/main/loader.luau"))()
--
-- It reads the key from getgenv().Key, locks it to the device (HWID), asks your
-- Cloudflare Worker to validate, and runs the real script it returns.
-- Contains NO secret — safe to be public. The real check happens on the Worker.

local KEY = tostring(getgenv().Key or "")
local URL = "https://ctd-loader.okyfjtr.workers.dev/load"

if KEY == "" then
	warn("[CTD] put a line  getgenv().Key = \"CTD-....\"  ABOVE the loadstring line")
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
	Body = game:GetService("HttpService"):JSONEncode({ key = KEY, hwid = HWID }),
})

if not res or res.StatusCode ~= 200 then
	warn("[CTD] " .. tostring(res and res.Body or "no response"))
	return
end

local fn, err = loadstring(res.Body)
if not fn then warn("[CTD] load error: " .. tostring(err)) return end
fn()
