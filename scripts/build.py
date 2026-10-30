#!/usr/bin/env python3
"""Build Android debug or unsigned iOS artifacts and record provenance."""
import argparse
import json
import os
from pathlib import Path
import subprocess
import sys
from prepare import prepare, digest, config
from verify import verify

p=argparse.ArgumentParser(description=__doc__)
p.add_argument('platform',choices=['android','ios'])
p.add_argument('--ios-target',choices=['device','simulator'],default='device')
p.add_argument('--ios-configuration',choices=['Debug','Release'],help='Defaults to Release/mainnet for device, Debug/testnet for simulator')
p.add_argument('--swift-package-cache',type=Path)
p.add_argument('--offline',action='store_true',help='Use cached Android dependencies only')
p.add_argument('--source',help='Local upstream clone used for a new preparation')
p.add_argument('--prepared',type=Path,help='Already prepared source directory (verified again)')
a=p.parse_args()
ios_configuration=a.ios_configuration or ('Release' if a.ios_target=='device' else 'Debug')
ios_derived_name='DerivedData-'+a.ios_target+'-'+ios_configuration.lower()
dest=a.prepared.resolve() if a.prepared else prepare(a.platform,a.source)
manifest_path=dest.parent/'provenance.json'
manifest=json.loads(manifest_path.read_text())
if manifest['platform'] != a.platform or manifest['brand'] != config():
    raise ValueError('Prepared identity/platform differs; prepare a fresh checkout')
verify(a.platform,dest,config())
env=os.environ.copy()
if a.platform=='android':
    env.setdefault('ANDROID_HOME',str(Path.home()/'Library/Android/sdk'))
    env['JAVA_HOME']=env.get('PASSMOT_JAVA_HOME','/Applications/Android Studio.app/Contents/jbr/Contents/Home')
    (dest/'local.properties').write_text(f'sdk.dir={env["ANDROID_HOME"]}\n')
    command=['./gradlew','-Dorg.gradle.java.home='+env['JAVA_HOME'],'--no-daemon',*(['--offline'] if a.offline else []),':app:assembleDebug']
    versions=subprocess.run([env['JAVA_HOME']+'/bin/java','-version'],capture_output=True,text=True)
    manifest['java']=versions.stderr
    glob='app/build/outputs/apk/**/*.apk'
else:
    command=['xcodebuild','-project','bitchat.xcodeproj','-scheme','bitchat (iOS)',
      '-configuration',ios_configuration,'-sdk','iphoneos' if a.ios_target=='device' else 'iphonesimulator',
      '-destination','generic/platform=iOS' if a.ios_target=='device' else 'generic/platform=iOS Simulator',
      '-derivedDataPath',str(dest.parent/ios_derived_name),
      '-clonedSourcePackagesDirPath',str(dest.parent/'SourcePackages'),
      '-disableAutomaticPackageResolution','-onlyUsePackageVersionsFromResolvedFile',
      'CODE_SIGNING_ALLOWED=NO','CODE_SIGNING_REQUIRED=NO','DEVELOPMENT_TEAM=', 'build']
    if a.swift_package_cache:
        command+=['-packageCachePath',str(a.swift_package_cache.resolve()),'-skipPackageUpdates']
    manifest['ios_target']=a.ios_target
    manifest['ios_configuration']=ios_configuration
    manifest['ble_network']='mainnet' if ios_configuration=='Release' else 'testnet'
    manifest['installable_on_iphone']=False  # This command never signs or provisions.
    manifest['xcode']=subprocess.check_output(['xcodebuild','-version'],text=True)
    glob=None
manifest['command']=command
log_path=dest.parent/('build.log' if a.platform=='android' else 'build-'+a.ios_target+'-'+ios_configuration.lower()+'.log')
manifest['build_log']=log_path.name
print(f'Build directory: {dest}\nLog: {log_path}',flush=True)
with log_path.open('w') as log:
    result=subprocess.run(command,cwd=dest,env=env,stdout=log,stderr=subprocess.STDOUT)
manifest['build_status']='passed' if result.returncode==0 else 'failed'
manifest['exit_code']=result.returncode
if glob:
    manifest['artifacts']={str(f.relative_to(dest.parent)):digest(f) for f in dest.glob(glob)}
else:
    products=dest.parent/ios_derived_name/'Build/Products'/(ios_configuration+('-iphoneos' if a.ios_target=='device' else '-iphonesimulator'))
    manifest['artifacts']={str(f.relative_to(dest.parent)):digest(f) for f in products.rglob('*') if f.is_file()}
manifest_path.write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')
print(f'Build {manifest["build_status"]}: {manifest_path}')
if result.returncode:
    print('\n'.join(log_path.read_text(errors='replace').splitlines()[-40:]))
sys.exit(result.returncode)
