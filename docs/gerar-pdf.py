#!/usr/bin/env python3
"""
Script: docs/gerar-pdf.py
Converte o relatório Markdown para HTML estilizado e renderiza em PDF via Google Chrome Headless.
Equipe: Daniel Satel Pereira, Felipe Pestana e Kellton Felipe
"""
import os
import subprocess
import markdown

ROOT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MD_FILE = os.path.join(ROOT_DIR, "docs", "tutorial-trabalho3.md")
CSS_FILE = os.path.join(ROOT_DIR, "docs", "style.css")
HTML_FILE = os.path.join(ROOT_DIR, "docs", "relatorio.html")
PDF_OUTPUT = os.path.join(ROOT_DIR, "Trabalho3_DevOps_Biblioteca_Equipe.pdf")

print(f"==> Lendo arquivo Markdown: {MD_FILE}")
with open(MD_FILE, "r", encoding="utf-8") as f:
    md_content = f.read()

print("==> Convertendo Markdown para HTML com extensões (tabelas, blocos de código)...")
html_body = markdown.markdown(
    md_content,
    extensions=["tables", "fenced_code", "toc", "sane_lists"]
)

with open(CSS_FILE, "r", encoding="utf-8") as f:
    css_content = f.read()

full_html = f"""<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <title>Trabalho 3 - DevOps Cloud - Biblioteca Multicloud</title>
    <style>
        {css_content}
    </style>
</head>
<body>
    {html_body}
</body>
</html>
"""

print(f"==> Salvando HTML intermediário: {HTML_FILE}")
with open(HTML_FILE, "w", encoding="utf-8") as f:
    f.write(full_html)

print("==> Renderizando PDF via Google Chrome Headless...")
chrome_cmd = [
    "google-chrome",
    "--headless",
    "--disable-gpu",
    "--no-sandbox",
    "--print-to-pdf-no-header",
    f"--print-to-pdf={PDF_OUTPUT}",
    HTML_FILE
]

res = subprocess.run(chrome_cmd, capture_output=True, text=True)
if res.returncode == 0:
    size_kb = os.path.getsize(PDF_OUTPUT) / 1024
    print(f"==> [SUCESSO] PDF gerado com sucesso!")
    print(f"==> Arquivo: {PDF_OUTPUT} ({size_kb:.1f} KB)")
else:
    print(f"==> [ERRO] Falha ao renderizar PDF: {res.stderr}")
    exit(1)
