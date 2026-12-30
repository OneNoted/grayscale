# Development

You need [mise](https://mise.jdx.dev), the latest [Blood release](https://github.com/anomalyco/blood/releases/latest), Clang 19 or newer, a Vulkan driver and the development files for Wayland, XCB, xkbcommon, FreeType, HarfBuzz, Fontconfig and D-Bus. Run `mise run setup` once. It fetches the dependencies below and takes a few seconds.

On Ubuntu 24.04, `sudo .github/dependencies.sh` installs the system packages, `.github/blood.sh` installs Blood, and `export BLOOD_CC=clang-19` points Blood at the right compiler. CI uses the same two scripts.

On Arch:

```sh
sudo pacman -S --needed clang lld mise unzip wayland libxcb libxkbcommon freetype2 harfbuzz fontconfig dbus vulkan-icd-loader
```

| Command | What it does |
| --- | --- |
| `mise run check` | Type check and lint |
| `mise run test` | Run every test |
| `mise run dev` | Build `dist/grayscale-dev` in about six seconds |
| `mise run build` | Build the optimised `dist/grayscale`, about thirty seconds from cold |
| `mise run faked` | Build the pretend daemon |
| `scripts/pictures.sh [FOLDER]` | Draw every screen from the pretend daemon in about two minutes |
| `mise run package` | Pack `dist` into the archive a release offers |
| `mise run install` | Build and install for this user, with a launcher entry. `PREFIX` changes the place |
| `env -u DISPLAY dist/grayscale-dev --screen overview --headless-render out.png --frames 90` | Draw the app to a picture without opening a window |

Name test files when you run `blood test` by hand, such as `blood test tailscale/*_tests.blood`. A folder target gives the same result but rescans the whole workspace, which takes about 22 seconds after an edit instead of 2.

Always pass `--screen` for pictures. The headless host plays a fixed input script that includes Ctrl K, and `--screen` puts the app back.

`--play` presses, points and types before the picture is saved, so hover, focus and menus can be seen. Give `--frames 100000` with it. The steps are separated by spaces: `move:X,Y`, `press:X,Y`, `right:X,Y` for a right click, `down:X,Y`, `up:X,Y`, `wheel:POINTS`, `key:tab`, `key:ctrl+b`, `type:word` and `wait:MILLISECONDS`. A `wait` right after a step shows a movement halfway. A press is real: “Open a terminal” starts a terminal and a link opens a browser. Put harmless programs named `xdg-terminal-exec`, `gio` and `xdg-open` first in `PATH` before you press anything like that.

Unset `DISPLAY` too. NVIDIA's Vulkan driver opens an X connection when it loads, even for a Wayland window. If the X server is stuck, every Vulkan program that has `DISPLAY` waits forever.

## Packages

- `tailscale` speaks the LocalAPI over the daemon's Unix socket. Every call goes through the `tailscale.Daemon` service, so a test can answer in its place.
- `exposure` finds what this computer shares: open ports and running tunnels from `/proc`, joined with what Tailscale serves. It knows nothing about Tailscale except what is passed in, and `Report.unseen` lists what it can’t know.
- `preview` turns the bytes of a picture into pixels at the size it is shown. It has no needs, so it can’t read a file or the network, and `plan` works out from the header how much memory a picture will need. It picks a smaller scale when that helps and refuses the picture when nothing does.
- `faked` is a pretend tailnet that behaves like the daemon. Use it for tests, pictures and anything that changes settings. Never point a test at the real socket.
- `app` holds the state, the background worker and the interface. `test:app` lets Blood choose the test engine. Tests that need sockets, host waits or the real text engine live in `app/native` and run under `test:window`. Keep the temporary directory path short so the pretend daemon’s socket name fits the Linux limit.

The interface never waits for the daemon. One worker runs the jobs that change the connection, in order. Three assistants run everything else, such as reading a folder, opening a page or checking the network, so the switch never waits for them. Two measurers only ask devices how far away they are. Three carriers move files, and each transfer has its own stop flag. Three peekers list folders on other devices and fetch and decode what is looked at. Each worker posts an `Event` to the `Mailbox` and wakes the window. The window turns events into messages, and `update` is the only place that changes `State`.

Every job leaves with a `Ticket`, and `World.running` holds the tickets that still count. An answer without one is dropped. `State.forget` throws away everything that belongs to an account, tickets included, when `Who` says another account took its place. A worker also checks the account right before it changes anything. News and answers carry the time they were asked for, so news from before a change can’t undo it on screen.

Closing gives the workers a quarter of a second to finish, then stops their calls. The one that listens for news waits without a timer. `Hush` in `app/hush.blood` is a pair of sockets, and a byte in it ends that wait at once. Every other wait looks at its stop flag ten times a second, which is fine because none of them lasts. A program started for the person, such as a browser, goes through `set_going`. It runs in its own session and is never killed. “Open a terminal” goes the same way: `xdg-terminal-exec` first, then `$TERMINAL`, with every argument passed as it is and no shell in between.

Folders and previews work with bytes from other computers. A `Glance` is one errand for a peeker, such as a listing, a tile or the text of a file, and its `Sight` is the answer. `State.plan` starts errands only for tiles on screen and calls the others off. A tile first shows the small picture inside a JPEG and is sharpened later. A peeker takes the weight of a picture from the `Purse` before it decodes it and waits while the others use the room, so all pictures being decoded at once stay under `preview.ROOM`. `weight.blood` counts what `image` really allocates: a progressive JPEG needs all its coefficients at full size, whatever the scale. Compare it with the peak `scripts/measure.sh` prints when `image` moves to a new version. `Album` holds at most `BUDGET` bytes of tiles, and `State.freed` lists the images the window gives back to the graphics card. Leaving Files frees all of them, and nothing is written to disk. Looking at a received file only reads it: saving and deleting are other requests. A waiting file has no account in its address, so a peeker checks the account before and after it reads one. Tailscale can’t start in the middle of one either, so a picture that needs more than its first 128 KB is read again from the start, unless its length says that it is over 25 MB.

The files that arrived are tiles on the front page of Files. `State.shelf` in `app/screens/files/shelf.blood` decides which of them are on the page, one row in a low window and two in a high one, with arrows for the rest, because the app can’t know how far a page is scrolled. `State.lay` hands exactly those to the peekers, one after the other: a picture at the size of its tile, or the first 2 KB of a text. A file that leaves the page gives its picture back at once. `State.turns` counts how often a name has come in, because someone can save `photo.jpg` and be sent another `photo.jpg`. Pictures, tiles, saves and the viewer all go by the name and that number. A name from another device can hold characters that turn the letters after them around or break the line. `plain_name` leaves those out wherever a name is shown and in the name of the saved file. Messages, jobs and widget keys keep the real one, so they reach the right file. A PDF, a film and everything else keep a plain sign, because nothing here opens them. Tailscale doesn’t say who sent a waiting file or whether a folder on another device is read only, so the page doesn’t either. `send-devices` in the settings folder counts how often each device was sent to, for each account.

An opened folder is `app/screens/folders/room.blood`: rows of folders, rows of photos and one row for each file in a single virtual list, so the arrow keys walk all of it with one rule. In a window with room for it, a folder without photos shows the chosen file beside the table, with the first 2 KB of a text. Only that one text is held. The layout never looks at whether the viewer is open, so the grid stays where it is while a photo grows out of it.

Only `main` can put a picture on the graphics card, so `peeks.blood` does that between two frames. `main` also asks the C library to give freed memory back sooner and to share its heaps between threads. Without that, every peeker keeps the room its largest picture needed.

`Survey` is the job behind the findings on Overview. It takes the tailnet as `State` knows it and reads what is served and `/proc` in one go, once a minute, when the tailnet changes and every four seconds while Services is open. Finding out who holds a port means reading everybody’s open files, so a look brings along the owners from the last one and only checks that they still run. Once a minute it starts from nothing. It also fills Exposure. It must stay in `Job.is_quiet`, because a job that isn’t quiet asks for news and news starts a survey. A change that could affect the answer, such as making something private, forgets a survey that is still on its way and starts a new one. What someone calls fine is kept for each account in `attention.json`. It is forgotten once it has been gone for a week, so the same thing is mentioned again if it comes back later.

`Thing.about` says what is behind a port or a share. The scan names the program that holds the socket, the folder it runs in, what keeps it running and when it started, all from `/proc`. A program in a container is found through the `docker-proxy` command line and the network addresses of the containers, so Docker is never asked. `life` is `Nothing` only when the whole table of listeners could be read and none of them answers at the target, or when a shared folder is gone. A folder that is there is not called running. With k3s, or Docker without its proxy, ports can be forwarded without a listener, so it stays `Unknown`. `/proc/self` tells where home is and leads to the shared folders, which lets a pretend `/proc` stand in for a whole computer.

`groups.blood` in `app/screens/serve` joins what Tailscale serves with what the survey found, and `State.head` writes the title of Services from it. It may only say that nothing is public when the shares, the open ports and every program that could be a tunnel were read. A tunnel, or a program that listens on an address of the internet, is said as a “may be” and never counted, whether or not that program is shared too. `Thing.faces_out` decides that. It is also true for a program that listens on every address when the computer has one of its own on the internet, which `exposure/addresses.blood` reads from `/proc/net`. On such a computer the title also needs the whole table of listeners. `tie` says how far this computer is connected: while Tailscale is starting, the title says what is about to be public, a share stays public until Tailscale itself says that it is off, and without contact the page speaks of the past. The panel takes its words from the same lists. A port forwarded by a router can’t be seen from here. `--screen exposure` and old notifications still lead to Services. A group on the page only glides when what is above it got smaller. When it got larger, everything is in its place in the first frame, so nothing ever covers a word.

`name_for` in `app/naming.blood` decides what a share is called: the title of its page, the project folder if the program could run anything, the program, and only then the address. Services, Overview, findings and notifications all ask it.

`about.title` is the title of the page behind a shared port. `State.read_pages` asks for one page at a time, only while Overview or Services is on screen, and only for `http` targets on this computer that are shared and have a program behind them. `about.mark` tells one program from the next, so a page is asked again only after something else took over its port. The request names nobody, follows redirects on the same port only, and gives up after a second or 64 KB. An app with a pretend socket asks no pages at all unless `--pages ADDRESS` says where to find them.

`app/pulse.blood` measures how far away devices are. While Overview, Devices or Network is on screen, the devices that are talking are asked together every five seconds, and the device in the details every second. Devices and Network also ask the quiet ones, four at a time, and again after five minutes. Everyone but the device in the details waits for the batch before, so one of the two measurers is always free for it. `tailscale.ping_together` has all questions of a batch in the air at once, and a silent device costs a second and a half, not more. A quiet phone or tablet is never asked, because that would wake it. `World.drop_gone` forgets the delays of devices that have left the tailnet. `State.rhythm` says what should happen right now, and the beat stops when the answer is nothing. `heed`, which looks at the desktop’s colours, also wakes for the beat. A beat reaches `State` without passing through the window, so the page is drawn once, when the answers come. `World.delays` has the last delay and `World.pulses` the last sixty. Tailscale calls a device active for 45 seconds after any ping, so `World.see_through` calls it quiet again unless traffic has really moved. The pretend daemon does the same as Tailscale here.

`State.stops` picks the shares that Grayscale may change from the list with nothing behind them. The button above that list counts them, and its press carries exactly them, so a filtered list never stops what it hides. Removing and restoring always work on a list, so one share and eight go the same way: one read, one save with the `ETag` that was read, and one Undo. A folder shared for browsing isn’t in that config and has to be stopped by itself.

`exits.State.towns` has every city with a Mullvad server once: its best server, how to choose it, whether it is in use, how far away it is and where it lies on the map. `exits.is_land` holds the map itself, 55 rows of 150 cells packed as bits, and `place_on_map` turns a latitude and longitude into the same cells, with a cell’s middle at half. A server without a sensible place keeps its town and has no point.

A map press captures the pointer and remembers the town. Releasing over the same town opens its country and scrolls the chosen row into view. The row handles clicks and Enter. Only those actions ask Tailscale to change the route.

Tailscale can’t ping Mullvad’s servers, so Grayscale shows a distance instead of a delay. `World.kilometres_to` measures from the nearest relay as the crow flies, and `distance_words` rounds it. The relay is the one Tailscale itself uses when the last network check has its place, because a check that runs through an exit node finds the relay nearest to the exit node. Without a relay there are no distances, no order by distance and one colour for all cities.

The exit node page is laid out by `plan` in `app/screens/exits/plan.blood`, which gives every row a place from nothing but the rows and the width. The arrow keys, scrolling to a row, a country that opens in its column and the drawing all read the same plan. Rows outside the window are not drawn. The land is drawn as dashed lines, one for each stretch of land in a row, so 2,564 dots are about 820 strokes. `col_rev` keeps them until the size or the colour changes. A cell is a whole number of pixels, which keeps every dot equally sharp, and the map can be a little narrower than the page. `spread` moves cities that lie on top of each other apart until each can be pointed at.

`World.picked` is the exit node on its way or else the one in use, and `World.exit_choice` is what Tailscale has confirmed. The sidebar, Ctrl E and Overview share `State.ways_out`. Whatever offers to turn off asks `picked`, so it is there from the moment a node is chosen. Titles and sentences about where traffic goes ask `exit_choice`, because they have to be true. `Ask.Leave` refuses a node that is offline. Enter only goes to a choice that is in sight, and otherwise scrolls to it.

`World.exit_since` tells when the exit node in use was turned on. Grayscale notes the moment it sees the node change, also when something else changed it, and keeps it beside the last used exit nodes in the settings folder. It stays empty when the node was already on before anyone looked, or when it changed during more than two minutes without a look.

Notifications follow the same rules. `look_around` finds what Overview shows, and `Memory.not_told` keeps the part nobody has been told about yet, so “That’s fine” silences both. `Bell` in `app/bell.blood` decides what rings. It waits before it believes a device that comes or goes, joins a burst into one notification, and only learns, without a word, for half a minute after the start, a sleep, a lost connection or another account. `Wishes` holds the switches from Settings and the devices someone follows, in `notifications.json`. `ring` calls `busctl` with every word as its own argument and escapes the text, because names come from the network and some desktops read markup. `mind_notices` in `app/ringer.blood` also listens for a click, which opens the window on `Notice.screen`. It starts one `busctl monitor` with the first notification and ends it when the last of ours has left the screen, after 60 seconds at most. A `State` made in a test rings nothing until `bell.on` is set. Put a stand-in `busctl` first in `PATH`, and unset `DBUS_SESSION_BUS_ADDRESS`, before you run the app against the pretend daemon, or your own desktop shows its notifications.

`Traffic` keeps five minutes of samples. `World.span` says how many of them the graphs show: one minute at first, then two, then five, and every graph on a page shares it. `Brush` in `app/design/curve.blood` draws a curve that goes through every sample and never above or below two neighbours. `Theme.trend` is the small graph and joins samples in groups that keep their members while time passes.

The traffic graph slides in Blood’s paint phase, so `draw` runs once for each sample and never for a frame. It is cut into blocks of samples, because one canvas holds 128 triangles. A new sample moves every block one step to the left and `Style.animate` carries them there. An empty block always waits beyond the right edge, because a block that has just appeared has nowhere to slide from. The slide stops after `Traffic.slide_ms`, when it is less than a tenth of a pixel from its place. Small graphs only slide until the graphs show five minutes, because a step is less than two pixels after that.

`World.steady_width` is the room a page has with the sidebar open. Exit nodes, Settings and Accounts count their columns from it, so folding the sidebar makes columns wider and never moves anything to another one.

`Viewport.resized` is true from the moment the size of the window changes until it has been steady for 200 ms. `World.eased` and the graphs jump to their places while it is true.

The map on Network is `app/screens/network/places.blood` and `map.blood`. `State.place` gives every online device a side and a height by name, so it stays there whoever talks, and takes the middle one of its last five delays. A device only moves when that differs by a fifth on the logarithmic scale. `hang` decides which names fit without covering a dot, a line or another name. The map is drawn with a few canvases and finds the device under the pointer itself, so four hundred devices cost four hundred dots and no controls. A `Spot` remembers where its device is in the list, because looking up four hundred devices by name took a seventh of every redraw.

The app declares two C symbols of its own. `blood_ui_post_event` is the thread-safe call that wakes the window, and Blood's own terminal app uses it the same way. `mallopt` sets when freed memory goes back to the system and limits the C library to two heaps, because every thread otherwise gets one of its own. That saves about 3 MB.

“Keep running when the window is closed” ends the UI runner completely, which gives back everything on the graphics card, and `keep_watch` in `app/unseen.blood` takes over. It waits on the same mailbox, calls the same `update` and keeps the timers itself. Focus and animations have no meaning there and are dropped. `State.unseen` slows the news to every half minute, or every ten seconds while `Bell` waits to believe a change, and the survey to every two minutes, and `State.shows` is false for every screen. The window opens again with the same `State`.

Only one Grayscale runs for each daemon socket. The first one holds a lock in `$XDG_RUNTIME_DIR` and answers on a socket beside it, see `app/door.blood`. A second one says which screen it wants and which version it is, and leaves. Blood can’t raise a window on Linux, so a window that isn’t in front is closed and opened again. The old Grayscale quits when the call comes from another desktop session or another version, or when its own program file has been replaced, so an update takes over by itself. If files are on their way it answers “busy”, shows them, and quits when they are done. `Here` in `app/here.blood` knows a session by the inode and time of its Wayland or X11 socket, because the next session often uses the same name. A Grayscale without a window quits when that socket is gone. `--hidden` is what “Start when I log in” writes into `~/.config/autostart`, and it only hides the window while “Keep running” is on.

## The pretend daemon

Build it once with `mise run faked`, then start it with a scene. The build is optimised because it draws pictures while it answers.

```sh
dist/faked --socket /tmp/grayscale.sock --scene home
curl --unix-socket /tmp/grayscale.sock http://local-tailscaled.sock/localapi/v0/status
```

The scenes are `home`, `large`, `crowded` with 40 shares, 30 folders, 60 waiting files and long names, `signed-out`, `needs-approval`, `stopped`, `unhealthy`, `guest` for someone who isn’t the operator, `stalled` for a daemon that never answers, `old` for one that can’t choose an exit node by itself, and `mullvad` for a tailnet with about 500 VPN servers. `POST pretend/operator` and `POST pretend/stall` change that while it runs, and `POST pretend/sleep?name=se-got` takes every device whose name starts that way offline. It remembers every change until it exits. Signing in finishes by itself after three seconds, and a photo arrives ten seconds after something first watches the bus. `eventful` is `home` with a public page, a key that expires in five days, an urgent update and a device that joins six ticks after something first watches the bus. `POST pretend/join`, `pretend/urgent`, `pretend/key?days=N` and `pretend/doze?device=NAME` cause the same things one at a time. In `home`, the first account may share folders and the second may not.

`--folders PORT` also answers for the folders on other devices, on that loopback port. Give the app the same place with `--folders 127.0.0.1:PORT`. Without it, an app with a pretend socket has no folders to open. In `homelab` the same port answers for the four pages behind its shares, by the port in the `Host` header, so add `--pages 127.0.0.1:PORT` to see their titles. Every picture in them is drawn by `scenery.blood`. `archive` has 240 pictures to scroll through, and `photos/Odd ones` has one on its side, a slow one, one of 31 MB, one that is cut short, one that promises impossible dimensions and files that aren’t what their names say. `Odd ones/Traps` holds small files that would take 400 MB each if they were decoded. `dist/faked proc FOLDER` writes a pretend `/proc` for `exposure.scan`.

`dist/faked netcheck` prints a network report, so `--netcheck dist/faked` checks a pretend network without the real command. `--proc FOLDER` makes the app look for open ports and tunnels in a pretend `/proc`. Give it for every picture, or the picture shows what is open on your computer. A `State` made in a test has no `/proc` at all.

A test calls `faked.run` in a `fork` with a shorter tick. See `tailscale/live_support_tests.blood`.

## Screens

Each screen has a folder in `app/screens` with its own `State`, `Msg`, `update` and `draw`. A screen appears in the sidebar, the palette and the Ctrl number shortcuts once its `BUILT` is `true`. A screen reaches the rest of the app by returning an `Ask`. Anything slow is a `Job` for a worker. A screen with its own jobs keeps them in its folder as `Job`, `Answer` and `perform`, and the app wraps them in one variant each.

`World.devices()` holds a person's own devices and `World.servers()` holds Mullvad's servers. `tailscale.decode_status` splits them once, so no list of devices has to leave the servers out. A `Way` is how someone chooses to reach the internet: straight, automatic, a device, a country or a city. `World.choice_for` turns it into the best server at that moment, and `World.picked()` includes a choice that is still on its way. Mullvad's servers only speak WireGuard, so Tailscale can't ping them.

`--screen` also opens what a screen can show, such as `files/pebble`, `files/send`, `files/folder`, `files/folders`, `services/add`, `services/empty` or `devices/attic-nas`.

[Interface rules](design.md) says how a screen should look and behave. The pieces that follow it are in `app/design`: `layout.blood` for a page, its columns, panels, headings and tables, `row.blood`, `setting.blood` for a switch, a choice or a value typed in place, `tile.blood`, `swatch.blood` for a small picture of a look, `act.blood` for action words and icons, and `menu.blood` for a value that opens a menu.

`devices.search_text` supplies the device names, addresses, tags and other terms for Devices and Ctrl K. The palette prepares the text when it opens. Literal matches are ranked before the list is cut to 50. A fuzzy search runs if there are no literal matches.

Settings is a list of `Item`s in `app/screens/settings/parts.blood`. The search field matches each title, explanation and the other words people use for it. Ctrl K shows the current value of a switch. For simple switches it uses the same edit as Settings and offers Undo when the switch is out of sight. Other choices open in Settings so you can read what they do first. Local network access in the exit menu and above the map uses the same `AllowLan` preference as Settings.

A focused field takes Left, Right, Home, End, Backspace and Delete before `v.key` sees them, also while it is empty. A page that wants one of them back lists it once, for `page_keys` and for its `find`, `finder` or `seek`. Test such keys with the keyboard in the field, because that is where it is when someone uses the page.

In Devices, `cursor` follows the keyboard and `chosen` is the device with its details open. Both hold device IDs. Arrow keys move the cursor and update an open side panel. While searching, the field keeps the keyboard so you can keep typing. After a search, a filter change or news from Tailscale, `arrange` checks both IDs against the rows left after folding. The details and their shortcuts go away together when their device leaves those rows.

A screen draws a virtual list with `Theme.rolling()`, so the wheel also scrolls when the pointer is on a row. Drawing can’t see which control has the keyboard. A control tells the app with `takes_ring` or `holds`, and a row reads `Theme.held` to show its actions. `Theme.open` is the one menu that is open. After each frame `main` asks the scene where the open menu hangs and tells `State` with `Msg.Moor`. `berth` in `app/design/menu.blood` then decides for every menu in the app: down where it fits, up near the bottom of the window, and moved in at the edges. A menu needs nothing for that except a container whose id is the menu’s. An `Item` with `on` is a switch: it turns in place and the menu stays open. A container must never answer a press itself, because that takes the press from the controls inside it.

`Palette.tinted` turns any palette grey, keeps its contrast and leaves warnings and errors in colour. Don’t write a colour into a screen or a piece.

“Same as the desktop” reads the desktop’s own colours. `Wardrobe` in `app/dressing.blood` looks for the current Omarchy theme first, then KDE’s `kdeglobals`, and turns what it finds into `Tones`. `Palette.dressed` in `app/design/tones.blood` makes a whole palette from those. It moves every colour until text reads at 7:1 and everything else at 4.5:1 on all the surfaces it can lie on, also when the window is grey. A theme’s yellow is only used for warnings when it looks like one. Without any theme, the portal’s accent colour goes on top of Grayscale’s own palette. One thread checks `theme.generation`, or `kdeglobals`, about once a second, and a change fades in with the same spring as connecting. To try a theme, point `XDG_STATE_HOME` or `XDG_CONFIG_HOME` at a pretend folder. Never switch the real theme for a test.

Blood’s UI library ignores files dropped on the window on Linux, so files are chosen in the app’s own picker.

The daemon's preferences live in `World.saved`. Read them with `World.prefs()`, which adds the changes that are still on their way, and change them with `Ask.Change`. The switch then turns at once and goes back by itself if the daemon refuses. `Ask.Confirm` opens a dialog with Cancel focused.

## Dependencies

`scripts/setup.sh` reads `blood --version` and copies Blood’s packages from the matching release tag into `pkg/`, leaving out tests and fixtures. After a compiler update, the next `mise run` fetches the new sources by itself. Run `mise run setup` first if you call `blood` by hand. We build them as part of the workspace because a [fetched package can’t include our wgpu-native headers](https://github.com/anomalyco/blood/issues/2922).

Blood’s `http` package has no `PROPFIND`, which Taildrive needs to list a folder, so `tailscale/folders.blood` uses the client’s own socket loop.

Blood draws through [wgpu-native](https://github.com/gfx-rs/wgpu-native) on Linux. The usual build brings along OpenGL, two more shader languages and a 200 MB reservation of graphics memory ([anomalyco/blood#812](https://github.com/anomalyco/blood/issues/812)), so `graphics/build.sh` builds it with only Vulkan and one patched line. The Graphics library workflow runs that script and publishes the result as a release of its own. `scripts/setup.sh` downloads it and checks its SHA-256 digest, and it becomes part of the program. To move to a new version, change the tag and commit in `graphics/build.sh`, run the workflow with a new release name, then change the name and digests in `scripts/setup.sh`.

## Speed

Motion runs at the full rate of the display, and nothing is drawn when nothing moves. `State.pace` decides how often the app asks Tailscale for news: every two seconds while something live is on screen, every ten otherwise. Tailscale pushes most changes by itself.

`mise run measure` opens the app on an invisible screen and prints its CPU and memory use, and the most memory it ever had. It needs `sway`. `./scripts/measure.sh closed hidden` measures Grayscale after its window has closed and after a start without one, and more than 0.1 % of a core there is a problem. A screen can be followed by steps to play first, such as `scripts/measure.sh "files/folders wait:800 press:420,174 wait:2000"`, and the measuring starts after `SECONDS_TO_SETTLE`. `HERTZ=240` tries a fast display, and `SECONDS_TO_SETTLE=20` waits until the pretend tailnet has played its opening. An Overview that uses more than 2 % of a core at 60 Hz while traffic flows has a problem, and so has any page above 0.3 % while nothing moves.

## Releases

Change `VERSION` in `app/version.blood`, commit, then push a tag with the same number, such as `v0.1.0`. The release workflow runs every test, builds for any x86-64 processor and publishes the archive with its SHA-256 digest.

The AUR package lives in [OneNoted/aur](https://github.com/OneNoted/aur), which looks for new releases every four hours and updates [grayscale-bin](https://aur.archlinux.org/packages/grayscale-bin) by itself.
