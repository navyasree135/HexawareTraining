from pathlib import Path
import random
import sys
import pandas as pd

SCRIPT_DIR = Path(__file__).resolve().parent
CSV_PATH = SCRIPT_DIR / "Screenings.csv"

# =============================================================================
# Starter Code: Generate January screenings and film catalogue
# =============================================================================
rng = random.Random(42)
genres = ["Comedy", "Drama", "Action", "Thriller", "Family"]
cities = ["Hyderabad", "Pune", "Mumbai", "Delhi", "Chennai",
          "Kochi", "Jaipur", "Kolkata", "Bengaluru", "Surat"]
slots = ["MORNING", "AFTERNOON", "EVENING", "NIGHT"]
capacity = pd.Series({"A": 150, "B": 120, "C": 90, "D": 60})

films = pd.DataFrame({
    "FilmID": [f"F{i:04d}" for i in range(1, 2001)],
    "Title": [f"Film {i:04d}" for i in range(1, 2001)],
    "Genre": rng.choices(genres, k=2000),
    "Minutes": [rng.randint(80, 165) for _ in range(2000)]
})

rows = []
for i in range(10000):
    screen = "ABCD"[(i // 4) % 4]
    rows.append([
        i + 1, f"2026-01-{1 + i // 400:02d}",
        f"F{rng.randint(1, 1800):04d}", cities[(i // 40) % 10],
        screen, slots[i % 4], rng.randint(0, int(capacity[screen])),
        rng.choice([120, 150, 180, 200, 250]),
        rng.choice(["GOOD", "FAIR", "EXCELLENT", None])
    ])

columns = ["ShowID", "Date", "FilmID", "City", "Screen",
           "Slot", "Tickets", "Price", "Rating"]
jan = pd.DataFrame(rows, columns=columns)
print(films.shape, jan.shape)

# =============================================================================
# Section 1: Generate the January data
# =============================================================================
print("\n" + "=" * 70)
print("SECTION 1: JANUARY DATA")
print("=" * 70)

# 1. Shapes, capacity of screen C using loc, last five screenings using iloc
print("\n1.1 Shapes:")
print(f"films.shape = {films.shape}, jan.shape = {jan.shape}")
print(f"Capacity of screen C (loc): {capacity.loc['C']}")
print("\nLast five January screenings (iloc):")
print(jan.iloc[-5:])

# 2. All comedies under 100 minutes, sorted by Minutes, shortest ten
print("\n1.2 Shortest ten comedies under 100 minutes:")
short_comedies = films[(films["Genre"] == "Comedy") & (films["Minutes"] < 100)]
short_comedies = short_comedies.sort_values("Minutes")
print(f"Total comedies under 100 minutes: {len(short_comedies)}")
print(short_comedies.head(10))

# 3. Add Length column using apply()
films["Length"] = films["Minutes"].apply(lambda m: "Long" if m >= 120 else "Standard")
print("\n1.3 Length column counts:")
print(films["Length"].value_counts())

# =============================================================================
# Section 2: Inspect the CSV
# =============================================================================
print("\n" + "=" * 70)
print("SECTION 2: INSPECT THE CSV")
print("=" * 70)

if not CSV_PATH.exists():
    print(f"\n[ERROR] Missing input file: {CSV_PATH}")
    print("Place Screenings.csv in the 31-Dec-2026 folder and re-run this script.")
    sys.exit(1)

types = {name: "string" for name in columns}
types["ShowID"] = "int32"
raw = pd.read_csv(CSV_PATH, dtype=types, na_values=["?", "-"])
print(f"\nraw.shape = {raw.shape}")

# 1. First/last five rows, info(), dtypes
print("\n2.1 First five rows:")
print(raw.head())
print("\nLast five rows:")
print(raw.tail())
print("\ninfo():")
raw.info()
print("\ndtypes:")
print(raw.dtypes)

# 2. Missing values by column & check how Pandas reads blank, NULL, N/A, NaN
print("\n2.2 Missing values by column:")
missing_counts = raw.isna().sum()
print(missing_counts)
most_missing_col = missing_counts.idxmax()
print(f"Column with the most missing values: {most_missing_col} ({missing_counts.max()})")

raw_literal = pd.read_csv(CSV_PATH, dtype=str, keep_default_na=False)
print("\nHow Pandas reads blank cells, NULL, N/A, NaN, ?, and -:")
for token in ["", "NULL", "N/A", "NaN", "?", "-"]:
    matched_mask = raw_literal.eq(token)
    count = int(matched_mask.to_numpy().sum())
    if count > 0:
        row_idx, col_idx = next(zip(*matched_mask.to_numpy().nonzero()))
        col_name = raw_literal.columns[col_idx]
        parsed_val = raw.iloc[row_idx, col_idx]
        is_na = pd.isna(parsed_val)
        print(f"  Raw token {token!r:>6}: {count:>6} occurrences "
              f"(e.g. col={col_name!r}, parsed={parsed_val!r}, isna={is_na})")
    else:
        print(f"  Raw token {token!r:>6}:      0 occurrences")

# 3. unique() on Screen, Slot, Rating
print("\n2.3 Unique values inspection:")
for col in ["Screen", "Slot", "Rating"]:
    vals = raw[col].unique()
    print(f"  {col} ({len(vals)} unique): {vals}")

# Identify formatting issues programmatically
issues = []
for col, expected in [
    ("Screen", {"A", "B", "C", "D"}),
    ("Slot", set(slots)),
    ("Rating", {"GOOD", "FAIR", "EXCELLENT"}),
]:
    for v in raw[col].dropna().unique():
        s = str(v)
        if s != s.strip():
            issues.append(f"{col}: leading/trailing whitespace in {s!r}")
        elif s != s.upper():
            issues.append(f"{col}: non-uppercase casing in {s!r}")
        elif s == "":
            issues.append(f"{col}: empty string value")
        elif s not in expected:
            issues.append(f"{col}: unexpected/abbreviated value {s!r}")
print("\nDetected formatting issues:")
for issue in issues[:20]:
    print(f"  - {issue}")
if len(issues) > 20:
    print(f"  ... and {len(issues) - 20} more")

# 4. Exact duplicate rows
print("\n2.4 Exact duplicate rows:")
dup_all = raw[raw.duplicated(keep=False)].sort_values(by="ShowID")
extra_copies = int(raw.duplicated().sum())
print(f"Rows involved in exact duplicates (keep=False): {len(dup_all)}")
print(f"Extra duplicate copies to remove: {extra_copies}")
print(dup_all.head(10))

dedup = raw.drop_duplicates().copy()
print(f"Rows after drop_duplicates(): {len(dedup)}")

# 5. Combine jan and deduplicated CSV into shows; check ShowID uniqueness
shows = pd.concat([jan, dedup], ignore_index=True)
print("\n2.5 Combined DataFrame 'shows':")
print(f"CSV rows: {len(raw):,} | Extra copies: {extra_copies:,} | Combined shows: {len(shows):,}")
print(f"Is ShowID unique? {shows['ShowID'].is_unique}")
assert len(raw) == 100_000, f"Expected 100,000 CSV rows, got {len(raw)}"
assert extra_copies == 2_000, f"Expected 2,000 extra copies, got {extra_copies}"
assert len(shows) == 108_000, f"Expected 108,000 combined rows, got {len(shows)}"
assert shows["ShowID"].is_unique, "Expected ShowID to be unique!"

# =============================================================================
# Section 3: Standardize values and validate counts
# =============================================================================
print("\n" + "=" * 70)
print("SECTION 3: STANDARDIZE VALUES AND VALIDATE COUNTS")
print("=" * 70)

# 1. Strip spaces; title case City; uppercase FilmID, Screen, Slot, Rating
shows["City"] = shows["City"].astype("string").str.strip().str.title()
for col in ["FilmID", "Screen", "Slot", "Rating"]:
    shows[col] = shows[col].astype("string").str.strip().str.upper()

# 2. Replace AM, PM, EVE in Slot
shows["Slot"] = shows["Slot"].replace({
    "AM": "MORNING",
    "PM": "AFTERNOON",
    "EVE": "EVENING",
})
print("\n3.2 Standardized Slot unique values:", shows["Slot"].unique())

# 3. Replace empty ratings with pd.NA after trimming; fill missing with UNKNOWN
shows["Rating"] = shows["Rating"].replace("", pd.NA).fillna("UNKNOWN")
print("3.3 Standardized Rating counts:")
print(shows["Rating"].value_counts())

# 4. Convert Tickets, Price, Date and compare missing counts before vs after
print("\n3.4 Missing counts before and after conversion:")
tickets_na_before = int(shows["Tickets"].isna().sum())
price_na_before = int(shows["Price"].isna().sum())
date_na_before = int(shows["Date"].isna().sum())

shows["Tickets"] = pd.to_numeric(shows["Tickets"], errors="coerce")
shows["Price"] = pd.to_numeric(shows["Price"], errors="coerce")
shows["Date"] = pd.to_datetime(shows["Date"], errors="coerce")

tickets_na_after = int(shows["Tickets"].isna().sum())
price_na_after = int(shows["Price"].isna().sum())
date_na_after = int(shows["Date"].isna().sum())

print(f"  Tickets: before={tickets_na_before}, after={tickets_na_after} "
      f"(newly coerced={tickets_na_after - tickets_na_before})")
print(f"  Price:   before={price_na_before}, after={price_na_after} "
      f"(newly coerced={price_na_after - price_na_before})")
print(f"  Date:    before={date_na_before}, after={date_na_after} "
      f"(newly coerced={date_na_after - date_na_before})")

# Validation rules in order
print("\nValidation pipeline row counts:")
# Step 1: Drop rows missing FilmID, Date, Tickets, or Price
shows = shows.dropna(subset=["FilmID", "Date", "Tickets", "Price"])
print(f"  Step 1 (drop missing FilmID/Date/Tickets/Price): {len(shows):,}")
assert len(shows) == 105_700, f"Expected 105,700 rows after Step 1, got {len(shows)}"

# Step 2: Convert Tickets and Price to integers
shows["Tickets"] = shows["Tickets"].astype(int)
shows["Price"] = shows["Price"].astype(int)
print(f"  Step 2 (astype int for Tickets and Price):       {len(shows):,} "
      f"(dtypes: Tickets={shows['Tickets'].dtype}, Price={shows['Price'].dtype})")

# Step 3: Map Screen to capacity Series to create Capacity column
shows["Capacity"] = shows["Screen"].map(capacity)
print(f"  Step 3 (add Capacity from Screen):               {len(shows):,} "
      f"(missing Capacity={shows['Capacity'].isna().sum()})")

# Step 4: Keep Tickets in [0, Capacity] and Price > 0
shows = shows[
    (shows["Tickets"] >= 0)
    & (shows["Tickets"] <= shows["Capacity"])
    & (shows["Price"] > 0)
]
print(f"  Step 4 (valid Tickets and positive Price):       {len(shows):,}")

# Step 5: Reset index and store in clean
clean = shows.reset_index(drop=True)
clean["Capacity"] = clean["Capacity"].astype(int)
print(f"  Step 5 (reset index -> clean):                   {len(clean):,}")
assert len(clean) == 104_800, f"Expected 104,800 rows in clean, got {len(clean)}"

# =============================================================================
# Section 4: Match the film records
# =============================================================================
print("\n" + "=" * 70)
print("SECTION 4: MATCH THE FILM RECORDS")
print("=" * 70)

# 1. Left join clean to films
left_join = clean.merge(films, on="FilmID", how="left", indicator=True)
unknown_film_counts = (
    left_join.loc[left_join["_merge"] == "left_only", "FilmID"]
    .value_counts()
    .sort_index()
)
print(f"\n4.1 Film codes only in screenings ({len(unknown_film_counts)} codes, "
      f"{unknown_film_counts.sum()} screenings):")
print(unknown_film_counts)

# 2. Right join clean to films
right_join = clean.merge(films, on="FilmID", how="right", indicator=True)
unscreened_titles = (
    right_join.loc[right_join["_merge"] == "right_only", "Title"]
    .sort_values()
    .tolist()
)
print(f"\n4.2 Catalogue film titles with no screenings ({len(unscreened_titles)} films):")
print(unscreened_titles)

# 3. Outer join indicator counts
outer_join = clean.merge(films, on="FilmID", how="outer", indicator=True)
merge_counts = outer_join["_merge"].value_counts()
print("\n4.3 Outer join _merge counts:")
print(merge_counts)
assert merge_counts["both"] == 104_400, f"Expected 104,400 both, got {merge_counts['both']}"
assert merge_counts["left_only"] == 400, f"Expected 400 left_only, got {merge_counts['left_only']}"
assert merge_counts["right_only"] == 50, f"Expected 50 right_only, got {merge_counts['right_only']}"

# 4. Inner join -> report
report = clean.merge(films, on="FilmID", how="inner")
print(f"\n4.4 Inner join 'report' shape: {report.shape}")

# =============================================================================
# Section 5: Calculate and compare performance
# =============================================================================
print("\n" + "=" * 70)
print("SECTION 5: CALCULATE AND COMPARE PERFORMANCE")
print("=" * 70)

# 1. Revenue and OccupancyPct
report["Revenue"] = report["Tickets"] * report["Price"]
report["OccupancyPct"] = (report["Tickets"] / report["Capacity"]) * 100

total_tickets = int(report["Tickets"].sum())
total_revenue = int(report["Revenue"].sum())
print(f"\n5.1 Totals: {total_tickets:,} tickets sold | ₹{total_revenue:,} revenue")
assert total_tickets == 5_683_782, f"Expected 5,683,782 tickets, got {total_tickets:,}"
assert total_revenue == 1_131_907_860, f"Expected 1,131,907,860 revenue, got {total_revenue:,}"

# 2. Evening screenings in Hyderabad with >= 90% occupancy, top 10 by Revenue
print("\n5.2 Top 10 highest earning Hyderabad evening screenings (>= 90% occupancy):")
hyd_eve = report[
    (report["City"] == "Hyderabad")
    & (report["Slot"] == "EVENING")
    & (report["OccupancyPct"] >= 90)
].sort_values("Revenue", ascending=False)
print(hyd_eve[["Date", "Title", "Tickets", "Price", "OccupancyPct", "Revenue"]].head(10))

# 3. Group by film: Shows, TotalTickets, TotalRevenue; top 5 by revenue
print("\n5.3 Top 5 films by revenue:")
film_perf = (
    report.groupby(["FilmID", "Title"], as_index=False)
    .agg(
        Shows=("ShowID", "count"),
        TotalTickets=("Tickets", "sum"),
        TotalRevenue=("Revenue", "sum"),
    )
    .sort_values("TotalRevenue", ascending=False)
)
print(film_perf.head(5))

# 4. Group by City and Genre: TotalRevenue and AvgOccupancyPct (rounded to 2 decimals)
print("\n5.4 Performance by City and Genre:")
city_genre = (
    report.groupby(["City", "Genre"], as_index=False)
    .agg(
        TotalRevenue=("Revenue", "sum"),
        AvgOccupancyPct=("OccupancyPct", "mean"),
    )
)
city_genre["AvgOccupancyPct"] = city_genre["AvgOccupancyPct"].round(2)
print(city_genre)

# 5. City total revenue alongside every screening using transform("sum")
report["CityTotalRevenue"] = report.groupby("City")["Revenue"].transform("sum")
print(f"\n5.5 Rows after transform('sum'): {len(report):,} (unchanged)")
print(report[["ShowID", "City", "Revenue", "CityTotalRevenue"]].head())

# 6. Group by Slot: rank by total tickets sold; compare with revenue
print("\n5.6 Time slot performance:")
slot_perf = (
    report.groupby("Slot", as_index=False)
    .agg(
        TotalTickets=("Tickets", "sum"),
        TotalRevenue=("Revenue", "sum"),
    )
)
slot_perf["TicketRank"] = slot_perf["TotalTickets"].rank(ascending=False).astype(int)
slot_perf = slot_perf.sort_values("TicketRank")
print(slot_perf)

busiest_slot = slot_perf.iloc[0]["Slot"]
highest_rev_slot = slot_perf.loc[slot_perf["TotalRevenue"].idxmax(), "Slot"]
same_slot = busiest_slot == highest_rev_slot
print(f"Busiest slot by tickets: {busiest_slot} | Highest revenue slot: {highest_rev_slot}")
print(f"Does the busiest slot also earn the most revenue? {'Yes' if same_slot else 'No'}")

# =============================================================================
# Section 6: Reshape and export
# =============================================================================
print("\n" + "=" * 70)
print("SECTION 6: RESHAPE AND EXPORT")
print("=" * 70)

# 1. Pivot table: City x Slot, sum of Revenue, fill_value=0
pivot = report.pivot_table(
    index="City",
    columns="Slot",
    values="Revenue",
    aggfunc="sum",
    fill_value=0,
)
print(f"\n6.1 Pivot table shape: {pivot.shape}")
print(pivot)
assert pivot.shape == (10, 4), f"Expected (10, 4) pivot shape, got {pivot.shape}"

# 2. Reset index and melt into 40 rows: City, Slot, Revenue
city_slot_revenue = pivot.reset_index().melt(
    id_vars="City",
    var_name="Slot",
    value_name="Revenue",
)
print(f"\n6.2 Melted DataFrame shape: {city_slot_revenue.shape}")
print(city_slot_revenue.head(10))
assert len(city_slot_revenue) == 40, f"Expected 40 rows after melt, got {len(city_slot_revenue)}"

# 3. Compare revenue totals across report, pivot table, and melted data
report_total = int(report["Revenue"].sum())
pivot_total = int(pivot.to_numpy().sum())
melted_total = int(city_slot_revenue["Revenue"].sum())
print("\n6.3 Revenue total verification:")
print(f"  report total: {report_total:,}")
print(f"  pivot total:  {pivot_total:,}")
print(f"  melted total: {melted_total:,}")
all_agree = report_total == pivot_total == melted_total
print(f"  All three agree? {all_agree}")
assert all_agree, "Revenue totals do not agree across report, pivot, and melted DataFrames!"

# 4. Export CSV files without index
matched_path = SCRIPT_DIR / "MatchedShows.csv"
city_slot_path = SCRIPT_DIR / "CitySlotRevenue.csv"
report.to_csv(matched_path, index=False)
city_slot_revenue.to_csv(city_slot_path, index=False)
print(f"\n6.4 Exported:")
print(f"  - {matched_path.name} ({len(report):,} rows)")
print(f"  - {city_slot_path.name} ({len(city_slot_revenue):,} rows)")
