# TC Business Lite

A local Python and SQLite prototype for tracking products, stock, and sales in Iraqi dinars. Developed by **Ahmed Hazeem Aziz** as part of Team Cyber.

## Run locally

Use Python 3. No third-party packages are required. From this directory:

```text
python app.py add "Notebook" 1500 10
python app.py sell 1 2
python app.py inventory
python app.py report
python -m unittest -q
```

Run `python app.py --help` to see receipt export, restocking, and low-stock commands. Prices use whole Iraqi dinars and the report shows gross sales. The default database is `business.db` in your current directory. The prototype runs locally for one user and has no payment processing, authentication, or tax calculation.

## بالعربي

نموذج محلي لإدارة المنتجات والمخزون وتسجيل المبيعات بالدينار العراقي. استخدم بيانات تجريبية أثناء العرض. يعرض التقرير إجمالي المبيعات، وتُحفظ البيانات محليًا في SQLite.
