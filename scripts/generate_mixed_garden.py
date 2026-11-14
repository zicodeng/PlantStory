"""Generate the PlantStory mixed-garden simulator fixture pack."""

import argparse
import json
import plistlib
import subprocess
import uuid
from datetime import date, datetime, time, timedelta, timezone
from pathlib import Path
from zoneinfo import ZoneInfo

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("output", type=Path, help="New directory for the generated files")
parser.add_argument("--device", default="booted", help="Booted simulator UDID (default: booted)")
args = parser.parse_args()

def simulator_command(*arguments):
    return subprocess.check_output(["xcrun", "simctl", *arguments], text=True).strip()

bundle = "com.zicodeng.PlantStory"
root = Path(simulator_command("get_app_container", args.device, bundle, "data"))
today = date.fromisoformat(simulator_command("spawn", args.device, "/bin/date", "+%F"))
timezone_path = simulator_command("spawn", args.device, "/usr/bin/readlink", "/etc/localtime")
local = ZoneInfo(timezone_path.split("/zoneinfo/", 1)[1])
preferences = root / f"Library/Preferences/{bundle}.plist"
season = plistlib.loads(preferences.read_bytes()).get("activeWateringSeason") if preferences.exists() else None
if season not in ("spring", "summer", "fall", "winter"):
    season = ("winter", "spring", "summer", "fall", "winter")[today.month // 3]

month = today.month
next_month = month % 12 + 1
images = Path(__file__).resolve().parents[1] / "PlantStory/Assets.xcassets"
output = args.output
output.mkdir()
(output / "Photos").mkdir()


def stamped(offset, hour=9, minute=0):
    return datetime.combine(today + timedelta(days=offset), time(hour, minute), local).astimezone(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")

def fixture_id(key):
    return str(uuid.uuid5(uuid.NAMESPACE_URL, "plantstory-simulator/mixed/" + key)).upper()

def photo(key, asset, landscape=False):
    source, = (images / f"{asset}.imageset").glob("*.png")
    filename = fixture_id("photo/" + key) + ".jpg"
    target = output / "Photos" / filename
    subprocess.run(["sips", "-s", "format", "jpeg", "-s", "formatOptions", "82", "-z",
                    "540" if landscape else "760", "760" if landscape else "540",
                    str(source), "--out", str(target)], check=True, stdout=subprocess.DEVNULL)
    assert target.read_bytes().startswith(b"\xff\xd8")
    return {"filename": filename}

def plant(key, name, species, room, age, *, alias=None, due=None, interval=7, assets=(),
          watered=(), fertilized=(), feed=(), prune=(), notes="", seasonal=None,
          snooze=None, events=None, cover=None):
    record = dict(id=fixture_id(key), name=name, species=species, notes=notes,
                  acquisitionDate=stamped(-age), createdAt=stamped(-age, 10),
                  wateringHistory=[stamped(day, 8) for day in watered],
                  fertilizingHistory=[stamped(day, 10) for day in fertilized],
                  photos=[photo(f"{key}/{i}", asset, landscape=i % 2 == 1) for i, asset in enumerate(assets)])
    for field, value in (("otherName", alias), ("location", room), ("cardPhotoIndex", cover)):
        if value is not None:
            record[field] = value
    if feed: record["fertilizingMonths"] = list(feed)
    if prune: record["pruningMonths"] = list(prune)
    if due is not None:
        reminder = dict(intervalDays=interval, hour=9, minute=0,
                        startDate=stamped(-age if watered else due - interval))
        if watered:
            assert max(watered) + interval == due
        if seasonal is not None:
            reminder["seasonalIntervals"] = seasonal
        if snooze is not None:
            reminder["snoozedUntil"] = stamped(snooze, 14)
        record["wateringReminder"] = reminder
    if events:
        assert len(events) == len(assets)
        record["photoDates"] = [stamped(day, 11) for day, *_ in events]
        record["photoEventTags"] = [event for _, event, *_ in events]
        record["photoNotes"] = [note for _, _, note, _ in events]
        record["photoCustomEventTitles"] = [label for _, _, _, label in events]
    return record

off = dict(spring=12, summer=8, fall=16, winter=24)
off[season] = 0
seasonal = dict(spring=8, summer=6, fall=12, winter=18)
plants = [
    plant("pothos", "Golden Pothos", "Epipremnum aureum", "Living Room", 240, alias="绿萝", due=-1, interval=7,
          assets=("PlantLeafShapeCordate", "PlantLeafPatternVariegated", "PlantGrowthStages"),
          watered=[-8-7*i for i in range(10)], fertilized=(-24,-54,-84), feed=(month,next_month), cover=1,
          events=((-238,"cameHome","First afternoon on the bookshelf.",""),(-100,"propagated","Cutting rooted in water.",""),(-28,"newGrowth","A new vine reached the edge of the shelf.","")),
          notes="Bright indirect light.\nRotate the pot a quarter turn after cleaning the shelf."),
    plant("peace-lily", "Peace Lily", "Spathiphyllum wallisii", "Bedroom", 180, due=-5, interval=10, watered=(-15,-25),
          assets=("PlantLeafShapeLanceolate",), fertilized=(-32,), prune=(month,)),
    plant("spider", "Spider Plant", "Chlorophytum comosum", "Kitchen", 100, due=-2, interval=7, watered=(-9,), assets=("PlantLeafPatternVariegated",)),
    plant("basil", "Basil", "Ocimum basilicum", "Kitchen", 40, due=0, interval=4, watered=(-4,-8), assets=("PlantLeafShapeElliptic",), feed=(month,), prune=(month,)),
    plant("calathea", "Rattlesnake Plant", "Goeppertia insignis", "Bathroom", 100, due=1, interval=7, watered=(-6,), assets=("PlantLeafPatternSpotted",)),
    plant("fern", "Boston Fern", "Nephrolepis exaltata", "Bathroom", 85, alias="波士顿蕨", due=3, interval=9, watered=(-6,-15), assets=("PlantGrowthStages",)),
    plant("monstera", "Monstera", "Monstera deliciosa", "Living Room", 420, alias="龟背竹", due=7, interval=14, watered=(-7,-21),
          assets=("PlantLeafFeatureFenestrated","PlantRootBound","PlantRootHealthy"), cover=0, fertilized=(-20,-49), prune=(next_month,),
          events=((-419,"cameHome","The smallest leaf was still unfurling.",""),(-95,"repotted","Moved up one pot size.",""),(-12,"customEvent","Added a support pole.","Moss pole day"))),
    plant("jade", "Jade Plant", "Crassula ovata", "Office", 300, due=30, interval=35, watered=(-5,), assets=("PlantLeafShapeElliptic",)),
    plant("snake", "Snake Plant", "Dracaena trifasciata", "Office", 300, due=31, interval=40, watered=(-9,), assets=("PlantLeafPatternVariegated",)),
    plant("snoozed", "Fittonia", "Fittonia albivenis", "Bedroom", 95, due=-3, interval=7, watered=(-10,), snooze=2, assets=("PlantAnatomyLeaf",)),
    plant("orchid", "Moth Orchid", "Phalaenopsis amabilis", "Bedroom", 190, due=-4, interval=10, watered=(-14,), seasonal=off,
          assets=("PlantAnatomyFlower",), notes=f"Fixture: watering is disabled in {season}."),
    plant("rubber", "Rubber Plant", "Ficus elastica", "Living Room", 210, due=4, interval=seasonal[season],
          watered=(4-seasonal[season],), seasonal=seasonal, assets=("PlantLeafShapeElliptic",), feed=(next_month,)),
    plant("mint", "薄荷 Mint", "Mentha spicata", "Kitchen", 50, due=2, interval=2, watered=(0,-2,-4),
          assets=("PlantLeafFeatureSerrated",), notes="今天早上浇过水。\n厨房窗台，有散射光。"),
    plant("memorial", "Geranium", "Pelargonium zonale", "Patio", 250, due=-13, interval=7, watered=(-20,),
          assets=("PlantAnatomyFlower","PlantAnatomyWhole","PlantAnatomyFlower"), cover=0,
          events=((-160,"bloomed","First cluster of blooms.",""),(-16,"death","Lost the plant after the cold snap.",""),(-6,None,"Added an old bloom photo to the memorial.",""))),
    plant("desk-pothos", "Golden Pothos", "Epipremnum aureum", "Office", 60, assets=("PlantLeafShapeCordate",), notes="No reminder. Shares a name with the living room plant."),
    plant("long-name", "Philodendron Brasil from the North-Facing Studio Window", "Philodendron hederaceum", "Office", 55,
          due=6, interval=11, watered=(-5,), assets=("PlantLeafPatternVariegated",),
          notes="A long display name and notes for testing line wrapping.\nThe vine trails along the far end of the shelf."),
    plant("minimal", "小多肉", "", None, 2),
    plant("ivy", "English Ivy", "Hedera helix", "Patio", 115, assets=("PlantLeafShapeLobed",), prune=(month,next_month),
          fertilized=tuple(-6-9*i for i in range(10))),
]

def find(key, name, species, sightings, alias=None):
    first = min(days for days, *_ in sightings)
    record = dict(id=fixture_id(key), name=name, species=species, discoveredDate=stamped(first, 13),
                  createdAt=stamped(first, 15), notes="Field notes from a fictional sighting.",
                  photos=[photo(f"{key}/{i}", asset, landscape=i % 2 == 0)
                          for i, (_, _, _, asset) in enumerate(sightings)],
                  photoDates=[stamped(days, 13) for days, *_ in sightings],
                  photoLocations=[place for _, place, *_ in sightings],
                  photoNotes=[note for _, _, note, _ in sightings])
    if alias: record["otherName"] = alias
    return record

finds = [
    find("maple", "Bigleaf Maple", "Acer macrophyllum", [
        (-110,"Ridge Trail","Broad lobed leaves along the switchback.","PlantLeafShapeLobed"),
        (-42,"Creek Overlook","Returned after a rainstorm.","PlantLeafShapeLobed"),
        (-9,"Ridge Trail","Leaves starting to change color.","PlantAnatomyLeaf")], "大叶槭"),
    find("maple-park", "Bigleaf Maple", "Acer macrophyllum", [
        (-27,"Hilltop Park","A separate tree beside the bench.","PlantLeafShapeLobed")]),
    find("ginkgo", "Ginkgo", "Ginkgo biloba", [(-38,"Cedar Avenue","Street-tree sighting.","PlantAnatomyLeaf")], "银杏"),
    find("dandelion", "Common Dandelion", "Taraxacum officinale", [(-14,"Hilltop Park","Beside the path.","PlantAnatomyFlower")]),
    find("wild-fern", "Sword Fern", "Polystichum munitum", [(-30,"Ridge Trail","In a shady patch below the trail.","PlantGrowthStages")]),
    find("unknown", "Unknown spotted leaf", "", [(-6,"","Location was not recorded.","PlantLeafPatternSpotted")]),
    find("violet", "Wild Violet", "Viola odorata", [(-16,"Oak Street","Growing beside a stone wall.","PlantAnatomyFlower")], "紫罗兰"),
    dict(id=fixture_id("no-photo-find"), name="Unidentified seedling", species="", discoveredDate=stamped(-2,13),
         createdAt=stamped(-2,13), photos=[]),
]

for name, records in (("plants.json", plants), ("wild-finds.json", finds)):
    (output / name).write_text(json.dumps(records, ensure_ascii=False, indent=2) + "\n")
assert len(plants) == 18 and len(finds) == 8
assert len({p["id"] for p in plants + finds}) == 26
print(f"Prepared {len(plants)} plants, {len(finds)} finds, {len(list((output / 'Photos').iterdir()))} photos for {today} ({season}).", flush=True)
