#!/usr/bin/env python3
"""Build an editable Roblox Studio XML place from source and primitive geometry."""
from pathlib import Path
import math
import random
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
random.seed(82147)
place = ET.Element("roblox", version="4")
ET.SubElement(place, "External").text = "null"
ET.SubElement(place, "External").text = "nil"
serial = 0

def item(parent, cls, name):
    global serial
    serial += 1
    node = ET.SubElement(parent, "Item", {"class": cls, "referent": f"RBX{serial}"})
    prop(node, "string", "Name", name)
    return node

def prop(node, tag, name, value):
    properties = node.find("Properties")
    if properties is None:
        properties = ET.SubElement(node, "Properties")
    child = ET.SubElement(properties, tag, name=name)
    child.text = str(value)
    return child

def vector(node, tag, name, xyz):
    holder = prop(node, tag, name, "")
    for axis, number in zip("XYZ", xyz):
        ET.SubElement(holder, axis).text = str(number)

def frame(node, pos):
    holder = prop(node, "CoordinateFrame", "CFrame", "")
    for axis, number in zip("XYZ", pos):
        ET.SubElement(holder, axis).text = str(number)
    for i in range(3):
        for j in range(3):
            ET.SubElement(holder, f"R{i}{j}").text = str(int(i == j))

def part(parent, name, pos, size, rgb, material="Plastic", collide=True, cls="Part"):
    node = item(parent, cls, name)
    vector(node, "Vector3", "size", size)
    frame(node, pos)
    prop(node, "Color3uint8", "Color3uint8", (255 << 24) | (rgb[0] << 16) | (rgb[1] << 8) | rgb[2])
    prop(node, "token", "Material", {"Plastic": 256, "Grass": 128, "Water": 256,
        "WoodPlanks": 136, "Concrete": 816, "Slate": 800, "Sand": 129,
        "Metal": 1088, "Asphalt": 1376}.get(material, 256))
    prop(node, "bool", "Anchored", "true")
    prop(node, "bool", "CanCollide", str(collide).lower())
    return node

workspace = item(place, "Workspace", "Workspace")
prop(workspace, "bool", "StreamingEnabled", "false")
part(workspace, "Ocean", (0, -8, 0), (530, 8, 530), (27, 83, 111), "Water")
part(workspace, "Island beach", (0, -4, 0), (390, 4, 390), (176, 155, 105), "Sand")
part(workspace, "High ground", (0, -2, 0), (350, 4, 350), (85, 112, 68), "Grass")

# A short road loop gives players navigable landmarks without imported assets.
for x, z, sx, sz in [(0, -90, 250, 11), (0, 90, 250, 11), (-100, 0, 11, 200),
                     (100, 0, 11, 200), (0, 0, 11, 190)]:
    part(workspace, "Broken road", (x, 0.08, z), (sx, 0.16, sz), (68, 71, 68), "Asphalt")

stations = [(-100, -90), (95, -85), (-95, 90), (100, 92), (0, -110), (0, 120)]
for idx, (x, z) in enumerate(stations):
    house = item(workspace, "Model", f"Outpost {idx + 1}")
    part(house, "Floor", (x, .25, z), (22, .5, 18), (108, 94, 76), "WoodPlanks")
    for dz in (-9, 9):
        part(house, "Wall", (x, 4.5, z + dz), (22, 8, .7), (149, 133, 104), "WoodPlanks")
    part(house, "West wall", (x - 11, 4.5, z), (.7, 8, 18), (149, 133, 104), "WoodPlanks")
    for dz in (-6.5, 6.5):
        part(house, "Doorway side", (x + 11, 4.5, z + dz), (.7, 8, 5), (149, 133, 104), "WoodPlanks")
    part(house, "Door lintel", (x + 11, 7, z), (.7, 3, 8), (149, 133, 104), "WoodPlanks")
    part(house, "Roof", (x, 9, z), (25, 1, 21), (69, 81, 73), "Metal")
    part(house, "Supply table", (x - 4, 1.7, z - 4), (5, 1.5, 3), (83, 65, 45), "WoodPlanks")
    part(house, "Front step", (x + 13, .2, z), (5, .4, 6), (103, 100, 85), "Concrete")
    for offset in (-7, 0, 7):
        part(house, "Fence post", (x + offset, 1.4, z + 17), (.65, 2.8, .65), (96, 71, 50), "WoodPlanks")

# Place trees outside the roads and building footprints.
for i in range(70):
    x, z = random.uniform(-165, 165), random.uniform(-165, 165)
    if abs(x) < 8 or abs(abs(x) - 100) < 14 or abs(abs(z) - 90) < 14:
        continue
    if any(abs(x - sx) < 17 and abs(z - sz) < 16 for sx, sz in stations):
        continue
    tree = item(workspace, "Model", "Pine")
    height = random.uniform(10, 16)
    part(tree, "Trunk", (x, height / 2, z), (1.8, height, 1.8), (80, 62, 44), "WoodPlanks")
    crown = part(tree, "Canopy", (x, height + 3, z), (8, 9, 8), (44, random.randint(82, 110), 58), "Grass", False)
    # Keep crown blocky and clear of traversal paths.
for i in range(35):
    x, z = random.uniform(-172, 172), random.uniform(-172, 172)
    if abs(x) < 8 or abs(abs(x) - 100) < 10: continue
    size = random.uniform(2, 5)
    part(workspace, "Stone", (x, size / 3, z), (size, size * .65, size), (95, 105, 96), "Slate")
for i, (x, z) in enumerate([(-170, 0), (170, 0), (0, -170), (0, 170)]):
    spawn = part(workspace, f"Coastal spawn {i + 1}", (x, .2, z), (6, .4, 6), (77, 127, 90), "Concrete", True, "SpawnLocation")
    prop(spawn, "bool", "Neutral", "true")
    prop(spawn, "int", "Duration", "0")

lighting = item(place, "Lighting", "Lighting")
prop(lighting, "string", "TimeOfDay", "17:30:00")
prop(lighting, "float", "FogEnd", "350")
prop(lighting, "float", "Brightness", "2")
color = prop(lighting, "Color3", "FogColor", "")
for axis, number in zip("RGB", (125, 141, 133)):
    ET.SubElement(color, axis).text = str(number / 255)
server = item(place, "ServerScriptService", "ServerScriptService")
script = item(server, "Script", "Survival")
prop(script, "ProtectedString", "Source", (ROOT / "src/Survival.server.lua").read_text())
starter = item(place, "StarterPlayer", "StarterPlayer")
character_scripts = item(starter, "StarterCharacterScripts", "StarterCharacterScripts")
health_script = item(character_scripts, "LocalScript", "Health")
prop(health_script, "ProtectedString", "Source", "")
starter_scripts = item(starter, "StarterPlayerScripts", "StarterPlayerScripts")
client = item(starter_scripts, "LocalScript", "SurvivalHUD")
prop(client, "ProtectedString", "Source", (ROOT / "src/Survival.client.lua").read_text())

output = ROOT / "LastLightOutpost.rbxlx"
ET.indent(place, space="  ")
ET.ElementTree(place).write(output, encoding="utf-8", xml_declaration=False)
print(f"Built {output.name}: {serial} instances ({output.stat().st_size:,} bytes)")
