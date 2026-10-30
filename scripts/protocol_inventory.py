"""Record unchanged protocol/crypto/transport inputs, using repository-relative paths."""
import hashlib
import json
from pathlib import Path
import subprocess

PREFIXES={
'android':['app/src/main/java/com/bitchat/android/'+p for p in ['protocol/','crypto/','noise/','mesh/','nostr/','sync/','services/','wifiaware/']],
'ios':['bitchat/'+p for p in ['Noise/','Protocols/','Nostr/','Sync/','Services/']]
}
EXCEPTIONS={'android':[], 'ios':['bitchat/Services/KeychainManager.swift']}

BLE_LIFECYCLE_FILES = {
    'app/src/main/java/com/bitchat/android/mesh/BluetoothGattServerManager.kt',
    'app/src/main/java/com/bitchat/android/mesh/BluetoothGattClientManager.kt',
}

def reviewed_android_changes(dest):
    manifest = Path(__file__).resolve().parent.parent/'patches/android/0008-reviewed-hashes.json'
    expected = json.loads(manifest.read_text())
    if set(expected) != BLE_LIFECYCLE_FILES:
        raise ValueError('Unexpected lifecycle review scope')
    rows = []
    for rel, hashes in sorted(expected.items()):
        original = subprocess.check_output(['git','-C',str(dest),'show','HEAD:'+rel])
        before = hashlib.sha256(original).hexdigest()
        after = hashlib.sha256((dest/rel).read_bytes()).hexdigest()
        if before != hashes['upstream_sha256'] or after != hashes['patched_sha256']:
            raise ValueError(f'Unreviewed BLE lifecycle source: {rel}')
        rows.append({'path':rel, 'upstream_sha256':before, 'patched_sha256':after,
                     'reason':'Acquire Bluetooth handles at start; retain handles for stop. No wire/UUID changes.'})
    return rows

def inventory(platform,dest):
    tracked=subprocess.check_output(['git','-C',str(dest),'ls-files','-z'],text=True).split('\0')
    rows=[]
    reviewed = reviewed_android_changes(dest) if platform == 'android' else []
    exceptions = EXCEPTIONS[platform] + [row['path'] for row in reviewed]
    for rel in tracked:
        if not any(rel.startswith(p) for p in PREFIXES[platform]) or rel in exceptions: continue
        original=subprocess.check_output(['git','-C',str(dest),'show','HEAD:'+rel])
        current=(dest/rel).read_bytes()
        if original!=current: raise ValueError(f'Protocol/transport source changed: {rel}')
        rows.append({'path':rel,'sha256':hashlib.sha256(current).hexdigest()})
    return {'scope':'Unchanged source evidence; does not prove on-device interoperability',
            'unchanged':rows,'exceptions':exceptions,'reviewed_changes':reviewed}
