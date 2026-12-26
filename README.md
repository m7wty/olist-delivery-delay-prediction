# Olist Late-Delivery Prediction

Can we tell at purchase time that an order is likely to arrive late? Flagging risky orders early would let a marketplace warn customers or follow up with sellers before the promised date is missed.

**Status:** data preparation done. EDA and modelling next.

## Key numbers

| Metric | Value |
|---|---|
| Delivered orders analyzed | 96,470 |
| Late orders | 6,534 (6.77%) |
| On-time orders | 89,936 |
| Purchase date range | [2016-09-15 to 2018-08-29]|

The target is imbalanced: a model that always predicts "on time" scores 93.2% accuracy and catches 0% of late orders. So accuracy is not used. The model is judged on **precision, recall, F1 and PR-AUC for the late class**.

## Project structure

- `sql/`: late definition, table exploration, building the clean dataset
- `data/orders_clean.csv`: one row per delivered order
- `notebooks/`: loading and describing the data, EDA, modelling

## How to run

1. Install the libraries: `pip install pandas jupyter`
2. Open `notebooks/01_load_and_describe.ipynb` and run all cells.

**To rebuild the dataset from scratch:**
1. Download the Brazilian E-Commerce Public Dataset by Olist from Kaggle.
2. Import the CSV files into SQLite (`olist.db`, not tracked in Git) as `orders`, `customers`, `order_items`, `order_payments`, `order_reviews`, `products`, `sellers`, `geolocation`, `category_translation`. Short table names are used in the SQL; the original Kaggle files are named `olist_*_dataset.csv`.
3. Run `sql/04_build_orders_clean.sql` and export the result to `data/orders_clean.csv`.

## Features and leakage

Only information known at purchase time is used as a feature. Planned features:

| Feature | Source | Why it's known at purchase |
|---|---|---|
| `customer_state` | customers | Buyer's location is fixed at purchase |
| `seller_state` | sellers | Seller is chosen at purchase |
| `category` | products | Product is chosen at purchase |
| `n_items`, `n_sellers` | order_items | Order contents are fixed at purchase |
| `total_price`, `total_freight` | order_items | Order contents are fixed at purchase |
| `promised_days` | estimated date − purchase date | Promise is made at purchase |

**Excluded (leakage):**
- `order_delivered_customer_date`: used only to build the label and for EDA
- `order_reviews`: written after delivery

## Baselines

The model must beat these, evaluated on the same time-based test set:

1. **Majority class:** always predict on time (93.2% accuracy, 0% recall).
2. **Olist's promise:** Olist's estimated date gives no late/on-time prediction on its own. It is the promise that gets missed. To compare fairly, we use `promised_days` as a risk signal: short promises should be flagged as risky. This is the "old system" proxy.
3. **Rule baseline (no ML):** flag orders whose `promised_days` is at or below a threshold chosen on the training set.
4. **Logistic regression**, then **tree-based model** (main comparison).

**Extra metric:** share of late orders captured in the top 10% riskiest orders.

## Data decisions

- **Scope:** only `order_status = 'delivered'` (96,478). Other statuses have no delivery outcome yet.
- **Excluded:** 8 delivered orders with a NULL delivery date (<0.01%), leaving 96,470 orders.
- **Late definition:** `date(order_delivered_customer_date) > date(order_estimated_delivery_date)`. The estimated date has no time part, so a full-timestamp comparison wrongly flags 1,292 same-day deliveries as late (6.77% vs 8.11%).
- **Join safety:** 775 orders have no items, none of them delivered, so joining with `order_items` loses no delivered orders.
- **Canceled orders with a delivery date:** 6 exist and are ignored, since we filter on delivered.
- **Order aggregation:** `order_items` reduced to one row per order (`n_items`, `n_sellers`, `total_price`, `total_freight`). Main seller/product = the priciest item in the order. This relies on SQLite's bare-column behavior with `MAX`, a documented limitation. Multi-seller orders are kept and flagged by `n_sellers`.
- **Missing category:** 1,358 orders (1.4%) have no product category. Kept as `unknown`. Their late rate (7.14%) is close to the rest (6.77%).
- **Output:** `data/orders_clean.csv`, 96,470 rows, one per order.

## EDA findings

- Late rate varies by customer state, from 2.8% (AM) to 21.4% (AL).
- Orders shipped from a seller outside the customer's state are later more often in most large states (e.g. RJ: 12.7% vs 4.7%).
- Lateness is better described by how often orders are late (rate) and how late the late orders are (median and p90 of days late, computed on late orders only). The average delivery time alone does not explain it.

## Decisions log

| Decision | Reason | Answer for the professor |
|---|---|---|
| Use `customer_state` and `seller_state` as features | Late rate differs by state, and cross-state shipping is later in most states | "State explains part of the risk, and seller location adds separate information." |
| Exclude states with small samples from conclusions | Rates based on under 50 orders can change with one order | "I don't draw conclusions from small samples, whatever the rate." |
| Measure lateness by rate and severity | Rate shows how often orders are late. Severity (median and p90 of days late) shows how late they are. A p90 over all orders hides delays in low-rate states, so severity is computed on late orders only | "I separate how often orders are late from how late they are. I measure severity only on late orders, because a p90 over all orders hides delays in states where most orders are on time." |
| Compare rates within each customer state | The overall comparison is distorted by São Paulo's share of orders | "I compared within each state to avoid the effect of order distribution." |

