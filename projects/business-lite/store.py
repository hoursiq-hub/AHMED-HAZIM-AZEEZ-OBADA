"""Local single-user inventory and sales prototype; integer IQD only."""
import sqlite3
from contextlib import closing

class Store:
    def __init__(self, path):
        self.path = path
        with closing(self.connect()) as db, db:
            db.executescript('''CREATE TABLE IF NOT EXISTS products(id INTEGER PRIMARY KEY, name TEXT NOT NULL, price INTEGER NOT NULL CHECK(price>=0), stock INTEGER NOT NULL CHECK(stock>=0));
            CREATE TABLE IF NOT EXISTS sales(id INTEGER PRIMARY KEY, product_id INTEGER NOT NULL REFERENCES products(id), quantity INTEGER NOT NULL CHECK(quantity>0), unit_price INTEGER NOT NULL CHECK(unit_price>=0));''')
    def connect(self):
        db=sqlite3.connect(self.path)
        db.execute('PRAGMA foreign_keys=ON')
        return db
    @staticmethod
    def integer(value, minimum=0):
        if type(value) is not int or not minimum <= value <= 10**9:
            raise ValueError('Invalid integer')
    def add(self,name,price,stock):
        if not isinstance(name,str) or not 1<=len(name.strip())<=200: raise ValueError('Invalid name')
        self.integer(price); self.integer(stock)
        with closing(self.connect()) as db, db:
            return db.execute('INSERT INTO products(name,price,stock) VALUES(?,?,?)',(name.strip(),price,stock)).lastrowid
    def sell(self,product,quantity):
        self.integer(product,1); self.integer(quantity,1)
        with closing(self.connect()) as db, db:
            db.execute('BEGIN IMMEDIATE')
            row=db.execute('SELECT price,stock FROM products WHERE id=?',(product,)).fetchone()
            if row is None or row[1]<quantity: raise ValueError('Insufficient stock or unknown product')
            db.execute('UPDATE products SET stock=stock-? WHERE id=?',(quantity,product))
            sid=db.execute('INSERT INTO sales(product_id,quantity,unit_price) VALUES(?,?,?)',(product,quantity,row[0])).lastrowid
            return {'id':sid,'total_iqd':quantity*row[0]}
    def restock(self, product, quantity):
        self.integer(product,1); self.integer(quantity,1)
        with closing(self.connect()) as db, db:
            db.execute('BEGIN IMMEDIATE')
            row=db.execute('SELECT stock FROM products WHERE id=?',(product,)).fetchone()
            if row is None: raise ValueError('Unknown product')
            total=row[0]+quantity
            self.integer(total)
            db.execute('UPDATE products SET stock=? WHERE id=?',(total,product))
            return {'product_id':product,'stock':total}
    def low_stock(self, threshold=5):
        self.integer(threshold)
        with closing(self.connect()) as db, db:
            return db.execute('SELECT id,name,price,stock FROM products WHERE stock<=? ORDER BY stock,id',(threshold,)).fetchall()
    def inventory(self):
        with closing(self.connect()) as db:
            return db.execute('SELECT id,name,price,stock FROM products ORDER BY id').fetchall()
    def report(self):
        with closing(self.connect()) as db:
            rows=db.execute('SELECT quantity,unit_price FROM sales').fetchall()
            return {'sales':len(rows),'gross_iqd':sum(q*p for q,p in rows)}
