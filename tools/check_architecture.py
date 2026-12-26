"""Check internal dependency direction and prohibit foundation cycles."""
from pathlib import Path
import re
root = Path("source/neko/integration")
layers = {"domain": {"domain"}, "ports": {"domain", "ports"}, "application": {"domain", "ports", "application"}}
for path in root.rglob("*.d"):
    layer = path.relative_to(root).parts[0]
    content = path.read_text()
    for module in re.findall(r"\bimport\s+([\w.]+)", content):
        if module.startswith("neko."):
            parts = module.split(".")
            assert parts[1] == "integration", (path, module)
            if layer in layers:
                assert len(parts) > 2 and parts[2] in layers[layer], (path, module)
        if layer in layers:
            assert module.startswith(("neko.integration.", "std.", "core.", "uim.foundation.")), (path, module)
manifest = Path("dub.sdl").read_text()
assert re.findall(r'^dependency\s+"([^"]+)"', manifest, re.M) == ["uim-foundation:core"]
print("Architecture dependency checks passed")
