import copy
import json
import unittest
from pathlib import Path

import sync


class ScanOptionsTest(unittest.TestCase):
    def setUp(self):
        self.cards = json.loads(Path(__file__).with_name('cards.json').read_text(encoding='utf-8'))

    def test_round_trip(self):
        for lang, directory in sync.DIRECTORIES.items():
            for key, card in self.cards.items():
                with self.subTest(lang=lang, key=key):
                    folder = key.split('_')[0]
                    path = directory / (f'{folder}/{folder}.swift' if lang == 'swift' else f'{key}.{lang}')
                    original = path.read_text(encoding='utf-8')
                    modified = dict(card, historyCount=card['historyCount'] + 1)
                    output = sync.update(original, key, modified, lang)
                    self.assertNotEqual(original, output)
                    self.assertEqual(output, sync.update(output, key, modified, lang))
                    self.assertEqual(original, sync.update(output, key, card, lang))

    def test_shared_swift_file(self):
        path = sync.DIRECTORIES['swift'] / 'jpIC/jpIC.swift'
        source = path.read_text(encoding='utf-8')
        limit = self.cards['jpIC_SAPICA']['historyCount'] + 1
        card = dict(self.cards['jpIC_SAPICA'], historyCount=limit)
        output = sync.update(source, 'jpIC_SAPICA', card, 'swift')
        self.assertIn(f'historyCount: {limit},', output.split('let jpIC_SAPICA')[1].split('let jpIC_IruCa')[0])
        self.assertEqual(output.split('let jpIC_SAPICA')[0], source.split('let jpIC_SAPICA')[0])

    def test_bad_settings(self):
        for field, value in [('historyCount', -1), ('historyCount', True),
                             ('felicaSystemCodes', ['003']), ('felicaSystemCodes', ['0003', '0003']),
                             ('currencyType', 'unknown'), ('pollingOption', 'iso14443')]:
            cards = copy.deepcopy(self.cards)
            cards['jpIC'][field] = value
            with self.subTest(field=field), self.assertRaises(ValueError):
                sync.validate(cards)

    def test_duplicate_id(self):
        with self.assertRaises(ValueError):
            json.loads('{"jpIC": {}, "jpIC": {}}', object_pairs_hook=sync.unique)


if __name__ == '__main__':
    unittest.main()
