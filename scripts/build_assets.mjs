import fs from 'node:fs';
import {poseShapes} from './art.mjs';
fs.writeFileSync('content/pose_geometry.json', JSON.stringify(poseShapes,null,2)+'\n');
// Static SVGs use exactly the same artwork as the native player. After baking
// motion with build_motion.py run Godot --headless --script scripts/export_poses.gd.
