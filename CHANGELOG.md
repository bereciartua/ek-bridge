# Changelog

Notable changes to EK Bridge, newest first, in the [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) format. Versions follow `CFBundleShortVersionString` in `Info.plist`. Release notes come from this file, so each version says what callers and agents must change, and whether a client registry upgrade can be rolled back.

Versions up to 0.7.0 were built and used from source only; none was published as a download.

## [Unreleased]

## [0.13.0] - 2026-12-11

Agents need no changes: same tools, ports, files and setups. EK Bridge now has a ready-made setup for LM Studio. The client registry stays at **version 4**, so going back to 0.12.0 works by installing its DMG over this one; there, a connection set up as LM Studio keeps working and its Connect tab shows Claude Code's setup until you choose an agent again.

### Added

- **LM Studio** in Add a Connection and on the Connect tab. LM Studio Bionic adds MCP servers in a form (Settings ▸ MCP ▸ Add custom MCP), so the setup lists the values to type, field by field, and the steps.
  - Recommended: the launcher (**On this computer**, the command and its two arguments), which needs no token in LM Studio.
  - Or direct HTTP (**Web address**, with the token from **Copy Token…** as the access token).
  - For the classic LM Studio app, the same entry for its `mcp.json`.
  - EK Bridge marks LM Studio **Installed** when it finds Bionic, the classic app or `~/.lmstudio`.

## [0.12.0] - 2026-10-20

Agents need no changes: same tools, ports, files and setups. EK Bridge can now stay light or dark whatever macOS uses, and Remote Access offers to move a Tailscale Funnel setup on port 8443 or 10000 to 443, the only port claude.ai and ChatGPT connect to. The client registry stays at **version 4**, so going back to 0.11.4 works by installing its DMG over this one.

### Added

- **Appearance: Automatic, Light or Dark.** In Settings ▸ General, keep EK Bridge dark while macOS is light, or the other way round. Automatic follows macOS, as before. It covers the window, Settings, approval and access panels, sheets, alerts and the menu bar menu, changes at once and is kept across launches. The same setting as in Funes Vault.
- **Remote Access offers to move a Tailscale Funnel setup on port 8443 or 10000 to 443.** claude.ai and ChatGPT only connect to 443. Setups from 0.11.3's drafts, or on a port picked by hand, showed as **Running**, or got start commands for the old port.
  - Once 443 can take EK Bridge's paths, the Tunnel row says so and shows the four commands that add them to 443, then the ones that turn off the old port's entry.
  - Then **Address ▸ Edit…** changes the address to the one without a port.
  - A setup on `/` of 443 stays as it is.
  - BridgeKit 0.4.1.

## [0.11.4] - 2026-10-19

Agents need no changes: same tools, ports, files and setups. An existing Tailscale Funnel setup keeps working as it is. The client registry stays at **version 4**, so going back to 0.11.2 works by installing its DMG over this one. 0.11.3 was built as a draft only and never published; everything in it is here, with this change to its Funnel fix.

### Changed

- **Remote Access shares Tailscale Funnel's port 443 by path** with Funes Vault and other apps on this Mac. claude.ai and ChatGPT only connect to port 443, so 0.11.3's other public ports didn't reach a second app.
  - A new Funnel setup shows one command per path EK Bridge answers. Each adds only that path to port 443, so other apps keep theirs.
  - The commands to turn it off name each path. A setup from before, which forwards the whole port (`/`), stays **Running** and turns off by path too, leaving other apps' paths alone.
  - If 443 has another app's tailnet-only entry, which Funnel would make public, the guide uses 8443 or 10000 and says that claude.ai and ChatGPT can't reach it there.
  - New Tunnel states: **Incomplete**, with the commands for the missing paths, and **No shareable port**.
  - After **Reset Path…**, the page shows the commands that move Funnel to the new path.

### Internal

- BridgeKit 0.4.0 (`RemotePaths`, `FunnelPorts`, `TailscaleFunnelCommand`). The tunnel goldens for Tailscale Funnel change to the path commands; every other golden and harness passes unchanged.

## [0.11.3] - 2026-10-19

Agents need no changes: same tools, ports, files and setups. Remote Access's guide now shares Tailscale Funnel with Funes Vault and other apps on this Mac instead of taking port 443 from them. The client registry stays at **version 4**, so going back to 0.11.2 works by installing its DMG over this one.

### Changed

- JSON-RPC request ids longer than 1 KiB (as the response writes them) are refused with `-32600` Invalid Request and `"id": null` (HTTP 400). No real MCP client sends ids like that: they use counters or UUIDs.

### Fixed

- **Remote Access shares Tailscale Funnel with other apps on this Mac**, such as Funes Vault's Remote Access.
  - The guide used to offer `tailscale funnel --bg 47616` whatever Funnel already served, and that takes port 443 from any app using it. It now checks what Funnel serves and uses the first free public port: 443, 8443 or 10000. With 443 free, nothing changes.
  - The address then ends in that port, such as `https://my-mac.tail1234.ts.net:8443`. If all three are taken, it says so and offers no command.
  - Another app's Funnel entry no longer shows as **Wrong port**; only one to the local MCP port does.
  - The command to turn Funnel off only touches EK Bridge's own port.
- A client on this Mac that sent requests without reading the replies could make EK Bridge's memory grow without limit. EK Bridge now reads the next request only once the client has taken the last reply, and closes a connection whose reply isn't taken within 30 seconds.

### Internal

- BridgeKit 0.1.1 (`scripts/bridgekit.sh`), which brings both changes above to the local MCP port and the Remote Access port.
- BridgeKit 0.3.0 for the Funnel ports above (`FunnelPorts`, `TailscaleFunnelCommand`). Every existing golden and harness passes unchanged; the tunnel tests now expect another app's Funnel entry to be another app's, not this tunnel at the wrong port.
- **Remote Access comes from BridgeKit 0.2.0.** The Remote Access listener, the OAuth server and its store, the client-metadata fetch, the tunnel checks and the reachability test moved to BridgeKit 0.2.0's `BridgeKitRemote`, shared with Funes Vault. Nothing changes for users or cloud agents: the same URLs, tokens, sign-in pages, wording and `remote-connections.json`. `build.sh` links it next to BridgeKitCore. Every existing test, golden and harness here passes unchanged; the tests of the moved code run in BridgeKit.

## [0.11.2] - 2026-10-17

Nothing changes for users or agents: same tools, wording, ports, files and setups. The client registry stays at **version 4**, so going back to 0.11.1 works by installing its DMG over this one.

### Internal

- **EK Bridge uses BridgeKit.** The MCP protocol and security core (the loopback HTTP server, MCP and JSON-RPC, tokens, rate limits, safe file loading, `bridge-mcp` and one-click agent setup) moved to [BridgeKit](https://github.com/bereciartua/bridgekit) 0.1.0, a Swift package shared with Funes Vault. `build.sh` builds it as a static library (`scripts/bridgekit.sh`, pinned to an exact tag and commit) and links it into the app, `bridge-mcp` and `bridge-client`. The tests of the moved code run in BridgeKit too; every existing test here passes unchanged against it.

## [0.11.1] - 2026-10-09

A small fix release for the tunnel check on Remote Access. Agents need no changes. The client registry stays at **version 4**, so going back to 0.11.0 or 0.10.3 works by installing its DMG over this one.

### Fixed

- Remote Access ▸ Tunnel said **Can't check on this Mac** for Tailscale Funnel whenever EK Bridge was opened from Finder, at login or by an update, so the guide didn't find a running Funnel and **Down** never showed. Tailscale.app's built-in CLI acts as the CLI only when started from a shell; EK Bridge now asks for it with `TAILSCALE_BE_CLI=1`.

## [0.11.0] - 2026-10-09

Remote Access can now switch tunnels properly and checks whether your tunnel is running on this Mac. **Switch Tunnel…** sets up and tests a new tunnel while the one in use keeps working, lists by name which cloud agents need the new URL and which signed-in cloud apps get disconnected, and saves nothing until you click **Switch**; EK Bridge remembers each tunnel's last address for switching back. The checks are read-only and local (the `tailscale` CLI's status, cloudflared's and ngrok's local status endpoints): they let the guide move on by itself once the tunnel runs, show the Tunnel row's state, and warn with **Down** in the sidebar when the tunnel stops; a notification for that is optional and off by default. **Address ▸ Edit…** now tests the new address before saving it. Agents need no changes; cloud agents need the new URL only when you switch tunnels or change the address, as before. The client registry stays at **version 4**, and the new settings (`RemoteTunnelAddresses`, `NotifyTunnelDown`) are ignored by 0.10.x, so going back to 0.10.3 works by installing its DMG over this one.

### Added

- **Remote Access checks whether your tunnel is running on this Mac.** For Tailscale Funnel it reads `tailscale status --json` and `tailscale funnel status --json`; for Cloudflare Tunnel and quick tunnels, cloudflared's local status server on `127.0.0.1:20241–20245`; for ngrok, its agent API on `127.0.0.1:4040`; and, when those are off, this user's process list. The checks are read-only: they never start, stop or change a tunnel, send nothing off the Mac, and never change what EK Bridge accepts. They run when you open Remote Access, every 60 seconds while it's on, after the Mac wakes and before each **Test**; nothing runs while Remote Access is off.
- **The Remote Access guide finds the tunnel for you.** On step 2 it says *Waiting for Tailscale Funnel…* and checks every 3 seconds; once the tunnel runs and forwards to the Remote Access port, it moves on to step 3 by itself with the address filled in (you still check it and save it, and it's tested). If the tunnel forwards to the wrong port or isn't public, it says how to fix it. **I've Started It** stays for Other tunnel and whenever the check can't tell. After **Back** from step 3 it shows **Continue** instead of moving on again.
- **Cloudflare Tunnel and ngrok ask for your hostname** in step 2, and the commands and `config.yml` use it.
- **Switch Tunnel…** on the Remote Access page: Choose · Start it · Paste and test · Switch. The tunnel in use keeps working, and nothing is saved, until you click **Switch**; **Cancel** works on every step. The new address is tested through the new tunnel first (EK Bridge answers its health check for that address only, never MCP or sign-in), the test says which tunnel answered, and the confirmation lists by name which connections need the new URL, which signed-in cloud apps will be disconnected, and the command to stop the old tunnel. Afterwards the page says *Switched to <tunnel>.*
- **A warning when the tunnel stops.** While Remote Access is on, the sidebar's Remote Access badge shows ⚠ **Down** and the menu bar menu says *Remote Access on · tunnel down* when the check on this Mac finds the tunnel isn't running (or forwards to the wrong port, or isn't public). An optional notification, *Tailscale Funnel stopped. Cloud agents can't reach this Mac.*, is off by default (Settings ▸ General ▸ Notifications ▸ **The Remote Access tunnel stopped**); it's posted once when a running tunnel stops, at most every 30 minutes, never at launch and never while Remote Access is off.
- **EK Bridge remembers each tunnel's last address**, shown as *Last used* when you switch and filled in when you switch back.

- **Live-test copy: Remote Access automation and quick tunnels for maintainers** ([details](docs/TESTING.md#live-test-copy)). EK Bridge Test's automation can turn Remote Access on, set the address, run Test and drive the guide, and `sh scripts/live_test.sh quicktunnel start|stop|stop-all|status` runs Cloudflare quick tunnels to the test copy's remote port only (never another port, never with `~/.cloudflared`). Nothing changes in the released app.

### Fixed

- Choosing another tunnel on a set-up Remote Access page went straight back to the tunnel in use, without showing its steps (the old **Tunnel ▸ Change**). **Switch Tunnel…** replaces it.
- Cloudflare Tunnel's commands and `config.yml` in the Remote Access guide used the host of the address already in use (for example a Tailscale `…ts.net` name). They now use the hostname you type in step 2.

### Changed

- **Address ▸ Edit…** tests the new address through the tunnel before saving it (Paste and test · Save), with the same confirmation as Switch Tunnel…. Before, it saved first.
- **The Remote Access page's Tunnel row** moves up under Status and says whether the tunnel is running on this Mac: *Running · on this Mac · forwards to 47616*, *Not running* with the command to start it (with Copy), *Wrong port*, *Not public* (Tailscale Serve without Funnel), *Not installed* with where to get it, or *Can't check on this Mac*. It names the tunnel that answered the last test, then what the address looks like, then the tunnel you picked, so it can't disagree with the address. When a test fails and the check explains why, the Status row says so (*Tailscale Funnel isn't running on this Mac.*). Its button is now **Switch Tunnel…**.

## [0.10.3] - 2026-10-09

A small fix release for the Remote Access guide. Agents need no changes. The client registry stays at **version 4**, so going back to 0.10.2 works by installing its DMG over this one.

### Fixed

- The Remote Access guide moves on as soon as you pick a tunnel and goes back when you click **Back**. Before, picking Tailscale Funnel (the preselected tunnel) or clicking **Back** on the second step left the page as it was until you opened another page and came back.

## [0.10.2] - 2026-10-09

A small release for how EK Bridge installs: opening the DMG now shows a window that says what to do. The app is unchanged. Agents need no changes. The client registry stays at **version 4**, so going back to 0.10.1 works by installing its DMG over this one.

### Changed

- The DMG opens to a drag-to-install window: EK Bridge and the Applications folder side by side on a cream background, with a dotted arc from the app to Applications and *Drag to Applications to install* below, no toolbar or sidebar, and the app icon on the disk.

## [0.10.1] - 2026-10-09

A small fix release. The sidebar's Remote Access badge now says **Off** until Remote Access is turned on *and* has a tunnel address, so a Mac without a tunnel never shows **On**. Agents need no changes. The client registry stays at **version 4**, so going back to 0.10.0 works by installing its DMG over this one.

### Fixed

- The sidebar shows Remote Access as **On** only when it's turned on and has a tunnel address, and **Off** otherwise; the menu bar's globe and Remote Access items follow the same rule. Before, turning it on in the guide's second step showed **On** before any tunnel was set up.
- The empty Activity page keeps its title and filters at the top, and the Connections **+** button lines up with the sidebar rows.

## [0.10.0] - 2026-10-09

A trust release. Activity says what each agent changed, by name (*Moved “Design review”*), looked up when you open it, with **Show in Calendar**; changes and problems are kept for 90 days. When an agent is refused only because it lacks one action on a calendar it can already read, EK Bridge asks you instead (**Allow Once**, **Always Allow**, **Not Now**). Notifications can tell you when a change wasn't made because nobody answered, Overview and the menu name the items that changed, and Codex and Gemini CLI get one-click setup next to their copyable setups. Agents need no changes; when you don't allow an access request, the `forbidden` message says so. Activity moves to its own file on the first launch. The client registry stays at **version 4** with an empty Activity list, so going back to 0.9.0 or 0.8.x means installing its DMG over this one: connections, access and settings are kept, and that version starts a new Activity list, which 0.10 imports again later.

### Added

- Activity says what changed: a **Change** column (*Added event*, *Moved event*, *Completed*) and an **Item** column with the event's or reminder's name, looked up in Calendar or Reminders when shown (only its ID is stored; a deleted one shows **Deleted item**). Rows are grouped under **Today**, **Yesterday** and dates, there's a **Changes** filter next to All and Problems, and the details below the table show the item with **Show in Calendar** / **Show in Reminders**. A refused move now says when it was the destination that lacked Create.
- **Ask for access when refused:** when an agent tries to add, change, complete or delete on a calendar or list it can already read but lacks that one action, EK Bridge asks you in the approval panel (*Claude Code can't add reminders to Groceries*) with **Not Now**, **Allow Once** and **Always Allow**, instead of refusing straight away. The answer counts as the approval for that change, so it fits in the agent's time limit. Writes only, never for calendars it can't read, at most once an hour per connection, calendar or list and action; each connection can turn it off (**Let … ask for more access**). Activity shows the answer, and the agent is told when you didn't allow it.
- **Notifications** (Settings ▸ General ▸ Notifications), opt-in by kind: a change that wasn't made because nobody answered (on), an agent that was refused without being able to ask (off, at most one per connection every 10 minutes), and an update (on, once per version). macOS asks for permission only when the first one is due or you turn one on. A notification about a change can include the item's title; EK Bridge never stores it.
- Overview's **Today** and the menu bar's **Recent changes** name the item: *Moved “Design review” · Claude Code* (looked up when shown; in the menu, only when it opens). **Needs you** and the menu list agents waiting for access, with **Allow…** bringing the panel forward.
- **Add to Codex…** and **Add to Gemini CLI…** on the Connect tab, next to the copyable setup: Codex's own `codex mcp add` (or, without it, the same table appended to `~/.codex/config.toml`, never rewriting the file), and a merge into Gemini CLI's `~/.gemini/settings.json`. A preview first, a backup, never the token.
- For a change you answered in the approval panel, Activity's details show what changed (*When: 10:00–11:00 → 11:00–12:00*) until EK Bridge quits. The panel's text is kept in memory only, never written.

### Removed

- Overview's one-time notice about the rename from EventKit Bridge. Upgrading from 0.7.0 still moves everything over and brings the setup checklist back for macOS access; docs/SETUP.md has the steps.

### Changed

- Activity has its own file, `activity/activity.jsonl`, instead of living inside the client registry. It keeps changes and problems for 90 days (up to 5,000) and other requests for 7 days (up to 2,000), instead of the last 500 rows in all. Each row now has a request ID, and changes keep the item's EventKit ID (never its title or content), so EK Bridge can look the item up when you open the row. Rows already in the registry move over at the first launch. The registry stays at version 4 with an empty Activity list, so rolling back to 0.8.2 or later still works.
- Each request no longer rewrites the client registry: Activity rows are appended instead.

## [0.9.0] - 2026-10-08

A structure release. The app calls clients **connections**, and one switch runs everything: when EK Bridge is on, the local MCP server runs for the connections that use it, and **Pause EK Bridge** (for an hour, until tomorrow or until you turn it on) stops all of it. Adding an agent is a tile and a starting access, and for Claude Desktop, Cursor and Claude Code one click writes the setup for you, with a preview and a backup. Setup takes three steps, a connection's page has Access · Connect · Activity tabs, Remote Access has its own guided page, Settings has tabs, and Overview shows today and what needs you. Agents and scripts need no changes; their messages say EK Bridge is paused instead of off. The client registry stays at **version 4** and the old MCP setting is kept in step, so going back to 0.8.3 means installing its DMG over this one.

### Added

- **Pause EK Bridge ▸ For 1 Hour / Until Tomorrow / Until I Turn It On** in the menu bar. A timed pause turns EK Bridge back on by itself (8:00 the next morning for Until Tomorrow), and Overview and the menu say until when.
- **Add a Connection** sheet: a tile per agent (agents found on this Mac first, marked **Installed**), a name filled in from it, and a **Starting access** (read everything, read everything and change one calendar or list, or nothing yet), so a new agent doesn't start from a blank grid. It replaces New Client and its Connects from choice.
- Access presets you can see: each column header in the access table has **Turn On for All** / **Turn Off for All** (for the rows shown), and each row has a **⋯** button with Read Only, Full Access and No Access.
- **Add to Claude Desktop… / Cursor… / Claude Code…** on a connection's Connect tab: EK Bridge shows the exact change first, keeps a backup of the config file, keeps every other setting and the file's layout, and never writes the token. Claude Code's own `claude mcp add-json` runs for you. **Restart Claude Desktop** quits and reopens it. The copyable setups stay under **Copy the setup instead**.

### Changed

- The app calls clients **connections** (sidebar, menus, Activity, Settings), and the master switch reads **EK Bridge is on** / **EK Bridge is paused**. The CLI, the API, file names and `--client` keep "client".
- One switch: the local MCP server runs whenever EK Bridge is on and a connection uses MCP, and stops when you pause it. There's no MCP step in setup; **Settings ▸ Advanced ▸ Local MCP server** turns it off for a Mac where no agent should connect. Upgrading keeps it running if it was on or a connection uses MCP. Overview and the menu bar say **MCP on port 47615**, and agents, `bridge-client` and `bridge-mcp check` say EK Bridge is paused instead of off.
- The menu bar menu is reordered: the switch and Pause, the MCP and Remote Access lines, **Needs you** (approvals, problems, an update), then **Recent changes**, which lists only adds, edits, completions and deletes.
- A connection's page has **Access · Connect · Activity** tabs. It opens on Connect until the first request arrives, then on Access, so the access table isn't below the fold any more. The header has one status line (Connected, Waiting for <agent>, Paused since…, or why the last request was refused), and the Activity tab replaces the Activity button. Agent setup moves the method choice under **Advanced options** and the agent list under **Set up a different agent…**.
- Setup takes three steps instead of seven: allow Calendar and Reminders (skip the one you don't need), add your agent, connect it. Connecting turns EK Bridge on and, for Claude Desktop, Cursor and Claude Code, is one click; the step is done when the agent's first request arrives. Its wording leads with AI agents; **Add a command-line connection…** is there for scripts.
- **Remote Access** has its own page in the sidebar (with an **On** label) and a guided setup: choose a tunnel, turn it on and start the tunnel, paste its address, and a test that runs by itself. Once set up, the page shows its status and settings and the connections with cloud access; the tunnel's steps and notes are behind ⓘ.
- Settings has **General · Advanced · About** tabs. General: start at login, Dock, updates and the Ask before changes defaults. Advanced: the local MCP server, the command-line tool and developer tools. About: version, links and the setup checklist.
- Overview is about today: a compact on/paused card, **Needs you** (changes waiting for approval, problems, unavailable calendars, refused requests you haven't seen, an update) only when something does, and **Today** with the day's requests, changes and problems and the latest changes. The connection list moved to the sidebar only, and the macOS access card shows only when access is missing.
- Less text on screen: explanations that don't prevent a mistake moved behind ⓘ buttons (Start at login, Dock, Ask before changes, developer tools, agent and tunnel notes), and notes that appeared more than once now appear once.

### Fixed

- A connection used only from the command line no longer says "Waiting for the agent…" next to its last request time; it reads **Connected · last request …**, and the time appears once.
- Setup's **Copy Test Command** turns EK Bridge on first, so the test doesn't fail because the bridge is off.

## [0.8.3] - 2026-10-08

A polish release: Activity's columns fit, Overview's client rows agree with themselves, a delete EK Bridge can't show is never the default, the menu bar shows the day-arc icon, the app offers to move itself to Applications, and unavailable calendars keep their names. Nothing changes for agents or scripts. The client registry stays at **version 4**, so going back to 0.8.2 means installing its DMG over this one; 0.8.2 ignores the new `collection-labels.json`.

### Added

- **Move to Applications.** Opened from Downloads, another folder or the disk image, EK Bridge asks once whether to move itself to Applications (with **Don't ask again**), and the "isn't in Applications" warnings, now one shared notice, offer **Move to Applications…**. It copies itself, checks the copy's signature against its own developer team, removes the quarantine flag, relaunches from Applications after any change waiting in the approval panel is answered, then moves the old copy to the Trash or offers to eject the disk image. An EK Bridge already in Applications goes to the Trash first, unless it's running.
- **Unavailable calendars keep their names.** EK Bridge now keeps the name, account and colour of each calendar and list a client has access to (`collection-labels.json`, mode 0600, nothing else). When one stops being listed (an account signed out, say), the review sheet shows "Project calendar (Exchange)" and "Not available since Oct 5", with the ID in a tooltip and **Copy ID**; the access banner and summaries name it too. A label is removed with the last access to its calendar or list. Older versions ignore the file.
- **Help menu links**: **EK Bridge Help**, **Set Up an AI Agent**, **Release Notes**, **Ask a Question…** (Discussions) and **Report an Issue…**, above **Show Setup Checklist**. Settings ▸ About has the same links.
- **⌘3** opens Settings (View menu), and **Find…** (**⌘F**, Edit menu) opens Activity with the cursor in its search field.
- **EK Bridge Test, a live-test copy for maintainers** (`sh scripts/live_test.sh`, [details](docs/TESTING.md#live-test-copy)). Built with `EVENTKIT_LIVE_TEST=1`, it has its own bundle ID, data folder, `/tmp` folder, ports (47625 and 47626) and MCP server key, refuses to start if any of them is the installed app's, and is driven through an automation channel that release builds never contain (`scripts/check_bundle.sh` checks). It creates, grants and removes only calendars and lists named "EK Bridge Test · …". Nothing changes in the released app.

### Changed

- **The menu bar icon is the app icon's day arc** instead of a calendar symbol, drawn as a template image in three states: on, paused (faded, with a pause sign) and needs attention (with a dot). The pending-change count, the Remote Access globe and the accessibility label are unchanged.

### Fixed

- **Activity's columns fit.** The Result column is as wide as the longest result ("Not approved in time"), so no result is cut off at the default or the minimum window size; Request keeps its labels whole at the default size ("List calendars" and "macOS access" are shorter in the table, the full name is in the tooltip); Client and Calendar or list share the rest and end in "…" with the full name in the tooltip. Times from earlier this year read "Oct 5" instead of "Oct 5, 2026", and at the minimum window size the filters move under the title instead of pushing the table out of the window.
- **Overview's client rows agree with themselves.** Each row shows its last request once (the agent's name and version no longer repeat the time), "Waiting for the agent…" shows only until the client's first request by any transport, and the access summary names only actions a calendar or list allows: a read-only calendar saved with Create reads "US Holidays: read", with an orange warning whose tooltip says some access can't apply.
- **A delete EK Bridge can't show is no longer the default.** When the item an agent wants to delete doesn't load, the approval panel says "EK Bridge can't show what will be deleted." with the item's ID (shortened, the full one in the tooltip), **Deny** is the default button (Return and Escape both deny), and deleting takes a click on **Delete Anyway**, after the same half-second arming.
- The approval panel fits its height to each change as you step through the queue; a taller change could cut off its buttons.
- A client with cloud access no longer shows a whole Cloud card while Remote Access is off: one line says cloud agents can't reach this Mac, with a **Remote Access…** link.
- Finished setup steps are no longer struck through: they collapse to one quiet line that says what happened ("Calendar access allowed", "Client created"), with a smaller check mark and their value on the right.
- Claude Desktop's setup had two **Show in Finder** buttons with different targets. The config one is now **Show Config File in Finder** and selects the file itself when it exists; the one under the Applications warning reads **Show EK Bridge in Finder**.
- Clearer words: the New Client sheet no longer repeats that a new client has no access; the setup checklist's optional access steps say "Skip it if your tools only use reminders" (or calendars); its last step, before any client exists, says to connect your agent and ask it something; a setup with a single step isn't numbered "1."; and a client without write access shows "Changes: none allowed. Ask me first applies once you allow a change." instead of a disabled picker, following the access you're editing.
- `ui_snapshots.sh` waits until each window has stopped moving before capturing it, and fails if any capture is under 400 pixels wide; its first captures used to catch the window still opening.

## [0.8.2] - 2026-10-07

Copied command-line commands now work as pasted in a downloaded copy, and every release also ships its disk image as `EKBridge.dmg`, so [one link](https://github.com/bereciartua/ek-bridge/releases/latest/download/EKBridge.dmg) always downloads the newest version. Nothing changes for agents or for existing scripts, and the client registry stays at **version 4**, so going back to 0.8.1 means installing its DMG over this one.

### Added

- Each release also carries its disk image as **`EKBridge.dmg`**, a name that's the same in every release, so [`releases/latest/download/EKBridge.dmg`](https://github.com/bereciartua/ek-bridge/releases/latest/download/EKBridge.dmg) always downloads the newest version. `scripts/release_assets.sh` makes the copy and writes `SHA256SUMS` for both DMG names and the zip; the versioned `EKBridge-<version>.dmg` stays for the Homebrew cask and older links.

### Changed

- The README opens like a product page: the icon, a one-line pitch, badges, a Download link, the Overview screenshot, three reasons to use it and the agents it has setups for. Three new sections follow the setup steps: **What you can ask** (example prompts and the tools they use), **How it works** (what's checked, the safeguards, and what it doesn't protect against) and a short **FAQ**. Nothing was removed.

### Fixed

- **A copied command now works as pasted in a downloaded copy.** The client page and the setup checklist offered `python3 client.py …`, "in the ek-bridge folder", unless the command-line tool was installed in `~/.local/bin`, which works only in a source checkout. They now copy `bridge-client …` when `bridge-client` runs this copy of the app (installed from Settings ▸ Developer or linked by Homebrew's cask), else the app's own copy by its full path, `/Applications/EKBridge.app/Contents/MacOS/bridge-client …`. Settings ▸ Developer says when Homebrew already linked it.

## [0.8.1] - 2026-10-07

The first update that installed copies of 0.8.0 get through **Check for Updates…**. Nothing changes for callers or agents, and the client registry stays at **version 4**, so going back to 0.8.0 means installing its DMG over this one.

### Added

- A Homebrew cask: `brew install --cask bereciartua/tap/ek-bridge` installs the release DMG's app and links `bridge-client` into Homebrew's `bin`. The cask lives in [`bereciartua/homebrew-tap`](https://github.com/bereciartua/homebrew-tap), which updates it after each release once the DMG's build attestation and checksum check out.
- An entry in the official [MCP Registry](https://registry.modelcontextprotocol.io), `io.github.bereciartua/ek-bridge` (`server.json`), published by `.github/workflows/mcp-registry.yml` when a release is published, with GitHub's OIDC token instead of a stored secret. `scripts/check_version.sh` checks that its version matches `Info.plist`.

### Changed

- A new app icon: the sun's path across a day over a dawn-cream tile, replacing the calendar page with a bridge, which read as Apple's Calendar icon at Dock size. The small sizes in Finder lists use a simpler drawing so they stay readable. On macOS 26 and later it's an Icon Composer icon, so it follows the system's Liquid Glass look and the Dark, Clear and Tinted icon styles.

## [0.8.0] - 2026-10-06

**The first public release.** EK Bridge is open source under the Apache License 2.0, and it ships as a universal (Apple silicon and Intel) download, signed with a Developer ID and notarized by Apple, that keeps itself up to date: it checks GitHub once a day and installs a new version when you click. The client registry stays at **version 4**, so rolling back to 0.7.0 keeps working (see the end of this list). Remote Access is labeled Experimental until its live cloud checks have run.

**EventKit Bridge is now EK Bridge.** The new name comes with a new bundle ID, `io.github.bereciartua.ekbridge`, and a new app name, `EKBridge.app`. To macOS it's a different app, so this upgrade needs a few steps once ([Setup](docs/SETUP.md#upgrading-from-eventkit-bridge-070-or-earlier)):

- Open the new app next to the old one. It asks the old app to quit, moves `~/Library/Application Support/EventKitBridge` to `EKBridge` (leaving a link at the old path), and copies the settings. Clients, keys, tokens, grants, cloud connections and Activity move unchanged; the client registry stays at version 4.
- macOS asks for Calendar and Reminders access again, once; the setup checklist comes back for it.
- **Agents:** copy every agent's setup again from the client's **Connect ▸ AI agent**. The launcher is now `/Applications/EKBridge.app/Contents/MacOS/bridge-mcp`, the MCP server key and `serverInfo.name` are `ek-bridge` (tool names become `mcp__ek-bridge__…`; update allowlists), the token variables are `EK_BRIDGE_TOKEN` and `EK_BRIDGE_REMOTE_TOKEN` (Copilot: `COPILOT_MCP_EK_BRIDGE_TOKEN`), and the Cloudflare named tunnel is `ek-bridge`. Remove the old `eventkit-bridge` entries. Cloud agents keep their Remote Access address and credentials.
- **Command line:** install the command-line tool again from **Settings ▸ Developer**. `client.py` looks for `EKBridge.app`. The request folder moved from `/tmp/eventkit-bridge-<uid>` to `/tmp/ek-bridge-<uid>`, so an old `bridge-client` can't reach the new app. Key file paths under the old folder keep working through the link.
- Turn on **Settings ▸ General ▸ Start at login** again if you used it, then delete the old app.
- **Rolling back** to 0.7.0: quit EK Bridge, delete the `EventKitBridge` link and rename `EKBridge` back to `EventKitBridge`. The old app keeps its own settings and access.

### Added

- Apache-2.0 `LICENSE` and a `NOTICE` file, also inside the app (`Contents/Resources/`); the About panel names the license.
- `SECURITY.md`, `CONTRIBUTING.md`, issue and pull request templates, and this changelog.
- The command-line client ships inside the app at `Contents/MacOS/bridge-client`, signed with it. **Settings ▸ Developer ▸ Install Command-Line Tool** links it into `~/.local/bin` (no administrator password), and the app's copied commands then start with `bridge-client` instead of `python3 client.py`.
- Universal builds: `EVENTKIT_ARCHS="arm64 x86_64" sh build.sh` builds the app, `bridge-mcp` and `bridge-client` for Apple silicon and Intel.
- Continuous integration on pull requests and `main` (`sh test.sh` and a universal `sh build.sh`), and `scripts/check_bundle.sh` and `scripts/check_version.sh` for releases.
- **In-app updates** with [Sparkle](https://sparkle-project.org) 2.10.0, embedded in the app (`Contents/Frameworks`, without its XPC services) and signed with it. Once a day, and from **Check for Updates…** in the app and menu bar menus or **Settings ▸ General**, the app reads `appcast.xml` from the latest GitHub release. A scheduled check never opens a window: a found update shows as **Update Available** in the menu bar menu and a card on Overview, and Sparkle's window, with the release notes, opens when you pick one. Installing always takes a click. Before installing, Sparkle checks the download's EdDSA signature against the app's `SUPublicEDKey` and that the new app is signed by the same team; the app waits for changes in the approval panel to be answered (45 seconds at most), then quits as usual and restarts at the same path, so access, clients and agent setups stay. **Settings ▸ General ▸ Check for updates automatically** (also in the setup checklist) turns the daily check off; a copy built from source has no key and never checks. Sparkle's license is in `NOTICE` and `Contents/Resources/Sparkle-LICENSE.txt`.
- `scripts/update_test.sh`: the Sparkle update, end to end, without GitHub. It builds two copies of a separate "EK Bridge Update Test" app (its own bundle ID, data folder and `/tmp` folder), serves a feed signed with a throwaway key on `127.0.0.1`, and checks that 0.0.1 updates itself to 0.0.2.
- The release pipeline ([Maintaining](docs/MAINTAINING.md#releasing)): `release.sh` runs the tests, builds the universal app signed with a Developer ID and a secure timestamp, notarizes and staples the app and a DMG, builds the zip Sparkle will install from, writes `SHA256SUMS` and, given a Sparkle key, `appcast.xml`, and creates a draft GitHub release with notes from this changelog. `.github/workflows/release.yml` runs it on a `v*` tag in the protected `release` environment with build attestations. `scripts/check_notarized.sh` checks Gatekeeper's verdict and the staple; `Tests/release_test.py` covers the tools and the script's refusals.

### Changed

- Renamed to EK Bridge, as above. The MCP `_meta` key that names the client is `io.github.bereciartua.ekbridge/client`, and the CIMD fetch's User-Agent is `EKBridge/<version>`. Synthetic probe collections are named "EK Bridge …". The `ekb_*` and `ekb3_` prefixes and the `EVENTKIT_*` build variables are unchanged.
- `build.sh` and `test.sh` use the SDK `xcrun` selects, or `EVENTKIT_SDK`, instead of a fixed path. With Command Line Tools alone they use the macOS 26 SDK, because SwiftUI's macros in the macOS 27 SDK need Xcode.
- `bridge-client` is built for macOS 14 like the app. It used to be built for the macOS version of the Mac that built it.
- `build.sh` requests a secure timestamp when signing with a real identity (notarization requires one). It downloads the pinned Sparkle once into `build/vendor` (`scripts/sparkle.sh`, checked against its SHA-256; `EVENTKIT_SPARKLE_ARCHIVE` for builds without network access). Ad hoc builds may load Sparkle without library validation, which needs a team; Developer ID builds keep it, and `scripts/check_bundle.sh` checks that.
- `release.sh` requires `EVENTKIT_SPARKLE_KEY_FILE` for a release once `Info.plist` has `SUPublicEDKey`, so every release has an `appcast.xml`, and checks the zip's signature against that key before going on (`scripts/verify_update_signature.swift`).
- `build/bridge-client` is a link to the copy inside the built app.
- `client.py` uses `EVENTKIT_CLIENT_BINARY` when set, else `build/bridge-client`, else the installed app's copy in `/Applications` or `~/Applications`. Run directly, the client's help and errors call it `bridge-client`.
- The README starts with installing, and has Privacy and Uninstall sections.

### Fixed

- Pairing an OAuth cloud agent could fail with a network error when the server holding the agent's client metadata closed the connection abruptly (without TLS close_notify) right after replying: the request's send completion reported the close before the reply was read. The read now reports the outcome. The fetch also no longer resumes TLS sessions, so every fetch evaluates the server's certificate in full.
- **Start at login** could not be turned on in a copy that had never been registered as a login item, such as every first install and the first launch after the rename: macOS reports that state as "not found", which disabled the switch. Only the install location disables it now.

### Removed

- `Candidate/`, the signed XPC design that was never used, and its test. It stays in the git history. The OpenAI tunnel spike note moved to `docs/history/`.
- The synthetic source check's fixed client and list names: `--synthetic-source-check` now takes `--synthetic-client NAME --synthetic-list TITLE`.

## [0.7.0] - 2026-10-06

App 0.7.0 adds **Pause Client** and **Resume Client**: a paused client keeps every credential, grant and setting, and every request from it is refused with the new outcome code `client_paused` (in `OutcomePresentation` and `AgentOutcomeText`; Activity shows **Client was paused**). The client registry stays at **version 4**: clients gain the optional `paused` and `pausedAt` fields, and no backup is written. **Rolling back to 0.6.0** keeps working but ignores the fields: paused clients are active again, and the old build's next write drops the fields for good. Resume or revoke paused clients before rolling back if that matters. Callers see `client_paused` only while a client is paused; scripts that treat any `ok:false` as a failure need no change.

## [0.6.0] - 2026-10-05

App 0.6.0 adds every EventKit field on events and reminders. The client registry stays at **version 4** and no grant actions were added; `get_event` and `get_reminder` need Read, and a move needs Edit on the source and Create on the destination. What changes for callers:

- **Time zones.** A timed event is saved in the requested `timeZone`, or the Mac's, instead of UTC. Events created by older versions stay in UTC until an update with only `timeZone` moves them (their instants don't change).
- **Partial updates.** `update_event` and `update_reminder` no longer need `title`, `start` and `end`; absent keeps, `null` clears. Old callers that always send them keep working. Moving a reminder's due date now keeps its alarms (one at the old due time follows it) instead of resetting them to the default.
- **CLI results.** Event and reminder rows gain the fields in [API](docs/API.md#reads); `read_events` pages with `nextCursor`/`afterKey` instead of failing with `too_many_events_narrow_range` (kept only for ranges with more than 20,000 events); reminder recurrence uses `monthDays` (0.5's `dayOfMonth` is accepted on input for one release); receipts gain `verified`. Requests may be 32 KB. `read_reminders` keeps returning every reminder unless `status` is given.
- **MCP results.** See the breaking changes in [MCP](docs/MCP.md#tools): `editable` is an object, event times carry the event's own offset, `verified` is a list, alarms use `minutes_before`, recurrence uses `month_days` and `end`, and `read_reminders` defaults to open reminders. Agents re-read the tool list when they reconnect.
- **Recurring reminder completion** uses an account-type and rule-shape allowlist (`RecurringReminderCompletion.verifiedShapes`) instead of a source ID pinned in `Info.plist`. Extend the allowlist only with shapes a supervised probe verified ([Testing](docs/TESTING.md#plan-03-live-probe-spikes-s1s6)).
- **Retired codes.** `all_day_or_attendees_unsupported`, `recurrence_delete_unsupported`, `complex_start_unsupported`, `complex_alarm_unsupported`, `floating_time_unsupported` and `recurrence_requires_alarm_reset` are no longer returned; their texts stay for journal replays of older results.

## [0.5.0] - 2026-10-05

App 0.5.0 adds Remote Access. The client registry stays at **version 4**: clients gain `remoteEnabled`, `remoteVerifier` and `remoteIssuedAt`, and Activity rows may have `via: remote`. 0.4.0 was never released on its own, so no version 5 or new backup was needed (the plan had called these fields v5). OAuth connections live in a new file, `remote-connections.json`. Remote Access is off until you turn it on, and every client starts without cloud access. Nothing changes for the CLI or local agents. See [Use from cloud agents](docs/MCP.md#use-from-cloud-agents).

## [0.4.0] - 2026-10-05

App 0.4.0 writes client registry **version 4** (MCP token digests, Ask before changes, `via` and agent in Activity). The first version 4 write keeps a one-time copy of the file it read as `client-registry.v3.backup.json` (or `client-registry.v2.backup.json` from a version 2 file). **0.3.x fails closed on version 4** ("client settings can't be read"). To roll back: quit the app, restore the backup over `client-registry.json`, and accept that changes made since the upgrade are lost, including every client's MCP access. See [Architecture](docs/ARCHITECTURE.md#client-registry-versions).

Existing clients keep their keys and grants and are set to *Allow without asking*. The MCP server is off until you turn it on. The write journal grows to 10,000 entries with a per-client quota, stored as one file per client in `write-journal/`; entries already in `write-journal.json` stay there and count toward the total only. CLI results gain `hasAttendees` on event rows, `completed` and `recurring` on reminder receipts, and `repeated` on journal replays, plus the `list_collections` command; scripts that ignore unknown keys keep working.

## [0.3.0] - 2026-10-05

App 0.3.0 writes client registry **version 3**. An older build fails closed on it ("client settings can't be read"). The first version 3 write keeps a one-time copy of the version 2 file as `client-registry.v2.backup.json`; to roll back, quit the app and restore that file over `client-registry.json` (changes made since the upgrade are lost). See [Architecture](docs/ARCHITECTURE.md#client-registry-versions).

The Controls, Clients & Permissions and Activity windows are replaced by one window. `client.py` failures now have specific messages and exit codes (see [API](docs/API.md)); scripts that only checked for a non-zero exit keep working.
