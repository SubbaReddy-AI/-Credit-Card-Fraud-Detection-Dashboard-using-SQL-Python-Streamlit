import streamlit as st
import psycopg2
import pandas as pd
import matplotlib.pyplot as plt

# -------------------------
# 🔹 TITLE
# -------------------------
st.title("💳 Fraud Detection Dashboard")

# -------------------------
# 🔹 CONNECT DB
# -------------------------
conn = psycopg2.connect(
    host="localhost",
    database="student_db",
    user="postgres",
    password="post123"
)

df = pd.read_sql("SELECT * FROM transactions;", conn)

# -------------------------
# 🔹 SIDEBAR FILTERS
# -------------------------
st.sidebar.header("🔍 Filter Data")

min_amount = st.sidebar.slider(
    "Minimum Amount",
    0,
    int(df['amount'].max()),
    0
)

filtered_df = df[df['amount'] >= min_amount]

fraud_option = st.sidebar.selectbox(
    "Transaction Type",
    ["All", "Fraud Only", "Non-Fraud Only"]
)

if fraud_option == "Fraud Only":
    filtered_df = filtered_df[filtered_df['class'] == 1]
elif fraud_option == "Non-Fraud Only":
    filtered_df = filtered_df[filtered_df['class'] == 0]

# -------------------------
# 🔹 METRICS
# -------------------------
col1, col2, col3 = st.columns(3)

col1.metric("Total Transactions", len(filtered_df))
col2.metric("Fraud Cases", filtered_df['class'].sum())
col3.metric(
    "Fraud %",
    f"{(filtered_df['class'].sum()/len(filtered_df))*100:.2f}%"
)

# -------------------------
# 🔹 DATA PREVIEW
# -------------------------
st.subheader("📊 Data Preview")
st.write(filtered_df.head())

# -------------------------
# 🔹 BAR CHART
# -------------------------
st.subheader("📊 Fraud vs Non-Fraud")

counts = filtered_df['class'].value_counts()
st.bar_chart(counts)

# -------------------------
# 🔹 HISTOGRAM
# -------------------------
st.subheader("📈 Amount Distribution")

fig, ax = plt.subplots()
filtered_df['amount'].hist(bins=50, ax=ax)
st.pyplot(fig)

# -------------------------
# 🔹 TOP 10
# -------------------------
st.subheader("💰 Top 10 Transactions")

top10 = filtered_df.sort_values(by='amount', ascending=False).head(10)
st.write(top10)