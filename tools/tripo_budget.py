"""Triangle budget per Tripo stem, from its role and size (see tripo_install.py)."""
import sys
sys.path.insert(0, __file__.rsplit('/', 1)[0] if '/' in __file__ else '.')
from tripo_manifest import ASSETS

PANELS = {"WallSlatPanelT", "TravertineWallT", "CeramicTileWallT", "GreenWallT", "FabricWallT"}
ARCH = {"StorefrontPilasterT", "MallColumnT", "SignBoxT", "HangingSignT"}


def budget(stem):
    if stem in PANELS: return 1200
    if stem in ARCH: return 2500
    if stem.startswith("Storefront") or stem.startswith("Shop_"): return 7000
    if stem.startswith("Front"): return 2500 if stem.endswith("PostT") else 6000
    size = max(ASSETS[stem][1]) if stem in ASSETS else 1.0
    if size < .6: return 1500
    if size < 1.4: return 3500
    if size < 2.6: return 6000
    return 9000


if __name__ == '__main__':
    print(budget(sys.argv[1]))
