#!/usr/bin/env python3
"""Generate one man page per function from the doxygen comments in CUDA headers.

Output: ~/.local/share/man/man3/<function>.3cuda
Usage:  python3 -I gen-cuda-man.py
"""
import os
import re
import sys
import textwrap
from datetime import date

HEADERS = [
    ("cuda_runtime_api.h", "cuda_runtime.h", "CUDA Runtime API"),
    ("cuda.h", "cuda.h", "CUDA Driver API"),
    ("cuda_device_runtime_api.h", "cuda_runtime.h", "CUDA Device Runtime API"),
    ("curand.h", "curand.h", "cuRAND"),
    ("nvrtc.h", "nvrtc.h", "NVRTC"),
    ("cufft.h", "cufft.h", "cuFFT"),
    ("cuda_profiler_api.h", "cuda_profiler_api.h", "CUDA Profiler API"),
    ("nvToolsExt.h", "nvToolsExt.h", "NVTX"),
]
INCDIR = "/usr/include"
OUTDIR = os.path.expanduser("~/.local/share/man/man3")
SECTION = "3cuda"

NOTE_MACROS = {
    "notefnerr": "Note that this function may also return error codes from previous, "
                 "asynchronous launches.",
    "note_init_rt": "Note that this function may also return cudaErrorInitializationError, "
                    "cudaErrorInsufficientDriver or cudaErrorNoDevice if this call tries to "
                    "initialize internal CUDA RT state.",
    "note_callback": "Note that as specified by cudaStreamAddCallback no CUDA function may be "
                     "called from callbacks.",
    "note_null_stream": "Note that the NULL stream has special synchronization semantics.",
    "note_async": "This function exhibits asynchronous behavior for most use cases.",
    "note_sync": "This function exhibits synchronous behavior for most use cases.",
    "note_destroy_ub": "Use of the handle after this call is undefined behaviour.",
    "note_graph_thread_safety": "Graph objects are not internally synchronized.",
}


def unescape(text):
    """Turn doxygen markup into plain text."""
    t = text
    t = re.sub(r"\\ref\s+(?:::)?[\w:()*,\s&<>\[\]]+?\s*\"([^\"]+)\"", r"\1", t)
    t = re.sub(r"\\ref\s+(?:::)?([\w:]+)", r"\1", t)
    t = re.sub(r"\\p\s+([\w:*\[\]\.\->]+)", r"\1", t)
    t = re.sub(r"\\[ace](?![A-Za-z])\s+([\w:*\[\]\.]+)", r"\1", t)
    t = re.sub(r"\\(?:b|em|anchor|link|endlink)(?![A-Za-z])\s*", "", t)
    t = re.sub(r"\\n\b", " ", t)
    t = re.sub(r"::(\w)", r"\1", t)
    t = re.sub(r"\\(?:code|endcode|verbatim|endverbatim)\b", "", t)
    t = t.replace("\\&", "&").replace("\\%", "%").replace("\\#", "#")
    t = t.replace("\\<", "<").replace("\\>", ">").replace("\\\\", "\\")
    return t


def groff_escape(text):
    return text.replace("\\", "\\e").replace("-", "\\-")


def parse_block(comment, decl):
    """Split a doxygen comment into its sections."""
    lines = []
    for raw in comment.splitlines():
        line = re.sub(r"^\s*\*ue?/?\s?", "", raw)
        line = re.sub(r"^\s*\*\s?", "", raw)
        lines.append(line.rstrip())

    brief, desc, params, ret, sa, notes = "", [], [], [], [], []
    mode, buf = "pre", []

    def flush():
        nonlocal buf
        txt = " ".join(x.strip() for x in buf if x.strip())
        buf = []
        return txt

    for line in lines:
        m = re.match(r"\s*\\(brief|param\[?[a-z,]*\]?|returns?|sa|see|note|deprecated)\b(.*)", line)
        macro = re.match(r"\s*\\(note\w+|notefnerr)\s*$", line)
        if macro:
            key = macro.group(1)
            if key in NOTE_MACROS:
                notes.append(NOTE_MACROS[key])
            continue
        if m:
            tag, rest = m.group(1), m.group(2)
            txt = flush()
            if mode == "brief":
                brief = txt
            elif mode == "desc" and txt:
                desc.append(txt)
            elif mode == "param" and txt:
                params.append(txt)
            elif mode == "ret" and txt:
                ret.append(txt)
            elif mode == "sa" and txt:
                sa.append(txt)
            elif mode == "note" and txt:
                notes.append(txt)
            if tag == "brief":
                mode = "brief"
            elif tag.startswith("param"):
                mode = "param"
            elif tag.startswith("return"):
                mode = "ret"
            elif tag in ("sa", "see"):
                mode = "sa"
            elif tag == "note":
                mode = "note"
            else:
                mode = "desc"
            buf = [rest]
            continue
        if not line.strip():
            txt = flush()
            if mode == "brief":
                brief = txt
                mode = "desc"
            elif mode == "desc" and txt:
                desc.append(txt)
            elif mode == "param" and txt:
                params.append(txt)
            elif mode == "ret" and txt:
                ret.append(txt)
            elif mode == "sa" and txt:
                sa.append(txt)
            elif mode == "note" and txt:
                notes.append(txt)
            continue
        buf.append(line)

    txt = flush()
    if txt:
        if mode == "brief":
            brief = txt
        elif mode == "param":
            params.append(txt)
        elif mode == "ret":
            ret.append(txt)
        elif mode == "sa":
            sa.append(txt)
        elif mode == "note":
            notes.append(txt)
        else:
            desc.append(txt)

    return brief, desc, params, ret, sa, notes


def clean_decl(decl):
    d = re.sub(r"\s+", " ", decl).strip()
    for junk in ("extern", "__host__", "__device__", "__cudart_builtin__",
                 "CUDARTAPI", "CUDAAPI", "__CUDA_DEPRECATED", "CURANDAPI",
                 "NVRTCAPI", "CUFFTAPI", "NVTX_DECLSPEC", "NVTX_API",
                 "__dv", "DEFAULT_FN_PTRS", "__declspec(dllexport)"):
        d = d.replace(junk + " ", "").replace(" " + junk, "")
    d = re.sub(r"\s*\b(?:__dv\([^)]*\))", "", d)
    return d.strip()


def fmt_params(params):
    out = []
    for p in params:
        m = re.match(r"([\w\[\]\*\.]+)\s*[-:]\s*(.*)", p)
        if m:
            out.append((m.group(1), m.group(2)))
        else:
            parts = p.split(None, 1)
            out.append((parts[0] if parts else "", parts[1] if len(parts) > 1 else ""))
    return out


def wrap(text, width=76):
    return "\n".join(textwrap.wrap(text, width)) if text else ""


def write_page(name, decl, include, libname, brief, desc, params, ret, sa, notes):
    today = date.today().strftime("%Y-%m-%d")
    L = []
    L.append(f'.TH {name} {SECTION} "{today}" "{libname}" "CUDA Programmer\'s Manual"')
    L.append(".SH NAME")
    L.append(f"{groff_escape(name)} \\- {groff_escape(brief) if brief else 'CUDA API'}")
    L.append(".SH SYNOPSIS")
    L.append(".nf")
    L.append(f".B #include <{include}>")
    L.append(".sp")
    L.append(".BI \"" + decl.replace('"', '\\"') + "\"")
    L.append(".fi")
    if desc:
        L.append(".SH DESCRIPTION")
        for para in desc:
            L.append(".PP")
            L.append(wrap(groff_escape(para)))
    if params:
        L.append(".SH PARAMETERS")
        for pname, ptext in fmt_params(params):
            L.append(".TP")
            L.append(f".I {groff_escape(pname)}")
            L.append(wrap(groff_escape(ptext)) or "\\-")
    if ret:
        L.append(".SH RETURN VALUE")
        body = " ".join(ret)
        items = [x.strip().rstrip(",") for x in re.split(r",\s*", body) if x.strip()]
        if len(items) > 1 and all(len(i.split()) <= 2 for i in items):
            for it in items:
                L.append(".br")
                L.append(groff_escape(it))
        else:
            L.append(wrap(groff_escape(body)))
    if notes:
        L.append(".SH NOTES")
        for n in dict.fromkeys(notes):
            L.append(".PP")
            L.append(wrap(groff_escape(n)))
    if sa:
        L.append(".SH SEE ALSO")
        refs = [r.strip().rstrip(",.") for r in re.split(r",\s*", " ".join(sa)) if r.strip()]
        seen, pretty = set(), []
        for r in refs:
            r = r.split("(")[0].strip()
            if re.fullmatch(r"[\w:]+", r) and r not in seen and r != name:
                seen.add(r)
                pretty.append(f"\\fB{groff_escape(r)}\\fR({SECTION})")
        if pretty:
            L.append(",\n".join(pretty))
    L.append(".SH COLOPHON")
    L.append(f"Generated from the doxygen comments in {include} by")
    L.append("gen\\-cuda\\-man.py; the text is NVIDIA's.")

    path = os.path.join(OUTDIR, f"{name}.{SECTION}")
    with open(path, "w", encoding="utf-8") as fh:
        fh.write("\n".join(x for x in L if x is not None) + "\n")
    return path


BLOCK_RE = re.compile(
    r"/\*\*((?:(?!\*/).)*)\*/\s*((?:[^;{/]|/(?!\*))*?)\s*;", re.S)
NAME_RE = re.compile(r"([A-Za-z_]\w*)\s*\(")


def main():
    total = 0
    for header, include, libname in HEADERS:
        src = os.path.join(INCDIR, header)
        if not os.path.exists(src):
            continue
        text = open(src, encoding="utf-8", errors="replace").read()
        count = 0
        for comment, decl in BLOCK_RE.findall(text):
            if "\\brief" not in comment:
                continue
            decl_clean = clean_decl(decl)
            m = NAME_RE.search(decl_clean)
            if not m:
                continue
            name = m.group(1)
            if not re.match(r"^(cu|cuda|CU|curand|nvrtc|cufft|nvtx)", name):
                continue
            if name.endswith("_v2") or name.endswith("_ptsz"):
                continue
            brief, desc, params, ret, sa, notes = parse_block(unescape(comment),
                                                              decl_clean)
            target = os.path.join(OUTDIR, f"{name}.{SECTION}")
            if os.path.exists(target) and header != HEADERS[0][0]:
                continue  # the runtime API wins on name clashes
            write_page(name, decl_clean, include, libname, brief, desc,
                       params, ret, sa, notes)
            count += 1
        print(f"{header:30s} {count:4d} pages", file=sys.stderr)
        total += count
    print(f"{total} CUDA man pages total -> {OUTDIR}", file=sys.stderr)


if __name__ == "__main__":
    main()
