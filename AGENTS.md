# CHECKLIST project specification

This file is the product contract for this repository. Every future coding
session must read it before changing the app. It records behaviour and visual
choices already approved by the user. Do not redesign, recolour, remove, rename,
or relocate an established element unless the user explicitly requests that
specific change.

When a requested change appears to conflict with this file, explain the
conflict and ask the user before altering the existing behaviour. A change in
one mode must not accidentally restyle the other mode. Add or update a
regression test for every approved visual or interaction change.

## Product identity and release policy

- Product name: **CHECKLIST**.
- Current source version: **0.6.4** (Dart version `0.6.4`). The Flutter build number may increase for
  rebuilt APKs, but the public version must not change without explicit user
  approval.
- Android application ID: `com.gather.checklist`.
- Designed by **Ákos Nemes using Codex AI**.
- The welcome dialog appears once per installation and again whenever the
  public version or internal build number changes. It states the public
  version, build number, and design credit. Its purple `read more` text expands
  the dialog with the implemented changes.
- Android is the released platform. The Flutter project also has an iPhone target
  with local signing and installation instructions in `IOS_INSTALL.md`.
- The app is local-first. Checklists, tasks, notes, categories, preferences,
  selections, and cover-image references are stored locally. Do not introduce
  accounts, cloud storage, analytics, or network requirements unless requested.
  Website screenshots visit the linked page when online and cache the result
  locally. Notes and photo text recognition work offline.

## Non-negotiable visual invariants

These details have already been approved and must not change incidentally:

- Square corners are used throughout buttons, fields, dialogs, menus, chips,
  drawers, snackbars, and window chrome except in Blue milk. Blue milk uses rounded
  corners and neumorphic raised and recessed surfaces with opposing soft
  shadows. Blue milk uses cool matte blue-white surfaces with upper-left highlights and
  lower-right shadows. Its drawer opener matches the raised reminder and
  priority controls. Selected formatting icons have a lavender face and soft
  glow. Pressing buttons animates the relief inwards and back with up to
  1.2 dp of travel over 120 ms in each direction. Three-dot controls keep
  their resting relief. Reduced motion removes the travel and shows the
  pressed relief immediately. The radius follows Android's
  reported display corners within safe layout bounds and defaults to 18 dp.
  Cyberpunk new-checklist, new-note, save, camera capture, reminder, and
  task checkbox controls have a bevel at the lower-right corner. The
  two Notes header frames match the new-note bevel at a 1 dp stroke.
- `CHECKLIST` and `NOTES` form one wordmark in the same font. There is no
  chromatic-aberration text effect. A checkmark appears immediately beside the
  selected mode, is visually aligned with the surrounding text, glitches when
  the selection changes, and performs a subtle ambient glitch at a random
  interval between 10 and 20 seconds.
- In the Boi theme the active word is white and the inactive word is grey. In
  the Pencil theme both words use the approved greys. Switching workspaces fades
  all affected UI except the drawer/sidebar opening animation itself.
- Boi Checklist mode uses purple; Boi Notes mode uses blue. Pencil mode uses
  only the approved neutral greys except for explicitly retained blue dialog
  frames, blue note links, and blue/yellow Notes formatting controls. Blue milk uses its approved
  palette with blue Notes hyperlinks.
- Boi checklist completion progress is brand yellow (`#F3ED23`). Pencil
  progress is black on a light-grey track. Cyberpunk uses a glowing brand
  yellow fill and a flat electric-blue (`#379BFF`) track, including for
  checklists with zero tasks.
- Checklist priorities are: low blue (`#229FE3`), normal purple
  (`#922FD0`), and high yellow (`#F3ED23`).
- The task-composer placeholder beginning `add a task…` and the note-editor
  placeholder `start writing…` are grey (`#9AA0AA`). Blue milk uses blue-grey
  (`#68788F`) for the task composer and slate (`#586982`) for the note hint.
  Typed note body text is white (`#F8F7FF`) in dark
  mode, slate (`#354461`) in Blue milk, and black in Pencil.
- Note-category colour affects the note title, category label, list indicator,
  and selected-row treatment. In Blue milk, bright category ink is darkened for
  readability while the category indicator retains the saved colour.
  Category colour does not recolour the note body text.
- White frames are intentional around the create-note button, filter/sort
  button, and category selector outside Blue milk. Cyberpunk's general UI borders, including
  the sidebar new-note button, use electric blue (`#379BFF`) with a faint
  glow by default. Its new-checklist button has a 1 dp brand-yellow frame.
  Its sidebar wordmark checkmark has a faint red halo. Switching workspaces
  briefly lights both words and glitches the create button for the workspace
  that opens.
- Three-dot settings buttons are vertical. The calendar file menu uses the
  same 44 dp tap target and 21 dp icon size as its navigation and view buttons.
  Blue milk uses two-thirds-width visual faces for Back and the file menu.
  Pixel draws icons as square pixels in workspaces, menus, and date pickers,
  and brightens menu glyphs while their popups are open. Cyberpunk icons use
  red and glow, using the wordmark checkmark's displacement on activation.
  An activation can briefly flash yellow before returning to red.
- The Notes filter button and `new note` button have exactly the same height.
- There are no static decorative hearts in the sidebar.
- Popup dialogs have a two-pixel default-note-blue frame. The linked-note and
  create-note popups use light line grey in Pencil. Dropdown menus use
  two-pixel default-note-blue frames in Boi and light grey in Pencil. Blue milk
  dialogs and menus use raised borderless surfaces. Blue milk dialog content can
  scroll separately from its actions and has space around labels and controls.
- Save and create buttons brighten for 60 milliseconds before completing the
  action. Dialog frames draw first and the contents then fade in. The complete
  transition takes 240 milliseconds in Blue milk and 280 milliseconds in other
  themes and respects reduced-motion settings.

### Canonical palette

| Role | Value |
| --- | --- |
| Dark app background | `#0D0912` |
| Dark surface | `#17101F` |
| Brand purple | `#922FD0` |
| Brand cyan | `#05E1E6` |
| Brand magenta | `#F000E6` |
| Brand yellow / checklist progress | `#F3ED23` |
| Border and body-text white | `#F8F7FF` |
| Dark checklist sidebar | `#26102F` |
| Dark Notes sidebar | `#0B1D3B` |
| Deep-blue button | `#1553A3` |
| Default note blue | `#5A9BFF` |
| Rename-note pale pastel blue | `#D9EAF7` |
| Placeholder / light-mode switch grey | `#9AA0AA` |
| Light app background | `#F7F5F2` |
| Light surface | `#E7E6E3` |
| Light sidebar | `#D5D4D1` |
| Light line | `#858C94` |
| Light control | `#666B70` |
| Light text / progress | `#101010` |
| Pencil high priority | `#0E2F44` |
| Pencil medium priority | `#64696A` |
| Pencil low priority | `#999999` |
| Blue milk background | `#E7EEF8` |
| Blue milk raised and writing surfaces | `#F0F4FC` |
| Blue milk sidebar | `#EAF4FA` |
| Blue milk recessed aqua | `#E0F5FA` |
| Blue milk ambient shadow | `#B5C5DB` |
| Blue milk engraving shadow | `#91A5BE` |
| Blue milk body text | `#354461` |
| Blue milk metadata and control ink | `#586982` |
| Blue milk selected surface | `#CBB9F2` |
| Blue milk completion gradient | `#CBB9F2` to `#A68BE8` |
| Blue milk high priority | `#D93646` |
| Blue milk medium priority | `#169FA7` |
| Blue milk low priority | `#B4A9D9` |

The 18 category colours are defined once in `_noteColours` in
`lib/main.dart`. Preserve their order because tests and saved user choices may
rely on the palette positions.

## Checklist mode

- The dark sidebar is deep purple and the light sidebar is neutral grey.
- The top action is `new checklist` with the checklist sort button beside it.
- The section label is `YOUR CHECKLISTS` with the current checklist count.
- Only checklist entries are visible in the sidebar while this mode is active.
- Checklist sorting supports newest, oldest, A–Z, and priority.
- A new installation creates `my first checklist` if no project exists.
- Each checklist shows its creation date, completion count, and priority.
- The selected checklist supports rename, delete, priority changes, optional
  cover image, reminder date/time, task creation, task editing, task deletion,
  and completion.
- Checklist creation contains only the medium-grey `checklist name` field and
  cancel/create actions. It has no `name it` heading or priority control, and
  new checklists default to medium priority. Priority can still be changed from
  the selected checklist header.
- The selected checklist shows a calendar reminder button. In Blue milk the
  reminder button, calendar and time picker use sculpted surfaces. Blue milk's
  calendar has a recessed aqua panel, raised month arrows, a lavender selection,
  and a scrollable body on shorter screens. Its time picker clips directional
  shadows and highlights to the digital numerals, colon, and dial glyphs. It
  keeps locale-based 12- or 24-hour input and a keyboard mode. A picker updates
  the reminder draft only on confirmation. The reminder control opens the date
  and time pickers; a saved reminder stays attached to that
  checklist and can be changed or removed. The checklist sidebar three-dot
  menu includes the lowercase `reminder` action.
- Cyberpunk's reminder picker has a red cut-corner frame with a brief glitch
  as it opens. Calendar days use thin cut-corner square outlines. A selected
  day fills, flashes yellow briefly, then settles into a red glow. Reduced
  motion shows the selected state immediately.
- On Android, a saved future checklist reminder or enabled calendar alarm
  is scheduled as an exact system alarm.
  It sounds the device alarm tone even when the Flutter UI is not open, shows
  an ongoing alarm notification with a stop action, and is restored after a
  device restart.
- Scribble Valley uses a taller reminder dialog with larger date cells and a
  scrollable body. The reminder dialog keeps `cancel`, `remove`, and `save` on one horizontal
  row. The removal label is `remove`, not `remove reminder`.
- Pixel's reminder adds a 10 dp gap below the month controls and uses
  40 dp-wide month arrows side by side.
- Checklist rows with reminders show a small bell beside the checklist name.
  The bell is centred beside and close to the settings dots. Upcoming reminder
  bells are white; bells for past reminders are grey.
- Pressing `Add a cover image` opens a small dropdown with `camera` and
  `browse`. The camera preview has a blue frame and uses the same 16:9 aspect
  ratio as the saved checklist cover. Browsed images open a local crop window;
  its purple frame marks the 16:9 area that will be saved, and the image can be
  moved and zoomed beneath it. The live Android camera preview can switch
  between rear and front cameras when both are available and displays detected
  written links and QR links offline.
- Saved cover photos have a frame that matches the active theme. The image
  stays 16:9 inside the frame. Cyberpunk clips it to the lower-right bevel
  and paints the frame over the photo. The rim is 0.65 dp on the sides
  and bottom and 1.3 dp at the top.
- The cover-image remove X is shown for two seconds, then fades out. Tapping
  the cover reveals it again for another two seconds before the next fade.
- Task-entry settings use an unframed vertical ellipsis centred vertically
  within each row. The menu labels
  `edit` and `delete` are lowercase, and `+ note` links an existing note to the
  task. A linked task also offers `- note`, which clears that task's link.
- Holding only the task-text area for at least 140 milliseconds starts
  reordering. The checkmark retains only its completion toggle and the
  three-dot button retains only its settings menu; neither starts a reorder.
  Moving the text area reprioritises the task and saves the new order locally.
  There is no six-dot drag handle.
- A linked task shows the Material `sticky_note_2` icon directly below its
  left-aligned checkbox. Linked and unlinked task checkboxes use the same fixed
  leading-column width and align with the top of the task text. Cyberpunk
  uses a thin stroke for task ticks and the wordmark checkmark. The icon is yellow in Boi and
  blue in Pencil and Blue milk. Tapping it opens the linked note in a
  scrollable popup that renders its formatting. Boi, Pencil and Blue milk
  show a purple tap cue.
  Cyberpunk uses the same yellow sticky-note glyph in the task and popup,
  with a subtle ambient glitch every 30 to 120 seconds.
  Links in the popup are clickable. The `+ note` chooser shows formatted
  previews of the existing notes.
  The task text wraps within the remaining row width and retains its
  established note-opening tap. Checked and unchecked text share the same
  font size and line height. Line height is 1.225, and Scribble Valley
  uses 19 dp task text in both states.
- In Blue milk, priority controls use rounded colour bars and red `#D93646` for high, teal `#169FA7` for
  medium, and lavender `#B4A9D9` for low. Its header priority control is
  at least 44 dp tall and its menu entries are 54 dp tall. In Pencil,
  priority controls use navy
  `#0E2F44` for high, dark grey `#64696A` for medium, and grey `#999999` for
  low. Boi priority colours do not change.
- The selected checklist header includes its creation date and task counts.
- Progress changes animate smoothly rather than jumping to the new value.
  Blue milk uses a recessed aqua track, including in empty checklists, with a clipped
  lavender fill. Its 24 dp task checkboxes are recessed when empty and use
  a lavender gradient and dark checkmark when checked. Task cards stay neutral
  and use 16 dp spacing. Blue milk inputs use a visible lavender focus marker.
  Cyberpunk priority buttons and menu markers glow in their priority colours.
  Pixel's progress fill, unchecked green checkbox frames, and task and
  workspace checkmarks glow. Copper uses polished copper task ticks and a
  metallic progress fill. Scribble Valley has a brown track and stepped blue
  water that flows right as tasks are completed, with brighter pixels at
  the leading edge. Cyberpunk
  task dividers use the current border colour at 50% opacity.
- The Checklist header uses 11 px of top padding inside the safe area. Its
  vertical gaps to the date, reminder, progress, and cover use compact spacing.
- New checklist and note rows fade into the sidebar. Confirmed deletion fades
  the row out before removing and persisting it.
- Selecting a different checklist fades in its title, cover image, and tasks
  from top to bottom. Selecting a different note fades in its title, category,
  and writing area from top to bottom.
- The Android soft-keyboard Done action adds the task. The placeholder is only
  `add a task…`, without a parenthetical Done instruction.
- Cyberpunk's task-composer frame starts red and fades to glowing electric
  blue as the field gains focus.
- The empty checklist message is `your list starts here`.

## Calendar

- The unframed sidebar calendar and Finance buttons share a row centred over the filter in both
  workspaces. It opens the full-screen calendar at the last date and view,
  including a year's month grid or a scrolled week. Back returns to the
  originating workspace.
- The calendar header displays the active period with space after Back.
  Its calendar button selects week, month, years, or today. The vertical
  three-dot file menu and arrows use the same icon size as the view button.
  Scribble Valley uses matching brown faces on its calendar controls. Pixel
  uses green, glowing calendar icons. A month fits every day in the
  viewport. A week is a scrollable stack of seven full-width days with
  wrapping titles and tappable entries. It starts on Monday and has its
  ISO week number in the date heading. Month and week day panels show
  small ISO week numbers in the top-right corner. Reminder calendars
  start on Monday and show one week number on the left of each row in the
  theme's primary colour. A horizontal drag moves the adjacent page under
  the finger, and the heading
  follows the page that occupies most of the viewport. Years are shown in
  groups of twelve. A year opens its month grid, and a month opens its days.
  The month grid starts on Monday in every language. Weekday labels and dates
  follow the selected language. The calendar three-dot menu has a persistent
  `week numbers` toggle, enabled by default, that also controls reminder week
  numbers. Turning it off leaves Monday as the first weekday.
  Today and the selected date have distinct theme-specific treatments. Cyberpunk
  highlights today with a slim yellow frame and uses a red frame with a
  15%-opacity holographic wall on the selected day. Blue milk has raised cards.
- Tasks and events have inclusive start and end dates. An entry can include
  a plain-text note and a local start time. Its alarm is off by default and
  uses the start date and time when enabled. Completing an entry task
  cancels its pending alarm. Notes, times and alarm settings are included
  in calendar exports and full backups. Older entries load as all-day entries.
  Single-day entries use the same start and end date. Users can add them from
  the calendar header or a day preview, and edit, complete tasks, or delete
  entries from the day preview. Everything is stored locally. The calendar
  menu exports a versioned CHECKLIST calendar JSON file and merges imported
  entries and dated checklists by ID after confirmation. Full app backups
  include calendar entries. The month grid shows up to four stacked
  labelled bars for overlapping multi-day entries. Each bar fills the dates
  it spans and can be tapped to edit it. The editor offers six theme colours
  and six reusable custom slots using hue, saturation, and value controls.
  Scribble Valley uses its shared dialog type scale in the calendar editor
  and date picker, with bold Task and Event labels.
  Assigned colours follow the entry in local storage and exports. The editor’s
  palette icon displays a rotating rainbow, with a static rainbow under
  reduced motion. Pixel and Cyberpunk add a glow to the icon.
- A checklist's calendar date and its alarm date are independent. Calendar
  dates use priority-coloured dots and reminder dates use priority-coloured
  squares along the bottom of day and month tiles. Date-only entries survive
  local storage and backup import/export.
- Tapping a day opens its agenda and checklist preview. On shared dates the
  picker switches between checklists. The tasks scroll above the actions.
  `open it` selects the corresponding checklist. The `add task or event` and
  `add new checklist` actions are subtly raised. The latter opens the
  existing checklist naming dialog for that date. Cancelling creates nothing.

## Finance

- The unframed Material Symbols finance icon sits beside the calendar shortcut
  in both sidebars and opens a full-screen Finance workspace.
- The ledger is entirely offline. The bottom menu starts with a 44 dp-wide
  Back control that spans the row height and returns to the originating workspace, followed by
  Transactions, Stats and Settings. Transactions has a bottom-right floating
  plus and a segmented bar for daily, calendar, monthly, total and notes.
  Horizontal swipes slide between these views and respect reduced motion.
  The calendar stretches to just above the add button and displays individual
  income amounts in each day. An ellipsis indicates additional amounts.
  The toolbar puts the year below the month when the date needs two lines.
  Scribble Valley uses a wood frame on the add button. Search, filters and
  starred entries stay available.
- Users can add, edit and delete income, expenses and transfers with date, time,
  account, category, notes, tags, description and an optional receipt thumbnail.
  New records default to the current local day. Editing keeps the saved date.
  Compact dropdowns share a control height with the amount calculator and
  category dropdown. Finance switches use the current theme's shapes and colours.
  The amount field supports calculator input. Monthly repeats and instalments
  create a finite series of dated records. Instalments split the exact total.
- Finance Settings manages currency, local accounts, and category order and
  visibility. Optional subcategories use an existing category as a parent.
  Account balances use opening entries and posted activity. Transfers move
  balances between accounts and are excluded from income and expense charts.
- Stats shows income or expenses as a labelled category pie. The two selectors
  each occupy half of a bar across the top of the pie frame. The yearly view
  compares monthly income and expenses, marks the highest spending month or
  months, and shows the year-end balance trend.
- A month can have an overall spending limit and individual category limits.
  Limits show spending, remaining amounts and overruns. Finance uses integer
  minor units and one currency, which can be chosen while the ledger is empty.
- Full local backups include finance records and budgets. Restoring an older
  backup without finance data preserves the existing ledger.

## Notes mode

- The sidebar remains open when switching between Checklist and Notes modes.
- The sidebar fades from purple to deep blue in dark mode. It remains neutral
  grey across both workspaces in light mode.
- The top action changes to blue `new note`; the adjacent Notes filter/sort
  control remains the same height.
- The section label becomes `YOUR NOTES` and shows the note count.
- Only note entries are shown in the sidebar while Notes mode is active.
- Note sorting supports newest, oldest, A–Z, and category A–Z.
- A note list entry uses its category colour (or default note colour), shows its
  creation date, and receives a category-coloured selected treatment outside
  Blue milk. Blue milk's checklist and note sidebar entries are flat with circular
  colour markers, recessed three-dot menus and a small recessed divider
  between rows. Selected entries use heavier text.
- The sidebar note-row menu uses an unframed vertical ellipsis and offers
  rename, delete, and category settings.
- The main Notes workspace deliberately has no `notes` heading, no `make a
  note` button, and no hamburger/sidebar button.
- On mobile, the drawer is opened with a left-edge swipe. Switching modes or
  selecting an entry must not automatically close an already-open drawer.
- The note page is expanded and shows, in order: note name, creation date,
  category, then the large writing field.
- The Notes workspace background extends behind the status bar. Its controls
  remain in the safe area with 14 px of top padding, and the writing surface
  is opaque in every theme.
- Note content autosaves locally after a short debounce. Leaving the app flushes pending edits.
  Newly entered asterisks are literal text. Notes without a content format field
  retain legacy star formatting on load. New saves and backups use contentFormat 2.
- Links in note text are underlined and open in the system browser or registered
  app when tapped outside edit mode. Boi uses brand yellow `#F3ED23`, Pencil
  uses default note blue `#5A9BFF`, and Blue milk uses deep blue `#1553A3`.
  Links glow briefly when tapped in other themes. Blue milk links brighten to
  `#5A9BFF` with a colour change.
  While editing, taps position the cursor.
- The note editor has unframed bold, italic, and underline controls. Inactive
  controls are default-note-blue; active controls are brand yellow. Cyberpunk
  starts with red controls that glitch into yellow on selection. Pixel's
  formatting controls use neon green and glow default-note-blue when active.
  Cyberpunk's note writing frame fades into a glow on focus. Formatting
  is rendered directly in the editable text, applies to highlighted text, and
  remains active for newly typed characters until switched off. The three styles
  toggle independently and can be combined. Their controls align on the right
  of the category name row below the header controls.
- Highlighted note text uses a borderless selection toolbar containing only
  cut, copy, paste, and the formatting letters `B`, `i`, and `U`.
- Tapping outside the note editor exits edit mode. The formatting toolbar is
  part of the editor tap region, so its buttons preserve focus and formatting
  state.
- Scribble Valley uses full wood-framed controls for `B`, `i`, and `U`, with Press Start 2P
  letters. Its category and photo buttons use the same finish and pixel glyphs.
- The create-note dialog uses the dark-blue Notes theme in Boi and the note
  editor's writing surface in Pencil and Blue milk. The rename-note dialog uses a
  pale pastel-blue `#D9EAF7` background with a blue frame outside Blue milk. Both retain the
  category selector.
- The note-header category button opens category assignment. The adjacent
  unframed vertical-ellipsis menu offers rename, delete, and category settings.
- On Android, a `+` button sits between the note category
  and three-dot buttons. Its menu offers `add picture` and `take a photo`.
  The Pixel `+` uses the theme's neon green. Cyberpunk uses a red
  `+` and its standard blue border.
  PaddleOCR turns the selected image into editable note text in English or
  Hungarian entirely offline and inserts it at the current editor selection.
  Photo imports preserve detected bold, italic, and underline as editable
  formatting. Style inference runs after capture and leaves live link scanning responsive.
  Notes camera capture targets the physical device orientation at shutter
  time and applies the resulting JPEG orientation before offline OCR.
  The live preview can switch between rear and front cameras when available.
  It displays recognised written addresses and QR links offline. Recognised
  addresses and QR links in a captured photo become tappable links in the note.
  Detected links can also be opened from the live Notes camera preview.
- The globe immediately before the Notes formatting buttons appears when the
  selected note contains an HTTP or HTTPS link. It opens saved web links
  across all notes with clickable screenshots. The app attempts to capture
  previews of newly typed and photographed website links while online.

### Category management

- Categories have a stable ID, editable name, and one colour from the approved
  18-colour palette.
- Category settings are available from both note three-dot menus.
- Editing a category can change both its name and colour without breaking note
  assignments.
- The normal change-category popup has `cancel`, `new`, and `remove` on one
  horizontal row in that order. Cyberpunk uses Cancel, Remove, then New in a
  yellow HUD frame. Blue milk uses borderless sculpted actions with
  slate labels. Boi uses a blue frame, transparent background, and grey text
  for Cancel, and blue buttons with white frames and text for New and Remove.
- Pressing `remove` changes colour dots into square selection boxes.
- Selecting a category shows a checkmark, crosses out its name, waits one
  second, then removes it from the popup.
- Notes assigned to a removed category become uncategorised; notes themselves
  are never deleted as a side effect.

## Settings, themes, and hidden heart interaction

- The former dark/light switch is removed. The bottom of the sidebar has a
  single `settings` row beneath a fixed full-width line. The public version is
  displayed below the closed row at half the Settings text size. It fades and
  collapses when Settings opens, and the menu sits close to the Settings label.
  The line stays the same length whether Settings is open or closed.
- Opening Settings fades and expands the option content. Closing it collapses
  the content and returns to the main Settings page. Closing the mobile
  sidebar also closes Settings and resets its page.
- The Settings arrow points down when open and up when closed. Pressing a
  Settings row briefly brightens its text.
  Blue milk's 32 dp arrow aligns horizontally with the sidebar three-dot menus.
  It stays recessed as Settings expands or collapses and then returns to its
  raised position. The Blue milk Settings divider extends to both drawer edges
  and uses the same recessed relief as its list dividers. Cyberpunk Settings icons
  are red and glow, with a brighter active state.
- The main Settings page contains `themes`, `language`, `import / export`,
  `about`, and `donate`. `donate` opens a themed Settings window with the
  author's message above the Ko-fi floating widget for `akosnemes`. The
  page and centred Ko-fi symbol use the active theme's frames and typography.
  The website button and the author's email link are stacked below the symbol.
  The elements have more vertical space on taller screens, and the message
  ends with a small heart emoji. Scribble Valley frames the message with a
  wooden hanging picture frame.
  It loads the widget on demand over HTTPS, rejects invalid certificates, and
  offers a direct browser link for completing checkout. The widget has no
  access to Checklist content or to a native JavaScript bridge.
- The Themes page replaces the main option text with a fade and offers `Boi`,
  `Pencil`, `Blue milk`, `Copper`, `Black Metal`, `Pixel`, `Cyberpunk`, and `Scribble Valley`.
  Boi is the established dark appearance,
  Pencil is the established light appearance, and Blue milk uses cool blue-white
  surfaces with soft raised and recessed relief. It keeps the stored `pastel`
  preference and colour overrides.
  Metadata and menu dots use slate ink. Blue milk uses Manrope with Nunito as a
  fallback, capsule primary buttons, a milk-jug icon in Themes, and a plain
  text wordmark. Copper uses
  charcoal surfaces, wine and plum
  sidebars, antique-gold progress and popup frames, dusty-rose note links,
  and serif headings. Copper keeps the previous Goth preference value.
  Copper's metallic frames and sidebar calendar glyph reflect device tilt
  and gyroscope movement. The checklist workspace glow uses the selected
  checklist's priority colour. A diagonal shine passes across copper
  Settings icons on opening and across checkmarks as they appear. Sensor
  lighting and the shine sweep respect reduced motion. Black Metal uses distressed black panels,
  deep-red buttons with a mottled finish, and steel-grey Notes links.
  Medium priority uses dark purple and low priority uses grey. The sidebar
  and workspace have staggered 640 ms metallic glints that pause between
  passes and are disabled under reduced motion. Pixel uses black and neon
  green, 1980s-style Pixelify Sans typography, softly glowing priority controls,
  and occasional slow grainy CRT distortion across its scanlines. Scribble
  Valley uses original layered pixel-art hills with softly stepped slopes,
  warm parchment, wooden panel
  edges, and larger VT323 text with Press Start 2P on the wordmark and
  formatting buttons. Dialogs share a role-based type scale with 28 dp
  titles, 22 dp body and input text, 20 dp actions and date cells, and 18 dp
  secondary text. System text scaling applies once. The priority
  button face is two-thirds of its build 72 scale and has a regular 16 dp
  label. Dropdown menus share compact, bold 20 dp VT323 labels. Checklist
  and Notes rows in the sidebar match with a 2 dp gap, 18 dp titles and
  16 dp metadata.
  Checklist date and
  completion text in the workspace keep their previous sizes. The supplied kookaburra sprite crosses the main
  workspace every 30 to 180 seconds, facing the direction of travel. It only
  flies while the workspace is visible and motion is enabled.
  The saved theme name remains `sv`.
  Saved Newsprint
  selections migrate to Pixel and saved Glass selections migrate to Pencil.
  Cyberpunk uses coral Checklist and cyan
  Notes accents and Rajdhani headings. A small upright 3D wireframe with
  glowing red laser edges levitates in the centre of the workspace at 50%
  opacity. It morphs between a rectangular box, a triangular prism and a
  cube at random intervals of 18 to 45 seconds. It is
  twice its build 73 projection size and glitches at random intervals of
  30 to 180 seconds. A separate faint scan rises through the backdrop
  with sparse horizontal fragments at independently
  randomized intervals of 30 to 120 seconds. Gyroscope input subtly rotates the wireframe. The sidebar
  uses a stationary backdrop. Red Meltdown V3 layers animate above the
  hologram in both workspaces at 30% layer opacity, 0.9× speed, 55% effect
  intensity, 33% glitch intensity, 2× pixel size, 6 dp bloom, 75% fragment density and 29%
  pixel density. Under reduced motion the backdrop uses a static sample with
  the pixel and corruption layers hidden. Its red new-checklist and blue (`#165AC8`)
  new-note buttons glitch on touch and at random intervals from 5 to 15
  seconds while visible. New checklist uses the cyber-button demo's clipped
  duplicate-face shimmy, which also runs on hover. The other
  Cyberpunk buttons have a 280 ms glitch on touch or hover. Cyberpunk loads
  directly, and all themes use the shared bottom-to-top reveal on selection.
  Cyberpunk backdrop lighting responds to saved HSV theme colours.
  Cyberpunk refreshes low-opacity grain on the workspace, field, calendar, and
  popup panels from one shared clock, while the sidebar grain stays stationary. Popup panels use soft
  accent-coloured illumination.
  Its 280 ms dialog
  transition opens a narrow illuminated frame, expands the layered panel, and
  fades in the contents. Menus open with eased expansion and staggered items.
  Cyberpunk popups and menus are instant under reduced motion.
  Backdrop movement, button glitches, and the reveal respect reduced motion.
  The selected theme is saved locally.
- A `customise` action appears beneath the selected theme. Its labelled
  swatches open hue, saturation, and value sliders with live colour previews.
  Saving persists colours independently per theme. Reset restores the theme's
  defaults when saved, and cancel discards the draft.
- The Language page offers persistent English, Hungarian, French, Czech,
  German, and Simplified Chinese selection. The translate icon is on the main Language row. Language choices
  are text-only. Visible interface labels, hints, menus, dialogs, tooltips,
  dates, and Android reminder messages respond to the selected language.
  User-created content is never translated.
- Import/export writes a versioned JSON backup containing checklists, tasks,
  reminders, notes, note categories, links, and current selections. Import
  validates the file and replaces the starter/local content after explicit
  confirmation. App-private cover image paths are cleared because they are not
  portable between installations.
- The About page reads `designed by Ákos Nemes` above the public version
  (with a `v` prefix) and a theme-coloured `credits` button. The button
  is brand yellow in Boi. The popup scrolls the
  credits upwards and includes Ákos Nemes, the CHECKLIST GitHub link above
  his email, Codex AI, and the
  font designers with the font, theme, and a labelled source link.
  It can be scrolled manually and
  disables automatic movement under reduced motion. Cyberpunk credits use
  red hyperlinks and yellow role descriptions. Copper credits render the
  names in the metallic copper finish.
- Both the main workspace and sidebar respond to theme changes.
- Seven taps on the empty middle area of the Settings row toggle
  the hidden heart animation. Seven taps again stop it.
- Three taps on that same middle area open a version popup listing the current
  build, implemented features, and the maker credits `Ákos Nemes · Codex AI`.
- A long press on that empty area restarts the blowing animation when enabled.
- Hearts behave like buoyant bubbles, react to phone tilt/gyro, collect at the
  current gravity edge, move again with motion, and burst when the mobile
  drawer closes.

## Android-specific contract

- The minimum supported Android version is Android 8.0 (API 26), as required
  by the bundled PaddleOCR Android SDK.
- Android is portrait-only. Do not re-enable automatic rotation unless asked.
- The mobile drawer starts above its former content position with half of the
  previous space above the wordmark, preserving the status-bar inset.
- `PopScope(canPop: false)` prevents an Android back gesture from closing the
  app while it is running.
- Android 10+ reserves a left-edge gesture-exclusion area in `MainActivity.kt`
  so the app drawer swipe can win over the operating-system back gesture.
- The main content and mobile drawer respect the Android bottom safe area so
  the task composer and Settings panel stay above gesture or three-button
  system navigation.
- Android uses transparent edge-to-edge system bars. In both workspaces every
  theme paints its background behind the status bar and navigation area.
  Workspace and drawer controls remain at their safe-area positions.
- The app label is `CHECKLIST`. Gradle packages the approved
  `Checklist_app_icon_safe.png` with centred lettering as both the legacy and
  adaptive launcher icon.

## iPhone-specific contract

- The iPhone target supports portrait on iOS 15 or newer and uses the approved
  CHECKLIST launcher artwork. Xcode signs it with the installer's Apple team.
- The Flutter checklists, Notes, backup format, themes, and local storage are
  shared. iPhone uses Apple Vision for on-device image text and QR recognition
  and inserts recognised text as plain text. Manual formatting is available.
- iPhone reminders are local notifications. The app synchronises the next 64
  upcoming reminders, respects the iPhone's notification settings, and uses
  the standard notification sound.
- iPhone link previews use a temporary WebKit web view and retain standard
  iOS transport rules. The shared Dart cache stores successful screenshots.

## Persistence and compatibility

`LocalStore` owns these SharedPreferences keys; preserve them and maintain
backward-compatible decoding:

- `checklist.projects.v1`
- `checklist.darkMode.v1`
- `checklist.theme.v1`
- `checklist.themeColours.v1`
- `checklist.language.v1`
- `checklist.sort.v1`
- `checklist.noteSort.v1`
- `checklist.calendarView.v1`
- `checklist.calendarPosition.v1`
- `checklist.calendarEntries.v1`
- `checklist.calendarPalette.v1`
- `checklist.calendarWeekNumbers.v1`
- `checklist.finance.v1`
- `checklist.selectedProject.v1`
- `checklist.heartAnimation.v1`
- `checklist.notes.v1`
- `checklist.noteCategories.v1`
- `checklist.selectedNote.v1`
- `checklist.welcome.v1`
- `checklist.lastSeenVersion.v1`
- `checklist.pendingRestore.v1` (temporary, for replaying a confirmed import before loading the workspace)

Never silently rename or delete a persistence key. A schema change requires an
explicit migration so existing user data survives an APK update. Cover-image
deletion must remain restricted to the app-owned support directory.

## Source map

- `lib/main.dart`: themes, application shell, checklist and Notes UI,
  interactions, dialogs, heart animation, and shared visual constants.
- `lib/metal_theme.dart`, `lib/copper_finish.dart`, and
  `lib/black_metal_finish.dart`: Copper and Black Metal palettes, surface
  texture, and lighting.
- `lib/modern_themes.dart`: Pixel palette, scanlines, and shared theme backdrop.
- `lib/appearance_motion.dart`: bottom-to-top theme reveal and Pixel CRT noise.
- `lib/interaction_finish.dart`: task checkboxes and themed settings menus.
- `lib/pastel_finish.dart`: Blue milk typography, material colours, and relief.
- `lib/milk_time_picker.dart`: Blue milk time selection and glyph-level engraving.
- `lib/sv_theme.dart`: Scribble Valley palette, parchment frames, and animated backdrop.
- `lib/cyberpunk_theme.dart` and `lib/cyberpunk_backdrop.dart`: Cyberpunk
  palette, button glitches, and the animated laser hologram.
- `lib/cyberpunk_finish.dart`: Cyberpunk grain, soft lighting, and popup frame motion.
- `lib/credits.dart`: scrolling credits and external links.
- `lib/donation_dialog.dart` and `assets/donations/ko_fi.html`: the Settings
  donation window and the Ko-fi widget shared by the Android and iPhone web views.
- `lib/theme_colours.dart`: role colours, theme overrides, and the HSV editor.
- `lib/app_localizations.dart` and `lib/app_translations.dart`: interface
  translations and the localized text wrapper.
- `lib/app_version.dart`: public version and internal build number.
- `lib/checklist_calendar.dart`: week and month grids, year drill-down, day
  agendas, priority markers, and calendar file actions.
- `lib/finance_workspace.dart`, `lib/finance_forms.dart`, `lib/finance_charts.dart`,
  `lib/finance_settings.dart` and
  `lib/models/finance.dart`: the offline ledger, monthly budgeting and charts.
- `lib/calendar_entry_dialog.dart`: task and event editor.
- `lib/calendar_ranges.dart`: calendar row packing and multi-day bars.
- `lib/calendar_colours.dart`: theme swatches and calendar colour editor.
- `lib/themed_day_picker.dart`: calendar day and year selection with themed icons.
- `lib/models/calendar_entry.dart` and `lib/models/calendar_backup.dart`:
  date-only entries and the versioned calendar transfer format.
- `lib/pixel_icons.dart`: Pixel glyphs and active menu icon rendering.
- `lib/models/checklist_project.dart`: checklist/project and task models.
- `lib/models/note.dart`: note and category models.
- `lib/note_formatting.dart`: note formatting, selection, and rendered styles.
- `lib/photo_camera_dialog.dart`: shared camera preview and live link display.
- `lib/popup_animation.dart`: shared dialog frame and content transitions.
- `lib/website_gallery.dart` and `lib/services/website_previews.dart`: saved
  web links, screenshot capture, and the local preview cache.
- `lib/services/local_store.dart`: preferences and cover-image persistence.
- `lib/services/note_links.dart`: note link detection and repair of common
  spacing errors in photographed web addresses.
- `android/app/src/main/AndroidManifest.xml`: Android identity and portrait lock.
- `android/app/src/main/kotlin/com/gather/checklist/MainActivity.kt`: sensor
  bridge, Android gesture exclusion, and offline PaddleOCR bridge.
- `android/app/src/main/kotlin/com/gather/checklist/CameraLinkScanner.kt`:
  camera-frame preparation and offline QR decoding.
- `android/app/src/main/kotlin/com/gather/checklist/PhotoTypography.kt` and
  `PhotoTextStyles.kt`: photo word regions and lettering style detection.
- `ios/Runner/`: iPhone launcher assets and the Apple Vision, notification,
  and WebKit bridges. `IOS_INSTALL.md` explains local installation and signing.
- `android/app/src/main/jniLibs/`: locally rebuilt OpenCV 4.5.3 JNI and C++
  runtime libraries for PaddleOCR, including 16 KB Android page support.
- `tool/opencv_16k.config.py`: reproducible OpenCV Android ABI/linker build
  configuration; `tool/check_android_elf_alignment.py` validates release APKs.
- `test/`: model, persistence, theme, drawer, Notes, category, welcome, and UI
  regression coverage.

## Change protocol for future Codex sessions

1. Read this entire file and the relevant implementation/tests before editing.
2. Treat every behaviour above as intentional. Scope edits only to the user's
   current request.
3. Do not make opportunistic visual changes. If a requested implementation
   would alter another established colour, size, label, animation, layout, or
   gesture, explain it and ask first.
4. Add or update regression tests, including exact colours/sizes where those
   are part of the contract.
5. Run `dart format`, `flutter analyze`, and the complete `flutter test` suite.
6. For an APK request, verify `versionName`, `versionCode`, signature, and
   SHA-256. Keep the public version unchanged unless explicitly authorised.
7. Local release APKs currently use the project's Android debug certificate;
   state that clearly when handing off an APK.
8. This machine may need a temporary JDK/Android SDK. Build with conservative
   Gradle limits (`-Xmx2048m`, at most two workers) and remove temporary SDK/JDK
   staging after verification to recover disk space.

## Current verification baseline

- Verified local Android APK: version 0.6.4 internal build `84`.
- Current source baseline: 204 passing Flutter tests and clean static analysis.
  The iPhone target has passed source checks and still needs an Xcode build and
  physical-device verification. The two JVM typography tests and bounded image-input test passed for build 64. The APK includes camera-based cover
  capture, offline PaddleOCR, exact Android checklist and calendar alarms,
  task-to-note links, tappable Notes hyperlinks, live text and QR link
  detection, and locally rebuilt OpenCV 4.5.3 libraries. All packaged
  64-bit ELF load segments and native ZIP entries
  pass the 16 KB-alignment regression check. OCR input is sampled and capped
  to a 1600-pixel longest side before detection to remain within the Android
  heap limit.
- Distribution APK names are `dist/checklist-<version>-android.apk` for a new
  public version and `dist/checklist-<version>-build<number>-android.apk` for
  a rebuild of the same public version.
- Publish one universal APK on each stable GitHub Release. Obtainium tracks
  the public repository URL. Keep the signing certificate consistent across updates.

If implementation and this specification ever disagree, do not assume the
code is correct. Inspect tests and recent user instructions, report the
discrepancy, and obtain confirmation before changing an established choice.
