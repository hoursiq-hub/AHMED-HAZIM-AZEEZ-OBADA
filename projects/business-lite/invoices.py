"""Read-only sale receipt export; not a tax invoice or payment confirmation."""
import json
from contextlib import closing
from pathlib import Path


def receipt(store, sale_id):
    store.integer(sale_id, 1)
    with closing(store.connect()) as db:
        row = db.execute('SELECT s.id,s.product_id,p.name,s.quantity,s.unit_price FROM sales s JOIN products p ON p.id=s.product_id WHERE s.id=?', (sale_id,)).fetchone()
    if row is None:
        raise ValueError('Unknown sale')
    sid, pid, name, quantity, price = row
    return {'sale_id':sid,'product_id':pid,'product_name':name,'quantity':quantity,'unit_price_iqd':price,'total_iqd':quantity*price,'currency':'IQD','document_type':'SALE_RECORD','payment_verified':False,'tax_invoice':False}


def export(store, sale_id, destination):
    data = json.dumps(receipt(store,sale_id),ensure_ascii=False,indent=2)+'\n'
    with Path(destination).open('x',encoding='utf-8') as f:
        f.write(data)
    return {'exported':True,'sale_id':sale_id}
