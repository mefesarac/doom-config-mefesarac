#!/usr/bin/env bash
# Doom'daki K / SPC c k / SPC c K dokuman aramasi icin man sayfalarini kurar (Debian).
#
# Kullanim:
#   ./install-docs.sh                 -> hepsi: c cpp cuda x86 riscv
#   ./install-docs.sh c x86           -> sadece secilenler
#   NO_APT=1 ./install-docs.sh        -> apt adimini atla (paketler zaten kurulu)
#
# Tekrar calistirmak = guncellemek: x86/RISC-V kaynaklari git pull edilir,
# CUDA ve RISC-V sayfalari yeniden uretilir.
#
# Kaynaklar:
#   c     -> apt manpages-dev (resmi Linux man-pages; bolum 2, 3)
#   cpp   -> cppman (cppreference.com), ~/.venvs/cppman; sayfayi ilk aramada ceker
#   cuda  -> /usr/include/cuda*.h doxygen metni -> gen-cuda-man.py -> man3/*.3cuda
#            (apt nvidia-cuda-dev, Debian'da non-free bileseni gerekir)
#   x86   -> github.com/ttmo-O/x86-manpages (Intel SDM) -> man7/x86-*.7
#   riscv -> github.com/riscv-software-src/riscv-unified-db -> gen-riscv-man.py
#            -> man7/riscv-*.7
#
# Sayfalar ~/.local/share/man altina yazilir; man-db bu dizini ~/.local/bin
# PATH'teyken kendiliginden tarar (Debian ~/.profile bunu ekler).
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MAN="$HOME/.local/share/man"
SRC="${DOCS_SRC:-${XDG_DATA_HOME:-$HOME/.local/share}/doom-docs/src}"
VENV="$HOME/.venvs/cppman"
NO_APT="${NO_APT:-0}"

ALL=(c cpp cuda x86 riscv)
SEL=("$@")
[ ${#SEL[@]} -eq 0 ] && SEL=("${ALL[@]}")

say()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*"; }
want() { local x; for x in "${SEL[@]}"; do [ "$x" = "$1" ] && return 0; done; return 1; }

for x in "${SEL[@]}"; do
    case "$x" in c|cpp|cuda|x86|riscv) ;; *) warn "bilinmeyen secim: $x (gecerli: ${ALL[*]})"; exit 1 ;; esac
done

# ---------------------------------------------------------------- apt
pkgs=(man-db)
want c     && pkgs+=(manpages-dev)
want cpp   && pkgs+=(python3 python3-venv groff-base)
want cuda  && pkgs+=(python3 nvidia-cuda-dev)
want x86   && pkgs+=(git)
want riscv && pkgs+=(git python3 python3-yaml)

if [ "$NO_APT" != 1 ]; then
    if want cuda && ! apt-cache policy nvidia-cuda-dev 2>/dev/null | grep -q 'Candidate: [0-9]'; then
        warn "nvidia-cuda-dev bulunamadi: /etc/apt/sources.list(.d) icinde 'non-free' bilesenini acip 'sudo apt update' yap"
        exit 1
    fi
    say "apt: ${pkgs[*]}"
    sudo apt-get install -y "${pkgs[@]}"
fi

mkdir -p "$MAN/man3" "$MAN/man7" "$SRC" "$HOME/.local/bin"

# git deposunu klonla ya da guncelle. $3.. = ek clone argumanlari
fetch() {
    local url="$1" dir="$2"; shift 2
    if [ -d "$dir/.git" ]; then
        git -C "$dir" pull -q --ff-only
    else
        git clone -q --depth 1 "$@" "$url" "$dir"
    fi
}

# ---------------------------------------------------------------- C
if want c; then
    say "C: manpages-dev"
    if man -w -s 3 printf >/dev/null 2>&1; then echo "   printf(3) bulundu"; else warn "printf(3) bulunamadi"; fi
fi

# ---------------------------------------------------------------- C++
if want cpp; then
    say "C++: cppman ($VENV)"
    [ -x "$VENV/bin/cppman" ] || python3 -m venv "$VENV"
    "$VENV/bin/pip" install -q --upgrade cppman
    ln -sf "$VENV/bin/cppman" "$HOME/.local/bin/cppman"
    # cppman'in onbellegini (~/.cache/cppman) man-db yoluna ekler (~/.manpath)
    "$VENV/bin/cppman" -m true >/dev/null
    echo "   sayfalar ilk aramada cppreference.com'dan cekilir (hepsi icin: cppman -c)"
fi

# ---------------------------------------------------------------- CUDA
if want cuda; then
    say "CUDA: NVIDIA header'larindan 3cuda sayfalari"
    python3 -I "$HERE/gen-cuda-man.py"
fi

# ---------------------------------------------------------------- x86
if want x86; then
    say "x86: Intel SDM (ttmo-O/x86-manpages)"
    fetch https://github.com/ttmo-O/x86-manpages "$SRC/x86-manpages"
    rm -f "$MAN"/man7/x86-*.7
    cp "$SRC"/x86-manpages/man7/x86-*.7 "$MAN/man7/"
fi

# ---------------------------------------------------------------- RISC-V
if want riscv; then
    say "RISC-V: riscv-unified-db"
    fetch https://github.com/riscv-software-src/riscv-unified-db "$SRC/udb" \
          --filter=blob:none --sparse
    git -C "$SRC/udb" sparse-checkout set spec/std/isa/inst
    python3 -I "$HERE/gen-riscv-man.py" "$SRC/udb" "$MAN/man7"
fi

# ---------------------------------------------------------------- index
say "mandb index"
mandb -q "$MAN" || mandb -q || true

say "ozet"
want cuda  && printf '   3cuda : %s sayfa\n' "$(find "$MAN/man3" -name '*.3cuda' | wc -l)"
want x86   && printf '   x86   : %s sayfa\n' "$(find "$MAN/man7" -name 'x86-*.7' | wc -l)"
want riscv && printf '   riscv : %s sayfa\n' "$(find "$MAN/man7" -name 'riscv-*.7' | wc -l)"
case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) warn "~/.local/bin PATH'te degil: man ~/.local/share/man'i bulamayabilir (yeniden giris yap)" ;;
esac
say "bitti. Doom'da: K / SPC c k (imlecteki kelime), SPC c K (sorarak)"
