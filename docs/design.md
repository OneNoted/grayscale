# Interface rules

Grayscale should feel calm and obvious. When a screen feels wrong, one of these is usually broken.

## The idea

Grayscale is grey when Tailscale is off. Connecting brings the colour in, across the whole window at once. Disconnecting drains it. This is the one big gesture in the app, so everything else stays quiet.

## Rows, not buttons

- The row is the control. Clicking a row does the obvious thing: choose this exit node, look at this file, open this device.
- Anything else you can do to a row appears on its right when you point at it or move to it with the keyboard. It is an icon or a plain word, never a box. The same actions are in the row's right-click menu.
- A button with a filled shape commits something you have typed or chosen, such as Share or Connect. A screen has one at most, and often none.
- A word in the accent colour is an action. A word followed by a small chevron is a value you can change, such as "Downloads" or "My tailnet".
- The chosen row has a check and the accent colour. It has no button that says so.

## Space, not boxes

- Lists sit directly on the canvas. No cards, no panels, no lines between rows.
- Dialogs, menus and the sidebar are the only surfaces.
- Everything on a screen shares one left edge: the title, the section names and the row icons. A highlighted row reaches 12 px past that edge on both sides, so its content stays in line.
- One column, 704 px wide, centred in the space beside the sidebar. A second column has to earn its place. Only Devices has one, for the selected device.
- Rows are 48 px high. Sections are 32 px apart. If a section needs more air, take something out.

## Words

- A screen starts with its title. No sentence under it that says what the title already said.
- A row is a name, then one quiet fact, then one value on the right.
- Say a thing once on a screen.
- Explain only what is surprising, and only when it matters.

## Sidebar

- The top is the connection: the mark, the tailnet, its state and the switch. Nothing is more important.
- It folds to icons with its own control at the bottom or with Ctrl B, and stays that way next time. In a narrow window it is always folded.
- A number appears only when something waits for you.

## Motion

- Movement answers what you did and shows where things went: the sidebar folding, a row leaving a list, a menu growing from what you clicked.
- Hover feedback is instant to appear and quick to leave.
- With reduced motion, everything arrives in its final place.

## Before you call it finished

Look at a picture of the screen and count the shapes with an outline or a fill. Then remove one.
