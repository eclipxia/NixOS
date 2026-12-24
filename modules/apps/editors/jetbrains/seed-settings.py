"""Fill in IDE settings that are still unset; never overwrite a value.

usage: seed-settings.py SPEC.json
SPEC: [{"dir": "<config dir>", "edits": [{"file", "root", "component"?,
        "options": {name: value}, "elements": [{"tag", "attrs"}]}]}]
The IDE rewrites these files while it runs, so run this with the IDE closed.
"""
import json
import os
import sys
import xml.etree.ElementTree as ET


def load(path, root):
    if os.path.exists(path):
        try:
            return ET.parse(path).getroot()
        except ET.ParseError:
            pass
    return ET.Element(root)


def main(spec_path):
    with open(spec_path) as f:
        spec = json.load(f)
    for ide in spec:
        for edit in ide["edits"]:
            path = os.path.join(ide["dir"], edit["file"])
            tree_root = load(path, edit["root"])
            node = tree_root
            if "component" in edit:
                node = next(
                    (
                        c
                        for c in tree_root.findall("component")
                        if c.get("name") == edit["component"]
                    ),
                    None,
                )
                if node is None:
                    node = ET.SubElement(
                        tree_root, "component", {"name": edit["component"]}
                    )
            changed = False
            for name, value in edit.get("options", {}).items():
                if not any(o.get("name") == name for o in node.findall("option")):
                    ET.SubElement(node, "option", {"name": name, "value": value})
                    changed = True
            for el in edit.get("elements", []):
                if node.find(el["tag"]) is None:
                    ET.SubElement(node, el["tag"], el["attrs"])
                    changed = True
            if changed:
                os.makedirs(os.path.dirname(path), exist_ok=True)
                ET.indent(tree_root)
                ET.ElementTree(tree_root).write(
                    path, encoding="UTF-8", xml_declaration=False
                )
                print("seeded", path)


main(sys.argv[1])
