import argparse,json
from store import Store
from invoices import receipt, export

def main():
    p=argparse.ArgumentParser(description='TC Business Lite | إدارة المخزون والمبيعات')
    p.add_argument('--db',default='business.db'); sub=p.add_subparsers(dest='action',required=True)
    a=sub.add_parser('add'); a.add_argument('name'); a.add_argument('price',type=int); a.add_argument('stock',type=int)
    s=sub.add_parser('sell'); s.add_argument('product',type=int); s.add_argument('quantity',type=int)
    r=sub.add_parser('receipt'); r.add_argument('sale_id',type=int)
    e=sub.add_parser('export-receipt'); e.add_argument('sale_id',type=int); e.add_argument('destination')
    t=sub.add_parser('restock'); t.add_argument('product',type=int); t.add_argument('quantity',type=int)
    l=sub.add_parser('low-stock'); l.add_argument('--threshold',type=int,default=5)
    sub.add_parser('inventory'); sub.add_parser('report'); args=p.parse_args(); store=Store(args.db)
    try:
        result={'add':lambda:store.add(args.name,args.price,args.stock),'sell':lambda:store.sell(args.product,args.quantity),'restock':lambda:store.restock(args.product,args.quantity),'low-stock':lambda:store.low_stock(args.threshold),'inventory':store.inventory,'report':store.report,'receipt':lambda:receipt(store,args.sale_id),'export-receipt':lambda:export(store,args.sale_id,args.destination)}[args.action]()
    except (ValueError, OSError) as e: p.error(str(e))
    print(json.dumps(result,ensure_ascii=False))
if __name__=='__main__': main()
