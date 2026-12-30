"""Windows-only resource compilation for a temporary, unsigned Godot export template."""
from ctypes import wintypes as W
from pathlib import Path
import ctypes as C
import struct
import shutil

def utf16(value):
    return (value + chr(0)).encode('utf-16le')

def align(block):
    return block + bytes((-len(block)) % 4)

def version_record(key, value=b'', text=False, children=()):
    if isinstance(value, str):
        text = True
        value = utf16(value)
    data = align(struct.pack('<HHH', 0, len(value) // (2 if text else 1), int(text)) + utf16(key)) + value
    for child in children:
        data = align(data) + child
    return struct.pack('<H', len(data)) + data[2:]

def version_info(version):
    major, minor, *parts = map(int, version.split('.'))
    pair2 = ((parts+[0])[0] << 16) | (parts+[0,0])[1]
    pair = (major << 16) | minor
    fixed = struct.pack('<13I', 0xFEEF04BD, 65536, pair, pair2, pair, pair2, 63, 0, 0x40004, 1, 0, 0, 0)
    metadata = {
        "FileDescription": "一念斩万妖",
        "FileVersion": version,
        "InternalName": "Inkbound",
        "OriginalFilename": "Inkbound.exe",
        "ProductName": "一念斩万妖 · Inkbound HD",
        "ProductVersion": version,
    }
    fields = [version_record(name, s) for name, s in metadata.items()]
    table = version_record("040904B0", text=True, children=fields)
    info = version_record("StringFileInfo", text=True, children=[table])
    lang = version_record("Translation", struct.pack('<HH', 1033, 1200))
    var = version_record("VarFileInfo", text=True, children=[lang])
    return version_record("VS_VERSION_INFO", fixed, children=[info, var])

def compile_template(templates, icon, version, scratch):
    # The original engine and the exported executable are never edited.
    src = Path(templates) / 'windows_release_x86_64.exe'
    target = Path(scratch) / 'InkboundTemplate.exe'
    if target.exists() or src.resolve() == target.resolve():
        raise FileExistsError(target)
    shutil.copyfile(src, target)
    data = Path(icon).read_bytes()
    reserved, kind, count = struct.unpack_from('<HHH', data)
    if reserved or kind != 1 or count != 7:
        raise ValueError('Unexpected ICO layout')
    kernel = C.WinDLL('kernel32', use_last_error=True)
    begin = kernel.BeginUpdateResourceW
    begin.argtypes = [W.LPCWSTR, W.BOOL]
    begin.restype = W.HANDLE
    update = kernel.UpdateResourceW
    update.argtypes = [W.HANDLE, C.c_void_p, C.c_void_p, W.WORD, C.c_void_p, W.DWORD]
    update.restype = W.BOOL
    close = kernel.EndUpdateResourceW
    close.argtypes = [W.HANDLE, W.BOOL]
    close.restype = W.BOOL
    session = begin(str(target), False)
    if not session:
        raise C.WinError(C.get_last_error())

    def store(rtype, name, payload):
        if not update(session, rtype, name, 1033, payload, len(payload)):
            raise C.WinError(C.get_last_error())

    try:
        directory = bytearray(data[:6])
        for i in range(count):
            start = 6 + i * 16
            size, offset = struct.unpack_from('<II', data, start + 8)
            image = data[offset:offset + size]
            if len(image) != size:
                raise ValueError('Truncated icon')
            store(3, i + 1, image)
            directory.extend(data[start:start + 12] + struct.pack('<H', i + 1))
        store(14, C.c_wchar_p('GODOT_ICON'), bytes(directory))
        store(16, 1, version_info(version))
    except BaseException:
        close(session, True)
        raise
    if not close(session, False):
        raise C.WinError(C.get_last_error())
    return target
