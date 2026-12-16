import copy
import json
import unittest
from pathlib import Path

import info
import protocols
import sync

HERE = Path(__file__).parent


class SharedTests(unittest.TestCase):
    def setUp(self):
        self.meta = json.loads((HERE / 'info.json').read_text())
        self.specs = json.loads((HERE / 'protocols.json').read_text())
        self.cards = json.loads((HERE / 'cards.json').read_text())

    def test_metadata_and_history(self):
        for lang, directory in sync.DIRECTORIES.items():
            for key, card in self.meta.items():
                folder = key.split('_')[0]
                path = directory / (folder + '/' + folder + '.swift' if lang == 'swift' else key + '.' + lang)
                with self.subTest(key=key, lang=lang):
                    source = path.read_text()
                    self.assertEqual(info.update(source, key, lang, card), source)
                    edited = copy.deepcopy(card)
                    edited['searchWords'].append('fixture')
                    if edited['sample']:
                        edited['sample']['balance'] = 42
                    changed = info.update(source, key, lang, edited)
                    self.assertIn('fixture', changed)
                    self.assertEqual(info.update(changed, key, lang, edited), changed)
                    self.assertIn('scanOption', changed)

    def test_limits(self):
        for value in [['0000', 255, 2, 1], ['abcd', 0, 1, 1], ['1234', 0, 1, 0]]:
            self.specs['jpIC']['services']['balance'] = value
            with self.assertRaises(ValueError):
                protocols.validate(self.specs, self.cards)

    def test_generated_sources(self):
        for lang, directory in sync.DIRECTORIES.items():
            path = directory / ('CardProtocols.' + lang)
            self.assertEqual(path.read_text(), protocols.generate(lang, self.specs))

    def test_bounds(self):
        for spec in ['-1:1', '15:2', '0:0', '1:4:other']:
            with self.assertRaises(ValueError):
                protocols.field(spec, 16)


if __name__ == '__main__':
    unittest.main()
