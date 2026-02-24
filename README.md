Clubs Management Database (SQL Server)
📌 Project Description

This project is a full SQL Server database system designed to manage a clubs center.

The system manages:

Clubs and categories

Instructors (leaders)

Enrollees (students)

Registrations

Payments calculation

Schedule management

🛠 Technologies

Microsoft SQL Server

T-SQL

Stored Procedures

Triggers

User Defined Functions

Views

Pivot Queries

Foreign Keys & Constraints

📂 Project Structure

Tables creation scripts

Sample data (seed data)

Business logic implementation

Views for reporting

Triggers for validation

Procedures for automation

⚙ Business Logic Includes

✔ Prevent schedule conflicts when changing club day
✔ Limit maximum students per club (15)
✔ Automatic student counter update
✔ Payment calculation per family
✔ Finding cheapest clubs by category
✔ Room lookup by instructor and time

🧠 Key SQL Concepts Used

JOIN

GROUP BY

HAVING

EXCEPT

CURSOR

ROW_NUMBER

PIVOT

DATE calculations

Transactions & ROLLBACK

🚀 How to Run

Create a database named clubs

Run the tables script

Run the seed data script

Run the business logic script


מסד נתונים לניהול מועדונים (SQL Server)
📌 תיאור הפרויקט

פרויקט זה הוא מערכת מסד נתונים מלאה של SQL Server שנועדה לנהל מרכז מועדונים.

המערכת מנהלת:

מועדונים וקטגוריות

מדריכים (מנהיגים)

נרשמים (תלמידים)

הרשמות

חישוב תשלומים

ניהול לוח זמנים

🛠 טכנולוגיות

Microsoft SQL Server

T-SQL

פרוצדורות מאוחסנות

טריגרים (טריגרים)

פונקציות מוגדרות על ידי המשתמש (user functions)

תצוגות (views)

שאילתות Pivot (pivot queries)

מפתחות ואילוצים זרים (foreign keys & constraints)

📂 מבנה הפרויקט

סקריפטים ליצירת טבלאות

נתוני דוגמה (seed data)

יישום לוגיקה עסקית (business logic)

תצוגות (views) לדיווח

טריגרים לאימות (validation)

נהלים לאוטומציה

⚙ לוגיקה עסקית כוללת:

✔ מניעת התנגשויות לוח זמנים בעת שינוי יום מועדון
✔ הגבלת מספר תלמידים מקסימלי למועדון (15)
✔ עדכון אוטומטי של מונה תלמידים
✔ חישוב תשלומים למשפחה
✔ מציאת המועדונים הזולים ביותר לפי קטגוריה
✔ חיפוש חדרים לפי מדריך ושעה

🧠 מושגי SQL מרכזיים בשימוש

הצטרף (JOIN)

קבוצה (GROUP) על ידי

בעל

למעט

סמן

מספר_שורה

ציר

חישובי תאריך

עסקאות והחזרה למצב קודם

🚀 כיצד להפעיל

יצירת מסד נתונים בשם מועדונים

הפעלת סקריפט הטבלאות

הפעלת סקריפט נתוני הזרעים

הפעלת סקריפט לוגיקת העסק