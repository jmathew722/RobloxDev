#!/usr/bin/env python3
"""Blackout Realism Pack: fetches, processes and checks the materials in catalog/selection.json.

  plan      what fetch would download (nothing is written)
  fetch     downloads the selection only, records source, licence and hash; a second run downloads nothing
  process   turns the sources into Roblox-ready PNG maps; the same input always gives the same bytes
  check     verifies files, hashes, sizes, channels, seams, licences and bindings
  uploads   writes manifests/upload_plan.json: every image that still needs a Roblox asset ID
  bind F    takes {"<key>/<map>": <id>} from file F, then writes the MaterialVariants and Bound.luau
  emit      writes the MaterialVariants and Bound.luau again from the manifest

Never part of the game. Holds no credentials and uploads nothing.
"""
import concurrent.futures, datetime, hashlib, io, json, os, re, sys, time, zipfile
import urllib.error, urllib.parse, urllib.request
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
PACK = ROOT / "assets/visuals/v11"
SOURCE, DONE, STUDIO = PACK / "source", PACK / "processed", PACK / "studio"
SELECTION, MANIFEST = PACK / "catalog/selection.json", PACK / "manifests/manifest.json"
PLAN, BOUND = PACK / "manifests/upload_plan.json", ROOT / "src/shared/Visuals/Bound.luau"

AGENT = "blackout-realism-pack/1.0"
HOSTS = {"api.polyhaven.com", "dl.polyhaven.org", "ambientcg.com", "acg-download.struffelproductions.com",
         "f003.backblazeb2.com"}
MOST_BYTES, MOST_UNZIPPED, TRIES = 40_000_000, 120_000_000, 4
LICENCE = {
    "polyhaven": ("CC0-1.0", "https://polyhaven.com/license", "https://polyhaven.com/a/{}"),
    "ambientcg": ("CC0-1.0", "https://docs.ambientcg.com/license/", "https://ambientcg.com/view?id={}"),
    "original": ("original work for Mansion Blackout", "", ""),
}
MAPS = ("color", "normal", "roughness", "metalness")


class PackError(Exception):
    pass


# --- Fetching ---------------------------------------------------------------------------------------------

def safe_url(url):
    parts = urllib.parse.urlsplit(url)
    if parts.scheme != "https" or parts.hostname not in HOSTS or parts.username or parts.port not in (None, 443):
        raise PackError(f"not an approved address: {url}")
    return url


class Redirects(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        safe_url(newurl)
        return super().redirect_request(req, fp, code, msg, headers, newurl)


OPENER = urllib.request.build_opener(Redirects)


def download(url, opener=None, sleep=time.sleep):
    safe_url(url)
    problem = None
    for attempt in range(TRIES):
        wait = 2.0 * 2 ** attempt
        try:
            request = urllib.request.Request(url, headers={"User-Agent": AGENT})
            with (opener or OPENER).open(request, timeout=60) as reply:
                data = reply.read(MOST_BYTES + 1)
            if len(data) > MOST_BYTES:
                raise PackError(f"too large: {url}")
            return data
        except urllib.error.HTTPError as error:
            if error.code not in (429, 500, 502, 503, 504):
                raise PackError(f"{error.code} from {url}") from error
            after = error.headers.get("Retry-After") if error.headers else None
            wait = min(float(after), 60) if after and after.isdigit() else wait
            problem = error
        except (urllib.error.URLError, TimeoutError, ConnectionError) as error:
            problem = error
        if attempt + 1 < TRIES:
            sleep(wait)
    raise PackError(f"no answer from {urllib.parse.urlsplit(url).hostname}: {problem}")


def unpack(data, wanted):
    """The wanted files of an archive, by the end of their name. Refuses anything odd in it."""
    try:
        archive = zipfile.ZipFile(io.BytesIO(data))
    except zipfile.BadZipFile as error:
        raise PackError("not an archive") from error
    if sum(item.file_size for item in archive.infolist()) > MOST_UNZIPPED:
        raise PackError("archive is far larger unpacked than any material")
    found = {}
    for item in archive.infolist():
        name = item.filename
        if name.startswith(("/", "\\")) or ".." in re.split(r"[/\\]", name) or ":" in name:
            raise PackError(f"archive wants to write outside its folder: {name}")
        for label, ending in wanted.items():
            if name.endswith(ending):
                found[label] = archive.read(item)
    return found


def image_of(data):
    try:
        image = Image.open(io.BytesIO(data))
        image.load()
    except Exception as error:
        raise PackError("not a picture") from error
    if not 256 <= image.width <= 8192 or abs(image.width / image.height - 1) > 0.05:
        raise PackError(f"unexpected size {image.size}")
    return image


def square(image):
    """Some weaves are a few pixels taller than wide. Evened out with the edges wrapped, so they still tile."""
    w, h = image.size
    if w == h:
        return image
    a, pad = np.asarray(image), 16
    a = np.pad(a, ((pad, pad), (0, 0)) + ((0, 0),) * (a.ndim - 2), mode="wrap")
    return Image.fromarray(a).resize((w, w), Image.LANCZOS, box=(0, pad, w, pad + h))


def polyhaven_urls(asset, metal, files=None):
    files = files or json.loads(download(f"https://api.polyhaven.com/files/{asset}"))
    out = {}
    for label, names in {"color": ("Diffuse", "diffuse"), "normal": ("nor_gl",), "roughness": ("Rough", "rough"),
                         "metalness": ("Metal", "metal")}.items():
        if label == "metalness" and not metal:
            continue
        for name in names:
            if name in files:
                entry = files[name]["1k"]
                kind = entry.get("png" if label == "normal" else "jpg") or entry.get("png") or entry["jpg"]
                out[label] = (safe_url(kind["url"]), kind.get("md5"))
                break
        else:
            raise PackError(f"{asset} has no {label} map")
    return out


def fetch_one(item):
    folder = SOURCE / item["key"]
    note = folder / "source.json"
    if note.exists():
        known = json.loads(note.read_text())
        if known["assetId"] == item["assetId"] and all(
            (folder / name).exists() and sha(folder / name) == digest["sha256"] for name, digest in known["files"].items()
        ):
            return item["key"], "already here", known
    folder.mkdir(parents=True, exist_ok=True)
    provider, asset = item["provider"], item["assetId"]
    licence, licence_url, page = LICENCE[provider]
    files, urls = {}, {}
    if provider == "polyhaven":
        for label, (url, md5) in polyhaven_urls(asset, item["metal"]).items():
            data = download(url)
            if md5 and hashlib.md5(data).hexdigest() != md5:
                raise PackError(f"{asset} {label}: checksum is wrong")
            files[label], urls[label] = data, url
    elif provider == "ambientcg":
        url = f"https://ambientcg.com/get?file={asset}_1K-JPG.zip"
        wanted = {"color": "_Color.jpg", "normal": "_NormalGL.jpg", "roughness": "_Roughness.jpg"}
        if item["metal"]:
            wanted["metalness"] = "_Metalness.jpg"
        files = unpack(download(url), wanted)
        if set(files) != set(wanted):
            raise PackError(f"{asset} lacks {sorted(set(wanted) - set(files))}")
        urls = {label: url for label in files}
    else:
        raise PackError(f"unapproved provider {provider}")
    record = {"provider": provider, "assetId": asset, "pageUrl": page.format(asset), "license": licence,
              "licenseUrl": licence_url, "retrievedAt": datetime.date.today().isoformat(), "files": {}}
    for label, data in files.items():
        image = image_of(data)
        name = f"{label}.{'png' if image.format == 'PNG' else 'jpg'}"
        (folder / name).write_bytes(data)
        record["files"][name] = {"map": label, "url": urls[label], "sha256": hashlib.sha256(data).hexdigest(),
                                 "bytes": len(data), "size": image.width}
    note.write_text(json.dumps(record, indent=1))
    return item["key"], "downloaded", record


# --- Processing -------------------------------------------------------------------------------------------

def to_linear(c):
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def to_srgb(c):
    c = np.clip(c, 0, 1)
    return np.where(c <= 0.0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - 0.055)


def shrink(array, size):
    """Averages whole blocks, so tiles still meet at their edges."""
    n = array.shape[0]
    if n == size:
        return array
    if n < size or n % size:
        raise PackError(f"cannot take {n} to {size}")
    k = n // size
    return array.reshape(size, k, size, k, -1).mean((1, 3))


def blur(field, share):
    """Wide blur that wraps round, by a Gaussian in frequency."""
    n = field.shape[0]
    f = np.fft.fftfreq(n)[:, None] ** 2 + np.fft.fftfreq(n)[None, :] ** 2
    return np.real(np.fft.ifft2(np.fft.fft2(field) * np.exp(-2 * (np.pi * share * n) ** 2 * f)))


def colour_map(rgb, size, contrast, own=False):
    """Pattern without the picture's own hue or uneven light: the part's colour then shows as the palette has it.
    Returns the map and what to multiply a part's (linear) colour by so that the average stays that colour."""
    linear = shrink(to_linear(rgb.astype(np.float64) / 255), size)
    light = linear.mean(2)
    wide = np.maximum(blur(light, 0.12), 1e-4)
    linear = linear / (wide / wide.mean())[:, :, None] ** 0.7
    if own:  # the picture's own colours, for the few that are not tinted
        return np.round(to_srgb(linear) * 255).astype(np.uint8), 1.0
    pattern = linear / np.maximum(linear.mean((0, 1)), 1e-4)
    grey = pattern.mean(2, keepdims=True)
    pattern = np.maximum(grey + (pattern - grey) * 0.2, 1e-3) ** contrast
    pattern = pattern / np.percentile(pattern, 99.5)
    out = np.round(to_srgb(pattern) * 255).astype(np.uint8)
    return out, float(1 / to_linear(out / 255).mean())


def normal_map(rgb, size, directx=False):
    n = shrink(rgb.astype(np.float64) / 127.5 - 1, size)
    if directx:
        n[:, :, 1] *= -1
    n[:, :, 2] = np.maximum(n[:, :, 2], 0.05)
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    return np.round((n + 1) * 127.5).astype(np.uint8)


def scalar_map(array, size):
    if array.ndim == 3:
        array = array[:, :, 0]
    return np.round(shrink(array[:, :, None].astype(np.float64), size)[:, :, 0]).astype(np.uint8)


def from_height(height, strength):
    """An OpenGL normal map (green up) of a tiling height field."""
    n = height.shape[0]
    dx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) * strength * n / 512
    dy = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) * strength * n / 512
    v = np.dstack([-dx, dy, np.ones_like(height)])
    v /= np.linalg.norm(v, axis=2, keepdims=True)
    return (v + 1) * 127.5


def original(name, n=1024):
    """Our own patterns, drawn from numbers alone. All tile."""
    rng = np.random.default_rng(1104)
    y, x = np.mgrid[0:n, 0:n] / n
    if name == "leaves":  # overlapping leaves, each with a rib
        shade, height = np.full((n, n), 0.25), np.zeros((n, n))
        for k in range(420):
            cx, cy, turn, long = rng.random(), rng.random(), rng.random() * 2 * np.pi, 0.05 + rng.random() * 0.035
            tone = 0.55 + rng.random() * 0.45
            dx, dy = (x - cx + 0.5) % 1 - 0.5, (y - cy + 0.5) % 1 - 0.5
            u, v = (dx * np.cos(turn) + dy * np.sin(turn)) / long, (dy * np.cos(turn) - dx * np.sin(turn)) / long
            half = 0.42 * np.clip(1 - u * u, 0, 1) ** 0.8
            inside = (np.abs(u) < 1) & (np.abs(v) < half)
            rib = np.exp(-(v / 0.035) ** 2) + 0.35 * np.exp(-(((np.abs(v) * 1.4 + u) * 5) % 1 - 0.5) ** 2 / 0.01)
            shade = np.where(inside, tone * (0.82 + 0.18 * rib - 0.25 * np.abs(v)), shade)
            height = np.where(inside, k / 420 * 0.4 + 0.5 * (half - np.abs(v)) + 0.06 * rib, height)
        rough = np.full((n, n), 0.6)
        tint = np.dstack([shade * 0.96, shade, shade * 0.86])
    elif name == "charred":  # wood burnt to blocks: long cells with pale ash in the cracks
        points = rng.random((90, 2))
        near = np.full((n, n), 9.0)
        second = np.full((n, n), 9.0)
        for px, py in points:
            dx, dy = (x - px + 0.5) % 1 - 0.5, ((y - py + 0.5) % 1 - 0.5) * 0.45
            d = np.hypot(dx, dy)
            second = np.where(d < near, near, np.minimum(second, d))
            near = np.minimum(near, d)
        gap = np.clip((second - near) * 45, 0, 1)
        grain = 0.5 + 0.5 * np.sin(2 * np.pi * (x * 60 + 0.4 * np.sin(2 * np.pi * y * 3)))
        shade = 0.42 + 0.3 * gap + 0.08 * grain + np.where(gap < 0.18, 0.5, 0)
        height, rough = gap * 0.8 + grain * 0.08, 0.95 - 0.25 * gap
        tint = np.dstack([shade] * 3)
    elif name == "feather":  # a quill down the middle, fine barbs slanting off it
        v = np.abs(x - 0.5) * 2
        barbs = 0.5 + 0.5 * np.sin(2 * np.pi * (y * 48 - np.round(v * 0) + 14 * v * (1 - v) + 7 * v))
        quill = np.exp(-(v / 0.03) ** 2)
        shade = 0.8 + 0.14 * barbs + 0.1 * quill - 0.06 * v * v
        height, rough = 0.22 * barbs + 1.2 * quill, 0.5 + 0.15 * barbs
        tint = np.dstack([shade, shade, shade * 1.01])
    else:
        raise PackError(f"no original called {name}")
    return {"color": np.round(to_srgb(np.clip(tint, 0, 1)) * 255), "normal": from_height(height, 9),
            "roughness": np.round(np.clip(rough, 0, 1) * 255)}


def seam(array):
    """How much harder the jump is where the tile meets itself than inside it. About 1 is seamless."""
    a = array.astype(np.float64).reshape(array.shape[0], array.shape[1], -1)
    worst = 0.0
    for b in (a, a.swapaxes(0, 1)):
        inside = np.abs(np.diff(b, axis=0)).mean((1, 2))
        worst = max(worst, np.abs(b[0] - b[-1]).mean() / max(np.percentile(inside, 99.5), 0.5))
    return float(worst)


def process_one(item):
    folder, size = SOURCE / item["key"], item["resolution"]
    if item["provider"] == "original":
        raw = original(item["assetId"])
        lineage = "tools/visuals/realism.py original()"
        source = {"provider": "original", "assetId": item["assetId"], "pageUrl": None, "retrievedAt": None,
                  "license": LICENCE["original"][0], "licenseUrl": None, "files": {}}
    else:
        note = folder / "source.json"
        if not note.exists():
            raise PackError(f"{item['key']}: not fetched")
        source = json.loads(note.read_text())
        raw = {}
        for name, digest in source["files"].items():
            data = (folder / name).read_bytes()
            if hashlib.sha256(data).hexdigest() != digest["sha256"]:
                raise PackError(f"{item['key']}: {name} is not the file that was downloaded")
            picture = image_of(data)
            if picture.mode not in ("RGB", "L", "I;16", "I"):
                picture = picture.convert("RGB")
            picture = square(picture)
            if digest["map"] in ("roughness", "metalness") and picture.mode.startswith("I"):
                raw[digest["map"]] = np.asarray(picture, dtype=np.float64) / 257
            else:
                raw[digest["map"]] = np.asarray(picture.convert("RGB" if digest["map"] in ("color", "normal") else "L"))
        lineage = "source.json"
    for label in ("color", "normal", "roughness") + (("metalness",) if item["metal"] else ()):
        if label not in raw:
            raise PackError(f"{item['key']}: no {label} map")
    made = {}
    made["color"], gain = colour_map(raw["color"], size, item["contrast"], item.get("ownColors", False))
    made["normal"] = normal_map(raw["normal"], size)
    made["roughness"] = scalar_map(raw["roughness"], size)
    if item["metal"]:
        made["metalness"] = scalar_map(raw["metalness"], size)
    out = DONE / item["key"]
    out.mkdir(parents=True, exist_ok=True)
    maps = {}
    for label in MAPS:
        if label not in made:
            maps[label] = {"file": None, "sha256": None, "robloxAssetId": None, "note": "not a metal: Roblox's own zero"}
            continue
        path = out / f"{item['key'].replace('.', '_')}_{label}.png"
        Image.fromarray(made[label]).save(path, optimize=False, compress_level=9)
        maps[label] = {"file": str(path.relative_to(PACK)), "sha256": sha(path), "bytes": path.stat().st_size,
                       "space": "sRGB" if label == "color" else "linear", "seam": round(seam(made[label]), 2),
                       "robloxAssetId": None}
    return {"materialKey": item["key"], "source": {k: source[k] for k in
            ("provider", "assetId", "pageUrl", "license", "licenseUrl", "retrievedAt")},
            "sourceFiles": source["files"], "lineage": lineage, "usage": item["usage"],
            "baseMaterial": item["baseMaterial"], "tileStuds": item["tileStuds"], "resolution": size,
            "normalConvention": "OpenGL (green up)", "colorGain": round(gain, 4), "ownColors": item.get("ownColors", False), "maps": maps,
            "status": "processed", "fallback": f"Enum.Material.{item['baseMaterial']}"}


# --- Manifest, checks and binding ---------------------------------------------------------------------------

def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def selection(only=None):
    data = json.loads(SELECTION.read_text())
    items = data["materials"]
    keys = [item["key"] for item in items]
    if data["schemaVersion"] != 1 or len(set(keys)) != len(keys):
        raise PackError("the selection has another version, or a key twice")
    return [item for item in items if not only or item["key"] in only]


def manifest():
    if not MANIFEST.exists():
        return {"schemaVersion": 1, "materials": []}
    data = json.loads(MANIFEST.read_text())
    if data["schemaVersion"] != 1:
        raise PackError("the manifest has another version")
    return data


def write_json(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, indent=1) + "\n")


def problems(data, files=True):
    out = []
    keys = [m["materialKey"] for m in data["materials"]]
    if sorted(keys) != sorted(item["key"] for item in selection()):
        out.append("the manifest and the selection list different materials")
    for m in data["materials"]:
        key = m["materialKey"]
        if m["source"]["license"] not in ("CC0-1.0", LICENCE["original"][0]):
            out.append(f"{key}: licence {m['source']['license']}")
        for label, spec in m["maps"].items():
            if spec["file"] is None:
                continue
            number = spec["robloxAssetId"]
            if number is not None and (type(number) is not int or number < 1):
                out.append(f"{key} {label}: {number!r} is not an asset ID")
            if spec["seam"] > 2.5:
                out.append(f"{key} {label}: a visible seam ({spec['seam']})")
            if not files:
                continue
            path = PACK / spec["file"]
            if not path.exists():
                out.append(f"{key} {label}: file is missing (run process)")
                continue
            if sha(path) != spec["sha256"]:
                out.append(f"{key} {label}: not the file in the manifest")
            image = Image.open(path)
            mode = "RGB" if label in ("color", "normal") else "L"
            if image.size != (m["resolution"],) * 2 or image.mode != mode:
                out.append(f"{key} {label}: {image.size} {image.mode}")
            a = np.asarray(image).astype(float)
            if label == "color" and a.std() < 1:
                out.append(f"{key}: the colour map is blank")
            if label == "normal" and (a[:, :, 2].mean() < 170 or abs(a[:, :, 0].mean() - 127.5) > 12):
                out.append(f"{key}: that is no tangent-space normal map")
        ids = [s["robloxAssetId"] for s in m["maps"].values() if s["file"]]
        if (m["status"] == "bound") != all(ids):
            out.append(f"{key}: status {m['status']} with asset IDs {ids}")
    return out


def emit(data):
    bound = [m for m in data["materials"] if m["status"] == "bound"]
    STUDIO.mkdir(parents=True, exist_ok=True)
    for old in STUDIO.glob("*.model.json"):
        old.unlink()
    names = {"color": "ColorMapContent", "normal": "NormalMapContent", "roughness": "RoughnessMapContent",
             "metalness": "MetalnessMapContent"}
    for m in bound:
        properties = {"BaseMaterial": m["baseMaterial"], "StudsPerTile": m["tileStuds"]}
        for label, spec in m["maps"].items():
            if spec["robloxAssetId"]:
                properties[names[label]] = f"rbxassetid://{spec['robloxAssetId']}"
        write_json(STUDIO / f"{m['materialKey'].replace('.', '_')}.model.json",
                   {"ClassName": "MaterialVariant", "Properties": properties})
    lines = ["--!strict", "-- Written by tools/visuals/realism.py: do not edit. The materials whose pictures are on Roblox,",
             "-- and what a part's colour is multiplied by so that the pattern does not darken it. 0: the picture's own colours.",
             "return {"]
    lines += [f"\t[\"{m['materialKey']}\"] = {0 if m['ownColors'] else m['colorGain']}," for m in bound]
    lines += ["} :: { [string]: number }", ""]
    BOUND.parent.mkdir(parents=True, exist_ok=True)
    BOUND.write_text("\n".join(lines))
    return len(bound)


def pending(data):
    return [{"name": f"{m['materialKey']}/{label}", "file": spec["file"], "sha256": spec["sha256"],
             "bytes": spec["bytes"], "assetType": "Image", "displayName": f"MB {m['materialKey']} {label}",
             "license": m["source"]["license"], "source": m["source"]["pageUrl"]}
            for m in data["materials"] for label, spec in m["maps"].items()
            if spec["file"] and not spec["robloxAssetId"]]


def bind(data, ids):
    known = {f"{m['materialKey']}/{label}": (m, spec) for m in data["materials"]
             for label, spec in m["maps"].items() if spec["file"]}
    used = {spec["robloxAssetId"]: name for name, (_, spec) in known.items() if spec["robloxAssetId"]}
    for name, number in ids.items():
        if name not in known:
            raise PackError(f"no such map: {name}")
        if type(number) is not int or number < 1:
            raise PackError(f"{name}: {number!r} is not an asset ID")
        if used.get(number, name) != name:
            raise PackError(f"{number} is already {used[number]}")
        used[number] = name
        known[name][1]["robloxAssetId"] = number
    for m in data["materials"]:
        m["status"] = "bound" if all(s["robloxAssetId"] for s in m["maps"].values() if s["file"]) else "processed"
    return data


def main(argv):
    if not argv or argv[0] not in ("plan", "fetch", "process", "check", "uploads", "bind", "emit"):
        print(__doc__)
        return 2
    command, rest = argv[0], argv[1:]
    failed = 0
    if command == "plan":
        for item in selection(rest):
            here = (SOURCE / item["key"] / "source.json").exists()
            print(f"{item['key']:26} {item['provider']:10} {item['assetId']:28} {'here' if here else 'to fetch'}")
    elif command == "fetch":
        items = [item for item in selection(rest) if item["provider"] != "original"]
        # ambientCG asks for patience: one at a time. Poly Haven: four.
        def run(item):
            try:
                key, what, _ = fetch_one(item)
                return key, what, False
            except PackError as error:
                return item["key"], f"FAILED {error}", True
        groups = [(4, [i for i in items if i["provider"] == "polyhaven"]), (1, [i for i in items if i["provider"] != "polyhaven"])]
        with concurrent.futures.ThreadPoolExecutor(2) as outer:
            def group(spec):
                with concurrent.futures.ThreadPoolExecutor(spec[0]) as pool:
                    return list(pool.map(run, spec[1]))
            for results in outer.map(group, groups):
                for key, what, bad in results:
                    failed += bad
                    print(f"{key:26} {what}")
    elif command == "process":
        old = {m["materialKey"]: m for m in manifest()["materials"]}
        with concurrent.futures.ThreadPoolExecutor(4) as pool:
            for made in pool.map(process_one, selection(rest)):
                before = old.get(made["materialKey"])
                for label, spec in made["maps"].items():
                    was = before and before["maps"].get(label)
                    if was and was["sha256"] == spec["sha256"]:
                        spec["robloxAssetId"] = was["robloxAssetId"]  # same picture, same upload
                old[made["materialKey"]] = made
        data = bind({"schemaVersion": 1, "materials": [old[i["key"]] for i in selection() if i["key"] in old]}, {})
        write_json(MANIFEST, data)
        emit(data)
        print(f"{len(data['materials'])} materials processed")
    elif command == "check":
        found = problems(manifest(), files="--no-files" not in rest)
        waiting = pending(manifest())
        for text in found:
            print("PROBLEM", text)
        print(f"{len(manifest()['materials'])} materials, {len(found)} problems, {len(waiting)} pictures not on Roblox yet")
        failed = len(found)
        if "--release" in rest and waiting:
            print("NOT a complete import")
            failed += 1
    elif command == "uploads":
        write_json(PLAN, {"schemaVersion": 1, "creator": "owner of the experience", "images": pending(manifest())})
        print(f"{len(pending(manifest()))} pictures to upload, listed in {PLAN.relative_to(ROOT)}")
    else:
        data = manifest()
        if command == "bind":
            data = bind(data, json.loads(Path(rest[0]).read_text()))
            write_json(MANIFEST, data)
        print(f"{emit(data)} materials bound")
    return 1 if failed else 0


if __name__ == "__main__":
    try:
        sys.exit(main(sys.argv[1:]))
    except PackError as error:
        print("STOPPED:", error)
        sys.exit(1)
