# 💧 Water Services Analysis & Improvement Project

## 📌 Overview
This SQL project analyzes water service data to:
- Combine multiple data sources into a unified analysis view.
- Calculate water access statistics at provincial and town levels.
- Identify problem areas such as contaminated water sources, broken taps, or long queue times.
- Recommend infrastructure improvements.
- Track progress of water source repair and upgrade projects.

The script is designed to be **modular**, with reusable queries, views, and temporary tables for efficient reporting.

---

## 🗂 Data Sources
The project assumes the following tables are available in the `md_water_services` database:

| Table             | Description |
|-------------------|-------------|
| `visits`          | Records of water source inspections, including visit counts and queue times. |
| `location`        | Location details such as province, town, and location type. |
| `water_source`    | Water source types, IDs, and the number of people served. |
| `well_pollution`  | Water quality test results. |
| `Project_progress`| Tracks planned and completed improvements to water infrastructure. |

---

## ⚙️ Features
### 1. Data Integration
- Joins `visits`, `location`, `water_source`, and `well_pollution` tables.
- Creates `combined_analysis_table` view for streamlined queries.

### 2. Statistical Analysis
- Calculates **% of people served by water source type** per province and town.
- Identifies **broken tap ratios**.
- Supports quick repeated queries via temporary aggregated tables.

### 3. Infrastructure Planning
- Generates improvement recommendations based on:
  - Water contamination type.
  - Long queue times.
  - Broken taps or reliance on rivers.
- Inserts flagged water sources with recommendations into `Project_progress` for engineer action.

---

## 📊 Example Metrics Generated
- **Province-level breakdown** of water source coverage.
- **Town-level breakdown** with duplicate town name handling.
- **Broken taps percentage** relative to total taps.
- Recommended **UV/RO filters**, **new taps**, or **well drilling**.

---

## 🚀 How to Use
1. **Import the SQL script**
   ```sql
   SOURCE Grand_Finale_Madji.sql;

