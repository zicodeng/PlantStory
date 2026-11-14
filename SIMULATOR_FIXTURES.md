# PlantStory simulator fixtures

When asked to **seed the mixed garden** or **generate PlantStory test data**, use the mixed garden defined in [generate_mixed_garden.py](scripts/generate_mixed_garden.py). Use the generator as the source of truth for the fixture IDs, records, schedules, histories, and images.

## Generate and install

Run from the repository root with PlantStory installed on a booted iOS simulator. The generator requires Python 3.9 or later, `xcrun simctl`, and `sips`.

```sh
fixture_dir="$(mktemp -d /tmp/plantstory-mixed-garden.XXXXXX)"
python3 scripts/generate_mixed_garden.py "$fixture_dir/fixtures"
```

If multiple simulators are booted, pass `--device <UDID>` and use that same UDID for installation. The generator reads the simulator's local day and time zone and the app's active watering season. It produces `plants.json`, `wild-finds.json`, and a `Photos/` directory. It only writes to the requested output directory.

1. Locate the app's simulator data container with `xcrun simctl get_app_container booted com.zicodeng.PlantStory data`. Its fixture files live under `Library/Application Support/PlantStory/`.
2. Stop PlantStory with `xcrun simctl terminate booted com.zicodeng.PlantStory` if it is running. Keep a temporary copy of the existing JSON files before editing.
3. Copy the generated JPEGs into the container's `Photos/` directory. Merge the generated JSON records into the corresponding arrays by `id`, replacing matching fixture IDs and preserving other records. If the user explicitly asks to replace existing simulator test data, install the generated arrays as-is and remove photos referenced only by the replaced records.
4. Verify the installed JSON and its photo references, then launch with `xcrun simctl launch booted com.zicodeng.PlantStory`.

Report the seeded simulator and the key cases to check. A fresh seed has **18 garden plants, 8 Wild Finds, and 32 JPEGs**. The pictures are placeholder artwork from the app's bundled assets.

## Garden plants

| Plant | Location | Expected test case on seed day |
| --- | --- | --- |
| Golden Pothos | Living Room | 1 day overdue, full watering history, featured middle photo, propagation event |
| Peace Lily | Bedroom | 5 days overdue, pruning this month |
| Spider Plant | Kitchen | 2 days overdue |
| Basil | Kitchen | Due today, fertilizing and pruning this month |
| Rattlesnake Plant | Bathroom | Due tomorrow |
| Boston Fern | Bathroom | Due in 3 days, bilingual name |
| Monstera | Living Room | Due in 7 days, featured first photo, repotting and custom timeline event, pruning next month |
| Jade Plant | Office | Due in 30 days, included at the forecast limit |
| Snake Plant | Office | Due in 31 days, outside the forecast limit |
| Fittonia | Bedroom | Snoozed until 2 days from today |
| Moth Orchid | Bedroom | Seasonal interval set to zero for the active season, excluded from the forecast |
| Rubber Plant | Living Room | Seasonal schedule, due in 4 days, fertilizing next month |
| 薄荷 Mint | Kitchen | Watered today and due again in 2 days, mixed-language name and notes |
| Geranium | Patio | Memorial with dated photos and a death event, excluded from the forecast despite an old reminder |
| Golden Pothos | Office | Duplicate display name, no watering reminder |
| Philodendron Brasil from the North-Facing Studio Window | Office | Long display name, multiline notes, due in 6 days |
| 小多肉 | No location | Minimal plant with no photo, species, or care history |
| English Ivy | Patio | Full fertilizing history, pruning this month and next month |

## Wild Finds

| Find | Expected test case |
| --- | --- |
| Bigleaf Maple | Three sightings across dates and locations, with photo notes |
| Bigleaf Maple | Separate record for a tree at Hilltop Park |
| Ginkgo | Neighborhood sighting with the alternate name 银杏 |
| Common Dandelion | Hilltop Park sighting |
| Sword Fern | Ridge Trail sighting |
| Unknown spotted leaf | Photo with no species or location |
| Wild Violet | Oak Street sighting with the alternate name 紫罗兰 |
| Unidentified seedling | Minimal record with no photo |
