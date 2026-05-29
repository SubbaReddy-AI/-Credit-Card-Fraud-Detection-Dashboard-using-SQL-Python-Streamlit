import psycopg2
import pandas as pd
import matplotlib.pyplot as plt

print("🚀 Fraud Analysis Started...")
try:
    conn = psycopg2.connect(
        host="localhost",
        database="student_db",
        user="postgres",
        password="post123"
    )

    df = pd.read_sql("SELECT * FROM transactions;", conn)

    # GRAPH 1
    df['class'].value_counts().plot(kind='bar')
    plt.title("Fraud vs Non-Fraud")
    plt.show()

    input("Next graph...")
    #Graph 2

    plt.figure()
    df['amount'].hist(bins=50)
    plt.title("Amount Distribution")
    plt.show()

    input("Next graph...")

    # GRAPH 3 
    plt.figure()
    df.boxplot(column='amount', by='class')
    plt.title("Amount vs Fraud")
    plt.suptitle("")
    plt.show()

    input("Next graph...")
    #Graph 4

    plt.figure()
    df.groupby('time')['amount'].sum().head(100).plot()
    plt.title("Transaction Amount Over Time")
    plt.xlabel("Time")
    plt.ylabel("Total Amount")
    plt.show()

    input("Next graph ")

    #Graph 5 
    top10 = df.sort_values(by='amount', ascending=False).head(10)

    plt.figure()
    plt.bar(range(len(top10)), top10['amount'])
    plt.title("Top 10 Highest Transactions")
    plt.xlabel("Transaction Index")
    plt.ylabel("Amount")
    plt.show()

    input("Next graph")

    #Graph 6
    fraud_df = df[df['class'] == 1]
    plt.figure()
    fraud_df['amount'].hist(bins=30)
    plt.title("Fraud Transaction Amount Distribution")
    plt.xlabel("Amount")
    plt.ylabel("Frequency")
    plt.show()
    
    input("Next graph")

    #Graph 7
    counts = df['class'].value_counts()
    plt.figure()
    plt.bar(['Non-Fraud','Fraud'], counts)
    plt.title("Fraud vs Non-Fraud Count")
    plt.show()

    

except Exception as e:
    print("❌ Error:", e)