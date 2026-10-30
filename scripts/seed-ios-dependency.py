#!/usr/bin/env python3
"""Seed a local Xcode package cache from the exact upstream dependency revision."""
import argparse
import json
from pathlib import Path
import subprocess
import tempfile
from prepare import ROOT, run

p=argparse.ArgumentParser(description=__doc__)
p.add_argument('prepared',type=Path)
p.add_argument('--source',type=Path,help='Existing official dependency clone; SHA and tag are verified')
a=p.parse_args()
resolved=json.loads((a.prepared/'Package.resolved').read_text())
pin=next(x for x in resolved['pins'] if x['identity']=='swift-secp256k1')
cache=ROOT/'build/swift-package-cache'
cache.mkdir(parents=True,exist_ok=True)
source=a.source
if source is None:
    source=Path(tempfile.mkdtemp(prefix='secp256k1-',dir=ROOT/'build'))/'source'
    run('git','-c','http.version=HTTP/1.1','clone','--depth','1','--branch',pin['state']['version'],pin['location'],source)
assert run('git','rev-parse','HEAD',cwd=source)==pin['state']['revision'],'Wrong dependency revision'
assert run('git','rev-parse',f"refs/tags/{pin['state']['version']}^{{commit}}",cwd=source)==pin['state']['revision'],'Wrong dependency tag'
# Xcode 26.5/SwiftPM cache key observed for this canonical URL. A future Xcode
# may use another key and fetch normally; the locked revision still applies.
repo=cache/'repositories/swift-secp256k1-2eb9e3c5'
if not repo.exists():
    repo.parent.mkdir(parents=True,exist_ok=True)
    run('git','clone','--bare','--no-hardlinks',source,repo)
    run('git','remote','set-url','origin',pin['location'],cwd=repo)
assert run('git','rev-parse',f"refs/tags/{pin['state']['version']}^{{commit}}",cwd=repo)==pin['state']['revision']
print(cache)
