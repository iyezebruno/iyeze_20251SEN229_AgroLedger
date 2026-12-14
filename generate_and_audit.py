import csv
import random
from collections import Counter

random.seed(42)

# Reference pools with deliberate spelling/formatting noise
cooperatives = [
    ("COOP-01", "Kigali AgriCoop", "Gasabo", "Bumbogo"),
    ("COOP-01", "kigali agricoop", "GASABO", "Bumbogo"),
    ("COOP-02", "Nyagatare Maize Growers", "Nyagatare", "Rwimiyaga"),
    ("COOP-02", "Nyagatare Maize Grwrs", "Nyagatare", "rwimiyaga"),
    ("COOP-03", "Musanze Irish Potato Union", "Musanze", "Kinigi"),
    ("COOP-04", "Huye Coffee & Beans Coop", "Huye", "Tumba"),
]

members = [
    (f"MEM-{i:04d}", f"ANON_FARMER_{i:04d}", f"+25078XXXX{i:03d}", random.choice(["M", "F", "Male", "Female"]))
    for i in range(1, 86)
]

seasons = [
    ("2026-A", "Season A 2026"),
    ("2026-B", "Season B 2026"),
    ("2027-A", "Season A 2027"),
]

# Each record represents a harvest delivery batch that includes a repeating list of inputs used
crops = [
    ("CRP-01", "Maize", "Grain", "420"),
    ("CRP-02", "Irish Potato", "Tuber", "380 RWF"),
    ("CRP-03", "Climbing Beans", "Legume", "750"),
    ("CRP-04", "Soybean", "Legume", "680"),
]

inputs_pool = [
    ("INP-01:NPK 17-17-17:25kg:AgriSupply Rwanda"),
    ("INP-02:Urea Fertilizer:15kg:AgriSupply Rwanda"),
    ("INP-03:Certified Hybrid Seed:10kg:Rwanda Seed Corp"),
    ("INP-04:DAP Fertilizer:20kg:Kigali AgroVet"),
    ("INP-05:Organic Compost:50kg:GreenHills Ltd"),
]

rows = []
base_records = 508

for idx in range(1, base_records + 1):
    delivery_id = f"DEL-{1000 + idx}"
    coop_id, coop_name, district, sector = random.choice(cooperatives)
    mem_id, mem_alias, phone_masked, gender = random.choice(members)
    season_code, season_name = random.choice(seasons)
    crop_id, crop_name, crop_cat, unit_price = random.choice(crops)

    # Deliberate missing dates (32 records)
    if idx % 16 == 0:
        harvest_date = ""
    else:
        month = random.randint(1, 11)
        day = random.randint(1, 28)
        # Deliberate mixed date formats
        if idx % 11 == 0:
            harvest_date = f"{day:02d}/{month:02d}/2026"
        else:
            harvest_date = f"2026-{month:02d}-{day:02d}"

    # Deliberate text noise in harvest_qty_kg
    qty_val = random.randint(120, 1850)
    if idx % 25 == 0:
        harvest_qty = f"{qty_val} kg"
    elif idx % 40 == 0:
        harvest_qty = ""  # missing quantity
    else:
        harvest_qty = str(qty_val)

    # Repeating group (multi-valued pipe-separated list of inputs used for this batch)
    num_inputs = random.randint(1, 3)
    chosen_inputs = random.sample(inputs_pool, num_inputs)
    inputs_used_list = "|".join(chosen_inputs)

    grade = random.choice(["Grade A", "Grade B", "grade a", "GRADE B", ""])

    rows.append([
        delivery_id, harvest_date, season_code, season_name,
        coop_id, coop_name, district, sector,
        mem_id, mem_alias, phone_masked, gender,
        crop_id, crop_name, crop_cat, harvest_qty, unit_price, grade,
        inputs_used_list
    ])

# Add 12 exact duplicate rows to reach 520 total records
duplicates = random.sample(rows, 12)
rows.extend(duplicates)
random.shuffle(rows)

headers = [
    "delivery_id", "harvest_date", "season_code", "season_name",
    "coop_id", "coop_name", "district", "sector",
    "member_id", "member_alias", "member_phone_masked", "member_gender",
    "crop_id", "crop_name", "crop_category", "harvest_qty_kg", "unit_price_rwf", "quality_grade",
    "inputs_used_list"
]

output_path = "data/raw/harvest_data.csv"
with open(output_path, "w", newline="", encoding="utf-8") as f:
    writer = csv.writer(f)
    writer.writerow(headers)
    writer.writerows(rows)

# --- QUALITY AUDIT (COUNTS ONLY) ---
print(f"Total rows written: {len(rows)}")
seen = set()
dup_count = 0
missing_counts = Counter()
coop_spellings = set()
district_spellings = set()
gender_spellings = set()
text_qty_count = 0
text_price_count = 0
slash_date_count = 0

for r in rows:
    tup = tuple(r)
    if tup in seen:
        dup_count += 1
    seen.add(tup)

    for h, val in zip(headers, r):
        if val.strip() == "":
            missing_counts[h] += 1

    coop_spellings.add(r[5])
    district_spellings.add(r[6])
    gender_spellings.add(r[11])
    if "kg" in r[15]:
        text_qty_count += 1
    if "RWF" in r[16]:
        text_price_count += 1
    if "/" in r[1]:
        slash_date_count += 1

print("Duplicate rows:", dup_count)
print("Missing values by column:", dict(missing_counts))
print("Distinct coop_name spellings (for 4 coops):", len(coop_spellings), coop_spellings)
print("Distinct district spellings (for 4 districts):", len(district_spellings), district_spellings)
print("Distinct gender labels:", len(gender_spellings), gender_spellings)
print("harvest_qty_kg with 'kg' text suffix:", text_qty_count)
print("unit_price_rwf with 'RWF' text suffix:", text_price_count)
print("harvest_date in DD/MM/YYYY format:", slash_date_count)