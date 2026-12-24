#!/bin/sh
set -eu
mkdir -p public
curl -fLsS 'https://drive.google.com/uc?export=download&id=1O_YvAgUwpVmAJxDJW4YXQT-A1EBEvG_a' -o public/cartao.pdf
[ "$(head -c 5 public/cartao.pdf)" = '%PDF-' ]
printf '%s\n' '<!doctype html><html lang="pt-BR"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><meta http-equiv="refresh" content="0;url=cartao.pdf"><title>My Support</title><a href="cartao.pdf">Abrir cartão digital My Support</a></html>' > public/index.html
