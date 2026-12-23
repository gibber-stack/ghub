# GHUB

Run this same entry each time. It downloads the current `main/ghub.lua`:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/gibber-stack/ghub/main/loader.lua?ghub="..tostring(os.time()),true))()
```

Save that entry in your executor, or add it to Auto Execute for new Roblox sessions.
Rejoins use the same online entry when the executor supports teleport queuing.
Updates apply when the loader next runs; an already running fight is not interrupted.
Saved settings, keybinds, panel positions and learned attacks stay in each player's local files.

## Publishing an update

Replace `ghub.lua` on the `main` branch and commit the change. Friends keep the same loader.
If the loader itself changes, replace `loader.lua` too. This repository receives the built hub;
editing a separate local copy does not publish an update until it is uploaded here.

The repository must be public for this unauthenticated loader. While it is private,
GitHub will reject downloads from an executor even if its owner is signed into a browser.
No GitHub password or access token belongs in the shared loader.

The downloaded full script is saved locally as `ghub_downloaded.lua`. The local
`ghub.lua` and `ghub_loader.lua` entries stay pointed at GitHub for future runs.
