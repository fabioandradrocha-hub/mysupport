#!/bin/sh
set -eu
mkdir -p public
curl -fLsS 'https://drive.google.com/uc?export=download&id=1O_YvAgUwpVmAJxDJW4YXQT-A1EBEvG_a' -o original.pdf
[ "$(head -c 5 original.pdf)" = '%PDF-' ]
python3 -m pip install --quiet --target /tmp/mysupport-pdf pymupdf==1.26.7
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
page.insert_link({'kind':fitz.LINK_URI,'from':link['from'],'uri':'https://mysupport-fpq1.onrender.com/contato.vcf'})
if len(doc) > 1:
    doc.delete_pages(from_page=1, to_page=len(doc)-1)
doc.save('public/cartao.pdf')
with open('public/contato.vcf','wb') as f:
    f.write(('\r\n'.join(['BEGIN:VCARD','VERSION:3.0','N:My Support;;;;','FN:My Support','ORG:My Support','TEL;TYPE=CELL,WORK:+5581979078435','URL:https://mysupport-fpq1.onrender.com','END:VCARD',''])).encode('utf-8'))
PY
printf '%s\n' '<!doctype html><html lang="pt-BR"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><meta http-equiv="refresh" content="0;url=cartao.pdf"><title>My Support</title><a href="cartao.pdf">Abrir cartão digital My Support</a></html>' > public/index.html
