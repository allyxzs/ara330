#!/usr/bin/env python3
"""Gera assets/demo.gif e assets/print.png do ARA 330.

Terminal simulado com o texto REAL da saída de `./ara330-bin demo`
(capturado do binário compilado). O GIF tem 8 quadros que revelam a
saída progressivamente; o PNG é o terminal completo.
"""
import os
import subprocess
import sys

from PIL import Image, ImageDraw, ImageFont

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BINARIO = os.path.join(RAIZ, "ara330-bin")
LARGURA, ALTURA = 820, 560
FUNDO = (30, 30, 46)
BARRA = (45, 45, 68)
TEXTO = (220, 220, 220)
VERDE = (120, 220, 130)
AMARELO = (240, 210, 110)
CINZA = (150, 150, 170)

FONTES = [
    "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf",
    "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf",
]


def fonte(tamanho, negrito=False):
    caminho = FONTES[1] if negrito else FONTES[0]
    try:
        return ImageFont.truetype(caminho, tamanho)
    except OSError:
        return ImageFont.load_default()


def captura_demo():
    if not os.path.exists(BINARIO):
        env = dict(os.environ)
        crystal = os.path.join(os.path.expanduser("~"), "crystal-1.22.3", "bin")
        env["PATH"] = crystal + os.pathsep + env.get("PATH", "")
        subprocess.run(["make", "build"], cwd=RAIZ, env=env, check=True)
    saida = subprocess.run(
        [BINARIO, "demo"], cwd=RAIZ, capture_output=True, text=True, check=True
    ).stdout
    return saida.rstrip("\n").split("\n")


def desenha_terminal(linhas, titulo="$ ara330 demo"):
    img = Image.new("RGB", (LARGURA, ALTURA), FUNDO)
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, LARGURA, 30], fill=BARRA)
    d.ellipse([12, 10, 24, 22], fill=(255, 95, 86))
    d.ellipse([32, 10, 44, 22], fill=(255, 189, 46))
    d.ellipse([52, 10, 64, 22], fill=(39, 201, 63))
    d.text((76, 8), "ara330 — terminal", font=fonte(13), fill=CINZA)
    f = fonte(14)
    f_negrito = fonte(14, negrito=True)
    y = 44
    d.text((16, y), titulo, font=f_negrito, fill=VERDE)
    y += 22
    for linha in linhas:
        if linha.startswith("=="):
            d.text((16, y), linha, font=f_negrito, fill=AMARELO)
        else:
            d.text((16, y), linha, font=f, fill=TEXTO)
        y += 19
    return img


def main():
    linhas = captura_demo()
    print(f"demo: {len(linhas)} linhas capturadas do binário")
    # print.png: terminal completo
    img = desenha_terminal(linhas)
    img.save(os.path.join(RAIZ, "assets", "print.png"))
    # demo.gif: 8 quadros revelando a saída progressivamente
    quadros = []
    total = len(linhas)
    for i in range(8):
        fim = (i + 1) * total // 8
        quadros.append(desenha_terminal(linhas[:fim]))
    quadros[0].save(
        os.path.join(RAIZ, "assets", "demo.gif"),
        save_all=True,
        append_images=quadros[1:],
        duration=160,
        loop=0,
    )
    print("assets/demo.gif e assets/print.png gerados")


if __name__ == "__main__":
    main()
