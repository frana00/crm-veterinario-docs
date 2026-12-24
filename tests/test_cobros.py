import csv
import json
import sqlite3
import unittest
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def leer(nombre):
    with (ROOT / nombre).open(encoding='utf8') as archivo:
        return list(csv.DictReader(archivo))


class Cobros(unittest.TestCase):
    def setUp(self):
        self.db = sqlite3.connect(':memory:')
        self.addCleanup(self.db.close)
        self.db.row_factory = sqlite3.Row
        self.db.executescript((ROOT / 'cobros.sql').read_text())

    def test_fuentes_del_panel(self):
        html = (ROOT / 'index.html').read_text()
        for tabla, marca in [('documentos', 'const docs='), ('pagos', 'payments=')]:
            with self.subTest(tabla=tabla):
                web, _ = json.JSONDecoder().raw_decode(html.split(marca, 1)[1])
                sql = [dict(r) for r in self.db.execute(f'SELECT * FROM {tabla} ORDER BY 1')]
                self.assertEqual(web, sql)
                self.assertEqual(leer(tabla + '.csv'), [
                    {k: str(v) for k, v in r.items()} for r in sql
                ])

    def test_movimientos_validos(self):
        self.assertFalse(self.db.execute('PRAGMA foreign_key_check').fetchall())
        for r in self.db.execute('SELECT * FROM pagos JOIN documentos USING(documento)'):
            self.assertLessEqual(date.fromisoformat(r['emision']), date.fromisoformat(r['fecha_pago']))
            self.assertEqual(r['situacion'], 'emitido')
        self.assertFalse(self.db.execute("""
            SELECT documento FROM documentos JOIN pagos USING(documento)
            GROUP BY documento HAVING SUM(abono_clp)>importe_clp
        """).fetchall())

    def test_cierres_publicados(self):
        filas = self.db.execute('SELECT * FROM resumen ORDER BY fin').fetchall()
        self.assertEqual(len(filas), 6)
        self.assertEqual(leer('cierres.csv'), [
            {k: str(v) for k, v in dict(r).items()} for r in filas
        ])
        apertura = 0
        for r in filas:
            self.assertEqual(apertura + r['emitido'] - r['caja'], r['saldo'], r['fin'])
            apertura = r['saldo']

    def test_pago_posterior_no_reescribe_junio(self):
        consulta = "SELECT saldo_clp FROM cartera WHERE fin='2026-06-30' AND documento='D037'"
        self.assertEqual(self.db.execute(consulta).fetchone()[0], 80000)
        self.db.execute("DELETE FROM pagos WHERE pago='P043'")
        self.assertEqual(self.db.execute(consulta).fetchone()[0], 80000)
        self.db.execute("INSERT INTO pagos VALUES ('prueba','D037','2026-06-30',80000)")
        self.assertEqual(self.db.execute(consulta).fetchone()[0], 0)

    def test_cartera_por_documento(self):
        documentos, pagos = leer('documentos.csv'), leer('pagos.csv')
        for cierre in leer('cierres.csv'):
            fin = cierre['fin']
            esperada = {}
            for d in documentos:
                if d['situacion'] != 'emitido' or d['emision'] > fin:
                    continue
                pagado = sum(int(p['abono_clp']) for p in pagos
                             if p['documento'] == d['documento'] and p['fecha_pago'] <= fin)
                esperada[d['documento']] = int(d['importe_clp']) - pagado
            filas = self.db.execute('SELECT documento, saldo_clp FROM cartera WHERE fin=?', (fin,)).fetchall()
            self.assertEqual(len(filas), len(esperada))
            self.assertEqual(dict(filas), esperada)
