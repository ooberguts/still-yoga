"""Reject malformed AI proposals without changing the installed catalog."""
import copy, importlib.util, json, unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
spec=importlib.util.spec_from_file_location('avatar_tool',ROOT/'scripts/avatar_tool.py')
tool=importlib.util.module_from_spec(spec);spec.loader.exec_module(tool)
class AvatarValidation(unittest.TestCase):
    def setUp(self):self.profile=json.loads((ROOT/'templates/avatar.example.json').read_text())['profile']
    def test_valid_catalog_and_template(self):
        self.assertEqual(tool.validate('rowan',self.profile),[])
        for id,profile in json.loads((ROOT/'content/avatars.json').read_text()).items():
            self.assertEqual(tool.validate(id,profile),[],id)
    def test_invalid_fields(self):
        for key,value in [('style','unimplemented'),('style',[]),('skin','red'),('name','<svg>'),('body_width',float('nan')),('body_width',True),('unknown',1),('personality',{'wave_speed':50}),('personality',{'surprise':1})]:
            with self.subTest(key=key,value=value):
                profile=copy.deepcopy(self.profile);profile[key]=value
                self.assertTrue(tool.validate('rowan',profile))
    def test_required_fields(self):
        for key in tool.REQUIRED:
            profile=copy.deepcopy(self.profile);del profile[key]
            self.assertTrue(tool.validate('rowan',profile),key)
    def test_bad_identifiers(self):
        for id in [None,[],1,'X','two words','../file','a'*33]:
            self.assertTrue(tool.validate(id,self.profile))
    def test_profile_must_be_object(self):
        for value in [None,[],1,'hello']:self.assertTrue(tool.validate('rowan',value))
if __name__=='__main__':unittest.main()
