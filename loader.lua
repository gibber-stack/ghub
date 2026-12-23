-- GHUB online loader. Save the same entry once; main/ghub.lua supplies future updates.
if game.GameId~=4127666953 then return end
if not game:IsLoaded()then game.Loaded:Wait()end
local global=getgenv()
if global.__GHUBOnlineLoaderBusy then return end
global.__GHUBOnlineLoaderBusy=true
local ok,reason=xpcall(function()
    assert(type(writefile)=="function"and type(isfile)=="function",
        "GHUB online loading needs executor file support.")
    local root="https://raw.githubusercontent.com/gibber-stack/ghub/main/"
    local fetched,source=pcall(function()
        return game:HttpGet(root.."ghub.lua?ghub="..tostring(os.time()),true)
    end)
    if not fetched then
        error("GHUB download failed. The GitHub repository must be readable without signing in. "..tostring(source))
    end
    assert(type(source)=="string"and source:sub(1,8)=="-- GHUB:"and #source<=2*1024*1024,
        "GitHub did not return the GHUB script. Check the repository visibility and main/ghub.lua.")
    local compiled,compileError=loadstring(source,"GHUB@main")
    assert(compiled,"GHUB update could not compile: "..tostring(compileError))

    -- Download and compile before touching an existing session.
    local combat=global.__PotassiumAutoParry
    if combat and combat.SaveLearning then
        combat:SaveLearning()
        assert(not combat.LearningDirty,"GHUB update stopped because learned attacks could not be saved.")
    end
    local settings=global.__PotassiumSuiteSettings
    if settings and settings.Dirty then
        local saved,saveError=settings:Save()
        assert(saved~=false,"GHUB update stopped because settings could not be saved: "..tostring(saveError))
    end

    local bootstrap='-- GHUB online entry; fetch the latest loader on every run.\n'
        ..'loadstring(game:HttpGet("'..root..'loader.lua?ghub="..tostring(os.time()),true))()\n'
    writefile("ghub_downloaded.lua",source)
    writefile("ghub_loader.lua",bootstrap)
    -- The hub already queues ghub.lua on teleport. Keep that local entry online,
    -- so existing teleport queues also fetch the latest release next time.
    writefile("ghub.lua",bootstrap)
    compiled()
end,debug.traceback)
global.__GHUBOnlineLoaderBusy=nil
if not ok then error(reason,0)end
