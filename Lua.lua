local BypassConfig = {
    -- Target Anti-Cheat Systems
    Targets = {
        {
            source = ".Client.Plugins.Anti_Cheat",
            hash = "f626e4726105224ed14412e060e97870858cc3ec7d230321a09fb13d6d4e81df371e04eff845bc41a1d7b18ade1b6cb1",
            name = "Primary Anti-Cheat"
        },
        {
            source = ".Client.Core.Anti",
            hash = "b3458ff7ee20ea7fb3f342d84e66c4d330bcefd8f4222e21cfb69858a1e7ffd00ff8495db5e24574df01bcebcf3b19bb",
            name = "Core Anti-Cheat"
        }
    },
    
    -- Legitimate Patterns (Allow these through)
    WhitelistPatterns = {
        "0",           -- Handshake
        "Ø",           -- Heartbeat
        "ping",        -- Network check
        "sync",        -- Sync operations
        "verify"       -- Verification (non-ban)
    },
    
    -- Spam Protection
    RateLimit = {
        MaxCallsPerSecond = 5,
        BlockDuration = 1, -- seconds to block after spam detected
        Enabled = true
    },
    
    -- Performance
    DebugMode = false,
    LogBlocks = true,
    AutoCleanup = true,
    
    -- Statistics
    Stats = {
        TotalHooked = 0,
        BlockedCalls = 0,
        AllowedCalls = 0,
        SpamDetections = 0,
        LastBlock = "Never"
    }
}

--════════════════════════════════════════════════════════════════════════════════
--                              RATE LIMITER
--════════════════════════════════════════════════════════════════════════════════

local RateLimiter = {}
RateLimiter.__index = RateLimiter

function RateLimiter.new()
    local self = setmetatable({}, RateLimiter)
    self.calls = {}
    self.blocked = {}
    return self
end

function RateLimiter:Check(key)
    local currentTime = tick()
    
    -- Check if currently blocked
    if self.blocked[key] then
        if currentTime < self.blocked[key] then
            return false, "spam_blocked"
        else
            self.blocked[key] = nil
        end
    end
    
    -- Initialize call tracking
    if not self.calls[key] then
        self.calls[key] = {}
    end
    
    -- Remove old calls (older than 1 second)
    local recentCalls = {}
    for _, callTime in ipairs(self.calls[key]) do
        if currentTime - callTime < 1 then
            table.insert(recentCalls, callTime)
        end
    end
    self.calls[key] = recentCalls
    
    -- Check rate limit
    if #self.calls[key] >= BypassConfig.RateLimit.MaxCallsPerSecond then
        -- SPAM DETECTED - Block for duration
        self.blocked[key] = currentTime + BypassConfig.RateLimit.BlockDuration
        BypassConfig.Stats.SpamDetections = BypassConfig.Stats.SpamDetections + 1
        
        if BypassConfig.DebugMode then
            warn(string.format("[SPAM DETECTED] %s - Blocking for %ds", 
                key, BypassConfig.RateLimit.BlockDuration))
        end
        
        return false, "rate_limit_exceeded"
    end
    
    -- Log this call
    table.insert(self.calls[key], currentTime)
    return true, "ok"
end

function RateLimiter:Cleanup()
    local currentTime = tick()
    
    -- Clean up old call records
    for key, calls in pairs(self.calls) do
        local recentCalls = {}
        for _, callTime in ipairs(calls) do
            if currentTime - callTime < 2 then
                table.insert(recentCalls, callTime)
            end
        end
        
        if #recentCalls == 0 then
            self.calls[key] = nil
        else
            self.calls[key] = recentCalls
        end
    end
    
    -- Clean up expired blocks
    for key, blockUntil in pairs(self.blocked) do
        if currentTime >= blockUntil then
            self.blocked[key] = nil
        end
    end
end

local limiter = RateLimiter.new()

--════════════════════════════════════════════════════════════════════════════════
--                           HOOK MANAGEMENT SYSTEM
--════════════════════════════════════════════════════════════════════════════════

local HookManager = {
    ActiveHooks = {},
    HookedFunctions = {}
}

function HookManager:IsWhitelisted(args)
    local argString = ""
    
    -- Safely convert args to string
    pcall(function()
        for _, arg in ipairs(args) do
            argString = argString .. tostring(arg) .. " "
        end
    end)
    
    -- Check whitelist patterns
    for _, pattern in ipairs(BypassConfig.WhitelistPatterns) do
        if argString:find(pattern, 1, true) then
            return true
        end
    end
    
    return false
end

function HookManager:CreateHook(targetFunc, targetInfo)
    local hookKey = targetInfo.source
    
    -- Prevent duplicate hooks
    if self.HookedFunctions[hookKey] then
        if BypassConfig.DebugMode then
            warn("[SKIP] Already hooked: " .. hookKey)
        end
        return
    end
    
    local originalFunc
    
    originalFunc = hookfunction(targetFunc, function(...)
        local args = {...}
        
        -- Check whitelist first (fastest path)
        if HookManager:IsWhitelisted(args) then
            BypassConfig.Stats.AllowedCalls = BypassConfig.Stats.AllowedCalls + 1
            return originalFunc(...)
        end
        
        -- Rate limit check
        local allowed, reason = limiter:Check(hookKey)
        
        if not allowed then
            if reason == "spam_blocked" then
                -- Silent block during spam - return nothing, no infinite wait
                return
            elseif reason == "rate_limit_exceeded" then
                -- Log and block
                if BypassConfig.LogBlocks then
                    print(string.format("[⚠️ SPAM] %s - Rate limit exceeded", targetInfo.name))
                end
                return
            end
        end
        
        -- This is likely a ban/kick attempt - BLOCK IT
        BypassConfig.Stats.BlockedCalls = BypassConfig.Stats.BlockedCalls + 1
        BypassConfig.Stats.LastBlock = os.date("%H:%M:%S")
        
        if BypassConfig.LogBlocks then
            print(string.format("[✅ BLOCKED] %s - Anti-cheat call intercepted", targetInfo.name))
        end
        
        -- CRITICAL: Just return nothing instead of infinite wait
        -- This prevents memory buildup from coroutines
        return
    end)
    
    -- Store hook info
    self.HookedFunctions[hookKey] = {
        Original = originalFunc,
        Info = targetInfo,
        HookedAt = tick()
    }
    
    table.insert(self.ActiveHooks, hookKey)
    BypassConfig.Stats.TotalHooked = BypassConfig.Stats.TotalHooked + 1
    
    if BypassConfig.DebugMode then
        print(string.format("[✓ HOOKED] %s", targetInfo.name))
    end
end

function HookManager:ScanAndHook()
    print("╔══════════════════════════════════════════════════════════════════════════════╗")
    print("║            PREMIUM ANTI-CHEAT BYPASS - INITIALIZING                        ║")
    print("╚══════════════════════════════════════════════════════════════════════════════╝")
    
    local scannedCount = 0
    local startTime = tick()
    
    for _, obj in pairs(getgc(true)) do
        if typeof(obj) == "function" then
            scannedCount = scannedCount + 1
            
            local success, source = pcall(function()
                return debug.info(obj, "s")
            end)
            
            if success and source then
                local success2, hash = pcall(function()
                    return tostring(getfunctionhash(obj))
                end)
                
                local funcHash = success2 and hash or ""
                
                -- Check against targets
                for _, target in pairs(BypassConfig.Targets) do
                    local matchBySource = source:find(target.source, 1, true)
                    local matchByHash = funcHash == target.hash
                    
                    if matchBySource or matchByHash then
                        self:CreateHook(obj, target)
                        break
                    end
                end
            end
        end
    end
    
    local scanTime = tick() - startTime
    
    print("╔══════════════════════════════════════════════════════════════════════════════╗")
    print(string.format("║  Scan Complete: %.2fs                                                    ║", scanTime))
    print(string.format("║  Functions Scanned: %-56d ║", scannedCount))
    print(string.format("║  Hooks Created: %-60d ║", BypassConfig.Stats.TotalHooked))
    print("╚══════════════════════════════════════════════════════════════════════════════╝")
end

--════════════════════════════════════════════════════════════════════════════════
--                           AUTO-CLEANUP SYSTEM
--════════════════════════════════════════════════════════════════════════════════

if BypassConfig.AutoCleanup then
    task.spawn(function()
        while true do
            task.wait(5) -- Cleanup every 5 seconds
            limiter:Cleanup()
            
            if BypassConfig.DebugMode then
                print(string.format("[CLEANUP] Blocked: %d | Allowed: %d | Spam: %d", 
                    BypassConfig.Stats.BlockedCalls,
                    BypassConfig.Stats.AllowedCalls,
                    BypassConfig.Stats.SpamDetections))
            end
        end
    end)
end

--════════════════════════════════════════════════════════════════════════════════
--                              STATISTICS API
--════════════════════════════════════════════════════════════════════════════════

local BypassAPI = {}

function BypassAPI.GetStats()
    return {
        Hooked = BypassConfig.Stats.TotalHooked,
        Blocked = BypassConfig.Stats.BlockedCalls,
        Allowed = BypassConfig.Stats.AllowedCalls,
        Spam = BypassConfig.Stats.SpamDetections,
        LastBlock = BypassConfig.Stats.LastBlock
    }
end

function BypassAPI.EnableDebug()
    BypassConfig.DebugMode = true
    print("[DEBUG MODE] Enabled")
end

function BypassAPI.DisableDebug()
    BypassConfig.DebugMode = false
    print("[DEBUG MODE] Disabled")
end

function BypassAPI.PrintStats()
    local stats = BypassAPI.GetStats()
    print("═══════════════════════════════════════════════════════════════")
    print("              BYPASS STATISTICS")
    print("═══════════════════════════════════════════════════════════════")
    print("Functions Hooked: " .. stats.Hooked)
    print("Calls Blocked: " .. stats.Blocked)
    print("Calls Allowed: " .. stats.Allowed)
    print("Spam Detections: " .. stats.Spam)
    print("Last Block: " .. stats.LastBlock)
    print("═══════════════════════════════════════════════════════════════")
end

--════════════════════════════════════════════════════════════════════════════════
--                              INITIALIZATION
--════════════════════════════════════════════════════════════════════════════════

-- Start the bypass system
HookManager:ScanAndHook()

-- Export API
getgenv().BypassAPI = BypassAPI

-- Success message
print("✅ PREMIUM ANTI-CHEAT BYPASS LOADED")
print("📊 Use getgenv().BypassAPI.PrintStats() to view statistics")
