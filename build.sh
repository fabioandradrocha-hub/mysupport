#!/bin/sh
set -eu
mkdir -p public
curl -fLsS 'https://drive.google.com/uc?export=download&id=1O_YvAgUwpVmAJxDJW4YXQT-A1EBEvG_a' -o original.pdf
[ "$(head -c 5 original.pdf)" = '%PDF-' ]
python3 -m pip install --quiet --target /tmp/mysupport-pdf pymupdf==1.26.7 Pillow
PYTHONPATH=/tmp/mysupport-pdf python3 - <<'PY'
import fitz
doc = fitz.open('original.pdf')
page = doc[0]
labels = page.search_for('Salvar contato')
assert len(labels) == 1
links = [l for l in page.get_links() if l['from'].intersects(labels[0])]
assert len(links) == 1
link = links[0]
page.delete_link(link)
page.insert_link({'kind':fitz.LINK_URI,'from':link['from'],'uri':'https://wa.me/5581979078435'})
if len(doc) > 1:
    doc.delete_pages(from_page=1, to_page=len(doc)-1)
doc.save('public/cartao.pdf')
with open('public/contato.vcf','wb') as f:
    f.write(('\r\n'.join(['BEGIN:VCARD','VERSION:3.0','N:My Support;;;;','FN:My Support','ORG:My Support','TEL;TYPE=CELL,WORK:+5581979078435','URL:https://mysupport-fpq1.onrender.com','END:VCARD',''])).encode('utf-8'))
PY
printf '%s\n' '<!doctype html><html lang="pt-BR"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><meta http-equiv="refresh" content="0;url=cartao.pdf"><title>My Support</title><a href="cartao.pdf">Abrir cartão digital My Support</a></html>' > public/index.html

cat > public/teste-contato.html <<'HTML'
<!doctype html><html lang="pt-BR"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Teste My Support</title><style>body{background:#101713;color:white;font:17px system-ui;max-width:440px;margin:40px auto;padding:20px}a{display:block;background:#08783e;color:white;padding:16px;border-radius:10px;text-decoration:none;margin:15px 0}p{line-height:1.5}</style><h1>My Support</h1><p>Teste de integração com contatos. O cartão oficial não foi alterado.</p><a href="/contato.vcf">Teste 1 — Abrir contato vCard</a><a href="intent:#Intent;action=android.intent.action.INSERT;type=vnd.android.cursor.dir/contact;S.name=My%20Support;S.phone=%2B5581979078435;end">Teste 2 — Agenda Android (Chrome)</a><p>O segundo teste é experimental e não funciona no iPhone. Se não abrir a agenda, use o primeiro. Nenhum contato é salvo sem confirmação.</p></html>
HTML

curl -fLsS 'https://drive.google.com/uc?export=download&id=1iYmSSLx-loOTGs_XtDyLnHzetQvQIMYa' -o capa-original
PYTHONPATH=/tmp/mysupport-pdf python3 - <<'PY'
from PIL import Image
with Image.open('capa-original') as im:
    im.convert('RGB').save('public/capa.jpg', quality=92)
PY
cat > public/index.html <<'HTML'
<!doctype html><html lang="pt-BR"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>My Support | Especialista em reparos de iPhone</title><meta property="og:type" content="website"><meta property="og:url" content="https://mysupport-fpq1.onrender.com/"><meta property="og:title" content="My Support | Especialista em reparos de iPhone"><meta property="og:description" content="Reparo Delivery — Atendemos na sua casa ou buscamos o seu aparelho."><meta property="og:image" content="https://mysupport-fpq1.onrender.com/capa.jpg"><meta property="og:image:type" content="image/jpeg"><meta name="twitter:card" content="summary_large_image"><meta name="twitter:image" content="https://mysupport-fpq1.onrender.com/capa.jpg"></head><body><a href="cartao.pdf">Abrir cartão digital My Support</a><script>location.replace("cartao.pdf");</script></body></html>
HTML

cat > public/index.html <<'HTML'
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>My Support | Especialista em reparos de iPhone</title>
<meta property="og:type" content="website">
<meta property="og:url" content="https://mysupport-fpq1.onrender.com/">
<meta property="og:title" content="My Support | Especialista em reparos de iPhone">
<meta property="og:description" content="Reparo Delivery — Atendemos na sua casa ou buscamos o seu aparelho.">
<meta property="og:image" content="https://mysupport-fpq1.onrender.com/capa.jpg">
<meta property="og:image:type" content="image/jpeg">
<meta name="twitter:card" content="summary_large_image">
<meta name="twitter:image" content="https://mysupport-fpq1.onrender.com/capa.jpg">
<style>
*{box-sizing:border-box}body{margin:0;background:#02120a;color:#fff;font-family:system-ui,-apple-system,Segoe UI,Roboto,sans-serif}
main{max-width:480px;margin:0 auto;padding:20px 18px 36px;text-align:center}
img{width:100%;border-radius:14px;display:block}
h1{margin:22px 0 6px;font-size:30px}p{margin:0 0 20px;color:#cfe8d8;line-height:1.45}
a{display:block;background:#8cff00;color:#02120a;font-weight:700;font-size:18px;text-decoration:none;padding:16px 14px;border-radius:12px;margin:12px 0}
a:active{opacity:.85}
</style>
</head>
<body>
<main>
<img src="capa.jpg" alt="My Support — Especialista em reparos de iPhone">
<h1>My Support</h1>
<p>Especialista em reparos de iPhone<br>Jaboatão dos Guararapes e Recife – PE</p>
<a href="cartao.pdf">Abrir cartão digital</a>
<a href="https://wa.me/5581979078435">Conversar no WhatsApp</a>
<a href="https://g.page/r/CfD9eP2Fb2e3EAI/review">Avalie no Google ⭐</a>
<a href="contato.vcf">Salvar contato</a>
</main>
</body>
</html>
HTML
