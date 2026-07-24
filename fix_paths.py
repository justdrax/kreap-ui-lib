import os
import re

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
SRC_DIR = os.path.join(BASE_DIR, "src")

def fix_file(path, rel_path):
    with open(path, "r", encoding="utf-8") as f:
        content = f.read()

    original = content

    if rel_path.startswith(os.path.join("Elements", "")) or rel_path.startswith("Elements/"):
        # Elements files: script.Parent.Parent. -> script.Parent.
        content = content.replace("require(script.Parent.Parent.", "require(script.Parent.")
    else:
        # Root src files: require(script.Parent.<Name>) -> require(script.<Name>)
        # But require(script.Parent.Elements.<Name>) -> require(script.Elements.<Name>)
        content = content.replace("require(script.Parent.Elements.", "require(script.Elements.")
        content = re.sub(r"require\(script\.Parent\.", "require(script.", content)

    if content != original:
        with open(path, "w", encoding="utf-8") as f:
            f.write(content)
        print(f"Fixed: {rel_path}")
    else:
        print(f"No changes: {rel_path}")

def walk(dir_path, base):
    for root, dirs, files in os.walk(dir_path):
        for file in files:
            if file.endswith(".luau"):
                full_path = os.path.join(root, file)
                rel_path = os.path.relpath(full_path, base)
                rel_path = rel_path.replace(os.sep, "/")
                fix_file(full_path, rel_path)

if __name__ == "__main__":
    walk(SRC_DIR, SRC_DIR)
