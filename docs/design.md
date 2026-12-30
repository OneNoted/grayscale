# Interface rules

Grayscale should feel calm and obvious. When a screen feels wrong, one of these is usually broken.

## The idea

Grayscale is grey when Tailscale is off. Connecting brings the colour in, across the whole window at once. Disconnecting drains it. This is the one big gesture in the app, so everything else stays quiet.

## Rows, not buttons

- The row is the control. Clicking a row does the obvious thing: choose this exit node, look at this file, open this device.
- Anything else you can do to a row appears on its right when you point at it or move to it with the keyboard. It is an icon or a plain word, never a box. The same actions are in the row's right-click menu.
- In Devices, reserve room for Copy and More even on the narrowest row. Show them on the open row as well as the one under the pointer or keyboard focus. Keep the numbers still.
- A button with a filled shape commits something you have typed or chosen, such as Share or Connect. A screen has one at most, and often none.
- A word in the accent colour is an action. A word followed by a small chevron is a value you can change, such as "Downloads" or "My tailnet".
- The chosen row has a check and the accent colour. It has no button that says so.

## Use the room

- A page fills the space beside the sidebar, with 32 px around it (24 px in a small window). It is never a thin column in a wide window. Above 1600 px of page the content stops growing and stays centred.
- The page answers one question at the top, in the title: how many devices are online, where you are on the internet, whether anything is public. The line under it says the next most useful thing.
- Then the thing worth looking at: a graph, a map, a table, pictures. Then the lists. What is dead or gone comes last and folded.
- Two or three columns when the window allows, one when it doesn't. Everything lines up on the same few edges, also between sections.
- Most things sit directly on the canvas. One or two soft panels on a page hold what belongs beside the rest, such as the details of a device. A panel has a fill and round corners, never an outline, and never holds another panel.
- A list where things are compared is a table: names line up, numbers line up on their right edge, and columns that don't fit leave in a fixed order. Table rows are 38 px high, other rows 44 or 48.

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

- The connection switch stays visible when the sidebar folds. The mark has no action. The tailnet name opens Accounts. The line below it opens the same exit choices as Overview and Ctrl E.
- A map dot shows where to look. Clicking one brings the city into view. Choosing its row changes the route.
- Show the route Tailscale has confirmed while a new one connects. Keep Local network access above the results, even during a search.
- Fold the sidebar with its bottom control or Ctrl B. It stays that way next time. In a narrow window it is always folded.
- A number appears only when something waits for you.

## Search

- Ctrl K starts with what you can do here. Show current values beside the actions. Enter flips a simple switch in place. If the switch is out of sight, say what changed and offer Undo. Open Settings first when a choice needs explanation or has no Undo.
- A name or an address should find the same device in Ctrl K and Devices. In Devices, typing from a row starts a search. Tab goes to the row’s actions.

## Motion

- Movement answers what you did and shows where things went: the sidebar folding, a row leaving a list, a menu growing from what you clicked.
- Hover feedback is instant to appear and quick to leave.
- With reduced motion, everything arrives in its final place.

## Before you call it finished

- Look at it with 43 devices and 12 shares (`faked --scene homelab`), at 1400x1390 and at 1100x720. Then with three devices, and with four hundred.
- Look at it while it moves and while the window is resized, frame by frame. Nothing may cover words, jump or lag behind.
- Count the shapes with an outline or a fill. Then remove one.
