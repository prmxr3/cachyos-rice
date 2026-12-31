"""merge_toml.py OLD NEW: append settings found only in OLD to NEW (scalars and tables of scalars)."""
import json, os, re, sys, tomllib


def load(path):
    if not os.path.exists(path):
        return {}
    with open(path, "rb") as f:
        return tomllib.load(f)


def merge(old, new):
    out = dict(new)
    for key, value in old.items():
        if key not in out:
            out[key] = value
        elif isinstance(value, dict) and isinstance(out[key], dict):
            out[key] = merge(value, out[key])
    return out


def key(k):
    return k if re.fullmatch(r"[A-Za-z0-9_-]+", k) else json.dumps(k)


def scalar(v):
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, (int, float)):
        return repr(v)
    if isinstance(v, str):
        return json.dumps(v, ensure_ascii=False)
    if isinstance(v, list) and not any(isinstance(i, dict) for i in v):
        return "[" + ", ".join(scalar(i) for i in v) + "]"
    sys.exit(f"cannot carry over this value automatically: {v!r}")


def dump(table, path=()):
    lines = [f"{key(k)} = {scalar(v)}" for k, v in table.items() if not isinstance(v, dict)]
    text = ""
    if lines:
        text = (f"[{'.'.join(map(key, path))}]\n" if path else "") + "\n".join(lines) + "\n\n"
    return text + "".join(dump(v, path + (k,)) for k, v in table.items() if isinstance(v, dict))


old_path, new_path = sys.argv[1:]
new = load(new_path)
merged = merge(load(old_path), new)
if merged != new:
    text = "# Login screen theme, merged with the settings that were already here\n" + dump(merged)
    assert tomllib.loads(text) == merged
    with open(new_path, "w") as f:
        f.write(text)
