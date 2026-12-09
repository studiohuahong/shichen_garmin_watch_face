"""Generate the watch face's Connect IQ bitmap fonts from TrueType or Hershey."""

import argparse
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


PROJECT = Path(__file__).resolve().parents[1]
SOURCE_FONT = PROJECT / "resources" / "fonts" / "HanyiSentySuciTablet.ttf"
CHARACTERS = sorted(set("子丑寅卯辰巳午未申酉戌亥初正刻壹贰叁"))
DATE_TIME_CHARACTERS = sorted(set("零一二三四五六七八九十月日点时"))
SCREEN_SIZES = (240, 360, 416)
DEFAULT_SCREEN_SIZE = 360
CELL_FRACTION = 0.24
FONT_TO_CELL_RATIO = 1  # Glyph size relative to the cell height.
TRUETYPE_TRACKING_FRACTION = -0.1  # Reduce the advance by 10% of the cell size.
STROKE_FRACTION = 0.06  # Stroke width relative to the glyph size.
HERSHEY_EM_WIDTH = 50
SUPERSAMPLE = 4
ATLAS_COLUMNS = 6
RESOURCE_XML = """<resources>
    <font id="ShiChenTime" filename="shichen-time.fnt" antialias="true" />
    <font id="ShiChenDateTime" filename="shichen-date-time.fnt" antialias="true" />
</resources>
"""


def load_strokes(path: Path) -> dict[str, list[list[tuple[int, int]]]]:
    required = {ord(character): character for character in CHARACTERS}
    glyphs = {}
    with path.open(encoding="ascii") as font:
        for line in font:
            codepoint = int(line[:5])
            if codepoint not in required:
                continue

            # The pair count includes the bearings. A space followed by R lifts the pen.
            count = int(line[5:8])
            data = line[8:].rstrip("\r\n")
            if len(data) != count * 2:
                raise ValueError(f"Invalid Hershey record length for U+{codepoint:04X}")
            strokes = [[]]
            for x, y in zip(data[2::2], data[3::2]):
                if (x, y) == (" ", "R"):
                    strokes.append([])
                else:
                    strokes[-1].append((ord(x) - ord("R"), ord(y) - ord("R")))
            strokes = [stroke for stroke in strokes if stroke]
            if not strokes:
                raise ValueError(f"No Hershey strokes for U+{codepoint:04X}")
            glyphs[required[codepoint]] = strokes

    missing = sorted(set(CHARACTERS) - glyphs.keys())
    if missing:
        raise ValueError(f"{path} is missing glyphs: {''.join(missing)}")
    return glyphs


def rasterize_strokes(strokes: list[list[tuple[int, int]]], cell_size: int, font_size: int) -> Image.Image:
    canvas_size = cell_size * SUPERSAMPLE
    scale = font_size * SUPERSAMPLE / HERSHEY_EM_WIDTH
    center = (canvas_size - 1) / 2
    stroke_width = max(1, round(font_size * SUPERSAMPLE * STROKE_FRACTION))
    radius = (stroke_width - 1) / 2
    mask = Image.new("L", (canvas_size, canvas_size))
    draw = ImageDraw.Draw(mask)
    for stroke in strokes:
        points = [(round(center + x * scale), round(center + y * scale)) for x, y in stroke]
        if len(points) > 1:
            draw.line(points, fill=255, width=stroke_width)
        for x, y in points:
            draw.ellipse((x - radius, y - radius, x + radius, y + radius), fill=255)
    mask = mask.resize((cell_size, cell_size), Image.Resampling.BOX)
    return mask.crop(mask.getbbox())


def rasterize_truetype(
    path: Path, font_size: int, characters: list[str]
) -> dict[str, Image.Image]:
    font = ImageFont.truetype(str(path), font_size * SUPERSAMPLE)
    # FreeType uses the same missing-glyph mask for unmapped characters.
    missing = font.getmask("\U0010FFFF", mode="L")
    missing_pixels = bytes(missing)
    glyphs = {}
    for character in characters:
        mask = font.getmask(character, mode="L")
        bounds = mask.getbbox()
        pixels = bytes(mask)
        if bounds is None or (mask.size == missing.size and pixels == missing_pixels):
            raise ValueError(f"{path} is missing glyph U+{ord(character):04X} ({character})")
        glyphs[character] = Image.frombytes("L", mask.size, pixels).crop(bounds)

    # Fit the largest ink bounds to the target size, using one scale for the whole face.
    scale = font_size / max(max(glyph.size) for glyph in glyphs.values())
    return {
        character: glyph.resize(
            (max(1, round(glyph.width * scale)), max(1, round(glyph.height * scale))),
            Image.Resampling.LANCZOS,
        )
        for character, glyph in glyphs.items()
    }


def generate_font(path: Path, screen_size: int) -> None:
    cell_size = round(screen_size * CELL_FRACTION)
    font_size = round(cell_size * FONT_TO_CELL_RATIO)
    if path.suffix.lower() == ".ttf":
        glyphs = rasterize_truetype(path, font_size, CHARACTERS)
        advance = round(cell_size * (1 + TRUETYPE_TRACKING_FRACTION))
    else:
        glyphs = {
            character: rasterize_strokes(strokes, cell_size, font_size)
            for character, strokes in load_strokes(path).items()
        }
        advance = cell_size
    write_bitmap_font(glyphs, screen_size, "shichen-time", "ShiChen Time", cell_size, font_size, advance)


def generate_date_time_font(path: Path, screen_size: int) -> None:
    cell_size = round(screen_size * 0.065)
    font_size = cell_size - 2
    glyphs = rasterize_truetype(path, font_size, DATE_TIME_CHARACTERS)
    write_bitmap_font(
        glyphs, screen_size, "shichen-date-time", "ShiChen Date and Time", cell_size, font_size, cell_size
    )


def write_bitmap_font(
    glyphs: dict[str, Image.Image], screen_size: int, filename: str, face_name: str,
    cell_size: int, font_size: int, advance: int
) -> None:
    width = ATLAS_COLUMNS * cell_size
    height = ((len(glyphs) + ATLAS_COLUMNS - 1) // ATLAS_COLUMNS) * cell_size
    atlas = Image.new("L", (width, height))
    descriptor = [
        f'info face="{face_name}" size={font_size} bold=0 italic=0 charset="" '
        'unicode=1 stretchH=100 smooth=1 aa=1 padding=0,0,0,0 spacing=0,0',
        f"common lineHeight={cell_size} base={cell_size} scaleW={width} scaleH={height} "
        "pages=1 packed=0 alphaChnl=0 redChnl=0 greenChnl=0 blueChnl=0",
        f'page id=0 file="{filename}.png"',
        f"chars count={len(glyphs)}",
    ]

    for index, character in enumerate(sorted(glyphs)):
        glyph = glyphs[character]
        glyph_width, glyph_height = glyph.size
        row, column = divmod(index, ATLAS_COLUMNS)
        x = column * cell_size + 1
        y = row * cell_size + 1
        atlas.paste(glyph, (x, y))
        descriptor.append(
            f"char id={ord(character)} x={x} y={y} width={glyph_width} height={glyph_height} "
            f"xoffset={(advance - glyph_width) // 2} yoffset={(cell_size - glyph_height) // 2} "
            f"xadvance={advance} page=0 chnl=15"
        )

    # The existing 360 px font also serves as the fallback for new resolutions.
    resource_dir = "resources"
    if screen_size != DEFAULT_SCREEN_SIZE:
        resource_dir = f"resources-round-{screen_size}x{screen_size}"
    output = PROJECT / resource_dir / "fonts"
    output.mkdir(parents=True, exist_ok=True)
    (output / "fonts.xml").write_text(RESOURCE_XML, encoding="utf-8")
    (output / f"{filename}.fnt").write_text("\n".join(descriptor) + "\n", encoding="utf-8")
    atlas.save(output / f"{filename}.png", optimize=True)


def main() -> None:
    parser = argparse.ArgumentParser(
        description=__doc__,
        epilog="Requires Pillow.",
    )
    fonts = parser.add_mutually_exclusive_group()
    fonts.add_argument(
        "--font", type=Path, default=SOURCE_FONT,
        help=f"path to a TrueType (.ttf) or Hershey font file (default: {SOURCE_FONT.name})",
    )
    fonts.add_argument(
        "--date-time-font", type=Path,
        help="generate the date and time font from NotoSansCJKsc-Regular.otf",
    )
    parser.add_argument(
        "screen_sizes", metavar="pixels", type=int, nargs="*",
        help="round screen diameters in pixels (default: 240 360 416)",
    )
    args = parser.parse_args()
    for screen_size in args.screen_sizes or SCREEN_SIZES:
        if args.date_time_font:
            generate_date_time_font(args.date_time_font, screen_size)
        else:
            generate_font(args.font, screen_size)


if __name__ == "__main__":
    main()
