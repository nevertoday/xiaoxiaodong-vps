"""Build local R4S teaching files from the reviewed Kwrt image and preset resources."""
import argparse
import hashlib
import io
import tarfile
import zipfile
import zlib
from pathlib import Path


# Pin the reviewed input and the raw SD image. Kwrt appends firmware metadata
# after the gzip member. Keep the original sysupgrade file intact.
FIRMWARE = "dad757e06d18c5caaa2a8059d9c84ec16d30b7e03d3eaf7cf07e5be0e2eab5ab"
IMAGE = "a36a8f0050590ce596e8ce5f4eb8dc51680ab233a805cfa325984fa4a19b2c9b"
# Pin only the reviewed public resources. Never copy configuration files,
# credentials, subscriptions, histories or arbitrary paths from the private backup.
RESOURCES = "9093cc0bdf15156db113bdbfb2728318c1fe84b6166e1b905e065d6dae158cbf"
CORE = "etc/openclash/core/clash_meta"


def write_image(source, dest):
    if hashlib.sha256(source.read_bytes()).hexdigest() != FIRMWARE:
        raise ValueError("Expected the reviewed NanoPi R4S Kwrt 25.12.7 image")
    decoder = zlib.decompressobj(31)
    digest = hashlib.sha256()
    with source.open("rb") as stream, zipfile.ZipFile(dest, "x") as archive:
        member = zipfile.ZipInfo("R4S.img", (2026, 12, 28, 0, 0, 0))
        member.compress_type = zipfile.ZIP_DEFLATED
        with archive.open(member, "w") as image:
            while chunk := stream.read(65536):
                raw = decoder.decompress(chunk)
                digest.update(raw)
                image.write(raw)
    if not decoder.eof or digest.hexdigest() != IMAGE:
        raise ValueError("Image verification failed")


def resources(source):
    allowed = {CORE, "etc/openclash/ASN.mmdb", "etc/openclash/china_ip_route.ipset",
               "etc/openclash/china_ip6_route.ipset"}
    result = {}
    with tarfile.open(source, "r:gz") as backup:
        for member in backup:
            name = member.name.removeprefix("./")
            if not member.isfile() or member.size > 16 * 1024**2:
                continue
            if name in allowed or (Path(name).parent == Path("etc/openclash/rule_provider")
                                   and name.endswith((".yaml", ".mrs"))):
                result[name] = backup.extractfile(member).read()
    digest = hashlib.sha256()
    for name, data in sorted(result.items()):
        digest.update(name.encode() + b"\0" + hashlib.sha256(data).digest())
    if digest.hexdigest() != RESOURCES:
        raise ValueError("Unreviewed OpenClash resources. Inspect the source before repacking.")
    return result


def write_preset(files, dest):
    files["etc/uci-defaults/99-r4s-setup"] = Path(__file__).with_name("99-r4s-setup").read_bytes()
    buffer = io.BytesIO()
    with tarfile.open(fileobj=buffer, mode="w", format=tarfile.USTAR_FORMAT) as archive:
        for name, content in sorted(files.items()):
            member = tarfile.TarInfo(name)
            member.size = len(content)
            member.mtime = 1798416000
            member.mode = 0o755 if name == CORE else 0o644
            archive.addfile(member, io.BytesIO(content))
    with dest.open("xb") as stream:
        stream.write(zlib.compress(buffer.getvalue(), level=9, wbits=31))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("firmware", type=Path)
    parser.add_argument("backup", type=Path)
    parser.add_argument("output", type=Path, help="New local directory outside the repository")
    args = parser.parse_args()
    files = resources(args.backup)
    args.output.mkdir(mode=0o700)
    firmware = args.output / "R4S.zip"
    preset = args.output / "R4S-setup.tar.gz"
    write_image(args.firmware, firmware)
    write_preset(files, preset)
    with (args.output / "SHA256SUMS.txt").open("x", encoding="utf-8") as manifest:
        for path in (firmware, preset):
            print(hashlib.sha256(path.read_bytes()).hexdigest(), path.name, sep="  ", file=manifest)


if __name__ == "__main__":
    main()
