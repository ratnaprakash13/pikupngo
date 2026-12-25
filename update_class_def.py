import os, re

target_file = r"lib\screens\new_shipment_screen.dart"

with open(target_file, "r", encoding="utf-8") as f:
    content = f.read()

# 1. Update _FurnitureSizeOption class definition
old_class_def = """class _FurnitureSizeOption {
  final String name;
  final String length;
  final String width;
  final String height;
  final String weight;
  final List<IconData> icons;

  const _FurnitureSizeOption({
    required this.name,
    required this.length,
    required this.width,
    required this.height,
    required this.weight,
    required this.icons,
  });
}"""

new_class_def = """class _FurnitureSizeOption {
  final String name;
  final String length;
  final String width;
  final String height;
  final String weight;
  final List<IconData> icons;
  final String? image;

  const _FurnitureSizeOption({
    required this.name,
    required this.length,
    required this.width,
    required this.height,
    required this.weight,
    required this.icons,
    this.image,
  });
}"""

if old_class_def not in content:
    print("Could not find exact old _FurnitureSizeOption class definition")
else:
    content = content.replace(old_class_def, new_class_def)
    print("Updated _FurnitureSizeOption class")

with open(target_file, "w", encoding="utf-8") as f:
    f.write(content)
