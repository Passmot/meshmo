import json
import plistlib
import re
import shutil
from brand_strings import brand
from make_ios_icon import generate

def configure(root, dest, cfg, replace):
    # Local builds have no Apple team and no provisioning. No upstream identity is reused.
    xc=dest/'Configs/Release.xcconfig'
    replace(xc,'MARKETING_VERSION = 1.8.0',f'MARKETING_VERSION = {cfg["PRODUCT_VERSION"]}')
    replace(xc,'CURRENT_PROJECT_VERSION = 1',f'CURRENT_PROJECT_VERSION = {cfg["PRODUCT_BUILD"]}')
    replace(xc,'DEVELOPMENT_TEAM = L3N5LHJD5Y','DEVELOPMENT_TEAM =')
    replace(xc,'PRODUCT_BUNDLE_IDENTIFIER = chat.bitchat',f'PASSMOT_BUNDLE_ID = {cfg["IOS_BUNDLE_ID"]}\nPRODUCT_BUNDLE_IDENTIFIER = $(PASSMOT_BUNDLE_ID)')
    replace(xc,'APP_GROUP_ID = group.chat.bitchat',f'APP_GROUP_ID = {cfg["IOS_APP_GROUP"]}')
    xc.write_text(xc.read_text()+'\nCODE_SIGNING_ALLOWED = NO\nCODE_SIGNING_REQUIRED = NO\n')
    # Remove the optional Local.xcconfig include, avoiding hidden overrides of provenance.
    replace(dest/'Configs/Debug.xcconfig','#include? "Local.xcconfig"','// Local identity is generated in Release.xcconfig from brand.env.')
    pbx=dest/'bitchat.xcodeproj/project.pbxproj'
    replace(pbx,'PRODUCT_BUNDLE_IDENTIFIER = "$(PRODUCT_BUNDLE_IDENTIFIER).ShareExtension";', 'PRODUCT_BUNDLE_IDENTIFIER = "$(PASSMOT_BUNDLE_ID).ShareExtension";',2)
    replace(pbx,'PRODUCT_BUNDLE_IDENTIFIER = "$(PRODUCT_BUNDLE_IDENTIFIER).tests";', 'PRODUCT_BUNDLE_IDENTIFIER = "$(PASSMOT_BUNDLE_ID).tests";',4)
    replace(pbx,'PRODUCT_BUNDLE_IDENTIFIER = "$(PRODUCT_BUNDLE_IDENTIFIER)";', 'PRODUCT_BUNDLE_IDENTIFIER = "$(PASSMOT_BUNDLE_ID)";',4)
    replace(pbx,'INFOPLIST_KEY_CFBundleDisplayName = bitchat;',f'INFOPLIST_KEY_CFBundleDisplayName = "{cfg["BRAND_NAME"]}";',6)
    replace(pbx,'CODE_SIGNING_ALLOWED = YES;','CODE_SIGNING_ALLOWED = NO;',10)
    replace(pbx,'CODE_SIGNING_REQUIRED = YES;','CODE_SIGNING_REQUIRED = NO;',10)
    replace(pbx,'ASSETCATALOG_COMPILER_APPICON_NAME = AppIconDebug;', 'ASSETCATALOG_COMPILER_APPICON_NAME = PassmotIcon;',2)
    replace(pbx,'ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;', 'ASSETCATALOG_COMPILER_APPICON_NAME = PassmotIcon;',2)
    replace(pbx,'ASSETCATALOG_COMPILER_INCLUDE_ALL_APPICON_ASSETS = YES;', 'ASSETCATALOG_COMPILER_INCLUDE_ALL_APPICON_ASSETS = NO;',4)
    # Preserve the selected upstream Xcode project and its target membership.
    target=dest/'bitchat/Brand'
    shutil.copytree(root/'overlay/ios',target,ignore=shutil.ignore_patterns('Assets.xcassets'))
    shutil.copytree(root/'overlay/ios/Assets.xcassets/BrandHandoff.imageset',
                    dest/'bitchat/Assets.xcassets/BrandHandoff.imageset')
    swift='import Foundation\n\n// Generated from brand.env by scripts/prepare_ios.py.\nenum BrandConfig {\n'
    for key,var in [('BRAND_NAME','displayName'),('IOS_BUNDLE_ID','bundleID'),('IOS_APP_GROUP','appGroup'),('IOS_KEYCHAIN_SERVICE','keychainService'),('IOS_URL_SCHEME','urlScheme')]:
        swift+=f'    static let {var} = {json.dumps(cfg[key],ensure_ascii=False)}\n'
    (target/'BrandConfig.swift').write_text(swift+'}\n')
    for rel in ['bitchat/Info.plist','bitchatShareExtension/Info.plist']:
        path=dest/rel
        info=plistlib.loads(path.read_bytes())
        info['CFBundleDisplayName']=cfg['BRAND_NAME']
        for key,value in info.items():
            if key.endswith('UsageDescription'):
                info[key]=brand(value,cfg['BRAND_NAME'],None)
        if 'CFBundleURLTypes' in info:
            info['CFBundleURLTypes'][0]['CFBundleURLSchemes']=[cfg['IOS_URL_SCHEME']]
        path.write_bytes(plistlib.dumps(info,sort_keys=False))
    # Catalog values only: never replace localization keys, source code, or network formats.
    for path in [dest/'bitchat/Localizable.xcstrings',dest/'bitchatShareExtension/Localization/Localizable.xcstrings']:
        if not path.is_file(): raise ValueError(f'Missing catalog {path}')
        original=path.read_text()
        catalog=json.loads(original)
        def walk(node):
            if isinstance(node,dict):
                if 'stringUnit' in node:
                    unit=node['stringUnit'];old=unit['value'];new=brand(old,cfg['BRAND_NAME'],None)
                    assert re.findall(r'%[0-9$.*-]*[@a-zA-Z]',old)==re.findall(r'%[0-9$.*-]*[@a-zA-Z]',new)
                    unit['value']=new
                for item in node.values(): walk(item)
            elif isinstance(node,list):
                for item in node: walk(item)
        for key,item in catalog['strings'].items():
            if not any(word in key.lower() for word in ('license','copyright','credit','attribution')): walk(item)
        # Keep catalog whitespace/order verbatim to make a small, reviewable diff.
        updated=iter(re.findall(r'"value"\s*:\s*("(?:[^"\\]|\\.)*")', json.dumps(catalog,ensure_ascii=False)))
        def replace_value(match):
            value=next(updated)
            return match.group(0) if json.loads(value)==json.loads(match.group(2)) else match.group(1)+value
        output=re.sub(r'("value"\s*:\s*)("(?:[^"\\]|\\.)*")', replace_value, original)
        assert json.loads(output)==catalog
        path.write_text(output)
    icon=dest/'bitchat/Assets.xcassets/PassmotIcon.appiconset'
    icon.mkdir()
    generate(icon/'icon.png')
    (icon/'Contents.json').write_text(json.dumps({'images':[{'filename':'icon.png','idiom':'universal','platform':'ios','size':'1024x1024'}],'info':{'author':'xcode','version':1}},indent=2)+'\n')
    resolved=dest/'bitchat.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved'
    resolved.parent.mkdir(parents=True,exist_ok=True)
    shutil.copy2(dest/'Package.resolved',resolved)
