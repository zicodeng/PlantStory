# Changelog

All notable user-facing changes to PlantStory are recorded here under **New features** and **Bug fixes**. These entries can also be used to prepare App Store “What’s New” notes.

## [1.20] - Unreleased

### New features

- Edit the date and time of watering and fertilizing history entries from each plant’s profile.

## [1.19] - 2026-12-28

### New features

- Choose or search saved My Garden locations with a compact picker and right-aligned selection and clear icons.
- Reuse locations from other Wild Finds with a searchable location picker for each photo sighting, with recent places first.

### Bug fixes

- Show “Discovered outside” before photo sightings on the same date in the Wild Finds life timeline.

## [1.18] - 2026-12-05

### New features

- Swipe left or right on a plant in the care calendar to log watering.

## [1.17] - 2026-11-15

### New features

- Use Vacation Mode in Settings to see which plants are due for watering within a window you choose and log early watering before a trip.

## [1.16] - 2026-10-30

### Bug fixes

- Standardized pronunciation labels in Leaf Shapes & Patterns to American English IPA, matching Plant Anatomy and Plant Families.

## [1.15] - 2026-10-27

### New features

- Set a seasonal watering interval to 0 days to turn off reminders and due indicators for that season.

## [1.14] - 2026-10-19

### New features

- Grouped Plant Wiki guides into everyday care, getting to know plants, growth and propagation, troubleshooting, and outdoor growing, with everyday care first.
- Replaced simplified pronunciation spellings with American English IPA in Plant Anatomy.
- Added IPA pronunciation beneath every scientific family name on the Plant Families & Taxonomy family detail pages.

### Bug fixes

- Limited timeline photo taps to the visible image in My Garden and Wild Finds, so tapping nearby no longer opens the full-screen photo.

## [1.13] - 2026-10-18

### Bug fixes

- Kept every app screen in its intended light appearance when the iPhone uses Dark Mode.

## [1.12] - 2026-10-06

### New features

- Added direct controls to select multiple photos from the photo library or take a new photo with the camera when editing plants and Wild Finds.

### Bug fixes

- Dismissed the keyboard consistently when tapping outside any text field or search box.
- Prevented garden and Wild Find cards from treating their surrounding grid cells as part of the cards.
- Made the full Plants and Calendar segments respond to taps, not only their labels.
- Made care-calendar rows consistently use each plant’s featured My Garden photo.

## [1.11] - 2026-10-04

### New features

- Increased the GitHub backup limit to 1 GB and added cancellable restore progress while photos download and validate one at a time.
- Grouped plants needing care by location in the care calendar.
- Added a U.S. hardiness-zone guide with the official 2023 USDA map, temperature explorer, and ZIP-code lookup.

### Bug fixes

- Updated AI suggestions to use OpenAI's supported replacement model before the previous model retires.
- Allowed GitHub restore to recover photos whose local files are missing or damaged.
- Standardized Simplified Chinese typography around English terms and numbers throughout the app and widget.
- Matched the Wild Finds search field's icon, prompt, cursor, and clear-button styling with My Garden.
- Dismissed the Wild Finds search keyboard when tapping outside the search field.
- Dismissed the keyboard in the Wild Find editor when tapping outside its text fields.

## [1.10] - 2026-10-03

### Bug fixes

- Reduced memory use and unexpected app exits for large, photo-heavy collections by storing photos as separate local files and loading resized images only when needed. Existing libraries optimize safely in the background with resumable progress and controls in Storage & Data.

## [1.9] - 2026-10-01

### Bug fixes

- Previewed GitHub backup contents and upload size before confirmation, and skipped uploads when the existing backup already matches this iPhone.
- Skipped GitHub restores when the remote backup already matches this iPhone, avoiding unnecessary photo downloads and local rewrites.
- Prevented a recently completed GitHub backup from appearing out of date because of cached repository responses.

## [1.8] - 2026-09-28

### New features

- Added the latest available App Store version to Settings alongside the installed app version.
- Made the latest available version in Settings a direct App Store update link when a newer version is available.
- Added “Propagated” as a plant timeline event.

### Bug fixes

- Allowed GitHub backups up to 500 MB in total and showed the estimated backup size in Settings.
- Prevented cached App Store lookup responses from showing an outdated latest version.
- Showed the update banner immediately when the last confirmed App Store version is newer than the installed version.
- Shortened the update banner’s “Later” reminder from seven days to one day.

## [1.7] - 2026-09-26

### New features

- Added optional manual backup and restore through a user-managed private GitHub repository, with photos stored as individual image files.

### Bug fixes

- Kept unsaved plant edits open while selecting photos.
- Dismissed the keyboard when tapping outside a field in the plant editor.

## [1.6] - 2026-09-25

### New features

- Added a gentle in-app notice when a newer PlantStory version is available on the App Store.
- Added a compact four-column My Garden layout with smaller, name-only plant cards.
- Expanded My Garden search to match plant locations.

### Bug fixes

- Made the My Garden search field dismiss the keyboard when tapping elsewhere on the page.
- Aligned the photo delete and Garden card selection controls in the plant editor.

## [1.5] - 2026-09-24

### Bug fixes

- Kept the Plant Anatomy library in light appearance so its text and cards remain easy to read when the device uses Dark Mode.

## [1.4] - 2026-09-22

### New features

- Added full-screen photo viewing from My Garden and Wild Finds life timelines.
- Added a photo picker for choosing which image appears on each My Garden card.

### Bug fixes

- Made the Review PlantStory action open the App Store review page reliably.

## [1.3] - 2026-09-19

### Bug fixes

- Clarified the care calendar with separate current-month markers and labels for plants due today and plants with overdue watering.
- Made watering reminder rows clearly state whether watering is due today, tomorrow, on a later date, or overdue.
- Shortened the care-calendar watering filter to the action-focused “Water” label and stabilized its layout when changing filters.

## [1.2] - 2026-09-16

### New features

- Expanded the Houseplant Family Finder to 100 source-verified plants across its ten featured families, including supported alternate and former scientific names.
- Added watering reminder dates to the care calendar, with a distinct month marker and filters for fertilizing, pruning, and watering due.

### Bug fixes

- Replaced crowded care-calendar labels with compact, color-coded icons that correspond to the legend.

## [1.1] - 2026-09-15

### New features

- Added **Plant Wiki**, a new beginner-friendly learning tab with visual guides for plant anatomy, common problems, leaf shapes and patterns, common pests, roots and repotting, watering, light, new growth and life stages, propagation, and plant families and taxonomy.
- Added interactive plant illustrations and visual comparisons that make unfamiliar plant parts, symptoms, light levels, pests, roots, and propagation methods easier to recognize.
- Added an interactive root close-up covering the root crown, structural and lateral roots, fine roots, root hairs, and growing tips.
- Added an interactive stem and node close-up covering growth points, leaf attachments, aerial roots, and pruning clues.
- Added an offline **Houseplant Family Finder** that can search common names, scientific names, alternate names, genera, and families without uploading search data.
- Added local watering reminders with a customizable schedule and time for each plant, reminder status on garden cards, and a central reminder dashboard in Settings.
- Added seasonal watering schedules with separate spring, summer, fall, and winter intervals and one shared active-season setting for the whole garden.
- Expanded My Garden AI suggestions with structured care guides, seasonal watering recommendations, plant taxonomy, and an option to create a reminder from the suggested intervals.
- Expanded Wild Finds AI suggestions with a taxonomy-first layout and structured field-guide details covering appearance, identifying features, growth habit, flowers and fruit, habitat, native range, and lookalikes.
- Added complete English and Simplified Chinese localization for the new reminders, AI guidance, and Plant Wiki content.
- Added a medium Home Screen widget that shows up to three due watering reminders and opens the selected plant.

### Bug fixes

- Fixed Plant Wiki anatomy cards not opening their interactive lessons.
- Made anatomy part sheets fit their content and added more breathing room below the final explanation.
- Kept garden cards the same height by showing a placeholder when a plant has no watering reminder.
- Made overdue watering reminders easier to notice with a distinct warning color.
- Fixed Plant Wiki titles and the Wild Finds discovery count not updating immediately after changing the app language.
- Fixed missing Chinese Plant Wiki translations and removed English pronunciation hints from Chinese plant-part lessons.
- Refined seasonal controls with distinct icons and colors, more consistent spacing, and no unexpected animation when switching guide tabs.

## [1.0] - 2026-09-14 (Initial release)

### New features

- Created **My Garden**, a home collection for organizing plants by reusable rooms and locations.
- Added plant profiles with common, alternate, and scientific names, acquisition dates, notes, photos, and days-raised tracking.
- Added search and sorting by name, acquisition date, last watered date, and last fertilized date.
- Added watering and fertilizing history with quick care actions and support for removing accidental entries.
- Added seasonal fertilizing and pruning schedules with a monthly care calendar.
- Added chronological life timelines with dated photos, notes, and event types such as new growth, blooming, repotting, pruning, treatment, and coming home.
- Added memorial handling for plants that have died while preserving their timelines and days-raised totals.
- Created **Wild Finds**, a separate collection for recording plants discovered outdoors, including names, species, dates, locations, notes, photos, search, and timelines.
- Added optional AI suggestions for plant identity, alternate names, seasonal care months, care notes, and Wild Find descriptions.
- Added review-before-apply controls for every AI suggestion.
- Added complete English and Simplified Chinese localization with an in-app language selector.
- Added manual JSON backup and restore for plants, Wild Finds, photos, notes, timelines, locations, and care history.
- Added optional consumable tips to support development without locking any app features.
- Added links to project information, source code, support, credits, and privacy details.
- Added local-first storage with no account, cloud database, advertising, analytics, or cross-app tracking.
- Added secure, device-only Keychain storage for the optional user-provided OpenAI API key.

### Bug fixes

- Removed the alpha channel from the app icon for App Store compatibility.
- Prevented unavailable tip products from appearing actionable and added an informative fallback display for support tiers.
- Disabled AI-assisted features and removed OpenAI references when the app is downloaded from the China mainland storefront.
