#!/usr/bin/env python3
"""Emit OctoPrint-Slic3r .profile files for Ender 3 Pro V2 / PLA.

Axes the user switches between:
  temperature:  200 / 210 / 220
  adhesion:     raft / skirt
  infill:       20% / 100%
  supports:     none / auto-everywhere
= 24 profiles. Name pattern: PLA{temp}_{adhesion}_{fill}fill_{support}supp.profile
"""
from pathlib import Path

START_GCODE = (
    "M140 S[first_layer_bed_temperature] ; set bed target, don't wait\\n"
    "M104 S160 ; hotend standby (below ooze temp)\\n"
    "M190 S[first_layer_bed_temperature] ; wait for bed\\n"
    "M104 S[first_layer_temperature] ; ramp hotend to print temp\\n"
    "G28 ; home all axes (BLTouch probes Z)\\n"
    "M109 S[first_layer_temperature] ; wait for hotend\\n"
    "G92 E0\\n"
    "G1 Z2.0 F3000\\n"
    "G1 X0.1 Y20 Z0.3 F5000.0\\n"
    "G1 X0.1 Y200.0 Z0.3 F1500.0 E15 ; purge line 1\\n"
    "G1 X0.4 Y200.0 Z0.3 F5000.0\\n"
    "G1 X0.4 Y20 Z0.3 F1500.0 E30 ; purge line 2\\n"
    "G92 E0\\n"
    "G1 Z2.0 F3000\\n"
    "G1 X5 Y20 Z0.3 F5000.0"
)

END_GCODE = (
    "G91\\n"
    "G1 E-2 F2700\\n"
    "G1 E-2 Z0.2 F2400\\n"
    "G1 X5 Y5 F3000\\n"
    "G1 Z10\\n"
    "G90\\n"
    "G1 X0 Y235\\n"
    "M106 S0\\n"
    "M104 S0\\n"
    "M140 S0\\n"
    "M84 X Y E"
)

BASE = """\
layer_height = 0.2
first_layer_height = 0.2
perimeters = 3
top_solid_layers = 4
bottom_solid_layers = 4
top_fill_pattern = monotonic
bottom_fill_pattern = monotonic
external_perimeters_first = 0

perimeter_speed = 45
external_perimeter_speed = 50%
small_perimeter_speed = 25
infill_speed = 50
solid_infill_speed = 40
top_solid_infill_speed = 30
bridge_speed = 25
gap_fill_speed = 30
travel_speed = 150
first_layer_speed = 20

retract_length = 5
retract_speed = 45
retract_before_travel = 2
retract_lift = 0

cooling = 1
min_fan_speed = 100
max_fan_speed = 100
bridge_fan_speed = 100
fan_below_layer_time = 60
slowdown_below_layer_time = 20
disable_fan_first_layers = 1
fan_always_on = 1

filament_type = PLA
filament_diameter = 1.75
extrusion_multiplier = 1
filament_density = 1.24
bed_temperature = 60
first_layer_bed_temperature = 60

printer_technology = FFF
gcode_flavor = marlin
bed_shape = 0x0,235x0,235x235,0x235
max_print_height = 250
nozzle_diameter = 0.4
use_relative_e_distances = 0
"""

RAFT = """\
raft_layers = 4
raft_first_layer_density = 90%
raft_first_layer_expansion = 3
raft_contact_distance = 0.1
raft_expansion = 1.5
skirts = 0
brim_width = 0
"""

SKIRT = """\
raft_layers = 0
skirts = 2
skirt_height = 1
skirt_distance = 3
min_skirt_length = 4
brim_width = 0
"""

NO_SUPPORT = """\
support_material = 0
support_material_auto = 0
"""

ALL_SUPPORT = """\
support_material = 1
support_material_auto = 1
support_material_threshold = 55
support_material_pattern = rectilinear
support_material_spacing = 2.5
support_material_contact_distance = 0.2
support_material_interface_layers = 2
support_material_buildplate_only = 0
"""

adhesions = {"raft": RAFT, "skirt": SKIRT}
supports = {"no": NO_SUPPORT, "all": ALL_SUPPORT}
# grid is fast at partial infill but errors at 100% ("not supposed to work at 100% density"),
# so the 100% variant uses rectilinear (solid-capable).
fills = {
    "20":  {"fill_density": "20%",  "fill_pattern": "grid"},
    "100": {"fill_density": "100%", "fill_pattern": "rectilinear"},
}

for temp in (200, 210, 220):
    for adh_name, adh_body in adhesions.items():
        for fill_name, fill_opts in fills.items():
            for sup_name, sup_body in supports.items():
                name = f"PLA{temp}_{adh_name}_{fill_name}fill_{sup_name}supp"
                body = (
                    f"# Name: {name}\n"
                    f"# Description: Ender 3 Pro V2 / PLA {temp}C / {adh_name} / "
                    f"{fill_name}% infill / {sup_name} supports / 0.2mm\n"
                    f"{BASE}"
                    f"temperature = {temp}\n"
                    f"first_layer_temperature = {temp}\n"
                    f"fill_density = {fill_opts['fill_density']}\n"
                    f"fill_pattern = {fill_opts['fill_pattern']}\n"
                    f"{adh_body}"
                    f"{sup_body}"
                    f"start_gcode = {START_GCODE}\n"
                    f"end_gcode = {END_GCODE}\n"
                )
                Path(f"{name}.profile").write_text(body)

print(f"wrote {len(list(Path('.').glob('PLA*.profile')))} profiles")
