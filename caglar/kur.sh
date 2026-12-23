#!/bin/bash
# Oracle Cloud Shell'de calisir: sifreli paketi indirir, acar, oyun sunucusuna kurar.
set -e
D=https://raw.githubusercontent.com/mehmetdem2005/SERVERS-/main/caglar; . ~/caglar.env; T=$(mktemp -d); trap 'rm -rf $T' EXIT; cd $T
for f in paket.bin paket.anahtar paket.sha256; do curl -fsSL -o "$f" "$D/$f?$RANDOM"; done
openssl pkeyutl -decrypt -inkey ~/.caglar_tasima.pem -pkeyopt rsa_padding_mode:oaep -pkeyopt rsa_oaep_md:sha256 -in paket.anahtar -out k
openssl enc -d -aes-256-cbc -pbkdf2 -in paket.bin -out s.zip -pass file:k
[ "$(sha256sum < s.zip | cut -c1-64)" = "$(cat paket.sha256)" ] || { echo "PAKET BOZUK"; exit 1; }
scp -q -i ~/.ssh/caglar s.zip ubuntu@$P:s.zip
ssh -i ~/.ssh/caglar ubuntu@$P 'rm -rf Caglar_Sunucu && unzip -oq s.zip && sudo bash Caglar_Sunucu/kur.sh; rm -rf s.zip Caglar_Sunucu'
