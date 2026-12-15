# TZK-ADMIN

Gerador local de credenciais assinadas para o painel TZK ADB.

## Preparar o administrador

```bash
pkg install openssl -y
./admin.sh init "$HOME/Tzk16cm/tzk_adb/auth_public.pem"
```

A chave privada fica em `~/.config/tzk-admin/private.pem`, fora do repositorio.
Nunca a publique nem a envie. A chave publica correspondente e publicada em
`tzk_adb/auth_public.pem` no repositorio do painel.

## Emitir credencial

```bash
./admin.sh issue
```

O arquivo `.tzklic` e criado em `~/.config/tzk-admin/issued/`. Transfira-o
ao titular por canal privado. No aparelho do titular:

```bash
mkdir -p ~/.config/tzk-adb
cp /caminho/da-credencial.tzklic ~/.config/tzk-adb/license.tzk
chmod 600 ~/.config/tzk-adb/license.tzk
```

## Limites

A assinatura protege a integridade da credencial e a senha nao fica em texto
puro. Este modelo offline nao oferece revogacao remota instantanea nem
expiracao automatica. Se a chave privada for perdida ou comprometida, gere
outro par de chaves, publique a nova chave publica e reemita as credenciais.
