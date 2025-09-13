# -*- coding: utf-8 -*-
"""
Created on Fri Jun 13 10:12:49 2025

@author: dines
"""


import pandas as pd
import numpy as np
df1= pd.read_csv(r"D:\360DIGIT\Project 2 Internship 360digit\Dataset\Hospital_Data\Hospital_Data\patients.csv")
df2= pd.read_csv(r"D:\360DIGIT\Project 2 Internship 360digit\Dataset\Hospital_Data\Hospital_Data\staff.csv")
df3=pd.read_csv(r"D:\360DIGIT\Project 2 Internship 360digit\Dataset\Hospital_Data\Hospital_Data\supply.csv")
import matplotlib.pyplot as plt
import seaborn as sns
from sklearn.preprocessing import MinMaxScaler

df1.head()
df2.head()
df3.head()


df1.tail()
df2.tail()
df3.tail()


df1.dtypes
df2.dtypes
df3.dtypes

# ------------------ PATIENTS ------------------
# Replace missing values in 'bed_id' with 0, and 'diagnosis' with 'Unknown'
df1['bed_id'].fillna(0, inplace=True)
df1['diagnosis'].fillna('Unknown', inplace=True)
df1['discharge_time'].fillna('Missing', inplace=True)  # or you can use a placeholder datetime

# ------------------ STAFF ------------------
# Replace missing values in 'shift' with 'Unknown' and 'department' with 'Unassigned'
df2['shift'].fillna('Unknown', inplace=True)
df2['department'].fillna('Unassigned', inplace=True)

# ------------------ SUPPLY ------------------
# Replace missing values in 'used_units' with 0
df3['used_units'].fillna(0, inplace=True)




# Remove any duplicate rows again after replacing
df1.drop_duplicates(inplace=True)
df2.drop_duplicates(inplace=True)
df3.drop_duplicates(inplace=True)

# Final data check
print("Final df1 shape:", df1.shape)
print("Final df2 shape:", df2.shape)
print("Final df3 shape:", df3.shape)




df1.describe(include="all")
df2.describe(include="all")
df3.describe(include="all")


df1.tail()
df2.tail()
df3.tail()


df1.shape
df2.shape
df3.shape





#----------------------------------------------------------
#----------------------------------------------------------
#1 TO 4 MOMEMTUM QUANTILE
# Rename them to match original code for consistency
patients = df1
staff    = df2
supply   = df3



# Specify relevant numeric columns
patients_cols = ['age', 'wait_time_min', 'bed_id']
staff_cols = []  # No numerical columns in staff.csv
supply_cols = ['used_units', 'inventory_level']

# Summarization function: 1st to 4th moments
def print_moments(df, cols, title):
    print(f"\n=== {title} ===")
    for col in cols:
        series = df[col].dropna()
        mean = series.mean()
        var = series.var()
        skewness = series.skew()
        kurt = series.kurtosis()
        print(f"{col}: Mean={mean:.2f}, Var={var:.2f}, Skew={skewness:.2f}, Kurt={kurt:.2f}")

# Run summaries
print_moments(patients, patients_cols, "PATIENTS (1st to 4th Moments)")
if staff_cols:
    print_moments(staff, staff_cols, "STAFF (1st to 4th Moments)")
else:
    print("\n=== STAFF ===\nNo numeric columns to calculate moments.")
print_moments(supply, supply_cols, "SUPPLY (1st to 4th Moments)")





# Convert to datetime
df1['admission_date'] = pd.to_datetime(df1['admission_date'], errors='coerce')
df1['admission_time'] = pd.to_datetime(df1['admission_time'], errors='coerce')
df1['discharge_time'] = pd.to_datetime(df1['discharge_time'], errors='coerce')

# Convert to categorical
df1['gender'] = df1['gender'].astype('category')
df1['severity'] = df1['severity'].astype('category')
df1['diagnosis'] = df1['diagnosis'].astype('category')

# Check result
print(df1.dtypes)

# Convert to datetime
df2['date'] = pd.to_datetime(df2['date'])

# Convert to categorical
df2['department'] = df2['department'].astype('category')
df2['shift'] = df2['shift'].astype('category')
df2['absent'] = df2['absent'].astype('int')  # if it's 0/1

# Check result
print(df2.dtypes)


# Convert to datetime
df3['date'] = pd.to_datetime(df3['date'])

# Convert to categorical
df3['supply_type'] = df3['supply_type'].astype('category')

# Check result
print(df3.dtypes)


df1.dtypes
df2.dtypes
df3.dtypes


#Normlization
from sklearn.preprocessing import MinMaxScaler

# Normalize selected patient and supply numeric columns
scaler = MinMaxScaler()

patients_scaled = patients.copy()
patients_scaled[['age', 'wait_time_min']] = scaler.fit_transform(patients_scaled[['age', 'wait_time_min']])
print("Normalized patient age and wait_time_min:\n", patients_scaled[['age', 'wait_time_min']].head())

supply_scaled = supply.copy()
supply_scaled[['used_units', 'inventory_level']] = scaler.fit_transform(supply_scaled[['used_units', 'inventory_level']])
print("Normalized supply used_units and inventory_level:\n", supply_scaled[['used_units', 'inventory_level']].head())



#Binning

# Binning age into groups
patients['age_group'] = pd.cut(patients['age'], bins=[0, 18, 35, 60, 100],
                               labels=["Child", "Youth", "Adult", "Senior"])
print("Binned Age Groups:\n", patients[['age', 'age_group']].head())


# Dummy variables for severity in patients
patients_dummies = pd.get_dummies(patients[['severity']], drop_first=True)
print("Dummy variables for severity:\n", patients_dummies.head())

# Dummy variables for shift in staff
staff_dummies = pd.get_dummies(staff[['shift']], drop_first=True)
print("Dummy variables for shift:\n", staff_dummies.head())



import numpy as np

# Log transform wait_time_min (after adding 1 to avoid log(0))
patients['log_wait_time'] = np.log1p(patients['wait_time_min'])
print("Log-transformed wait_time_min:\n", patients[['wait_time_min', 'log_wait_time']].head())

# Log transform used_units
supply['log_used_units'] = np.log1p(supply['used_units'])
print("Log-transformed used_units:\n", supply[['used_units', 'log_used_units']].head())



#-Univariate Analysis

sns.histplot(patients['wait_time_min'], kde=True)
plt.title("Patient Wait Time Distribution")
plt.show()

sns.boxplot(x=patients['age'])
plt.title("Patient Age Spread")
plt.show()


#-Bivariate Analysis

sns.boxplot(x='severity', y='wait_time_min', data=patients)
plt.title("Wait Time vs Severity")
plt.show()

sns.countplot(x='absent', hue='shift', data=staff)
plt.title("Staff Absences by Shift")
plt.show()


corr = patients[['age', 'wait_time_min', 'bed_id']].corr()
sns.heatmap(corr, annot=True, cmap='coolwarm')
plt.title("Correlation in Patient Data")
plt.show()

sns.boxplot(x=patients['wait_time_min'])
plt.title("Outliers in Wait Time")
plt.show()



# Rename for clarity
patients = df1
staff = df2
supply = df3

# --- Function to detect and visualize outliers using IQR ---
def detect_outliers_iqr(df, column, dataset_name):
    print(f"\n Detecting Outliers in '{column}' column of {dataset_name} dataset...")
    Q1 = df[column].quantile(0.25)
    Q3 = df[column].quantile(0.75)
    IQR = Q3 - Q1

    lower_bound = Q1 - 1.5 * IQR
    upper_bound = Q3 + 1.5 * IQR

    outliers = df[(df[column] < lower_bound) | (df[column] > upper_bound)]
    print(f"🔎 Number of outliers in '{column}': {len(outliers)}")
    
    # Visualization
    plt.figure(figsize=(8, 1))
    sns.boxplot(data=df, x=column)
    plt.title(f"{dataset_name}: Outlier Detection for '{column}'")
    plt.show()

# --- Apply to relevant columns ---

# PATIENTS Dataset
detect_outliers_iqr(patients, 'age', 'PATIENTS')
detect_outliers_iqr(patients, 'wait_time_min', 'PATIENTS')
detect_outliers_iqr(patients, 'bed_id', 'PATIENTS')

# STAFF Dataset (only valid if numeric columns like 'absent' treated as 0/1)
detect_outliers_iqr(staff, 'absent', 'STAFF')

# SUPPLY Dataset
detect_outliers_iqr(supply, 'used_units', 'SUPPLY')
detect_outliers_iqr(supply, 'inventory_level', 'SUPPLY')





















#Univariante analysis
numeric_cols = df1.select_dtypes(include=['number']).columns
print(numeric_cols)

# Histogram
df1[numeric_cols].hist(bins=30, figsize=(15, 10))
plt.suptitle("Histograms of Numeric Features")
plt.show()

# Boxplot
for col in numeric_cols:
    plt.figure()
    sns.boxplot(data=df1[col])
    plt.title(f"Boxplot of {col}")
    plt.show()

numeric_cols = df2.select_dtypes(include=['number']).columns
df2['absent'] = df2['absent'].astype(int)

sns.boxplot(x='department', y='absent', data=df2)
plt.title("Absenteeism by Department")
plt.show()

# Histogram
df2[numeric_cols].hist(bins=30, figsize=(15, 10))
plt.suptitle("Histograms of Numeric Features")
plt.show()

for col in numeric_cols:
    plt.figure()
    sns.boxplot(data=df2[col])
    plt.title(f"Boxplot of {col}")
    plt.show()





numeric_cols = df3.select_dtypes(include=['number']).columns
# Histogram
df3[numeric_cols].hist(bins=30, figsize=(15, 10))
plt.suptitle("Histograms of Numeric Features")
plt.show()
for col in numeric_cols:
    plt.figure()
    sns.boxplot(data=df3[col])
    plt.title(f"Boxplot of {col}")
    plt.show()



df1.columns

numeric_cols = df1.select_dtypes(include=['number']).columns
















#-------------------------------------------------------------------------
#-------------------------------------------------------------------------
#-------------------------------------------------------------------------








import pandas as pd
from sqlalchemy import create_engine, text
from urllib.parse import quote

# Load CSV files
df1 = pd.read_csv(r"D:\360DIGIT\Project 2 Internship 360digit\Dataset\Hospital_Data\Hospital_Data\patients.csv")
df2 = pd.read_csv(r"D:\360DIGIT\Project 2 Internship 360digit\Dataset\Hospital_Data\Hospital_Data\staff.csv")
df3 = pd.read_csv(r"D:\360DIGIT\Project 2 Internship 360digit\Dataset\Hospital_Data\Hospital_Data\supply.csv")

# Connection details
user = 'root'
pw = 'lotusb001'
port='3306'
db = 'Hospital'

# Create engine (for SQLAlchemy < 2.x)
encoded_pw = quote(pw)
engine = create_engine(f"mysql+pymysql://{user}:{encoded_pw}@localhost/{db}")

# Save to separate tables
df1.to_sql('patients', con=engine, if_exists='replace', index=False)
df2.to_sql('staff', con=engine, if_exists='replace', index=False)
df3.to_sql('supply', con=engine, if_exists='replace', index=False)

# Read back from MySQL
sql1 = "SELECT * FROM patients"
sql2 = "SELECT * FROM staff"
sql3 = "SELECT * FROM supply"

# Use text() for SQLAlchemy 2.x compatibility
df1_sql = pd.read_sql_query(text(sql1), engine.connect())
df2_sql = pd.read_sql_query(text(sql2), engine.connect())
df3_sql = pd.read_sql_query(text(sql3), engine.connect())




























