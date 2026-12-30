# Interface rules

Grayscale should feel calm and obvious. When a screen feels wrong, one of these is usually broken.

## The idea

Grayscale is grey when Tailscale is off. Connecting brings the colour in, across the whole window at once. Disconnecting drains it. This is the one big gesture in the app, so everything else stays quiet.

## Rows, not buttons

- The row is the control. Clicking a row does the obvious thing: choose this exit node, look at this file, open this device.
- Anything else you can do to a row appears on its right when you point at it or move to it with the keyboard. It is an icon or a plain word, never a box. The same actions are in the row's right-click menu.
- In Devices, the address copies itself when clicked. Reserve room for More at every width. Show it on the open row and on the rows under the pointer or keyboard focus. Keep the columns still.
- Show the full name, owner or tags, system and addresses after half a second on a row with the pointer or keyboard. Skip the preview when details are open. Keep the row visible. In details put the addresses and actions before the graphs.
- A button with a filled shape commits something you have typed or chosen, such as Share or Connect. A screen has one at most, and often none.
- A word in the accent colour is an action. A word followed by a small chevron is a value you can change, such as "Downloads" or "My tailnet".
- The chosen row has a check and the accent colour. It has no button that says so.

## Use the room

- At 1300 px and up the sidebar is 220 px wide. From 800 to 1299 it becomes a 64 px rail. Below 800 put navigation across the top, 46 px high or 52 px below 600. Leave out the mark below 420 and whenever it would crowd the two names.
- Use 32 px margins beside the sidebar, 24 beside the rail in smaller windows and 20 below the top bar. Narrow them to 16 below 600 and 12 below 420. Centre the page when its content reaches 1600 px.
- Lead with the answer someone came for. A warning that needs action comes before a graph or a map. Add a second line only if it says something useful.
- In Overview, put a failed exit node and its remedy before other notices. Each item in the badge has one notice. Keep inactive shares and signed-out devices separate. Keep the online count, local address and both rates in view on a short screen. From 1,000 px tall, let the graph grow and fill the space below the active connections with other online devices.
- In Services, keep the public verdict, incomplete checks and missing folders in view across tabs and filters. Show the common host once and keep the port, path and target visible when More appears. Label public addresses individually. Leave out the browser action when the target is gone. In a tall, wide window show the shares, ports, folders and tailnet services together. In less space use tabs. The audience counts include local ports and folders as well as shared addresses.
- Keep inactive addresses folded after running shares. Review puts them first, with nothing checked. Space toggles a row. Changing the audience or search clears the checks. Show the addresses and targets together before stopping them.
- In Network, show active connections in order of delay before the checks. Keep the delay in its own column. From 416 to 575 points of table width, put the path under the name to fit both rates. Below 416, drop the two rates together.
- In Files, keep the recipient’s owner or tag with the device name. Check arrivals with the mouse or Space. Enter opens a preview. Show how many files each Save action will take. Keep deletion on individual files.
- Keep the folder name and search in reach when comparing photos. Show filenames and sizes in both views. Changing views keeps the chosen file in sight.
- In Settings, show the consequences for privacy, permissions and connectivity on the row. Other explanations appear on hover and keyboard focus. A narrow search field gets its own line.
- In Accounts, show who is signed in, who else can sign in and how to add an account before sign-out. Give long names and logins room to wrap.
- Keep 12 px clear around dialogs at 360 × 480. Scroll long explanations above the actions. Put keyboard shortcuts in one column when the two would collide.
- Count columns from the space left on the page. Devices needs 900 px for the list and details together. When only the details fit, Back returns to the same search, filters and row.
- Two or three columns when the window allows, one when it doesn't. Everything lines up on the same few edges, also between sections.
- Most things sit directly on the canvas. One or two soft panels on a page hold what belongs beside the rest, such as the details of a device. A panel has a fill and round corners, never an outline, and never holds another panel.
- Use a table to compare things. Line up names on the left and numbers on the right. Drop columns in a fixed order as the window narrows. Single-line table rows are 38 px high. Give two-line connection rows 48 px and other rows 44 or 48.
- Keep names and addresses together in Directory, with space to show Copy and the check in the same place. At 1,000 points of list width show the graph and both rates for active devices. Put offers back at 1,280. Use Traffic to compare rates or totals. Sort by the numbers on screen and leave the rows still while someone uses them.

## Say what it is

- Show a thing by what a person calls it. A shared port is the title of its page, the program and the folder it runs in. The number comes after.
- Show how it is doing: running or not, how fast, how far away, since when.
- Live numbers have a small graph when the last minute says more than the last second.
- Only show what is known. Nothing is guessed, and an unknown value is left out instead of written as “unknown”.
- Colour means something. Green is direct and working, yellow needs a look, red is broken or public by mistake, blue is what you chose or can press. Everything else is grey.

## Words

- A row is a name, then quiet facts, then values on the right.
- Say a thing once on a screen.
- A short explanation shows when you point at the thing it explains, or is simply there. It is never behind a click. A problem always explains itself.

## Connection

- Keep the switch, exit choices and search in reach at every width. Only the switch changes the connection. The mark has no action. The tailnet name opens Accounts. Ctrl E opens the exit choices.
- On the exit node map, clicking a dot brings the city into view. Choosing its row changes the route. On the network map, pointing at a device highlights its row. Use Left and Right to move through devices by name and Enter to open details. Escape returns to the same device.
- Show the route Tailscale has confirmed while a new one connects. Keep Local network access above the results, even during a search.
- Fold the sidebar with its bottom control or Ctrl B. Remember that choice at full width. Ctrl B or the menu button adds labels beside the rail icons. With a top bar, the menu opens under its leftmost button. Escape returns focus to the menu button.
- A number appears only when something waits for you.

## Search

- Ctrl K starts with what you can do here. Show current values beside the actions. Keep the query and the marked result when those values change. Enter flips a simple switch in place. If the switch is out of sight, say what changed and offer Undo. Open Settings first when a choice needs explanation or has no Undo.
- A name or an address should find the same device in Ctrl K and Devices. In Devices, typing from a row starts a search. Tab goes to the row’s actions.

## Actions and focus

- Pointing at an icon and tabbing to it show the same hint. Give an 18 px icon a 30 px target. Copy changes to a check for 1.6 seconds. Leave the value in place.
- Keep menus inside the window. If the items cannot fit, scroll them under a fixed Close action. Bring the keyboard choice into view. Close the menu as soon as its owner disappears or the window resizes.

## Motion

- Movement answers what you did and shows where things went. The sidebar folds, a row leaves a list and a menu grows from what you clicked. Sheets open immediately. With reduced motion or during a resize, menus do too.
- Hover feedback is instant to appear and quick to leave.
- With reduced motion, everything arrives in its final place.

## Before you call it finished

- Look at it with 43 devices and 12 shares (`faked --scene homelab`), at 1400x1390 and at 1100x720. Then with three devices, and with four hundred. Check every screen at 360 × 480 too.
- Look at it while it moves and while the window is resized, frame by frame. Nothing may cover words, jump or lag behind.
- Count the shapes with an outline or a fill. Then remove one.
