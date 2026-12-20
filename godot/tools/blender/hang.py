"""A model that flies or floats, only lifted: it hangs in the air in every clip and rises and sinks as it stands.
blender -b --python tools/blender/hang.py -- <in.glb> <out.glb> <lift> <bob> [walk_beats]
Lift and bob are in units of the model (it is about 1 long)."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import motion

src, dst = motion.args()
rest = sys.argv[sys.argv.index("--") + 3:]
arm = motion.load(src)
motion.hang(arm, float(rest[0]), float(rest[1]), int(rest[2]) if len(rest) > 2 else 1)
motion.save(dst)
