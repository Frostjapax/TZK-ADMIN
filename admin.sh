#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

CONF="${XDG_CONFIG_HOME:-$HOME/.config}/tzk-admin"
PRIVATE="$CONF/private.pem"
PUBLIC="$CONF/public.pem"

mkdir -p "$CONF"
chmod 700 "$CONF"

case "${1:-}" in
  init)
    DEST="${2:?Informe o destino da chave publica}"
    if [ ! -s "$PRIVATE" ]; then
      openssl genpkey -algorithm RSA \
        -pkeyopt rsa_keygen_bits:3072 -out "$PRIVATE"
      chmod 600 "$PRIVATE"
    fi
    openssl pkey -in "$PRIVATE" -pubout -out "$PUBLIC"
    install -m 644 "$PUBLIC" "$DEST"
    echo "[OK] Chaves preparadas."
    echo "[OK] Chave privada mantida fora do repositorio."
    ;;

  issue)
    [ -s "$PRIVATE" ] || {
      echo "[ERRO] Execute primeiro: ./admin.sh init CAMINHO_CHAVE_PUBLICA"
      exit 1
    }

    read -r -p "ID: " ID
    read -r -p "Nick: " NICK

    [[ "$ID" =~ ^[A-Za-z0-9._-]{3,48}$ ]] || {
      echo "[ERRO] ID invalido."
      exit 1
    }
    [[ "$NICK" =~ ^[A-Za-z0-9._\ -]{2,40}$ ]] || {
      echo "[ERRO] Nick invalido. Use letras, numeros, espacos, ponto, _ ou -."
      exit 1
    }

    read -r -s -p "Senha (minimo 12 caracteres): " PASS
    echo
    [ "${#PASS}" -ge 12 ] || {
      echo "[ERRO] A senha precisa ter pelo menos 12 caracteres."
      exit 1
    }

    SALT="$(openssl rand -hex 16)"
    HASH="$(openssl passwd -6 -salt "$SALT" "$PASS")"
    unset PASS

    OUT="$CONF/issued"
    mkdir -p "$OUT"
    chmod 700 "$OUT"

    PAYLOAD="$(mktemp)"
    SIG="$(mktemp)"
    trap 'rm -f "$PAYLOAD" "$SIG"' EXIT

    printf 'ID=%s\nNICK=%s\nSALT=%s\nHASH=%s\n' \
      "$ID" "$NICK" "$SALT" "$HASH" > "$PAYLOAD"

    openssl dgst -sha256 -sign "$PRIVATE" \
      -out "$SIG" "$PAYLOAD"

    {
      cat "$PAYLOAD"
      printf 'SIGNATURE='
      base64 < "$SIG" | tr -d '\n'
      printf '\n'
    } > "$OUT/$ID.tzklic"

    chmod 600 "$OUT/$ID.tzklic"
    echo "[OK] Credencial criada."
    echo "Arquivo privado: $OUT/$ID.tzklic"
    echo "Transfira esse arquivo ao usuario por canal privado."
    ;;

  *)
    echo "Uso:"
    echo "  ./admin.sh init CAMINHO_CHAVE_PUBLICA"
    echo "  ./admin.sh issue"
    exit 1
    ;;
esac
