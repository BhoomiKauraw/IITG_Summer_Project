# Decoding Customer Value: A SQL-Driven Retention Strategy

**Consulting & Analytics Club, IIT Guwahati — Summer Projects '26**

A end-to-end customer analytics project for a US-based D2C fashion brand (~3,900 customers, 4 product categories, 50 US states). The project engineers customer value/loyalty metrics from raw transactional data, analyzes them in SQL, visualizes them in Power BI, and translates the findings into a business strategy and executive summary.

## Business Question

Is this brand successfully building a loyal customer base, or is it reliant on continuous promotional activity?

## Key Finding

The brand already has loyal customers — but it's paying for loyalty it has already earned. 43% of transactions use a discount (~$99,411 of revenue, an estimated $14,912 in margin at risk), yet the most loyal customers (37 average previous purchases, highest loyalty scores) receive discounts on every purchase and would buy regardless. The subscription program functions less like a loyalty driver and more like a discount delivery mechanism.

## Repository Structure

| File | Deliverable | Description |
|---|---|---|
| `Customer_Value_Retention_Analysis(D1).ipynb` | D1 | Python notebook: data cleaning, feature engineering, and exploratory analysis |
| `customer_retention_engineered(D1).csv` | D1 | Final engineered dataset (3,900 rows) used for SQL and Power BI |
| `customer_segmentation_final(D2).sql` | D2 | SQL queries answering the core segmentation and demand questions |
| `sql_query_outputs(D2)/` | D2 | CSV outputs from each SQL query (query1a–query3c) |
| `IIT G project Dashboard(D3).pbix` | D3 | Power BI dashboard for interactive exploration |
| `Retention_Playbook _IITG Project(D4).docx` | D4 | Feature engineering rationale, promotional sunset plan, and ideal customer profile |
| `Executive_Summary(D5).docx` | D5 | One-page summary of findings and recommendations for leadership |

## Methodology

### 1. Feature Engineering (D1)
Since the raw dataset had no timestamps, churn labels, or loyalty score, the following metrics were engineered from transactional and behavioral fields:

- **Frequency Score** — derived from purchase frequency (Weekly → Annually)
- **Discount Independence Score** — measures whether a customer buys regardless of discounts
- **Satisfaction Score** — weighted: Review Rating (60%), Previous Purchases (20%), Subscription Status (20%)
- **Loyalty Score** — weighted: Previous Purchases (50%), Subscription Status (30%), Review Rating (20%)
- **Customer Value Score** — weighted: Previous Purchases (30%), Frequency Score (20%), Discount Independence (20%), Subscription Status (30%)

Customers were segmented into **Low / Medium / High Value** tiers and **Low / Medium / High Loyalty** tiers using quantile-based binning.

### 2. SQL Analysis (D2)
Ten queries grouped into three business questions:
1. What separates high-value customers from low-value ones? (profile, frequency, exact-profile deep dive)
2. Which product categories and frequencies do low-tenure vs. high-tenure customers prefer?
3. Which US states show organic demand vs. discount-driven demand?

### 3. Dashboard (D3)
A Power BI (`.pbix`) dashboard built on the engineered dataset for interactive segment, geography, and category exploration.

### 4. Strategy & Communication (D4, D5)
- The **Retention Playbook** translates the analysis into a promotional sunset plan and an ideal customer profile.
- The **Executive Summary** condenses the full analysis into a one-page, leadership-ready brief.

## Key Insights

- Average spend is nearly identical ($59–$60) across all value segments — **transaction size alone does not identify a valuable customer**.
- Subscribed customers are **74.26%** likely to be High Value vs. **17.77%** for non-subscribed — but 100% of subscribed customers also receive discounts.
- **Moderate** discount dependency customers (not zero-discount customers) are the most loyal: 68% High Value, vs. 21.68% (Low Dependency) and 26.46% (High Dependency).
- Weekly, high-tenure buyers are **89.31%** High Value; annual, low-tenure buyers are **0%** High Value across every category.
- 76% of states are discount-driven yet produce similar High Value rates to organic states — the brand pays a margin premium in 38 states to generate loyalty that 12 states produce for free.
- Female customers show 0% discount usage and the highest discount independence, but are underrepresented (1,248 vs. 2,652 male customers) and 0% subscribed.

## Recommendation

Redirect promotions surgically — away from customers who would buy regardless, toward the levers that genuinely change behavior — rather than cutting discounts wholesale. A graduated (~9-month) rollback is recommended in discount-dependent states with no organic demand base, with subscriber perks communicated *before* discounts are removed.

## Tools Used

- **Python** (pandas, numpy, matplotlib, seaborn, scikit-learn) — data cleaning & feature engineering
- **SQL** (MySQL) — segmentation and cohort analysis
- **Power BI** — dashboarding
- **Excel/CSV** — intermediate data outputs
- ##  Team

- **Saumya Pawar** - https://github.com/saumyapawar
- **Vidisha Mittal** - https://github.com/vidisha1001
- **Prasad Dahore** - https://github.com/pvdahore911
