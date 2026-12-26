# Rabee phone screen review

For ages 3–10, the pictures should help a child choose before they can read. Keep the next action near that picture, give it the strongest outline, and leave space for Arabic letter forms and diacritics. The changes below are in priority order within each screen.

### 01 · Home

1. Shorten the greeting and portrait area so the four daily steps and main action appear sooner. Keep the portrait opposite the name in both languages.
2. Ring the current step and use one solid colour for its action. Let the other steps sit on a quiet connecting line.
3. Give the destination cards equal space, with a picture above each name. Keep the last unpaired tile full width.

### 02 · Games

1. Give level badges their own space above the illustrations. A child looking for the familiar cone or blender should see its whole silhouette.
2. Pair the river landscape with its description in one broad tile. Use the new scarf-wearing fox portrait for Funk so its artwork has the same depth as its neighbours.
3. Align names and short instructions under the pictures. Allow longer English names to wrap.

### 03 · Learning topic

1. Keep the chosen topic and its sample symbols together on a coloured strip. A child can recognise the numbers or shapes without rereading the title.
2. Make each game a full row with an icon, action and level. This gives the longer instructions room and keeps the level clear of the picture.

### 04 · Habits and adhkar

1. The weekly chart squeezed each day into 27–30 px. Put the habit name and points above the seven buttons so each day has at least 44 × 44 px even at 320 px.
2. Keep the dates in view while scrolling the chart. Give today a dark heading and outline its column so a child can follow it down.
3. Separate the prayer text from the listening and completion controls. Keep the five progress markers together above the reading.

### 05 · Quran map

1. Give the next stop a gold centre and a double ring. Use mint and a dark rim for completed stops so they remain distinct on the grass.
2. Widen the label space around each existing station centre. Keep names and stars on white, away from the detailed painting.

### 06 · Stories

1. Let each cover fill the top of its card. Keep two equal columns so a child can scan by picture.
2. Enlarge the story name and give its lesson a separate label below. Align those labels along the bottom even when one title wraps.

### 07 · Story page

1. Where an avatar is used, shrink it and let it straddle the lower edge of the picture. Leave the original clear corner and the first line of text unobstructed.
2. Use a quiet cream reading panel with generous line spacing. Keep narration immediately below the words.
3. Stretch the current page dot into a capsule so progress is visible by shape as well as colour.

### 08 · Drawing

1. At narrow widths the tool buttons could shrink to 38 px. Trim gaps and internal padding first so brushes, sizes, colours and stickers all retain finger-sized targets.
2. Give the selected sheet and colour strong outlines. Let the row of sheets snap to a picture when swiped.
3. Keep undo, clear and save together, with Done on its own wide row. Move the stationary hint hand off the centre of the picture in reduced-motion mode.

### 09 · Ramadan

1. Separate the gold countdown from the expected date with a dark date panel. Give the colouring activity a warm lantern-coloured card directly below.
2. Give each fasting day a full touch target and a larger date. Use a dark outline to distinguish a marked day.

### 10 · Parents

1. Put today's games status beside a strong edge and make its action full width. Keep the return-to-child control separate from the settings tabs.
2. Give profile, time and PIN fields room for 16 px text and a 48 px minimum height.
3. Tint each counted screen's row and retain the written status and switch position. Parents can check what counts without relying on colour.

### 11 · Printables

1. Put sheet types in a two-column chooser and individual letters or numbers in a separate, evenly spaced grid. Outline the selection at both levels.
2. Frame the tracing area without changing the canvas coordinates. Keep a wide print action immediately after the preview and exclude the redesign from print media.

## Integration

On the Rabee app branch, place this link immediately after the existing `rabee.css` link in the document head. The art branch leaves the app entry point unchanged.

```html
<link rel="stylesheet" href="rabee-look.css">
```

The stylesheet uses the existing theme variables and resolves `img/r/ui-funk.webp` relative to the CSS file. No scripts or data migration are needed.

## Checks

Tested the 11 views locally with the stylesheet linked after `rabee.css` on `rabee` at `b39b4ea`. WebKit phone emulation covered Arabic and English in all five themes at 320, 390 and 430 CSS px. Checks covered horizontal overflow, control dimensions and computed text colours against CSS backgrounds. Remote fonts were blocked for the test, so check final typography on a device with the production fonts loaded.
