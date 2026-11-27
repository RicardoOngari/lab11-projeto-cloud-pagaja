#!/bin/sh
# Troca o valor de INSTANCE_LABEL no index.html pelo valor da variável de ambiente.
# Assim cada EC2 mostra o próprio rótulo no rodapé sem precisar editar o HTML.
set -e
FILE=/usr/share/nginx/html/index.html
LABEL="${INSTANCE_LABEL:-web-srv-01}"
sed -i "s|const INSTANCE_LABEL = \"[^\"]*\";|const INSTANCE_LABEL = \"${LABEL}\";|" "$FILE"
sed -i "s|id=\"host\">[^<]*<|id=\"host\">${LABEL}<|" "$FILE"
echo "INSTANCE_LABEL definido como: ${LABEL}"
