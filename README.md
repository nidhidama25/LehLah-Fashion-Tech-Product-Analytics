# Decoding Creator Commerce: A Product Analytics Case Study on LehLah

> **A complete product analytics case study** analyzing LehLah — India's emerging creator commerce platform — through the lens of a Product Analyst. This project covers product teardown, event tracking design, synthetic data generation, SQL analytics, dashboard visualization, and actionable business insights.

---

## 🎯 About This Project

LehLah is a three-sided creator commerce marketplace connecting **Creators** (content producers), **Consumers** (shoppers), and **Brand Partners** (Myntra, Flipkart, Nykaa) through affiliate-driven commerce. This case study simulates what a Product Analyst would do when joining such a platform — from understanding the product to delivering data-backed growth recommendations.

**Tools Used:** Python (pandas, numpy, faker) · SQL (PostgreSQL) · Power BI · PostHog (exploration)

---

## 📂 Project Structure

```
lehlah-product-analytics/
│
├── README.md                          # You're here
├── requirements.txt                   # Python dependencies
│
├── docs/
│   ├── product_teardown.md            # Phase 1: Business model & user journey mapping
│   ├── event_tracking_plan.md         # Phase 2: Complete event schema design
│   ├── data_dictionary.md             # Data model & column definitions
│   └── insights_report.md            # Phase 6: 7 key insights & recommendations
│
├── data_generation/
│   └── generate_lehlah_data.py        # Phase 3: Synthetic dataset generator
│
├── data/                              # Generated CSV files (after running script)
│   ├── users.csv
│   ├── creators.csv
│   ├── events.csv
│   ├── purchases.csv
│   └── content.csv
│
├── sql/
│   ├── 01_funnel_analysis.sql         # Phase 4: Purchase & onboarding funnels
│   ├── 02_cohort_retention.sql        # Phase 4: Weekly cohort retention analysis
│   ├── 03_creator_performance.sql     # Phase 4: Creator segmentation & GMV
│   ├── 04_product_health.sql          # Phase 4: DAU/MAU, stickiness, revenue metrics
│   └── 05_anomaly_detection.sql       # Phase 4: Identifying metric anomalies
│
├── dashboards/                        # Power BI exports & screenshots
│   └── (coming soon)
│
└── images/                            # Visuals for case study
    └── (coming soon)
```

---

## 🔍 Key Analyses

### 1. Funnel Analysis
Mapped the complete purchase funnel: `app_opened → content_viewed → product_tag_clicked → affiliate_link_clicked → purchase_completed` — segmented by device type and acquisition channel to identify where and why users drop off.

### 2. Cohort Retention
Built weekly signup cohort retention tables (D1, D7, D14, D30) to understand whether newer cohorts retain better. Compared retention for users who completed onboarding vs. those who didn't.

### 3. Creator Performance & Segmentation
Analyzed creator tiers (Nano / Micro / Macro) against GMV contribution, content efficiency, and engagement — revealing that micro creators deliver significantly higher ROI per post.

### 4. Product Health Metrics
Tracked DAU, WAU, MAU, stickiness (DAU/MAU ratio), session metrics, and revenue KPIs over a 6-month simulated period.

### 5. Anomaly Detection
Identified anomalous drop-off weeks in the synthetic data and performed root cause investigation by device, channel, and creator segment.

---

## 🧠 Key Insights (Preview)

| # | Insight | Impact |
|---|---------|--------|
| 1 | 35% of users abandon onboarding at step 2 (interest selection) | Users who complete onboarding show 2.5x better D30 retention |
| 2 | Android affiliate redirect conversion is 40% lower than iOS | Indicates a technical friction point in the redirect flow |
| 3 | Micro creators have 3.2x higher engagement rate per follower | Underinvested segment with highest per-post efficiency |
| 4 | Users following 3+ creators in first session retain 45% better at D30 | "3-creator threshold" — critical onboarding design insight |
| 5 | Instagram-acquired users have 2.3x higher LTV | Strongest acquisition channel by ROI |
| 6 | Creators who don't post within 7 days have 80% churn probability | Early warning signal for creator retention |
| 7 | Weekend GMV is 40% higher, but creator posting is 25% lower | Content supply-demand mismatch opportunity |

---

## 🚀 How to Run

### 1. Install Dependencies
```bash
pip install -r requirements.txt
```

### 2. Generate Synthetic Data
```bash
cd data_generation
python generate_lehlah_data.py
```
This creates 5 CSV files in the `data/` folder simulating 6 months of LehLah platform activity.

### 3. Load into SQL
Import the CSV files into your preferred SQL database (PostgreSQL, MySQL, or SQLite) and run the queries in the `sql/` folder.

---

## 📊 Dashboard

A 5-page Power BI dashboard covering Product Health, Funnel Analysis, Retention Cohorts, Creator Analytics, and Insights & Recommendations. *(Dashboard files coming soon)*

---

## 👤 About Me

**Nidhi** — Aspiring Product Analyst with 1+ year of SQL experience in ERP systems. Passionate about creator commerce, e-commerce, and SaaS analytics. Currently building portfolio projects that demonstrate product thinking, not just technical skills.

- 📧 [Your Email]
- 🔗 [LinkedIn Profile]

---

## 📝 License

This project is for educational and portfolio purposes. The synthetic data does not represent real LehLah platform data.
