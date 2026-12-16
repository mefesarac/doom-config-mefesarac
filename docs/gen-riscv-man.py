#!/usr/bin/env python3
"""Generate RISC-V instruction man pages from RISC-V International's
riscv-unified-db (https://github.com/riscv-software-src/riscv-unified-db).

Every page text comes from the database's per-instruction YAML
(spec/std/isa/inst/**/*.yaml): long_name, description, assembly, encoding,
definedBy, pseudoinstructions and the IDL operation().

Pages: ~/.local/share/man/man7/riscv-<mnemonic>.7   (e.g. riscv-fmadd.s.7)
Standard assembler pseudoinstructions (from the ISA manual's pseudoinstruction
tables) become .so redirects to the instruction they expand to.

usage: gen-riscv-man.py [UDB_DIR] [OUT_DIR]
"""
import datetime
import glob
import os
import re
import subprocess
import sys

import yaml

HERE = os.path.dirname(os.path.abspath(__file__))
UDB = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "src", "udb")
OUT = sys.argv[2] if len(sys.argv) > 2 else os.path.expanduser("~/.local/share/man/man7")
INST = os.path.join(UDB, "spec", "std", "isa", "inst")
PREFIX = "riscv-"

# pseudoinstruction -> base instruction (RISC-V unprivileged ISA manual,
# "RISC-V Assembly Programmer's Handbook" pseudoinstruction tables)
PSEUDO = {
    "nop": "addi", "li": "addi", "mv": "addi", "not": "xori", "neg": "sub",
    "negw": "subw", "sext.w": "addiw", "seqz": "sltiu", "snez": "sltu",
    "sltz": "slt", "sgtz": "slt",
    "fmv.s": "fsgnj.s", "fabs.s": "fsgnjx.s", "fneg.s": "fsgnjn.s",
    "fmv.d": "fsgnj.d", "fabs.d": "fsgnjx.d", "fneg.d": "fsgnjn.d",
    "beqz": "beq", "bnez": "bne", "blez": "bge", "bgez": "bge",
    "bltz": "blt", "bgtz": "blt", "bgt": "blt", "ble": "bge",
    "bgtu": "bltu", "bleu": "bgeu",
    "j": "jal", "jr": "jalr", "ret": "jalr", "call": "jalr", "tail": "jalr",
    "la": "auipc", "lla": "auipc",
    "rdinstret": "csrrs", "rdcycle": "csrrs", "rdtime": "csrrs",
    "rdinstreth": "csrrs", "rdcycleh": "csrrs", "rdtimeh": "csrrs",
    "csrr": "csrrs", "csrw": "csrrw", "csrs": "csrrs", "csrc": "csrrc",
    "csrwi": "csrrwi", "csrsi": "csrrsi", "csrci": "csrrci",
    "frcsr": "csrrs", "fscsr": "csrrw", "frrm": "csrrs", "fsrm": "csrrw",
    "fsrmi": "csrrwi", "frflags": "csrrs", "fsflags": "csrrw",
    "fsflagsi": "csrrwi",
    "zext.b": "andi", "zext.w": "add.uw",
}


def esc(s):
    """Escape text for roff."""
    s = str(s).replace("\\", "\\e")
    return s


def line_safe(s):
    """Protect lines that start with a roff control character."""
    return "\\&" + s if s[:1] in (".", "'") else s


def inline(s):
    s = re.sub(r"\[\.[\w-]+\]#([^#]*)#", r"\1", s)        # [.rotate]#x# -> x
    s = re.sub(r"\\([()\[\]{}*_`<>#])", r"\1", s)      # AsciiDoc escapes
    s = esc(s)
    s = re.sub(r"`([^`]+)`", r"\\fB\1\\fR", s)
    s = re.sub(r"(?<![\w*])\*([^*\n]+)\*(?![\w*])", r"\\fB\1\\fR", s)
    s = re.sub(r"(?<![\w_])_([^_\n]+)_(?![\w_])", r"\\fI\1\\fR", s)
    s = re.sub(r"<<[^,>]*,\s*([^>]+)>>", r"\1", s)   # <<ref, text>>
    s = re.sub(r"<<([^>]+)>>", r"\1", s)
    return s


def adoc_to_roff(text):
    """Very small AsciiDoc subset -> roff (paragraphs, lists, literal blocks)."""
    out = []
    literal = False
    pending = ""
    table = None          # cell separator while inside a |=== / !=== table
    text = re.sub(r"<%.*?%>", "", str(text))     # ERB conditionals of the db
    for raw in text.rstrip().splitlines():
        line = raw.rstrip()
        if re.match(r"^[|!]===$", line):
            if table is None:
                table = line[0]
                out.append(".PP\n.nf")
            else:
                table = None
                out.append(".fi")
            continue
        if table is not None:
            if line.endswith(" +"):          # hard line break inside a cell
                pending += line[:-2].strip() + " "
                continue
            line, pending = pending + line, ""
            if line.strip():
                cells = [c.strip()
                         for c in re.split(r"(?:\d+\+)?" + re.escape(table), line)]
                cells = [inline(c) for c in cells if c]
                out.append(line_safe("  " + "  \\(bv  ".join(cells)))
            continue
        if re.match(r"^\[[^\]]*\]$", line) or line == "+":
            continue                      # block attributes / continuations
        m = re.match(r"^\.([A-Za-z].*)$", line)
        if m:
            out.append(".PP\n\\fB%s\\fR" % inline(m.group(1)))
            continue
        if re.match(r"^(----|\.\.\.\.|\[source.*\]|\[NOTE\]|====)$", line):
            if line in ("----", "...."):
                literal = not literal
                out.append(".nf" if literal else ".fi")
            continue
        if literal:
            out.append(line_safe(esc(line)))
            continue
        if not line.strip():
            out.append(".PP")
            continue
        m = re.match(r"^\s*(\*+|-|\d+\.|\.)\s+(.*)$", line)
        if m:
            out.append('.IP "\\(bu" 2')
            out.append(line_safe(inline(m.group(2))))
            continue
        m = re.match(r"^\s*(NOTE|TIP|IMPORTANT|WARNING|CAUTION):\s*(.*)$", line)
        if m:
            out.append(".PP")
            out.append("\\fB%s:\\fR %s" % (m.group(1), inline(m.group(2))))
            continue
        if re.match(r"^=+\s", line):
            out.append(".SS " + inline(re.sub(r"^=+\s*", "", line)))
            continue
        out.append(line_safe(inline(line.strip())))
    if literal:
        out.append(".fi")
    return "\n".join(out)


def defined_by(d):
    if d is None:
        return ""
    if isinstance(d, dict):
        if set(d) == {"extension"}:
            return defined_by(d["extension"])
        if "name" in d and len(d) <= 2:
            v = d.get("version")
            return d["name"] + (" " + str(v) if v else "")
        for k in ("allOf", "anyOf", "oneOf", "noneOf"):
            if k in d:
                j = {"allOf": " and ", "anyOf": " or ", "oneOf": " xor "}.get(k, ", ")
                inner = j.join(defined_by(x) for x in d[k])
                return ("not (%s)" % inner) if k == "noneOf" else "(%s)" % inner
        if "not" in d:
            return "not " + defined_by(d["not"])
        return ", ".join("%s: %s" % (k, defined_by(v)) for k, v in d.items())
    if isinstance(d, list):
        return ", ".join(defined_by(x) for x in d)
    return str(d)


def encoding_block(enc):
    out = []
    if isinstance(enc, dict) and "match" not in enc:
        for base, e in enc.items():
            if e:
                out.append(".PP\n\\fB%s\\fR" % esc(base))
                out.append(encoding_block(e))
        return "\n".join(out)
    if not isinstance(enc, dict):
        return ""
    m = str(enc.get("match", ""))
    out.append(".nf")
    out.append("match: " + esc(m) + "   (bit 31 ... bit 0)")
    for v in enc.get("variables") or []:
        loc = v.get("location", "")
        extra = ""
        if v.get("not") is not None:
            extra += "  (!= %s)" % v["not"]
        if v.get("left_shift"):
            extra += "  (<< %s)" % v["left_shift"]
        if v.get("sign_extend"):
            extra += "  (sign-extended)"
        out.append("  %-8s %s%s" % (esc(v.get("name", "")), esc(loc), esc(extra)))
    out.append(".fi")
    return "\n".join(out)


def page(d, relpath, rev, date):
    name = d["name"]
    title = (PREFIX + name).upper()
    o = []
    o.append('.TH "%s" 7 "%s" "riscv-unified-db %s" "RISC-V ISA"' % (esc(title), date, rev))
    o.append(".SH NAME")
    o.append("%s \\- %s" % (esc(name), inline(d.get("long_name", ""))))
    o.append(".SH SYNOPSIS")
    o.append(".nf")
    o.append(line_safe("\\fB%s\\fR %s" % (esc(name), esc(d.get("assembly", "") or ""))))
    o.append(".fi")
    o.append(".SH DESCRIPTION")
    o.append(adoc_to_roff(d.get("description", "")))
    db = defined_by(d.get("definedBy"))
    if db:
        o.append(".SH EXTENSION")
        o.append(esc(db))
    if d.get("base"):
        o.append(".PP\nRV%s only." % d["base"])
    o.append(".SH ENCODING")
    o.append(encoding_block(d.get("encoding")))
    ps = d.get("pseudoinstructions") or []
    if ps:
        o.append(".SH PSEUDOINSTRUCTIONS")
        o.append(".nf")
        for p in ps:
            o.append(line_safe("%s    when %s" % (esc(p.get("to", "")), esc(p.get("when", "")))))
        o.append(".fi")
    acc = d.get("access")
    if isinstance(acc, dict):
        o.append(".SH PRIVILEGE")
        o.append("Accessible in: " + esc(", ".join("%s=%s" % kv for kv in acc.items())))
        if d.get("access_detail"):
            o.append(".PP\n" + adoc_to_roff(d["access_detail"]))
    op = d.get("operation()")
    if op:
        o.append(".SH OPERATION")
        o.append("(IDL, the database's executable specification)")
        o.append(".PP\n.nf")
        for line in str(op).rstrip().splitlines():
            o.append(line_safe(esc(line)))
        o.append(".fi")
    o.append(".SH SOURCE")
    o.append(".nf")
    o.append("riscv-unified-db (RISC-V International), commit %s" % rev)
    o.append(esc(relpath))
    o.append("https://github.com/riscv-software-src/riscv-unified-db")
    o.append(".fi")
    return "\n".join(o) + "\n"


def main():
    try:
        rev = subprocess.check_output(["git", "-C", UDB, "rev-parse", "--short", "HEAD"],
                                      text=True).strip()
    except Exception:
        rev = "unknown"
    date = datetime.date.today().isoformat()
    os.makedirs(OUT, exist_ok=True)
    for old in glob.glob(os.path.join(OUT, PREFIX + "*.7")):
        os.remove(old)
    names = set()
    for f in sorted(glob.glob(os.path.join(INST, "**", "*.yaml"), recursive=True)):
        with open(f) as fh:
            d = yaml.safe_load(fh)
        if not isinstance(d, dict) or d.get("kind") != "instruction":
            continue
        rel = os.path.relpath(f, UDB)
        with open(os.path.join(OUT, PREFIX + d["name"] + ".7"), "w") as fh:
            fh.write(page(d, rel, rev, date))
        names.add(d["name"])
    n_alias = 0
    for p, base in PSEUDO.items():
        if p in names or base not in names:
            continue
        with open(os.path.join(OUT, PREFIX + p + ".7"), "w") as fh:
            fh.write(".so man7/%s%s.7\n" % (PREFIX, base))
        n_alias += 1
    print("riscv: %d instruction pages, %d pseudoinstruction redirects -> %s"
          % (len(names), n_alias, OUT))


if __name__ == "__main__":
    main()
