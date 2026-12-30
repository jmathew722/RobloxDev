"""python3 -m unittest tools/visuals/test_realism.py   (no network, writes only to a temporary folder)"""
import copy, hashlib, io, json, sys, tempfile, unittest, urllib.error, zipfile
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
import realism as r


def picture(array, kind="PNG"):
    out = io.BytesIO()
    Image.fromarray(array).save(out, kind)
    return out.getvalue()


def zipped(files):
    out = io.BytesIO()
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        for name, data in files.items():
            z.writestr(name, data)
    return out.getvalue()


class Reply(io.BytesIO):
    pass


class Opener:
    def __init__(self, *answers):
        self.answers, self.calls = list(answers), 0

    def open(self, request, timeout):
        self.calls += 1
        answer = self.answers.pop(0)
        if isinstance(answer, Exception):
            raise answer
        return Reply(answer)


def busy(after=None):
    return urllib.error.HTTPError("https://ambientcg.com/", 429, "busy", {"Retry-After": after} if after else {}, None)


class Fetching(unittest.TestCase):
    def test_only_approved_addresses(self):
        for bad in ("http://ambientcg.com/a", "https://evil.example/a", "file:///etc/passwd",
                    "https://ambientcg.com.evil.example/", "https://a:b@ambientcg.com/", "https://ambientcg.com:8080/"):
            with self.assertRaises(r.PackError, msg=bad):
                r.safe_url(bad)
        with self.assertRaises(r.PackError):
            r.Redirects().redirect_request(None, None, 302, "", {}, "https://evil.example/x.zip")

    def test_waits_as_told_and_then_gives_up(self):
        waits = []
        self.assertEqual(r.download("https://ambientcg.com/x", Opener(busy("7"), b"ok"), waits.append), b"ok")
        self.assertEqual(waits, [7])
        opener = Opener(*[urllib.error.URLError("offline")] * 9)
        with self.assertRaisesRegex(r.PackError, "no answer from ambientcg.com"):
            r.download("https://ambientcg.com/x", opener, waits.append)
        self.assertEqual(opener.calls, r.TRIES)

    def test_archives(self):
        good = r.unpack(zipped({"A_Color.jpg": b"1", "run.exe": b"2"}), {"color": "_Color.jpg"})
        self.assertEqual(good, {"color": b"1"})  # nothing else is ever taken out
        for name in ("../A_Color.jpg", "/etc/A_Color.jpg", "a/../../A_Color.jpg", "C:\\A_Color.jpg"):
            with self.assertRaises(r.PackError, msg=name):
                r.unpack(zipped({name: b"1"}), {"color": "_Color.jpg"})
        with self.assertRaises(r.PackError):
            r.unpack(zipped({"A_Color.jpg": b"\0" * (r.MOST_UNZIPPED + 1)}), {"color": "_Color.jpg"})
        with self.assertRaises(r.PackError):
            r.unpack(b"<html>", {})
        with self.assertRaises(r.PackError):
            r.image_of(b"MZ\x90 not a picture")

    def test_missing_map(self):
        with self.assertRaises(r.PackError):
            r.polyhaven_urls("x", False, files={"Diffuse": {"1k": {"jpg": {"url": "https://dl.polyhaven.org/x"}}}})

    def test_second_run_downloads_nothing(self):
        with tempfile.TemporaryDirectory() as folder:
            old, r.SOURCE, r.OPENER, opener = r.SOURCE, Path(folder), None, r.OPENER
            try:
                flat = picture(np.full((256, 256, 3), 128, np.uint8), "JPEG")
                item = {"key": "k", "provider": "ambientcg", "assetId": "A1", "metal": False}
                r.OPENER = Opener(zipped({f"A1_1K-JPG{e}.jpg": flat for e in ("_Color", "_NormalGL", "_Roughness")}))
                self.assertEqual(r.fetch_one(item)[1], "downloaded")
                self.assertEqual(r.fetch_one(item)[1], "already here")
                self.assertEqual(r.OPENER.calls, 1)
            finally:
                r.SOURCE, r.OPENER = old, opener


class Processing(unittest.TestCase):
    def test_colour_average_survives(self):
        rgb = np.random.default_rng(1).integers(60, 180, (512, 512, 3)).astype(np.uint8)
        out, gain = r.colour_map(rgb, 256, 1)
        self.assertEqual(out.shape, (256, 256, 3))
        self.assertAlmostEqual(float(r.to_linear(out / 255).mean() * gain), 1, places=5)

    def test_normals_stay_normals(self):
        slope = np.zeros((512, 512, 3), np.uint8)
        slope[:] = (128, 200, 230)
        up, down = r.normal_map(slope, 256), r.normal_map(slope, 256, directx=True)
        self.assertGreater(int(up[0, 0, 1]), 128)
        self.assertLess(int(down[0, 0, 1]), 128)
        length = np.linalg.norm(up[0, 0] / 127.5 - 1)
        self.assertAlmostEqual(length, 1, delta=0.02)

    def test_height_gives_green_up(self):
        y = np.mgrid[0:256, 0:256][0] / 256
        n = r.from_height(np.sin(2 * np.pi * y), 9)  # rises going down the picture at the top: faces up
        self.assertGreater(n[2, 0, 1], 127.5)

    def test_scalar_keeps_its_direction(self):
        self.assertEqual(int(r.scalar_map(np.full((512, 512), 200, np.uint8), 256)[0, 0]), 200)

    def test_refuses_to_enlarge(self):
        with self.assertRaises(r.PackError):
            r.scalar_map(np.zeros((256, 256), np.uint8), 512)

    def test_same_bytes_every_time(self):
        a, b = r.original("charred", 256), r.original("charred", 256)
        self.assertTrue(all((a[k] == b[k]).all() for k in a))
        self.assertLess(r.seam(a["color"]), 2)
        ramp = np.tile(np.arange(256, dtype=np.uint8), (256, 1))
        self.assertGreater(r.seam(ramp), 2.5)  # a picture that does not tile is caught


class Binding(unittest.TestCase):
    def setUp(self):
        self.data = copy.deepcopy(r.manifest())
        for m in self.data["materials"]:
            m["status"] = "processed"
            for spec in m["maps"].values():
                spec["robloxAssetId"] = None

    def test_partial_whole_and_wrong(self):
        name = "mansion.wall.plaster"
        spec = next(m for m in self.data["materials"] if m["materialKey"] == name)
        r.bind(self.data, {f"{name}/color": 11})
        self.assertEqual(spec["status"], "processed")  # not until every map is there
        r.bind(self.data, {f"{name}/normal": 12, f"{name}/roughness": 13})
        self.assertEqual(spec["status"], "bound")
        self.assertEqual(r.problems(self.data, files=False), [])
        for bad in ({"nothing/color": 5}, {f"{name}/color": "rbxassetid://5"}, {f"{name}/color": 0},
                    {"mansion.wall.brick/color": 11}):
            with self.assertRaises(r.PackError):
                r.bind(copy.deepcopy(self.data), bad)

    def test_a_false_state_is_caught(self):
        self.data["materials"][0]["status"] = "bound"
        self.assertTrue(r.problems(self.data, files=False))
        self.data["materials"][1]["source"]["license"] = "unknown"
        self.assertTrue(any("licence" in p for p in r.problems(self.data, files=False)))

    def test_no_secrets(self):
        text = r.MANIFEST.read_text().lower()
        for word in ("cookie", "token", "api_key", "x-api-key", "password"):
            self.assertNotIn(word, text)


if __name__ == "__main__":
    unittest.main()
