import unittest,tempfile
from pathlib import Path
from store import Store
class BusinessTests(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory(); self.addCleanup(self.tmp.cleanup); self.path=Path(self.tmp.name)/'test.db'; self.s=Store(self.path)
    def test_arabic(self):
        self.s.add('دفتر',1500,10); self.assertEqual(self.s.inventory()[0][1],'دفتر')
    def test_sale(self):
        i=self.s.add('x',1500,10); self.assertEqual(self.s.sell(i,2)['total_iqd'],3000); self.assertEqual(self.s.inventory()[0][3],8)
    def test_oversell(self):
        i=self.s.add('x',1,2)
        with self.assertRaises(ValueError): self.s.sell(i,3)
        self.assertEqual(self.s.inventory()[0][3],2); self.assertEqual(self.s.report()['sales'],0)
    def test_invalid(self):
        for price in (-1,True,1.5):
            with self.assertRaises(ValueError): self.s.add('x',price,1)
    def test_persistence(self):
        i=self.s.add('x',500,3); self.s.sell(i,2); self.assertEqual(Store(self.path).report(),{'sales':1,'gross_iqd':1000})
    def test_unknown(self):
        with self.assertRaises(ValueError): self.s.sell(999,1)
