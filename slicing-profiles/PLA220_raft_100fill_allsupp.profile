# Name: PLA220_raft_100fill_allsupp
# Description: Ender 3 Pro V2 / PLA 220C / raft / 100% infill / all supports / 0.2mm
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
temperature = 220
first_layer_temperature = 220
fill_density = 100%
fill_pattern = rectilinear
raft_layers = 4
raft_first_layer_density = 90%
raft_first_layer_expansion = 3
raft_contact_distance = 0.1
raft_expansion = 1.5
skirts = 0
brim_width = 0
support_material = 1
support_material_auto = 1
support_material_threshold = 55
support_material_pattern = rectilinear
support_material_spacing = 2.5
support_material_contact_distance = 0.2
support_material_interface_layers = 2
support_material_buildplate_only = 0
start_gcode = M140 S[first_layer_bed_temperature] ; set bed target, don't wait\nM104 S160 ; hotend standby (below ooze temp)\nM190 S[first_layer_bed_temperature] ; wait for bed\nM104 S[first_layer_temperature] ; ramp hotend to print temp\nG28 ; home all axes (BLTouch probes Z)\nM109 S[first_layer_temperature] ; wait for hotend\nG92 E0\nG1 Z2.0 F3000\nG1 X0.1 Y20 Z0.3 F5000.0\nG1 X0.1 Y200.0 Z0.3 F1500.0 E15 ; purge line 1\nG1 X0.4 Y200.0 Z0.3 F5000.0\nG1 X0.4 Y20 Z0.3 F1500.0 E30 ; purge line 2\nG92 E0\nG1 Z2.0 F3000\nG1 X5 Y20 Z0.3 F5000.0
end_gcode = G91\nG1 E-2 F2700\nG1 E-2 Z0.2 F2400\nG1 X5 Y5 F3000\nG1 Z10\nG90\nG1 X0 Y235\nM106 S0\nM104 S0\nM140 S0\nM84 X Y E
