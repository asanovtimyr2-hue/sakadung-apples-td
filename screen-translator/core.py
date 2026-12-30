from dataclasses import dataclass

import mss
import pytesseract
from deep_translator import GoogleTranslator
from langdetect import LangDetectException, detect
from PIL import Image


@dataclass
class Region:
    left: int
    top: int
    width: int
    height: int


def capture_region(region: Region) -> Image.Image:
    with mss.mss() as sct:
        shot = sct.grab(
            {
                "left": region.left,
                "top": region.top,
                "width": region.width,
                "height": region.height,
            }
        )
    return Image.frombytes("RGB", shot.size, shot.rgb)


def recognize_text(image: Image.Image, tesseract_lang: str) -> str:
    return pytesseract.image_to_string(image, lang=tesseract_lang).strip()


def detect_language(text: str) -> str:
    try:
        return detect(text)
    except LangDetectException:
        return "auto"


def translate_text(text: str, source: str, target: str) -> tuple[str, str]:
    source = detect_language(text) if source == "auto" else source
    translator = GoogleTranslator(source=source, target=target)
    if len(text) <= 5000:
        return translator.translate(text), source
    chunks = []
    current = ""
    for line in text.splitlines(keepends=True):
        if len(current) + len(line) > 5000 and current:
            chunks.append(current)
            current = line
        else:
            current += line
    if current:
        chunks.append(current)
    translated = "\n".join(GoogleTranslator(source=source, target=target).translate(chunk) for chunk in chunks)
    return translated, source
