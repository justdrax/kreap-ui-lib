import os
import re

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
SRC_DIR = os.path.join(BASE_DIR, "src")
OUTPUT = os.path.join(BASE_DIR, "dist", "KreapUI.luau")

def get_files(dir_path):
    files = []
    for root, _, filenames in os.walk(dir_path):
        for name in filenames:
            if name.endswith(".luau"):
                full = os.path.join(root, name)
                rel = os.path.relpath(full, dir_path).replace(os.sep, "/")
                files.append((full, rel))
    files.sort(key=lambda x: x[1])
    return files

def resolve_require(file_rel, require_expr):
    """
    Resolve require(script....) to an absolute module path relative to src/.
    Examples:
        file_rel = "Window.luau", expr = "script.Theme" -> "Theme.luau"
        file_rel = "Elements/Button.luau", expr = "script.Parent.Theme" -> "Theme.luau"
    """
    # Determine directory of current file
    dir_path = os.path.dirname(file_rel)  # e.g. "" or "Elements"

    # Extract the path components from the require expression
    # e.g. "script.Parent.Theme" -> ['script', 'Parent', 'Theme']
    parts = require_expr.split(".")
    if parts[0] != "script":
        return None

    # Start at the file's directory
    current_dir = dir_path
    for part in parts[1:]:
        if part == "Parent":
            current_dir = os.path.dirname(current_dir)
        else:
            current_dir = os.path.join(current_dir, part) if current_dir else part

    # The target is a module file at current_dir + ".luau"
    target = (current_dir + ".luau") if current_dir else None
    return target.replace(os.sep, "/") if target else None

def process_file(full_path, file_rel):
    with open(full_path, "r", encoding="utf-8") as f:
        content = f.read()

    # Pattern to match require(script. ...)
    def replacer(match):
        expr = match.group(1)
        target = resolve_require(file_rel, expr)
        if not target:
            return match.group(0)
        return f'__require("{target}")'

    # Match require(...) where inside is a chain of script. ...
    content = re.sub(r'require\((script(?:\.\w+)+)\)', replacer, content)
    return content

def build():
    files = get_files(SRC_DIR)
    modules = []
    for full, rel in files:
        code = process_file(full, rel)
        modules.append((rel, code))

    lines = []
    lines.append("-- Kreap UI Library (Single File Bundle)")
    lines.append("-- Generated automatically. Do not edit manually.")
    lines.append("local __modules = {}")
    lines.append("local __cache = {}")
    lines.append("")
    lines.append("local function __require(path)")
    lines.append("    if __cache[path] ~= nil then return __cache[path] end")
    lines.append("    local mod = __modules[path]")
    lines.append("    if not mod then error(\"Module not found: \" .. tostring(path), 2) end")
    lines.append("    -- Cache a placeholder before loading to guard against circular dependencies.")
    lines.append("    local placeholder = {}")
    lines.append("    __cache[path] = placeholder")
    lines.append("    local result = mod()")
    lines.append("    if result ~= nil then")
    lines.append("        __cache[path] = result")
    lines.append("    end")
    lines.append("    return __cache[path]")
    lines.append("end")
    lines.append("")

    for rel, code in modules:
        # Wrap each module in a function and assign to __modules
        lines.append(f"__modules['{rel}'] = function()")
        for line in code.splitlines():
            lines.append("    " + line)
        lines.append("end")
        lines.append("")

    # Entry point
    lines.append("return __require('init.luau')")

    os.makedirs(os.path.dirname(OUTPUT), exist_ok=True)
    with open(OUTPUT, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))

    print(f"Built: {OUTPUT}")
    print(f"Modules bundled: {len(modules)}")

if __name__ == "__main__":
    build()
